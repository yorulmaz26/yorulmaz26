package com.magiclumos.bugunneoldu.data

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import androidx.room.Room
import androidx.room.testing.MigrationTestHelper
import androidx.sqlite.db.framework.FrameworkSQLiteOpenHelperFactory
import androidx.test.core.app.ApplicationProvider
import androidx.test.platform.app.InstrumentationRegistry
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.BackupBeforeOpenFactory
import com.magiclumos.bugunneoldu.data.db.MediaTypes
import com.magiclumos.bugunneoldu.data.db.Migrations
import com.magiclumos.bugunneoldu.data.db.PreMigrationBackup
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/**
 * Şema geçmişi app/schemas altında saklanır. Her yeni veritabanı sürümünde buraya
 * "eski sürümde veri yaz → migration çalıştır → verinin korunduğunu doğrula" testi eklenir.
 */
@RunWith(RobolectricTestRunner::class)
class MigrationTest {
    @get:Rule
    val helper = MigrationTestHelper(InstrumentationRegistry.getInstrumentation(), AppDatabase::class.java)

    private val context: Context = ApplicationProvider.getApplicationContext()
    private val dbName = "mig-test.db"

    @After fun cleanup() {
        context.deleteDatabase(dbName)
        PreMigrationBackup(context, dbName, AppDatabase.VERSION).deleteAll()
    }

    /** 1.0.0'da oluşturulabilecek gerçekçi veri: favori, taslak, ruh hâli, iki fotoğraf, Türkçe metin. */
    private fun writeV1Data() {
        helper.createDatabase(dbName, 1).use { db ->
            db.execSQL(
                "INSERT INTO journal_entries (id,title,content,highlight,entryDate,createdAt,updatedAt,mood,isFavorite,isDraft,searchText) VALUES " +
                    "('e1','Şemsiyeli gün','Yağmurda yürüdük','Çay',${LocalDate.of(2025, 12, 17).toEpochDay()},100,200,'happy',1,0,'semsiyeli gun yagmurda yuruduk cay')," +
                    "('e2','','Taslak metin','',${LocalDate.of(2026, 2, 28).toEpochDay()},300,300,NULL,0,1,'taslak metin')",
            )
            db.execSQL(
                "INSERT INTO media_attachments (id,entryId,localPath,displayOrder,createdAt) VALUES " +
                    "('m1','e1','a.jpg',0,110),('m2','e1','b.jpg',1,120)",
            )
        }
    }

    @Test fun migrate1To2_preservesEntriesAndPhotos() {
        writeV1Data()
        helper.runMigrationsAndValidate(dbName, 2, true, Migrations.MIGRATION_1_2).use { db ->
            db.query("SELECT id,title,content,highlight,entryDate,mood,isFavorite,isDraft,searchText FROM journal_entries ORDER BY id").use { c ->
                assertEquals(2, c.count)
                c.moveToFirst()
                assertEquals("e1", c.getString(0))
                assertEquals("Şemsiyeli gün", c.getString(1))
                assertEquals("Yağmurda yürüdük", c.getString(2))
                assertEquals("Çay", c.getString(3))
                assertEquals(LocalDate.of(2025, 12, 17).toEpochDay(), c.getLong(4))
                assertEquals("happy", c.getString(5))
                assertEquals(1, c.getInt(6))
                assertEquals(0, c.getInt(7))
                c.moveToNext()
                assertEquals(1, c.getInt(7)) // taslak korunur
            }
            db.query("SELECT id,entryId,localPath,displayOrder,mediaType,mimeType,durationMs,sizeBytes,thumbnailPath FROM media_attachments ORDER BY id").use { c ->
                assertEquals(2, c.count)
                c.moveToFirst()
                assertEquals("a.jpg", c.getString(2))
                assertEquals(0, c.getInt(3))
                assertEquals(MediaTypes.IMAGE, c.getString(4))
                assertTrue(c.isNull(5) && c.isNull(6) && c.isNull(7) && c.isNull(8))
                c.moveToNext()
                assertEquals("b.jpg", c.getString(2))
                assertEquals(MediaTypes.IMAGE, c.getString(4))
            }
            // Yeni tablolar boş ve kullanılabilir.
            db.execSQL("INSERT INTO time_capsules (id,title,message,photoPath,openDate,createdAt,updatedAt,notifiedAt,openedAt) VALUES ('c','t','m',NULL,1,1,1,NULL,NULL)")
            db.execSQL("INSERT INTO life_events (id,title,description,eventDate,category,customCategoryId,recurrence,coverPath,createdAt,updatedAt) VALUES ('ev','t','',1,'OTHER',NULL,'NONE',NULL,1,1)")
            db.execSQL("INSERT INTO event_entry_links (eventId,entryId,createdAt) VALUES ('ev','e1',1)")
        }
    }

