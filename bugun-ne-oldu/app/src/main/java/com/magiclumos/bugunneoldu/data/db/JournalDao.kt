package com.magiclumos.bugunneoldu.data.db

import androidx.paging.PagingSource
import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Transaction
import androidx.room.Update
import java.time.LocalDate
import kotlinx.coroutines.flow.Flow

@Dao
interface JournalDao {

    // ---- Okuma ----

    /**
     * Anılarım listesi: en yeniden eskiye, filtreler isteğe bağlı. Sayfalı okunur; bütün arşiv belleğe alınmaz.
     * [likeQuery] SearchNormalizer.toLikeQuery çıktısıdır (null = arama yok).
     */
    @Transaction
    @Query(
        """
        SELECT * FROM journal_entries
        WHERE (:favoritesOnly = 0 OR isFavorite = 1)
          AND (:mood IS NULL OR mood = :mood)
          AND (:from IS NULL OR entryDate >= :from)
          AND (:to IS NULL OR entryDate <= :to)
          AND (:likeQuery IS NULL OR searchText LIKE :likeQuery ESCAPE '\')
          AND (:photosOnly = 0 OR EXISTS (SELECT 1 FROM media_attachments m WHERE m.entryId = journal_entries.id AND m.mediaType = 'IMAGE'))
        ORDER BY entryDate DESC, createdAt DESC
        """,
    )
    fun pagingSource(
        favoritesOnly: Boolean,
        photosOnly: Boolean,
        mood: String?,
        from: LocalDate?,
        to: LocalDate?,
        likeQuery: String?,
    ): PagingSource<Int, EntryWithMedia>

    @Transaction
    @Query("SELECT * FROM journal_entries WHERE id = :id")
    fun observeEntry(id: String): Flow<EntryWithMedia?>

    @Transaction
    @Query("SELECT * FROM journal_entries WHERE id = :id")
    suspend fun getEntry(id: String): EntryWithMedia?

    @Transaction
    @Query("SELECT * FROM journal_entries WHERE entryDate = :date ORDER BY createdAt DESC")
    fun observeEntriesForDay(date: LocalDate): Flow<List<EntryWithMedia>>

    @Transaction
    @Query("SELECT * FROM journal_entries ORDER BY entryDate DESC, createdAt DESC LIMIT :limit")
    fun observeRecent(limit: Int): Flow<List<EntryWithMedia>>

    /**
     * Geçmişte Bugün: [before] tarihinden önceki yıllarda, ay-günü [monthDays] ("MM-dd") içinde olan kayıtlar.
     * entryDate epochDay olduğu için gün * 86400 saniye UTC'de aynı takvim gününe denk gelir (saat dilimi kaymaz).
     */
    @Transaction
    @Query(
        """
        SELECT * FROM journal_entries
        WHERE strftime('%m-%d', entryDate * 86400, 'unixepoch') IN (:monthDays) AND entryDate < :before
        ORDER BY entryDate DESC, createdAt DESC
        LIMIT :limit
        """,
    )
    fun observeOnThisDay(monthDays: List<String>, before: LocalDate, limit: Int): Flow<List<EntryWithMedia>>

    @Transaction
    @Query("SELECT * FROM journal_entries WHERE id IN (:ids) ORDER BY entryDate DESC, createdAt DESC")
    fun observeEntriesByIds(ids: List<String>): Flow<List<EntryWithMedia>>

    @Transaction
    @Query(
        """
        SELECT * FROM journal_entries WHERE entryDate BETWEEN :from AND :to
          AND isDraft = 0 AND (:favoritesOnly = 0 OR isFavorite = 1)
        ORDER BY entryDate ASC, createdAt ASC
        """,
    )
    suspend fun entriesBetween(from: LocalDate, to: LocalDate, favoritesOnly: Boolean): List<EntryWithMedia>

    @Query(
        """
        SELECT j.entryDate AS entryDate, COUNT(*) AS count,
          (SELECT j2.mood FROM journal_entries j2
             WHERE j2.entryDate = j.entryDate AND j2.mood IS NOT NULL
             ORDER BY j2.createdAt DESC LIMIT 1) AS mood
        FROM journal_entries j
        WHERE j.entryDate BETWEEN :from AND :to
        GROUP BY j.entryDate
        """,
    )
    fun observeDaySummaries(from: LocalDate, to: LocalDate): Flow<List<DaySummaryRow>>

    @Query("SELECT COUNT(*) FROM journal_entries")
    fun observeEntryCount(): Flow<Int>

    @Query("SELECT COUNT(*) FROM journal_entries WHERE entryDate = :date")
    suspend fun countForDay(date: LocalDate): Int

    @Query("SELECT COUNT(*) FROM journal_entries")
    suspend fun entryCount(): Int

    @Query("SELECT COUNT(*) FROM media_attachments")
    suspend fun mediaCount(): Int

    @Query("SELECT id FROM journal_entries")
    suspend fun allEntryIds(): List<String>

    @Transaction
    @Query("SELECT * FROM journal_entries ORDER BY entryDate ASC, createdAt ASC LIMIT :limit OFFSET :offset")
    suspend fun entriesChunk(limit: Int, offset: Int): List<EntryWithMedia>

    @Query("SELECT localPath FROM media_attachments")
    suspend fun allMediaPaths(): List<String>

    @Query("SELECT thumbnailPath FROM media_attachments WHERE thumbnailPath IS NOT NULL")
    suspend fun allThumbnailPaths(): List<String>

    @Query("SELECT COUNT(*) FROM media_attachments WHERE entryId = :entryId AND mediaType = :type")
    suspend fun mediaCountOfType(entryId: String, type: String): Int

    @Query("SELECT * FROM media_attachments WHERE entryId = :entryId ORDER BY displayOrder ASC")
    suspend fun mediaForEntry(entryId: String): List<MediaAttachmentEntity>

    @Query("SELECT * FROM media_attachments WHERE id = :id")
    suspend fun getMedia(id: String): MediaAttachmentEntity?

    // ---- Yazma ----

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertEntry(entry: JournalEntryEntity)

    @Update
    suspend fun updateEntry(entry: JournalEntryEntity)

    @Query("UPDATE journal_entries SET isFavorite = :favorite, updatedAt = :updatedAt WHERE id = :id")
    suspend fun setFavorite(id: String, favorite: Boolean, updatedAt: Long)

    @Query("DELETE FROM journal_entries WHERE id = :id")
    suspend fun deleteEntry(id: String)

    @Query("DELETE FROM journal_entries")
    suspend fun deleteAllEntries()

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertMedia(media: List<MediaAttachmentEntity>)

    @Query("DELETE FROM media_attachments WHERE id = :id")
    suspend fun deleteMedia(id: String)

    @Query("UPDATE media_attachments SET displayOrder = :order WHERE id = :id")
    suspend fun setMediaOrder(id: String, order: Int)
}
