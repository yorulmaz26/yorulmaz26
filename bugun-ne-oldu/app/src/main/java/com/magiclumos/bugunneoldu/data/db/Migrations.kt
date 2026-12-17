package com.magiclumos.bugunneoldu.data.db

import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase

/** Bütün migration'lar burada; her yeni sürüm için MigrationTest'e bir test eklenir. */
object Migrations {

    /**
     * 1 → 2 (uygulama 1.0.0 → 1.1.0)
     *  - media_attachments: mediaType (var olan satırlar 'IMAGE'), mimeType, durationMs, sizeBytes, thumbnailPath
     *    sütunları eklenir. Var olan satırlar ve dosyalar değişmez; yalnızca yeni sütunlar eklenir (ADD COLUMN),
     *    tablo yeniden oluşturulmaz.
     *  - Yeni tablolar: time_capsules, event_categories, life_events, event_entry_links.
     * journal_entries tablosuna dokunulmaz.
     */
    val MIGRATION_1_2 = object : Migration(1, 2) {
        override fun migrate(db: SupportSQLiteDatabase) {
            db.execSQL("ALTER TABLE `media_attachments` ADD COLUMN `mediaType` TEXT NOT NULL DEFAULT 'IMAGE'")
            db.execSQL("ALTER TABLE `media_attachments` ADD COLUMN `mimeType` TEXT")
            db.execSQL("ALTER TABLE `media_attachments` ADD COLUMN `durationMs` INTEGER")
            db.execSQL("ALTER TABLE `media_attachments` ADD COLUMN `sizeBytes` INTEGER")
            db.execSQL("ALTER TABLE `media_attachments` ADD COLUMN `thumbnailPath` TEXT")
            db.execSQL("CREATE INDEX IF NOT EXISTS `index_media_attachments_mediaType` ON `media_attachments` (`mediaType`)")

            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `time_capsules` (`id` TEXT NOT NULL, `title` TEXT NOT NULL, " +
                    "`message` TEXT NOT NULL, `photoPath` TEXT, `openDate` INTEGER NOT NULL, `createdAt` INTEGER NOT NULL, " +
                    "`updatedAt` INTEGER NOT NULL, `notifiedAt` INTEGER, `openedAt` INTEGER, PRIMARY KEY(`id`))",
            )
            db.execSQL("CREATE INDEX IF NOT EXISTS `index_time_capsules_openDate` ON `time_capsules` (`openDate`)")

            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `event_categories` (`id` TEXT NOT NULL, `name` TEXT NOT NULL, " +
                    "`createdAt` INTEGER NOT NULL, PRIMARY KEY(`id`))",
            )
            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `life_events` (`id` TEXT NOT NULL, `title` TEXT NOT NULL, " +
                    "`description` TEXT NOT NULL, `eventDate` INTEGER NOT NULL, `category` TEXT NOT NULL, " +
                    "`customCategoryId` TEXT, `recurrence` TEXT NOT NULL, `coverPath` TEXT, `createdAt` INTEGER NOT NULL, " +
                    "`updatedAt` INTEGER NOT NULL, PRIMARY KEY(`id`), FOREIGN KEY(`customCategoryId`) " +
                    "REFERENCES `event_categories`(`id`) ON UPDATE NO ACTION ON DELETE SET NULL )",
            )
            db.execSQL("CREATE INDEX IF NOT EXISTS `index_life_events_eventDate` ON `life_events` (`eventDate`)")
            db.execSQL("CREATE INDEX IF NOT EXISTS `index_life_events_customCategoryId` ON `life_events` (`customCategoryId`)")

            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `event_entry_links` (`eventId` TEXT NOT NULL, `entryId` TEXT NOT NULL, " +
                    "`createdAt` INTEGER NOT NULL, PRIMARY KEY(`eventId`, `entryId`), " +
                    "FOREIGN KEY(`eventId`) REFERENCES `life_events`(`id`) ON UPDATE NO ACTION ON DELETE CASCADE , " +
                    "FOREIGN KEY(`entryId`) REFERENCES `journal_entries`(`id`) ON UPDATE NO ACTION ON DELETE CASCADE )",
            )
            db.execSQL("CREATE INDEX IF NOT EXISTS `index_event_entry_links_entryId` ON `event_entry_links` (`entryId`)")
        }
    }

    /**
     * 2 → 3 (uygulama 1.1.0 → 2.0.0)
     *  - Yalnızca YENİ tablolar ve tetikleyiciler eklenir: sync_outbox, sync_control, sync_state, sync_conflicts,
     *    media_uploads, sync_meta. Var olan tablolara ve verilere dokunulmaz.
     *  - Tetikleyiciler bulut kapalıyken de giden kutusunu tutar; bulut ilk açıldığında tüm kayıtlar ayrıca sıraya alınır.
     */
    val MIGRATION_2_3 = object : Migration(2, 3) {
        override fun migrate(db: SupportSQLiteDatabase) {
            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `sync_outbox` (`entityType` TEXT NOT NULL, `entityId` TEXT NOT NULL, " +
                    "`changedAt` INTEGER NOT NULL, PRIMARY KEY(`entityType`, `entityId`))",
            )
            db.execSQL("CREATE TABLE IF NOT EXISTS `sync_control` (`id` INTEGER NOT NULL, `applying` INTEGER NOT NULL, PRIMARY KEY(`id`))")
            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `sync_state` (`entityType` TEXT NOT NULL, `entityId` TEXT NOT NULL, " +
                    "`baseRev` INTEGER NOT NULL, PRIMARY KEY(`entityType`, `entityId`))",
            )
            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `sync_conflicts` (`entityType` TEXT NOT NULL, `entityId` TEXT NOT NULL, " +
                    "`localJson` TEXT, `remoteJson` TEXT, `remoteRev` INTEGER NOT NULL, `detectedAt` INTEGER NOT NULL, " +
                    "PRIMARY KEY(`entityType`, `entityId`))",
            )
            db.execSQL(
                "CREATE TABLE IF NOT EXISTS `media_uploads` (`fileName` TEXT NOT NULL, `sessionUri` TEXT, " +
                    "`uploadedAt` INTEGER, PRIMARY KEY(`fileName`))",
            )
            db.execSQL("CREATE TABLE IF NOT EXISTS `sync_meta` (`key` TEXT NOT NULL, `value` TEXT NOT NULL, PRIMARY KEY(`key`))")
            SyncTriggers.install(db)
        }
    }

    val ALL: Array<Migration> = arrayOf(MIGRATION_1_2, MIGRATION_2_3)
}
