package com.magiclumos.bugunneoldu.data.backup

import android.content.Context
import android.net.Uri
import androidx.room.withTransaction
import com.magiclumos.bugunneoldu.BuildConfig
import com.magiclumos.bugunneoldu.core.di.IoDispatcher
import com.magiclumos.bugunneoldu.core.text.SearchNormalizer
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.JournalDao
import com.magiclumos.bugunneoldu.data.db.JournalEntryEntity
import com.magiclumos.bugunneoldu.data.db.MediaAttachmentEntity
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.domain.Mood
import dagger.hilt.android.qualifiers.ApplicationContext
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.time.Instant
import java.time.LocalDate
import java.util.UUID
import java.util.zip.ZipEntry
import java.util.zip.ZipInputStream
import java.util.zip.ZipOutputStream
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.withContext
import kotlinx.serialization.json.Json

class BackupFormatException(message: String) : IOException(message)

/** İçe aktarma öncesi kullanıcıya gösterilen doğrulanmış önizleme. */
data class ImportPreview(
    val manifest: BackupManifest,
    val entries: List<BackupEntry>,
    val existingIds: Set<String>,
    internal val workDir: File,
) {
    val newCount get() = entries.count { it.id !in existingIds }
    val duplicateCount get() = entries.size - newCount
    val mediaCount get() = entries.sumOf { it.media.size }
}

enum class ImportMode { MERGE, REPLACE }

data class ImportResult(val imported: Int, val skipped: Int, val photos: Int)

/**
 * Dışa aktarma/geri yükleme. Dosya konumunu kullanıcı Android dosya seçicisiyle (SAF) belirler;
 * uygulama hiçbir veriyi kendiliğinden bir yere göndermez.
 */
