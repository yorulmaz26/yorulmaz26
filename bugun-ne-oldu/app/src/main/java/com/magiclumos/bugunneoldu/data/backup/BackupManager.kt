package com.magiclumos.bugunneoldu.data.backup

import android.content.Context
import android.net.Uri
import androidx.room.withTransaction
import com.magiclumos.bugunneoldu.BuildConfig
import com.magiclumos.bugunneoldu.core.di.IoDispatcher
import com.magiclumos.bugunneoldu.core.text.SearchNormalizer
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.CapsuleDao
import com.magiclumos.bugunneoldu.data.db.EventCategoryEntity
import com.magiclumos.bugunneoldu.data.db.EventDao
import com.magiclumos.bugunneoldu.data.db.EventEntryLinkEntity
import com.magiclumos.bugunneoldu.data.db.JournalDao
import com.magiclumos.bugunneoldu.data.db.JournalEntryEntity
import com.magiclumos.bugunneoldu.data.db.LifeEventEntity
import com.magiclumos.bugunneoldu.data.db.MediaAttachmentEntity
import com.magiclumos.bugunneoldu.data.db.MediaTypes
import com.magiclumos.bugunneoldu.data.db.TimeCapsuleEntity
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.data.repo.CapsuleScheduleHook
import com.magiclumos.bugunneoldu.domain.EventCategory
import com.magiclumos.bugunneoldu.domain.Recurrence
import com.magiclumos.bugunneoldu.domain.Mood
import dagger.hilt.android.qualifiers.ApplicationContext
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import java.util.zip.Deflater
import java.util.zip.ZipEntry
import java.util.zip.ZipInputStream
import java.util.zip.ZipOutputStream
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.withContext
import kotlinx.serialization.json.Json

/** İçe aktarma hatası. Kullanıcıya [reason] üzerinden yerelleştirilmiş metin gösterilir; [detail] yalnızca teknik bilgidir. */
class BackupFormatException(val reason: Reason, detail: String? = null) : IOException(listOfNotNull(reason.name, detail).joinToString(": ")) {
    enum class Reason { NOT_A_BACKUP, NEWER_VERSION, NO_SPACE, CORRUPT }
}

/** İçe aktarma öncesi kullanıcıya gösterilen doğrulanmış önizleme. */
data class ImportPreview(
    val manifest: BackupManifest,
    val entries: List<BackupEntry>,
    val existingIds: Set<String>,
    internal val workDir: File,
    val capsules: List<BackupCapsule> = emptyList(),
    val events: BackupEvents = BackupEvents(),
    val existingCapsuleIds: Set<String> = emptySet(),
    val existingEventIds: Set<String> = emptySet(),
) {
    val newCount get() = entries.count { it.id !in existingIds }
    val duplicateCount get() = entries.size - newCount
    val mediaCount get() = entries.sumOf { it.media.size }
    val capsuleCount get() = capsules.size
    val eventCount get() = events.events.size
}

enum class ImportMode { MERGE, REPLACE }

data class ImportResult(val imported: Int, val skipped: Int, val photos: Int, val capsules: Int = 0, val events: Int = 0)

/**
 * Dışa aktarma/geri yükleme. Dosya konumunu kullanıcı Android dosya seçicisiyle (SAF) belirler;
 * uygulama hiçbir veriyi kendiliğinden bir yere göndermez.
 */
