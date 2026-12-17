package com.magiclumos.bugunneoldu.data

import androidx.room.testing.MigrationTestHelper
import androidx.test.platform.app.InstrumentationRegistry
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import kotlin.test.assertEquals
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

    @Test fun schemaV1IsExportedAndUsable() {
        helper.createDatabase("mig-test", 1).use { db ->
            db.execSQL(
                "INSERT INTO journal_entries (id,title,content,highlight,entryDate,createdAt,updatedAt,mood,isFavorite,isDraft,searchText) " +
                    "VALUES ('a','t','c','',20000,1,1,NULL,0,0,'t c')",
            )
            db.query("SELECT COUNT(*) FROM journal_entries").use { c ->
                c.moveToFirst()
                assertEquals(1, c.getInt(0))
            }
        }
    }
}