@Singleton
class BackupManager @Inject constructor(
    @ApplicationContext private val context: Context,
    private val db: AppDatabase,
    private val dao: JournalDao,
    private val mediaStore: MediaFileStore,
    private val clock: AppClock,
    @IoDispatcher private val io: CoroutineDispatcher,
) {
    private val json = Json {
        ignoreUnknownKeys = true // yeni sürümlerin eklediği alanlar eski sürümde okunabilsin
        encodeDefaults = true
        prettyPrint = false
    }

    suspend fun export(target: Uri, onProgress: (Float) -> Unit = {}): Int = withContext(io) {
        val out = context.contentResolver.openOutputStream(target, "wt") ?: throw IOException("Dosya yazılamadı")
        out.use { export(it, onProgress) }
    }

    /** Akışa yazar ve dışa aktarılan kayıt sayısını döndürür. */
    suspend fun export(output: OutputStream, onProgress: (Float) -> Unit = {}): Int = withContext(io) {
        val total = dao.entryCount()
        val entries = ArrayList<BackupEntry>(total)
        ZipOutputStream(output.buffered()).use { zip ->
            var offset = 0
            var mediaCount = 0
            while (true) {
                val chunk = dao.entriesChunk(CHUNK, offset)
                if (chunk.isEmpty()) break
                for (e in chunk) {
                    val media = e.media.sortedBy { it.displayOrder }.mapNotNull { m ->
                        val file = mediaStore.fileFor(m.localPath)
                        if (!file.exists()) return@mapNotNull null // kayıp dosya yedeği bozmasın
                        val path = "media/${file.name}"
                        zip.putNextEntry(ZipEntry(path))
                        file.inputStream().use { it.copyTo(zip) }
                        zip.closeEntry()
                        mediaCount++
                        BackupMedia(m.id, path, m.displayOrder, m.createdAt)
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
                if (total > 0) onProgress(offset.toFloat() / total)
            }
            zip.putNextEntry(ZipEntry(ENTRIES))
            zip.write(json.encodeToString(entries).toByteArray())
            zip.closeEntry()
            val manifest = BackupManifest(
                formatVersion = BackupManifest.CURRENT_VERSION,
                appVersion = BuildConfig.VERSION_NAME,
                exportedAt = Instant.ofEpochMilli(clock.nowMillis()).toString(),
                entryCount = entries.size,
                mediaCount = mediaCount,
            )
            zip.putNextEntry(ZipEntry(MANIFEST))
            zip.write(json.encodeToString(manifest).toByteArray())
            zip.closeEntry()
        }
        entries.size
    }

    suspend fun prepareImport(source: Uri): ImportPreview = withContext(io) {
        val input = context.contentResolver.openInputStream(source) ?: throw IOException("Dosya açılamadı")
        input.use { prepareImport(it) }
    }

    /**
     * Arşivi geçici klasöre açar ve doğrular: yol geçişi (../), boyut sınırı, biçim sürümü,
     * JSON yapısı, tarihler ve her medya referansının arşivde bulunması. Mevcut veriye dokunmaz.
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
                    if (!isSafeName(name)) throw BackupFormatException("Geçersiz dosya yolu: $name")
                    if (++count > MAX_FILES) throw BackupFormatException("Arşivde çok fazla dosya var")
                    val target = File(workDir, name)
                    target.parentFile?.mkdirs()
                    target.outputStream().use { out ->
                        val buf = ByteArray(64 * 1024)
                        while (true) {
                            val n = zip.read(buf)
                            if (n < 0) break
                            total += n
                            if (total > maxImportBytes()) throw BackupFormatException("Arşiv cihazdaki boş alana sığmıyor")
                            out.write(buf, 0, n)
                        }
                    }
                }
            }
            val manifestFile = File(workDir, MANIFEST)
            val entriesFile = File(workDir, ENTRIES)
            if (!manifestFile.exists() || !entriesFile.exists()) throw BackupFormatException("Bu dosya bir Bugün Ne Oldu? yedeği değil")
            val manifest = try {
                json.decodeFromString<BackupManifest>(manifestFile.readText())
            } catch (e: Exception) {
                throw BackupFormatException("Yedek bilgisi okunamadı")
            }
            if (manifest.format != BackupManifest.FORMAT_ID) throw BackupFormatException("Bu dosya bir Bugün Ne Oldu? yedeği değil")
            if (manifest.formatVersion > BackupManifest.CURRENT_VERSION) {
                throw BackupFormatException("Bu yedek uygulamanın daha yeni bir sürümüyle oluşturulmuş. Lütfen uygulamayı güncelleyin.")
            }
            val entries = try {
                json.decodeFromString<List<BackupEntry>>(entriesFile.readText())
            } catch (e: Exception) {
                throw BackupFormatException("Günlük kayıtları okunamadı")
            }
            val ids = HashSet<String>()
            for (e in entries) {
                if (e.id.isBlank() || !ids.add(e.id)) throw BackupFormatException("Yedekte hatalı veya yinelenen kayıt var")
                runCatching { LocalDate.parse(e.entryDate) }.getOrElse { throw BackupFormatException("Geçersiz tarih: ${e.entryDate}") }
                for (m in e.media) {
                    if (!isSafeName(m.file) || !m.file.startsWith("media/") || !File(workDir, m.file).isFile) {
                        throw BackupFormatException("Yedekte eksik fotoğraf var")
                    }
                }
            }
            val existing = dao.allEntryIds().toSet()
            ImportPreview(manifest, entries, existing.intersect(ids), workDir)
        } catch (e: Exception) {
            workDir.deleteRecursively()
            throw e
        }
    }

    /**
     * MERGE: yedekteki ve cihazdaki aynı kimlikli kayıtlar atlanır (cihazdaki korunur), yeniler eklenir.
     * REPLACE: cihazdaki bütün günlükler ve fotoğraflar silinir, yedek yüklenir.
     * Fotoğraflar önce kopyalanır; veritabanı yazımı tek işlemde yapılır. Hata olursa kopyalanan dosyalar geri silinir.
     */
    suspend fun import(preview: ImportPreview, mode: ImportMode): ImportResult = withContext(io) {
        val copied = mutableListOf<String>()
        try {
            val toImport = when (mode) {
                ImportMode.MERGE -> preview.entries.filter { it.id !in preview.existingIds }
                ImportMode.REPLACE -> preview.entries
            }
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
                val media = e.media.sortedBy { it.displayOrder }.mapIndexed { index, m ->
                    val src = File(preview.workDir, m.file)
                    val name = mediaStore.importFile(src, src.extension)
                    copied += name
                    MediaAttachmentEntity(
                        id = if (mode == ImportMode.MERGE) UUID.randomUUID().toString() else m.id,
                        entryId = e.id,
                        localPath = name,
                        displayOrder = index,
                        createdAt = m.createdAt,
                    )
                }
                entity to media
            }
            val oldFiles = if (mode == ImportMode.REPLACE) dao.allMediaPaths() else emptyList()
            db.withTransaction {
                if (mode == ImportMode.REPLACE) dao.deleteAllEntries()
                rows.forEach { (entity, media) ->
                    dao.insertEntry(entity)
                    if (media.isNotEmpty()) dao.insertMedia(media)
                }
            }
            oldFiles.forEach { mediaStore.delete(it) }
            ImportResult(
                imported = rows.size,
                skipped = preview.entries.size - rows.size,
                photos = rows.sumOf { it.second.size },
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
        private const val CHUNK = 100
        private const val MAX_FILES = 50_000

        internal fun isSafeName(name: String): Boolean =
            name.isNotBlank() && !name.startsWith("/") && !name.contains("\\") &&
                name.split('/').none { it == ".." || it == "." || it.isEmpty() }
    }
}