    @Test fun migrate2To3_addsSyncTablesAndTriggers_keepsData() {
        writeV1Data()
        helper.runMigrationsAndValidate(dbName, 2, true, Migrations.MIGRATION_1_2).close()
        helper.runMigrationsAndValidate(dbName, 3, true, Migrations.MIGRATION_2_3).use { db ->
            db.query("SELECT COUNT(*) FROM journal_entries").use { c -> c.moveToFirst(); assertEquals(2, c.getInt(0)) }
            db.query("SELECT COUNT(*) FROM media_attachments").use { c -> c.moveToFirst(); assertEquals(2, c.getInt(0)) }
            // Migration mevcut kayıtları giden kutusuna yazmaz (bulut açılınca ayrıca sıraya alınır).
            db.query("SELECT COUNT(*) FROM sync_outbox").use { c -> c.moveToFirst(); assertEquals(0, c.getInt(0)) }
            db.query("SELECT applying FROM sync_control WHERE id = 1").use { c -> c.moveToFirst(); assertEquals(0, c.getInt(0)) }
            // Tetikleyiciler: taslak olmayan kayıt değişince giden kutusu dolar; taslak değişince dolmaz.
            db.execSQL("UPDATE journal_entries SET title = 'yeni' WHERE id = 'e1'")
            db.execSQL("UPDATE journal_entries SET title = 'taslak' WHERE id = 'e2'")
            db.query("SELECT entityType, entityId FROM sync_outbox").use { c ->
                assertEquals(1, c.count); c.moveToFirst()
                assertEquals("entry", c.getString(0)); assertEquals("e1", c.getString(1))
            }
            // Uzaktan uygulama sırasında (applying = 1) tetikleyici susar.
            db.execSQL("DELETE FROM sync_outbox")
            db.execSQL("UPDATE sync_control SET applying = 1 WHERE id = 1")
            db.execSQL("UPDATE journal_entries SET title = 'uzak' WHERE id = 'e1'")
            db.query("SELECT COUNT(*) FROM sync_outbox").use { c -> c.moveToFirst(); assertEquals(0, c.getInt(0)) }
        }
    }

    /** Uygulamanın gerçek açılış yolu: Room + Migrations.ALL + migration öncesi kopya. Sonra veri, uygulama katmanından okunur. */
    @Test fun realOpenPath_backsUpThenMigrates_andAppReadsOldData() = runBlocking {
        writeV1Data()
        val backup = PreMigrationBackup(context, dbName, AppDatabase.VERSION)
        val db = Room.databaseBuilder(context, AppDatabase::class.java, dbName)
            .addMigrations(*Migrations.ALL)
            .openHelperFactory(BackupBeforeOpenFactory(FrameworkSQLiteOpenHelperFactory(), backup))
            .allowMainThreadQueries()
            .build()
        try {
            val e1 = assertNotNull(db.journalDao().getEntry("e1"))
            assertEquals(true, e1.entry.isFavorite)
            assertEquals(listOf("a.jpg", "b.jpg"), e1.media.sortedBy { it.displayOrder }.map { it.localPath })
            assertTrue(e1.media.all { it.mediaType == MediaTypes.IMAGE })
            assertEquals(2, db.journalDao().entryCount())
            // Fotoğraf filtresi migration sonrası eski fotoğrafları görür.
            assertEquals(2, db.journalDao().mediaCountOfType("e1", MediaTypes.IMAGE))
        } finally {
            db.close()
        }

        // Kopya v1 sürümündedir ve bütün veriyi içerir.
        val copy = assertNotNull(backup.latest())
        SQLiteDatabase.openDatabase(copy.path, null, SQLiteDatabase.OPEN_READONLY).use { old ->
            assertEquals(1, old.version)
            old.rawQuery("SELECT COUNT(*) FROM journal_entries", null).use { c ->
                c.moveToFirst()
                assertEquals(2, c.getInt(0))
            }
        }
        // Güncel sürümde tekrar açılışta yeni kopya alınmaz.
        assertNull(backup.backupIfNeeded())
    }

    @Test fun backup_skippedForFreshInstall() {
        assertNull(PreMigrationBackup(context, "does-not-exist.db", AppDatabase.VERSION).backupIfNeeded())
    }
}
