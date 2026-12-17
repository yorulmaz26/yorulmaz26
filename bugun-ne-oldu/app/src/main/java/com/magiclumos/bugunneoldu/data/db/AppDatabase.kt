package com.magiclumos.bugunneoldu.data.db

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.TypeConverters

/**
 * Şema sürümleri ve migration'lar [Migrations] içinde tutulur. Kullanıcı verisini korumak için
 * fallbackToDestructiveMigration KULLANILMAZ: eksik migration derleme/test aşamasında yakalanır.
 */
@Database(
    entities = [
        JournalEntryEntity::class,
        MediaAttachmentEntity::class,
        TimeCapsuleEntity::class,
        EventCategoryEntity::class,
        LifeEventEntity::class,
        EventEntryLinkEntity::class,
    ],
    version = AppDatabase.VERSION,
    exportSchema = true,
)
@TypeConverters(Converters::class)
abstract class AppDatabase : RoomDatabase() {
    abstract fun journalDao(): JournalDao
    abstract fun capsuleDao(): CapsuleDao
    abstract fun eventDao(): EventDao
    abstract fun statsDao(): StatsDao

    companion object {
        const val NAME = "bugun_ne_oldu.db"

        /** 1: 1.0.0 (MVP) · 2: 1.1.0 (ses/video, zaman kapsülü, önemli olaylar) */
        const val VERSION = 2
    }
}
