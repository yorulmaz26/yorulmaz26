package com.magiclumos.bugunneoldu.data.db

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Upsert
import kotlinx.coroutines.flow.Flow

@Dao
interface SyncDao {
    @Query("SELECT * FROM sync_outbox ORDER BY changedAt, entityType, entityId LIMIT :limit")
    suspend fun outbox(limit: Int = 500): List<SyncOutboxEntity>

    @Query("SELECT COUNT(*) FROM sync_outbox")
    fun observeOutboxCount(): Flow<Int>

    @Query("SELECT * FROM sync_outbox WHERE entityType = :type AND entityId = :id")
    suspend fun outboxRow(type: String, id: String): SyncOutboxEntity?

    /** Yalnızca gönderildiği andaki değişiklik hâlâ en sonuncuysa siler (arada yeni düzenleme varsa kalır). */
    @Query("DELETE FROM sync_outbox WHERE entityType = :type AND entityId = :id AND changedAt = :changedAt")
    suspend fun ackOutbox(type: String, id: String, changedAt: Long)

    @Query("DELETE FROM sync_outbox WHERE entityType = :type AND entityId = :id")
    suspend fun removeOutbox(type: String, id: String)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun enqueue(row: SyncOutboxEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun enqueueAll(rows: List<SyncOutboxEntity>)

    @Query("UPDATE sync_control SET applying = :value WHERE id = 1")
    suspend fun setApplying(value: Int)

    @Query("SELECT baseRev FROM sync_state WHERE entityType = :type AND entityId = :id")
    suspend fun baseRev(type: String, id: String): Long?

    @Upsert
    suspend fun setState(state: SyncStateEntity)

    @Query("SELECT * FROM sync_conflicts ORDER BY detectedAt")
    fun observeConflicts(): Flow<List<SyncConflictEntity>>

    @Query("SELECT * FROM sync_conflicts WHERE entityType = :type AND entityId = :id")
    suspend fun conflict(type: String, id: String): SyncConflictEntity?

    @Upsert
    suspend fun putConflict(c: SyncConflictEntity)

    @Query("DELETE FROM sync_conflicts WHERE entityType = :type AND entityId = :id")
    suspend fun deleteConflict(type: String, id: String)

    @Query("SELECT * FROM media_uploads WHERE fileName = :name")
    suspend fun upload(name: String): MediaUploadEntity?

    @Upsert
    suspend fun setUpload(u: MediaUploadEntity)

    @Query("SELECT value FROM sync_meta WHERE `key` = :key")
    suspend fun meta(key: String): String?

    @Query("SELECT value FROM sync_meta WHERE `key` = :key")
    fun observeMeta(key: String): Flow<String?>

    @Upsert
    suspend fun setMeta(m: SyncMetaEntity)

    @Query("DELETE FROM sync_meta WHERE `key` = :key")
    suspend fun deleteMeta(key: String)

    /** Bulut bağlantısı kesildiğinde (çıkış/hesap silme/yerel sıfırlama) senkron durumunu temizler; yerel kayıtlar kalır. */
    @Query("DELETE FROM sync_state")
    suspend fun clearState()

    @Query("DELETE FROM sync_outbox")
    suspend fun clearOutbox()

    @Query("DELETE FROM sync_conflicts")
    suspend fun clearConflicts()

    @Query("DELETE FROM media_uploads")
    suspend fun clearUploads()

    @Query("DELETE FROM sync_meta")
    suspend fun clearMeta()

    @Query("SELECT id FROM journal_entries WHERE isDraft = 0")
    suspend fun allEntryIds(): List<String>

    @Query("SELECT id FROM time_capsules")
    suspend fun allCapsuleIds(): List<String>

    @Query("SELECT id FROM life_events")
    suspend fun allEventIds(): List<String>

    @Query("SELECT id FROM event_categories")
    suspend fun allCategoryIds(): List<String>

    @Query("SELECT eventId || '_' || entryId FROM event_entry_links")
    suspend fun allLinkIds(): List<String>

    // --- Uzaktan gelen değişikliği uygulamak için (yalnızca SyncEngine kullanır) ---

    @Query("SELECT * FROM journal_entries WHERE id = :id")
    suspend fun entry(id: String): JournalEntryEntity?

    @Query("SELECT * FROM media_attachments WHERE entryId = :entryId ORDER BY mediaType, displayOrder")
    suspend fun mediaOf(entryId: String): List<MediaAttachmentEntity>

    @Upsert
    suspend fun upsertEntry(e: JournalEntryEntity)

    @Upsert
    suspend fun upsertMedia(m: List<MediaAttachmentEntity>)

    @Query("DELETE FROM media_attachments WHERE entryId = :entryId AND id NOT IN (:keep)")
    suspend fun deleteMediaExcept(entryId: String, keep: List<String>)

    @Query("DELETE FROM journal_entries WHERE id = :id")
    suspend fun deleteEntry(id: String)

    @Query("SELECT * FROM time_capsules WHERE id = :id")
    suspend fun capsule(id: String): TimeCapsuleEntity?

    @Upsert
    suspend fun upsertCapsule(c: TimeCapsuleEntity)

    @Query("DELETE FROM time_capsules WHERE id = :id")
    suspend fun deleteCapsule(id: String)

    @Query("SELECT * FROM life_events WHERE id = :id")
    suspend fun event(id: String): LifeEventEntity?

    @Upsert
    suspend fun upsertEvent(e: LifeEventEntity)

    @Query("DELETE FROM life_events WHERE id = :id")
    suspend fun deleteEvent(id: String)

    @Query("SELECT * FROM event_categories WHERE id = :id")
    suspend fun category(id: String): EventCategoryEntity?

    @Upsert
    suspend fun upsertCategory(c: EventCategoryEntity)

    @Query("DELETE FROM event_categories WHERE id = :id")
    suspend fun deleteCategory(id: String)

    @Query("SELECT * FROM event_entry_links WHERE eventId = :eventId AND entryId = :entryId")
    suspend fun link(eventId: String, entryId: String): EventEntryLinkEntity?

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insertLink(l: EventEntryLinkEntity)

    @Query("DELETE FROM event_entry_links WHERE eventId = :eventId AND entryId = :entryId")
    suspend fun deleteLink(eventId: String, entryId: String)

    /** Yerelde başvurulan tüm medya dosya adları (eksik dosyaları buluttan indirmek için). */
    @Query(
        "SELECT localPath FROM media_attachments UNION SELECT thumbnailPath FROM media_attachments WHERE thumbnailPath IS NOT NULL " +
            "UNION SELECT photoPath FROM time_capsules WHERE photoPath IS NOT NULL " +
            "UNION SELECT coverPath FROM life_events WHERE coverPath IS NOT NULL",
    )
    suspend fun referencedFiles(): List<String>
}
