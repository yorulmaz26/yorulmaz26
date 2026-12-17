package com.magiclumos.kararver.data.db

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.Query
import androidx.room.Transaction
import androidx.room.Update
import kotlinx.coroutines.flow.Flow

@Dao
interface TemplateDao {
    @Query("SELECT * FROM templates ORDER BY updatedAt DESC, id DESC")
    fun observeTemplates(): Flow<List<TemplateEntity>>

    @Query("SELECT * FROM templates WHERE id = :id")
    suspend fun getTemplate(id: Long): TemplateEntity?

    @Query("SELECT * FROM template_items WHERE templateId = :id ORDER BY position, id")
    suspend fun getItems(id: Long): List<TemplateItemEntity>

    @Query("SELECT COUNT(*) FROM templates")
    suspend fun count(): Int

    @Insert suspend fun insertTemplate(t: TemplateEntity): Long
    @Update suspend fun updateTemplate(t: TemplateEntity)
    @Insert suspend fun insertItems(items: List<TemplateItemEntity>)

    @Query("DELETE FROM template_items WHERE templateId = :id")
    suspend fun deleteItems(id: Long)

    @Query("DELETE FROM templates WHERE id = :id")
    suspend fun deleteTemplate(id: Long)

    @Query("DELETE FROM templates")
    suspend fun deleteAll()

    @Query("SELECT * FROM templates ORDER BY id")
    suspend fun getAll(): List<TemplateEntity>

    @Transaction
    suspend fun replaceItems(id: Long, items: List<TemplateItemEntity>) {
        deleteItems(id)
        insertItems(items.mapIndexed { i, it -> it.copy(id = 0, templateId = id, position = i) })
    }
}
