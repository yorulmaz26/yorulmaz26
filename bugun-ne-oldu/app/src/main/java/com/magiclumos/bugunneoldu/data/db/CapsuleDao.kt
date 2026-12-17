package com.magiclumos.bugunneoldu.data.db

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import java.time.LocalDate
import kotlinx.coroutines.flow.Flow

@Dao
interface CapsuleDao {
    @Query("SELECT * FROM time_capsules ORDER BY openDate ASC, createdAt ASC")
    fun observeAll(): Flow<List<TimeCapsuleEntity>>

    @Query("SELECT * FROM time_capsules WHERE id = :id")
    fun observe(id: String): Flow<TimeCapsuleEntity?>

    @Query("SELECT * FROM time_capsules WHERE id = :id")
    suspend fun get(id: String): TimeCapsuleEntity?

    /** Açılma günü gelmiş ama kullanıcının henüz okumadığı kapsüller (ana sayfadaki uygulama içi bildirim). */
    @Query("SELECT * FROM time_capsules WHERE openDate <= :today AND openedAt IS NULL ORDER BY openDate ASC")
    fun observeReadyUnread(today: LocalDate): Flow<List<TimeCapsuleEntity>>

    /** Açılma günü gelmiş ve henüz bildirimi gönderilmemiş kapsüller. */
    @Query("SELECT * FROM time_capsules WHERE openDate <= :today AND notifiedAt IS NULL AND openedAt IS NULL")
    suspend fun dueForNotification(today: LocalDate): List<TimeCapsuleEntity>

    /** Bildirimi bekleyen en yakın açılma günü (zamanlayıcı için). */
    @Query("SELECT MIN(openDate) FROM time_capsules WHERE notifiedAt IS NULL AND openedAt IS NULL")
    suspend fun nextPendingOpenDate(): LocalDate?

    @Query("SELECT * FROM time_capsules ORDER BY createdAt ASC")
    suspend fun all(): List<TimeCapsuleEntity>

    @Query("SELECT photoPath FROM time_capsules WHERE photoPath IS NOT NULL")
    suspend fun allPhotoPaths(): List<String>

    @Query("SELECT id FROM time_capsules")
    suspend fun allIds(): List<String>

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insert(capsule: TimeCapsuleEntity)

    @Update
    suspend fun update(capsule: TimeCapsuleEntity)

    @Query("UPDATE time_capsules SET notifiedAt = :at WHERE id IN (:ids)")
    suspend fun markNotified(ids: List<String>, at: Long)

    @Query("UPDATE time_capsules SET openedAt = :at WHERE id = :id AND openedAt IS NULL")
    suspend fun markOpened(id: String, at: Long)

    @Query("DELETE FROM time_capsules WHERE id = :id")
    suspend fun delete(id: String)

    @Query("DELETE FROM time_capsules")
    suspend fun deleteAll()
}
