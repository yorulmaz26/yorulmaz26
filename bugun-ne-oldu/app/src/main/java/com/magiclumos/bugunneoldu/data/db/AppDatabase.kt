package com.magiclumos.bugunneoldu.data.db

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.TypeConverters

/**
 * Şema sürümleri ve migration'lar [Migrations] içinde tutulur. Kullanıcı verisini korumak için
 * fallbackToDestructiveMigration KULLANILMAZ: eksik migration derleme/test aşamasında yakalanır.
 */
@Database(
    entities = [JournalEntryEntity::class, MediaAttachmentEntity::class],
    version = 1,
    exportSchema = true,
)
@TypeConverters(Converters::class)
abstract class AppDatabase : RoomDatabase() {
    abstract fun journalDao(): JournalDao

    companion object {
        const val NAME = "bugun_ne_oldu.db"
    }
}
