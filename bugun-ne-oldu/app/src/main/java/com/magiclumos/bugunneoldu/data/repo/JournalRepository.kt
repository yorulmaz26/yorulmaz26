package com.magiclumos.bugunneoldu.data.repo

import android.net.Uri
import androidx.paging.Pager
import androidx.paging.PagingConfig
import androidx.paging.PagingData
import androidx.paging.map
import androidx.room.withTransaction
import com.magiclumos.bugunneoldu.core.text.SearchNormalizer
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.CapsuleDao
import com.magiclumos.bugunneoldu.data.db.EventDao
import com.magiclumos.bugunneoldu.data.db.MediaTypes
import com.magiclumos.bugunneoldu.data.db.PreMigrationBackup
import com.magiclumos.bugunneoldu.data.media.ImportedVideo
import com.magiclumos.bugunneoldu.domain.AudioClip
import com.magiclumos.bugunneoldu.domain.MediaType
import com.magiclumos.bugunneoldu.domain.VideoClip
import com.magiclumos.bugunneoldu.data.db.EntryWithMedia
import com.magiclumos.bugunneoldu.data.db.JournalDao
import com.magiclumos.bugunneoldu.data.db.JournalEntryEntity
import com.magiclumos.bugunneoldu.data.db.MediaAttachmentEntity
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.domain.DaySummary
import com.magiclumos.bugunneoldu.domain.EntryFilter
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.domain.Photo
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/** Editörden gelen alanlar. */
data class EntryDraft(
    val title: String = "",
    val content: String = "",
    val highlight: String = "",
    val entryDate: LocalDate,
    val mood: Mood? = null,
)

