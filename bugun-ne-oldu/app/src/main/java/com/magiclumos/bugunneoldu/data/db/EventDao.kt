package com.magiclumos.bugunneoldu.data.db

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import kotlinx.coroutines.flow.Flow

@Dao
interface EventDao {
    @Query("SELECT * FROM life_events ORDER BY eventDate DESC, createdAt DESC")
    fun observeAll(): Flow<List<LifeEventEntity>>

    @Query("SELECT * FROM life_events WHERE id = :id")
    fun observe(id: String): Flow<LifeEventEntity?>

    @Query("SELECT * FROM life_events WHERE id = :id")
    suspend fun get(id: String): LifeEventEntity?

    @Query("SELECT * FROM life_events ORDER BY createdAt ASC")
    suspend fun all(): List<LifeEventEntity>

    @Query("SELECT id FROM life_events")
    suspend fun allIds(): List<String>

    @Query("SELECT coverPath FROM life_events WHERE coverPath IS NOT NULL")
    suspend fun allCoverPaths(): List<String>

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insert(event: LifeEventEntity)

    @Update
    suspend fun update(event: LifeEventEntity)

    @Query("DELETE FROM life_events WHERE id = :id")
    suspend fun delete(id: String)

    @Query("DELETE FROM life_events")
    suspend fun deleteAll()

    // ---- Kategoriler ----

    @Query("SELECT * FROM event_categories ORDER BY name COLLATE NOCASE ASC")
    fun observeCategories(): Flow<List<EventCategoryEntity>>

    @Query("SELECT * FROM event_categories ORDER BY createdAt ASC")
    suspend fun allCategories(): List<EventCategoryEntity>

    @Query("SELECT * FROM event_categories WHERE name = :name COLLATE NOCASE LIMIT 1")
    suspend fun categoryByName(name: String): EventCategoryEntity?

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertCategory(category: EventCategoryEntity)

    @Query("DELETE FROM event_categories WHERE id = :id")
    suspend fun deleteCategory(id: String)

    @Query("DELETE FROM event_categories")
    suspend fun deleteAllCategories()

    // ---- Kayıt bağlantıları ----

    @Query("SELECT entryId FROM event_entry_links WHERE eventId = :eventId")
    fun observeLinkedEntryIds(eventId: String): Flow<List<String>>

    @Query(
        """
        SELECT e.* FROM life_events e JOIN event_entry_links l ON l.eventId = e.id
        WHERE l.entryId = :entryId ORDER BY e.eventDate DESC
        """,
    )
    fun observeEventsForEntry(entryId: String): Flow<List<LifeEventEntity>>

    @Query("SELECT * FROM event_entry_links")
    suspend fun allLinks(): List<EventEntryLinkEntity>

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insertLinks(links: List<EventEntryLinkEntity>)

    @Query("DELETE FROM event_entry_links WHERE eventId = :eventId AND entryId = :entryId")
    suspend fun deleteLink(eventId: String, entryId: String)
}