@Singleton
class BackupManager @Inject constructor(
    @ApplicationContext private val context: Context,
    private val db: AppDatabase,
    private val dao: JournalDao,
    private val capsuleDao: CapsuleDao,
    private val eventDao: EventDao,
    private val mediaStore: MediaFileStore,
    private val capsuleSchedule: CapsuleScheduleHook,
    private val clock: AppClock,
    @IoDispatcher private val io: CoroutineDispatcher,
) {
    private val json = Json {
        ignoreUnknownKeys = true // yeni sürümlerin eklediği alanlar eski sürümde okunabilsin
        encodeDefaults = true
        prettyPrint = false
    }

    suspend fun export(target: Uri, onProgress: (Float) -> Unit = {}): Int = withContext(io) {
        val out = context.contentResolver.openOutputStream(target, "wt") ?: throw IOException("cannot open output")
        out.use { export(it, onProgress) }
    }

    /** Akışa yazar ve dışa aktarılan kayıt sayısını döndürür. */
    suspend fun export(output: OutputStream, onProgress: (Float) -> Unit = {}): Int = withContext(io) {
        val total = dao.entryCount()
        val entries = ArrayList<BackupEntry>(total)
        ZipOutputStream(output.buffered()).use { zip ->
            val written = HashSet<String>()

            /** Medyayı arşive ekler (bir kez) ve arşiv yolunu döndürür; dosya kayıpsa null. Zaten sıkıştırılmış
             *  biçimler (JPEG, MP4, M4A) için sıkıştırma kapatılır: daha hızlı ve neredeyse aynı boyut. */
            fun putMedia(localPath: String): String? {
                val file = mediaStore.fileFor(localPath)
                if (!file.isFile) return null // kayıp dosya yedeği bozmasın
                val path = "media/${file.name}"
                if (written.add(path)) {
                    zip.setLevel(Deflater.NO_COMPRESSION)
                    zip.putNextEntry(ZipEntry(path))
                    file.inputStream().use { it.copyTo(zip) }
                    zip.closeEntry()
                    zip.setLevel(Deflater.DEFAULT_COMPRESSION)
                }
                return path
            }

            fun putJson(name: String, text: String) {
                zip.putNextEntry(ZipEntry(name))
                zip.write(text.toByteArray())
                zip.closeEntry()
            }

            var offset = 0
            var mediaCount = 0
            while (true) {
                val chunk = dao.entriesChunk(CHUNK, offset)
                if (chunk.isEmpty()) break
                for (e in chunk) {
                    val media = e.media.sortedWith(compareBy({ it.mediaType }, { it.displayOrder })).mapNotNull { m ->
                        val path = putMedia(m.localPath) ?: return@mapNotNull null
                        mediaCount++
                        BackupMedia(
                            id = m.id,
                            file = path,
                            displayOrder = m.displayOrder,
                            createdAt = m.createdAt,
                            mediaType = m.mediaType,
                            mimeType = m.mimeType,
                            durationMs = m.durationMs,
                            sizeBytes = m.sizeBytes,
                            thumbnail = m.thumbnailPath?.let(::putMedia),
                        )
                    }
                    entries += BackupEntry(
                        id = e.entry.id,
                        title = e.entry.title,
                        content = e.entry.content,
                        highlight = e.entry.highlight,
                        entryDate = e.entry.entryDate.toString(),
                        createdAt = e.entry.createdAt,
                        updatedAt = e.entry.updatedAt,
                        mood = e.entry.mood,
                        isFavorite = e.entry.isFavorite,
                        isDraft = e.entry.isDraft,
                        media = media,
                    )
                }
                offset += chunk.size
                if (total > 0) onProgress(offset.toFloat() / total * 0.9f)
            }
            val capsules = capsuleDao.all().map { c ->
                BackupCapsule(
                    id = c.id,
                    title = c.title,
                    message = c.message,
                    photo = c.photoPath?.let(::putMedia),
                    openDate = c.openDate.toString(),
                    createdAt = c.createdAt,
                    updatedAt = c.updatedAt,
                    notifiedAt = c.notifiedAt,
                    openedAt = c.openedAt,
                )
            }
            val events = BackupEvents(
                categories = eventDao.allCategories().map { BackupCategory(it.id, it.name, it.createdAt) },
                events = eventDao.all().map { ev ->
                    BackupEvent(
                        id = ev.id,
                        title = ev.title,
                        description = ev.description,
                        eventDate = ev.eventDate.toString(),
                        category = ev.category,
                        customCategoryId = ev.customCategoryId,
                        recurrence = ev.recurrence,
                        cover = ev.coverPath?.let(::putMedia),
                        createdAt = ev.createdAt,
                        updatedAt = ev.updatedAt,
                    )
                },
                links = eventDao.allLinks().map { BackupLink(it.eventId, it.entryId, it.createdAt) },
            )
            putJson(ENTRIES, json.encodeToString(entries))
            putJson(CAPSULES, json.encodeToString(capsules))
            putJson(EVENTS, json.encodeToString(events))
            val manifest = BackupManifest(
                formatVersion = BackupManifest.CURRENT_VERSION,
                appVersion = BuildConfig.VERSION_NAME,
                exportedAt = Instant.ofEpochMilli(clock.nowMillis()).toString(),
                entryCount = entries.size,
                mediaCount = mediaCount,
                capsuleCount = capsules.size,
                eventCount = events.events.size,
            )
            putJson(MANIFEST, json.encodeToString(manifest))
            onProgress(1f)
        }
        entries.size
    }

    suspend fun prepareImport(source: Uri): ImportPreview = withContext(io) {
        val input = context.contentResolver.openInputStream(source) ?: throw IOException("cannot open input")
        input.use { prepareImport(it) }
    }

    /**
     * Arşivi geçici klasöre açar ve doğrular: yol geçişi (../), boyut sınırı, biçim sürümü,
     * JSON yapısı, tarihler, medya türleri ve her medya referansının arşivde bulunması. Mevcut veriye dokunmaz.
     * v1 yedekleri (kapsül/olay dosyası olmayan, yalnızca fotoğraflı) aynen kabul edilir.
     */
    suspend fun prepareImport(input: InputStream): ImportPreview = withContext(io) {
        val workDir = File(context.cacheDir, "import-${UUID.randomUUID()}").apply { mkdirs() }
        try {
            var total = 0L
            var count = 0
            ZipInputStream(input.buffered()).use { zip ->
                while (true) {
                    val entry = zip.nextEntry ?: break
                    if (entry.isDirectory) continue
                    val name = entry.name
                    if (!isSafeName(name)) throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "unsafe path")
                    if (++count > MAX_FILES) throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "too many files")
                    val target = File(workDir, name)
                    target.parentFile?.mkdirs()
                    target.outputStream().use { out ->
                        val buf = ByteArray(64 * 1024)
                        while (true) {
                            val n = zip.read(buf)
                            if (n < 0) break
                            total += n
                            if (total > maxImportBytes()) throw BackupFormatException(BackupFormatException.Reason.NO_SPACE)
                            out.write(buf, 0, n)
                        }
                    }
                }
            }
            val manifestFile = File(workDir, MANIFEST)
            val entriesFile = File(workDir, ENTRIES)
            if (!manifestFile.exists() || !entriesFile.exists()) throw BackupFormatException(BackupFormatException.Reason.NOT_A_BACKUP)
            val manifest = try {
                json.decodeFromString<BackupManifest>(manifestFile.readText())
            } catch (e: Exception) {
                throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "manifest")
            }
            if (manifest.format != BackupManifest.FORMAT_ID) throw BackupFormatException(BackupFormatException.Reason.NOT_A_BACKUP)
            if (manifest.formatVersion > BackupManifest.CURRENT_VERSION) {
                throw BackupFormatException(BackupFormatException.Reason.NEWER_VERSION)
            }
            val entries = try {
                json.decodeFromString<List<BackupEntry>>(entriesFile.readText())
            } catch (e: Exception) {
                throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "entries")
            }
            val capsules = File(workDir, CAPSULES).takeIf { it.isFile }?.let {
                try {
                    json.decodeFromString<List<BackupCapsule>>(it.readText())
                } catch (e: Exception) {
                    throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "capsules")
                }
            } ?: emptyList()
            val events = File(workDir, EVENTS).takeIf { it.isFile }?.let {
                try {
                    json.decodeFromString<BackupEvents>(it.readText())
                } catch (e: Exception) {
                    throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "events")
                }
            } ?: BackupEvents()

            fun requireMedia(path: String?) {
                if (path == null) return
                if (!isSafeName(path) || !path.startsWith("media/") || !File(workDir, path).isFile) {
                    throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "missing media")
                }
            }
            fun requireDate(value: String) {
                runCatching { LocalDate.parse(value) }.getOrElse { throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "date") }
            }

            val ids = HashSet<String>()
            for (e in entries) {
                if (e.id.isBlank() || !ids.add(e.id)) throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "entry id")
                requireDate(e.entryDate)
                for (m in e.media) {
                    if (m.mediaType !in MEDIA_TYPES) throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "media type")
                    requireMedia(m.file)
                    requireMedia(m.thumbnail)
                }
            }
            val capsuleIds = HashSet<String>()
            for (c in capsules) {
                if (c.id.isBlank() || !capsuleIds.add(c.id)) throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "capsule")
                requireDate(c.openDate)
                requireMedia(c.photo)
            }
            val categoryIds = HashSet<String>()
            for (c in events.categories) {
                if (c.id.isBlank() || c.name.isBlank() || !categoryIds.add(c.id)) throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "category")
            }
            val eventIds = HashSet<String>()
            for (ev in events.events) {
                if (ev.id.isBlank() || !eventIds.add(ev.id)) throw BackupFormatException(BackupFormatException.Reason.CORRUPT, "event")
                requireDate(ev.eventDate)
                requireMedia(ev.cover)
            }
            ImportPreview(
                manifest = manifest,
                entries = entries,
                existingIds = dao.allEntryIds().toSet().intersect(ids),
                workDir = workDir,
                capsules = capsules,
                events = events,
                existingCapsuleIds = capsuleDao.allIds().toSet().intersect(capsuleIds),
                existingEventIds = eventDao.allIds().toSet().intersect(eventIds),
            )
        } catch (e: Exception) {
            workDir.deleteRecursively()
            throw e
        }
    }

    /**
     * MERGE: yedekteki ve cihazdaki aynı kimlikli kayıt/kapsül/olay atlanır (cihazdaki korunur), yeniler eklenir;
     * aynı adlı özel kategoriler birleştirilir.
     * REPLACE: cihazdaki bütün günlükler, kapsüller, olaylar ve medya silinir, yedek yüklenir.
     * Medya önce kopyalanır; veritabanı yazımı tek işlemde yapılır. Hata olursa kopyalanan dosyalar geri silinir.
     */
    suspend fun import(preview: ImportPreview, mode: ImportMode): ImportResult = withContext(io) {
        val copied = mutableListOf<String>()
        suspend fun copy(path: String?): String? {
            if (path == null) return null
            val src = File(preview.workDir, path)
            return mediaStore.importFile(src, src.extension).also(copied::add)
        }
        try {
            val merge = mode == ImportMode.MERGE
            val toImport = if (merge) preview.entries.filter { it.id !in preview.existingIds } else preview.entries
            val rows = toImport.map { e ->
                val entity = JournalEntryEntity(
                    id = e.id,
                    title = e.title,
                    content = e.content,
                    highlight = e.highlight,
                    entryDate = LocalDate.parse(e.entryDate),
                    createdAt = e.createdAt,
                    updatedAt = e.updatedAt,
                    mood = Mood.fromKey(e.mood)?.key,
                    isFavorite = e.isFavorite,
                    isDraft = e.isDraft,
                    searchText = SearchNormalizer.forEntry(e.title, e.content, e.highlight),
                )
                // Sıra her medya türü içinde 0'dan yeniden numaralanır.
                val media = e.media.groupBy { it.mediaType }.flatMap { (_, list) ->
                    list.sortedBy { it.displayOrder }.mapIndexed { index, m ->
                        MediaAttachmentEntity(
                            id = if (merge) UUID.randomUUID().toString() else m.id,
                            entryId = e.id,
                            localPath = copy(m.file)!!,
                            displayOrder = index,
                            createdAt = m.createdAt,
                            mediaType = m.mediaType,
                            mimeType = m.mimeType,
                            durationMs = m.durationMs,
                            sizeBytes = m.sizeBytes,
                            thumbnailPath = copy(m.thumbnail),
                        )
                    }
                }
                entity to media
            }
            val capsules = (if (merge) preview.capsules.filter { it.id !in preview.existingCapsuleIds } else preview.capsules).map { c ->
                TimeCapsuleEntity(
                    id = c.id,
                    title = c.title,
                    message = c.message,
                    photoPath = copy(c.photo),
                    openDate = LocalDate.parse(c.openDate),
                    createdAt = c.createdAt,
                    updatedAt = c.updatedAt,
                    notifiedAt = c.notifiedAt,
                    openedAt = c.openedAt,
                )
            }

            // Kategoriler: birleştirmede aynı kimlik ya da aynı ad (büyük/küçük harf duyarsız) varsa cihazdaki kullanılır.
            val categoryMap = HashMap<String, String>()
            val newCategories = ArrayList<EventCategoryEntity>()
            val deviceCategories = if (merge) eventDao.allCategories() else emptyList()
            for (c in preview.events.categories) {
                val existing = deviceCategories.firstOrNull { it.id == c.id }
                    ?: deviceCategories.firstOrNull { it.name.equals(c.name.trim(), ignoreCase = true) }
                    ?: newCategories.firstOrNull { it.name.equals(c.name.trim(), ignoreCase = true) }
                if (existing != null) {
                    categoryMap[c.id] = existing.id
                } else {
                    newCategories += EventCategoryEntity(c.id, c.name.trim(), c.createdAt)
                    categoryMap[c.id] = c.id
                }
            }
            val events = (if (merge) preview.events.events.filter { it.id !in preview.existingEventIds } else preview.events.events).map { ev ->
                LifeEventEntity(
                    id = ev.id,
                    title = ev.title,
                    description = ev.description,
                    eventDate = LocalDate.parse(ev.eventDate),
                    category = EventCategory.fromKey(ev.category).key,
                    customCategoryId = ev.customCategoryId?.let(categoryMap::get),
                    recurrence = Recurrence.fromKey(ev.recurrence).name,
                    coverPath = copy(ev.cover),
                    createdAt = ev.createdAt,
                    updatedAt = ev.updatedAt,
                )
            }

            val oldFiles = if (merge) {
                emptyList()
            } else {
                dao.allMediaPaths() + dao.allThumbnailPaths() + capsuleDao.allPhotoPaths() + eventDao.allCoverPaths()
            }
            db.withTransaction {
                if (!merge) {
                    eventDao.deleteAll() // bağlantılar CASCADE ile silinir
                    eventDao.deleteAllCategories()
                    capsuleDao.deleteAll()
                    dao.deleteAllEntries()
                }
                rows.forEach { (entity, media) ->
                    dao.insertEntry(entity)
                    if (media.isNotEmpty()) dao.insertMedia(media)
                }
                capsules.forEach { capsuleDao.insert(it) }
                newCategories.forEach { eventDao.insertCategory(it) }
                events.forEach { eventDao.insert(it) }
                // Bağlantı yalnızca iki ucu da veritabanında varsa eklenir (birleştirmede cihazdaki kayıtlar dahil).
                val entryIds = dao.allEntryIds().toHashSet()
                val eventIds = eventDao.allIds().toHashSet()
                val links = preview.events.links
                    .filter { it.eventId in eventIds && it.entryId in entryIds }
                    .map { EventEntryLinkEntity(it.eventId, it.entryId, it.createdAt) }
                if (links.isNotEmpty()) eventDao.insertLinks(links)
            }
            oldFiles.forEach { mediaStore.delete(it) }
            if (capsules.isNotEmpty() || !merge) capsuleSchedule.reschedule()
            ImportResult(
                imported = rows.size,
                skipped = preview.entries.size - rows.size,
                photos = rows.sumOf { it.second.size },
                capsules = capsules.size,
                events = events.size,
            )
        } catch (e: Exception) {
            copied.forEach { mediaStore.delete(it) }
            throw e
        } finally {
            preview.workDir.deleteRecursively()
        }
    }

    fun discard(preview: ImportPreview) {
        preview.workDir.deleteRecursively()
    }

    private fun maxImportBytes(): Long = (context.filesDir.usableSpace / 2).coerceAtLeast(16L * 1024 * 1024)

    companion object {
        const val MANIFEST = "manifest.json"
        const val ENTRIES = "entries.json"
        const val CAPSULES = "capsules.json"
        const val EVENTS = "events.json"
        private const val CHUNK = 100
        private const val MAX_FILES = 50_000
        private val MEDIA_TYPES = setOf(MediaTypes.IMAGE, MediaTypes.AUDIO, MediaTypes.VIDEO)

        internal fun isSafeName(name: String): Boolean =
            name.isNotBlank() && !name.startsWith("/") && !name.contains("\\") &&
                name.split('/').none { it == ".." || it == "." || it.isEmpty() }
    }
}