/** Günlük verisinin tek giriş noktası. UI ve ViewModel'ler DAO'ya doğrudan erişmez. */
@Singleton
class JournalRepository @Inject constructor(
    private val db: AppDatabase,
    private val dao: JournalDao,
    private val capsuleDao: CapsuleDao,
    private val eventDao: EventDao,
    private val mediaStore: MediaFileStore,
    private val preMigrationBackup: PreMigrationBackup,
    private val clock: AppClock,
) {

    // ---------- Okuma ----------

    fun pagedEntries(filter: EntryFilter): Flow<PagingData<JournalEntry>> =
        Pager(PagingConfig(pageSize = 30, prefetchDistance = 15, enablePlaceholders = false)) {
            dao.pagingSource(
                favoritesOnly = filter.favoritesOnly,
                photosOnly = filter.photosOnly,
                mood = filter.mood?.key,
                from = filter.from,
                to = filter.to,
                likeQuery = SearchNormalizer.toLikeQuery(filter.query),
            )
        }.flow.map { page -> page.map { it.toDomain() } }

    fun observeEntry(id: String): Flow<JournalEntry?> = dao.observeEntry(id).map { it?.toDomain() }

    suspend fun getEntry(id: String): JournalEntry? = dao.getEntry(id)?.toDomain()

    fun observeEntriesForDay(date: LocalDate): Flow<List<JournalEntry>> =
        dao.observeEntriesForDay(date).map { list -> list.map { it.toDomain() } }

    fun observeRecent(limit: Int): Flow<List<JournalEntry>> =
        dao.observeRecent(limit).map { list -> list.map { it.toDomain() } }

    fun observeMonth(month: YearMonth): Flow<Map<LocalDate, DaySummary>> =
        dao.observeDaySummaries(month.atDay(1), month.atEndOfMonth()).map { rows ->
            rows.associate { it.entryDate to DaySummary(it.entryDate, it.count, Mood.fromKey(it.mood)) }
        }

    fun observeEntryCount(): Flow<Int> = dao.observeEntryCount()

    /**
     * Geçmişte Bugün: [today] ile aynı ay ve gündeki, önceki yıllara ait kayıtlar (en yeni yıl önce).
     * 29 Şubat kuralı: artık yıl olmayan bir yılda 28 Şubat'ta, önceki yılların 29 Şubat kayıtları da gösterilir;
     * böylece 29 Şubat anıları dört yılda bir değil her yıl hatırlanır. 29 Şubat'ın kendisinde yalnızca 29 Şubat kayıtları gelir.
     */
    fun observeOnThisDay(today: LocalDate, limit: Int = 20): Flow<List<JournalEntry>> =
        dao.observeOnThisDay(onThisDayKeys(today), LocalDate.of(today.year, 1, 1), limit).map { list ->
            list.map { it.toDomain() }
        }

    fun observeEntriesByIds(ids: List<String>): Flow<List<JournalEntry>> =
        dao.observeEntriesByIds(ids).map { list -> list.map { it.toDomain() } }

    suspend fun entriesBetween(from: LocalDate, to: LocalDate, favoritesOnly: Boolean): List<JournalEntry> =
        dao.entriesBetween(from, to, favoritesOnly).map { it.toDomain() }

    suspend fun countForDay(date: LocalDate): Int = dao.countForDay(date)

    // ---------- Yazma ----------

    /** Yeni kayıt oluşturur ve kimliğini döndürür. */
    suspend fun createEntry(draft: EntryDraft, isDraft: Boolean): String {
        val now = clock.nowMillis()
        val id = UUID.randomUUID().toString()
        dao.insertEntry(
            JournalEntryEntity(
                id = id,
                title = draft.title.trim(),
                content = draft.content,
                highlight = draft.highlight.trim(),
                entryDate = draft.entryDate,
                createdAt = now,
                updatedAt = now,
                mood = draft.mood?.key,
                isFavorite = false,
                isDraft = isDraft,
                searchText = SearchNormalizer.forEntry(draft.title, draft.content, draft.highlight),
            ),
        )
        return id
    }

    /** Alanları günceller; [isDraft] null ise taslak durumu korunur. */
    suspend fun updateEntry(id: String, draft: EntryDraft, isDraft: Boolean? = null) {
        db.withTransaction {
            val current = dao.getEntry(id)?.entry ?: return@withTransaction
            dao.updateEntry(
                current.copy(
                    title = draft.title.trim(),
                    content = draft.content,
                    highlight = draft.highlight.trim(),
                    entryDate = draft.entryDate,
                    mood = draft.mood?.key,
                    isDraft = isDraft ?: current.isDraft,
                    updatedAt = clock.nowMillis(),
                    searchText = SearchNormalizer.forEntry(draft.title, draft.content, draft.highlight),
                ),
            )
        }
    }

    suspend fun setFavorite(id: String, favorite: Boolean) = dao.setFavorite(id, favorite, clock.nowMillis())

    /** Kaydı ve ona bağlı bütün fotoğraf dosyalarını siler. */
    suspend fun deleteEntry(id: String) {
        val files = dao.mediaForEntry(id).flatMap { listOfNotNull(it.localPath, it.thumbnailPath) }
        dao.deleteEntry(id) // media_attachments satırları FOREIGN KEY CASCADE ile silinir
        files.forEach { mediaStore.delete(it) }
    }

    /**
     * Seçilen fotoğrafları kopyalar ve kayda ekler. Kopyalanamayanlar atlanır; sonuç başarılı/başarısız sayısını verir.
     * Dosya kopyalandıktan sonra veritabanı yazımı başarısız olursa kopya silinir (yetim dosya kalmaz).
     */
    suspend fun addPhotos(entryId: String, uris: List<Uri>): AddPhotosResult {
        var added = 0
        var failed = 0
        var lastError: Throwable? = null
        for (uri in uris) {
            val imported = try {
                mediaStore.importImage(uri)
            } catch (e: Exception) {
                failed++
                lastError = e
                continue
            }
            try {
                attach(entryId, MediaType.IMAGE, imported.name, imported.mimeType, null, imported.sizeBytes, null)
                added++
            } catch (e: Exception) {
                mediaStore.delete(imported.name)
                failed++
                lastError = e
            }
        }
        if (added > 0) touch(entryId)
        return AddPhotosResult(added, failed, lastError)
    }

    /** Uygulama klasörüne zaten kopyalanmış bir videoyu kayda bağlar. Hata olursa dosyalar silinir. */
    suspend fun attachVideo(entryId: String, video: ImportedVideo) {
        try {
            attach(entryId, MediaType.VIDEO, video.name, video.mimeType, video.durationMs, video.sizeBytes, video.thumbnailName)
        } catch (e: Exception) {
            mediaStore.delete(video.name)
            video.thumbnailName?.let { mediaStore.delete(it) }
            throw e
        }
        touch(entryId)
    }

    /** Kaydedilen ses dosyasını (medya klasöründe) kayda bağlar. Hata olursa dosya silinir. */
    suspend fun attachAudio(entryId: String, name: String, durationMs: Long, sizeBytes: Long, mimeType: String) {
        try {
            attach(entryId, MediaType.AUDIO, name, mimeType, durationMs, sizeBytes, null)
        } catch (e: Exception) {
            mediaStore.delete(name)
            throw e
        }
        touch(entryId)
    }

    /** Oynatıcı ekranı için tek video. */
    suspend fun getVideo(mediaId: String): VideoClip? {
        val m = dao.getMedia(mediaId) ?: return null
        if (m.mediaType != MediaTypes.VIDEO) return null
        return VideoClip(
            id = m.id,
            entryId = m.entryId,
            file = mediaStore.fileFor(m.localPath),
            thumbnail = m.thumbnailPath?.let(mediaStore::fileFor),
            mimeType = m.mimeType,
            durationMs = m.durationMs,
            sizeBytes = m.sizeBytes,
            displayOrder = m.displayOrder,
        )
    }

    suspend fun mediaCount(entryId: String, type: MediaType): Int = dao.mediaCountOfType(entryId, type.name)

    private suspend fun attach(
        entryId: String,
        type: MediaType,
        name: String,
        mime: String?,
        durationMs: Long?,
        sizeBytes: Long?,
        thumbnail: String?,
    ) {
        db.withTransaction {
            val nextOrder = (
                dao.mediaForEntry(entryId).filter { it.mediaType == type.name }.maxOfOrNull { it.displayOrder } ?: -1
                ) + 1
            dao.insertMedia(
                listOf(
                    MediaAttachmentEntity(
                        id = UUID.randomUUID().toString(),
                        entryId = entryId,
                        localPath = name,
                        displayOrder = nextOrder,
                        createdAt = clock.nowMillis(),
                        mediaType = type.name,
                        mimeType = mime,
                        durationMs = durationMs,
                        sizeBytes = sizeBytes,
                        thumbnailPath = thumbnail,
                    ),
                ),
            )
        }
    }

    suspend fun removePhoto(photoId: String) = removeMedia(photoId)

    /** Herhangi bir eki (fotoğraf, video, ses) ve dosyalarını siler; aynı türdeki eklerin sırasını sıkıştırır. */
    suspend fun removeMedia(mediaId: String) {
        val m = dao.getMedia(mediaId) ?: return
        db.withTransaction {
            dao.deleteMedia(mediaId)
            dao.mediaForEntry(m.entryId).filter { it.mediaType == m.mediaType }
                .forEachIndexed { i, it -> dao.setMediaOrder(it.id, i) }
        }
        mediaStore.delete(m.localPath)
        m.thumbnailPath?.let { mediaStore.delete(it) }
        touch(m.entryId)
    }

    /** Fotoğrafların yeni sırasını kaydeder. */
    suspend fun reorderPhotos(entryId: String, orderedIds: List<String>) {
        db.withTransaction {
            orderedIds.forEachIndexed { index, id -> dao.setMediaOrder(id, index) }
        }
        touch(entryId)
    }

    /**
     * Bütün kullanıcı verisini kalıcı olarak siler: günlükler, medya, zaman kapsülleri, önemli olaylar,
     * kategoriler ve migration öncesi alınmış veritabanı kopyası.
     */
    suspend fun deleteAll() {
        db.withTransaction {
            eventDao.deleteAll() // bağlantılar CASCADE ile silinir
            eventDao.deleteAllCategories()
            capsuleDao.deleteAll()
            dao.deleteAllEntries()
            // Silme tetikleyicilerinin ürettiği satırlar buluta "sil" olarak GİTMEZ: yerel sıfırlama buluttaki
            // yedeğe dokunmaz (bulutu silmek için hesap silme kullanılır). Senkron durumu da sıfırlanır.
            val sync = db.syncDao()
            sync.clearOutbox(); sync.clearState(); sync.clearConflicts(); sync.clearUploads(); sync.clearMeta()
        }
        mediaStore.deleteAll()
        mediaStore.clearTemp()
        mediaStore.clearExports()
        preMigrationBackup.deleteAll()
    }

    /** Medya klasöründe veritabanının başvurduğu bütün dosya adları (ekler, video küçük resimleri, kapsül ve olay kapakları). */
    suspend fun referencedMediaNames(): Set<String> = buildSet {
        addAll(dao.allMediaPaths())
        addAll(dao.allThumbnailPaths())
        addAll(capsuleDao.allPhotoPaths())
        addAll(eventDao.allCoverPaths())
    }

    /** Uygulama açılışında: veritabanında karşılığı olmayan medya dosyalarını ve yarım kalmış geçici dosyaları temizler. */
    suspend fun cleanOrphanMedia(): Int {
        mediaStore.clearTemp(olderThanMillis = 60 * 60 * 1000L, nowMillis = clock.nowMillis())
        return mediaStore.deleteOrphans(referencedMediaNames(), olderThanMillis = 60 * 60 * 1000L, nowMillis = clock.nowMillis())
    }

    private suspend fun touch(entryId: String) {
        db.withTransaction {
            dao.getEntry(entryId)?.entry?.let { dao.updateEntry(it.copy(updatedAt = clock.nowMillis())) }
        }
    }

    fun EntryWithMedia.toDomain(): JournalEntry = JournalEntry(
        id = entry.id,
        title = entry.title,
        content = entry.content,
        highlight = entry.highlight,
        entryDate = entry.entryDate,
        createdAt = entry.createdAt,
        updatedAt = entry.updatedAt,
        mood = Mood.fromKey(entry.mood),
        isFavorite = entry.isFavorite,
        isDraft = entry.isDraft,
        photos = media.filter { it.mediaType == MediaTypes.IMAGE }.sortedBy { it.displayOrder }.map {
            Photo(it.id, it.entryId, mediaStore.fileFor(it.localPath), it.displayOrder)
        },
        videos = media.filter { it.mediaType == MediaTypes.VIDEO }.sortedBy { it.displayOrder }.map {
            VideoClip(
                id = it.id,
                entryId = it.entryId,
                file = mediaStore.fileFor(it.localPath),
                thumbnail = it.thumbnailPath?.let(mediaStore::fileFor),
                mimeType = it.mimeType,
                durationMs = it.durationMs,
                sizeBytes = it.sizeBytes,
                displayOrder = it.displayOrder,
            )
        },
        audios = media.filter { it.mediaType == MediaTypes.AUDIO }.sortedBy { it.displayOrder }.map {
            AudioClip(
                id = it.id,
                entryId = it.entryId,
                file = mediaStore.fileFor(it.localPath),
                mimeType = it.mimeType,
                durationMs = it.durationMs,
                sizeBytes = it.sizeBytes,
                displayOrder = it.displayOrder,
                createdAt = it.createdAt,
            )
        },
    )

    companion object {
        /** Geçmişte Bugün için aranacak "MM-dd" anahtarları (bkz. [observeOnThisDay]). */
        fun onThisDayKeys(today: LocalDate): List<String> {
            val key = "%02d-%02d".format(java.util.Locale.ROOT, today.monthValue, today.dayOfMonth)
            return if (today.monthValue == 2 && today.dayOfMonth == 28 && !today.isLeapYear) listOf(key, "02-29") else listOf(key)
        }
    }
}

data class AddPhotosResult(val added: Int, val failed: Int, val error: Throwable?)
