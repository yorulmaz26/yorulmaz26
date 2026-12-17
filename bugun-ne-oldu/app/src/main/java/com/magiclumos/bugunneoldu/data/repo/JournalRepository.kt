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
    private val mediaStore: MediaFileStore,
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
        val files = dao.mediaForEntry(id).map { it.localPath }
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
            val name = try {
                mediaStore.importImage(uri)
            } catch (e: Exception) {
                failed++
                lastError = e
                continue
            }
            try {
                db.withTransaction {
                    val nextOrder = (dao.mediaForEntry(entryId).maxOfOrNull { it.displayOrder } ?: -1) + 1
                    dao.insertMedia(
                        listOf(
                            MediaAttachmentEntity(
                                id = UUID.randomUUID().toString(),
                                entryId = entryId,
                                localPath = name,
                                displayOrder = nextOrder,
                                createdAt = clock.nowMillis(),
                            ),
                        ),
                    )
                }
                added++
            } catch (e: Exception) {
                mediaStore.delete(name)
                failed++
                lastError = e
            }
        }
        if (added > 0) touch(entryId)
        return AddPhotosResult(added, failed, lastError)
    }

    suspend fun removePhoto(photoId: String) {
        val m = dao.getMedia(photoId) ?: return
        db.withTransaction {
            dao.deleteMedia(photoId)
            dao.mediaForEntry(m.entryId).forEachIndexed { i, it -> dao.setMediaOrder(it.id, i) }
        }
        mediaStore.delete(m.localPath)
        touch(m.entryId)
    }

    /** Fotoğrafların yeni sırasını kaydeder. */
    suspend fun reorderPhotos(entryId: String, orderedIds: List<String>) {
        db.withTransaction {
            orderedIds.forEachIndexed { index, id -> dao.setMediaOrder(id, index) }
        }
        touch(entryId)
    }

    /** Bütün günlükleri ve fotoğraf dosyalarını kalıcı olarak siler. */
    suspend fun deleteAll() {
        dao.deleteAllEntries()
        mediaStore.deleteAll()
    }

    /** Uygulama açılışında: veritabanında karşılığı olmayan medya dosyalarını temizler. */
    suspend fun cleanOrphanMedia(): Int {
        val referenced = dao.allMediaPaths().toSet()
        return mediaStore.deleteOrphans(referenced, olderThanMillis = 60 * 60 * 1000L, nowMillis = clock.nowMillis())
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
        photos = media.sortedBy { it.displayOrder }.map {
            Photo(it.id, it.entryId, mediaStore.fileFor(it.localPath), it.displayOrder)
        },
    )
}

data class AddPhotosResult(val added: Int, val failed: Int, val error: Throwable?)
