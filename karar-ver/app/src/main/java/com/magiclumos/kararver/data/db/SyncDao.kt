package com.magiclumos.kararver.data.db

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query

/** Bulut senkronizasyonu için meta veri sorguları. Kullanıcı onayı olmadan çağrılmaz. */
@Dao
interface SyncDao {
    // --- Kararlar ---
    @Query("SELECT * FROM decisions WHERE syncedAt IS NULL OR syncedAt != updatedAt ORDER BY id")
    suspend fun dirtyDecisions(): List<DecisionEntity>

    @Query("SELECT * FROM decisions WHERE uuid = :uuid")
    suspend fun decisionByUuid(uuid: String): DecisionEntity?

    @Query("UPDATE decisions SET syncVersion = :version, syncedAt = :syncedAt WHERE uuid = :uuid")
    suspend fun markDecisionSynced(uuid: String, version: Long, syncedAt: Long?)

    @Query("SELECT * FROM decision_results WHERE decisionId = :decisionId ORDER BY createdAt, id")
    suspend fun results(decisionId: Long): List<DecisionResultEntity>

    @Query("DELETE FROM decision_results WHERE decisionId = :decisionId")
    suspend fun deleteResults(decisionId: Long)

    @Insert
    suspend fun insertResults(results: List<DecisionResultEntity>)

    // --- Şablonlar ---
    @Query("SELECT * FROM templates WHERE syncedAt IS NULL OR syncedAt != updatedAt ORDER BY id")
    suspend fun dirtyTemplates(): List<TemplateEntity>

    @Query("SELECT * FROM templates WHERE uuid = :uuid")
    suspend fun templateByUuid(uuid: String): TemplateEntity?

    @Query("UPDATE templates SET syncVersion = :version, syncedAt = :syncedAt WHERE uuid = :uuid")
    suspend fun markTemplateSynced(uuid: String, version: Long, syncedAt: Long?)

    // --- Silmeler ---
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertTombstone(t: SyncTombstoneEntity)

    @Query("SELECT * FROM sync_tombstones")
    suspend fun tombstones(): List<SyncTombstoneEntity>

    @Query("DELETE FROM sync_tombstones WHERE collection = :collection AND uuid = :uuid")
    suspend fun deleteTombstone(collection: String, uuid: String)

    @Query("SELECT COUNT(*) FROM sync_tombstones")
    suspend fun tombstoneCount(): Int

    /** Farklı hesaba geçişte veya sunucu verisi silindiğinde: her şey yeniden gönderilecek. */
    @Query("UPDATE decisions SET syncVersion = 0, syncedAt = NULL")
    suspend fun resetDecisions()

    @Query("UPDATE templates SET syncVersion = 0, syncedAt = NULL")
    suspend fun resetTemplates()

    @Query("DELETE FROM sync_tombstones")
    suspend fun clearTombstones()

    @Query("SELECT COUNT(*) FROM decisions WHERE syncedAt IS NULL OR syncedAt != updatedAt")
    suspend fun dirtyDecisionCount(): Int

    @Query("SELECT COUNT(*) FROM templates WHERE syncedAt IS NULL OR syncedAt != updatedAt")
    suspend fun dirtyTemplateCount(): Int
}

object SyncCollections {
    const val DECISIONS = "decisions"
    const val TEMPLATES = "templates"
}
