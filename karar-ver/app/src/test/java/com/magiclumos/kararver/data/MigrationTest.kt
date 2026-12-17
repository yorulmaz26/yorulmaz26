package com.magiclumos.kararver.data

import androidx.room.Room
import androidx.room.testing.MigrationTestHelper
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.db.KararVerDatabase

import com.magiclumos.kararver.data.repo.DecisionRepository
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * MVP (şema 1) verisiyle dolu bir veritabanının 2. sürüme kayıpsız taşındığını doğrular.
 * Gerçek kullanıcı güncellemesini taklit eder: 1.json şemasıyla oluşturulan DB, uygulamanın
 * kullandığı MIGRATIONS ile açılır ve repository üzerinden okunur.
 */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class MigrationTest {
    private val dbName = "migration-test.db"

    @get:Rule
    val helper = MigrationTestHelper(InstrumentationRegistry.getInstrumentation(), KararVerDatabase::class.java)

    private fun seedV1() {
        helper.createDatabase(dbName, 1).apply {
            // 1: karşılaştırma, sonuç + son seçim
            execSQL("INSERT INTO decisions (id,title,type,note,finalChoice,createdAt,updatedAt) VALUES (1,'Laptop','COMPARE','özel not','A',1000,2000)")
            execSQL("INSERT INTO decision_options (id,decisionId,label,position) VALUES (1,1,'A',0),(2,1,'B',1)")
            execSQL("INSERT INTO criteria (id,decisionId,name,weight,position) VALUES (1,1,'Fiyat',5,0),(2,1,'Pil',2,1)")
            execSQL("INSERT INTO option_scores (optionId,criterionId,score) VALUES (1,1,4),(1,2,3),(2,1,2)")
            execSQL("INSERT INTO decision_results (id,decisionId,method,resultText,isTie,createdAt) VALUES (1,1,'WEIGHTED','A',0,2000)")
            // 2: hızlı seçim, yalnız sonuç
            execSQL("INSERT INTO decisions (id,title,type,note,finalChoice,createdAt,updatedAt) VALUES (2,'Yemek','QUICK_PICK',NULL,NULL,3000,3000)")
            execSQL("INSERT INTO decision_options (id,decisionId,label,position) VALUES (3,2,'Pizza',0),(4,2,'Döner',1)")
            execSQL("INSERT INTO decision_results (id,decisionId,method,resultText,isTie,createdAt) VALUES (2,2,'WHEEL','Döner',0,3000)")
            // 3: sonuçsuz taslak karşılaştırma
            execSQL("INSERT INTO decisions (id,title,type,note,finalChoice,createdAt,updatedAt) VALUES (3,'Taslak','COMPARE',NULL,NULL,4000,4000)")
            execSQL("INSERT INTO decision_options (id,decisionId,label,position) VALUES (5,3,'X',0)")
            close()
        }
    }

    @Test
    fun migrate1To2_validatesSchema() {
        seedV1()
        helper.runMigrationsAndValidate(dbName, 2, true, *KararVerDatabase.MIGRATIONS).close()
    }

    @Test
    fun migrate1To2_keepsAllMvpRecords(): Unit = runBlocking {
        seedV1()
        helper.runMigrationsAndValidate(dbName, 2, true, *KararVerDatabase.MIGRATIONS).close()
        val db = Room.databaseBuilder(ApplicationProvider.getApplicationContext(), KararVerDatabase::class.java, dbName)
            .addMigrations(*KararVerDatabase.MIGRATIONS)
            .allowMainThreadQueries()
            .build()
        try {
            val repo = DecisionRepository(db)
            val rows = repo.observeSummaries().first()
            assertEquals(listOf(3L, 2L, 1L), rows.map { it.id })
            rows.forEach { assertEquals(DecisionCategory.OTHER, it.category) }
            assertEquals(DecisionStatus.DECIDED, rows.first { it.id == 1L }.status)
            assertEquals(DecisionStatus.DECIDED, rows.first { it.id == 2L }.status)
            assertEquals(DecisionStatus.OPEN, rows.first { it.id == 3L }.status)

            val laptop = repo.observeDetail(1).first()!!
            assertEquals(DecisionType.COMPARE, laptop.decision.type)
            assertEquals("özel not", laptop.decision.note)
            assertEquals("A", laptop.decision.finalChoice)
            assertEquals(2000L, laptop.decision.decidedAt)
            assertEquals(listOf("A", "B"), laptop.options.map { it.label })
            assertEquals(listOf("Fiyat" to 5, "Pil" to 2), laptop.criteria.map { it.name to it.weight })
            assertNull(laptop.criteria.first().groupName)
            assertEquals("A", laptop.results.single().resultText)

            // Eski karşılaştırma yeni editörde açılabilir; eksik puan eksik kalır.
            val draft = repo.loadCompareDraft(1)!!
            assertEquals(mapOf((0 to 0) to 4, (0 to 1) to 3, (1 to 0) to 2), draft.scores)
            assertEquals(listOf("Pizza", "Döner"), repo.loadQuickPick(2)!!.second)
        } finally {
            db.close()
        }
    }

    @Test
    fun migrate1To3_fullUpgradePathValidatesSchema() {
        seedV1()
        helper.runMigrationsAndValidate(dbName, 3, true, *KararVerDatabase.MIGRATIONS).close()
    }

    @Test
    fun migrate2To3_keepsDataAndAddsUniqueUuids(): Unit = runBlocking {
        seedV1()
        helper.runMigrationsAndValidate(dbName, 2, true, *KararVerDatabase.MIGRATIONS).apply {
            execSQL("INSERT INTO templates (id,name,category,kind,createdAt,updatedAt) VALUES (1,'Menü','OTHER','QUICK_PICK',5000,5000)")
            close()
        }
        helper.runMigrationsAndValidate(dbName, 3, true, *KararVerDatabase.MIGRATIONS).close()
        val db = Room.databaseBuilder(ApplicationProvider.getApplicationContext(), KararVerDatabase::class.java, dbName)
            .addMigrations(*KararVerDatabase.MIGRATIONS)
            .allowMainThreadQueries()
            .build()
        try {
            val decisions = db.decisionDao().getAllDecisions()
            assertEquals(3, decisions.size)
            val uuids = decisions.map { it.uuid }
            assertEquals(3, uuids.toSet().size)
            uuids.forEach { assertTrue(Regex("[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}").matches(it), it) }
            decisions.forEach { assertEquals(0L, it.syncVersion); assertNull(it.syncedAt) }
            // Göç edilen kayıtlar “kirli”dir: kullanıcı bulut yedeklemeyi açarsa gönderilir.
            assertEquals(3, db.syncDao().dirtyDecisionCount())
            assertEquals("özel not", decisions.first { it.id == 1L }.note)
            val tpl = db.templateDao().getAll().single()
            assertEquals("Menü", tpl.name)
            assertTrue(tpl.uuid.isNotBlank())
            assertEquals(0, db.syncDao().tombstoneCount())
        } finally {
            db.close()
        }
    }
}
