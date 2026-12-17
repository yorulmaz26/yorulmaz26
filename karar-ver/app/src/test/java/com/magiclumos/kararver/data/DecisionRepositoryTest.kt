package com.magiclumos.kararver.data

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.data.repo.CompareDraft
import com.magiclumos.kararver.data.repo.ComputedSnapshot
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.OptionDraft
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.inMemoryDb
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class DecisionRepositoryTest {

    private var now = 1_000L
    private val clock = { now }

    @Test
    fun quickPickSaveUpdateAndResults(): Unit = runBlocking {
        val db = inMemoryDb()
        val repo = DecisionRepository(db, clock)
        val id = repo.saveQuickPick(null, "Akşam", listOf("A", "B"), "B", ResultMethod.WHEEL)
        now = 2_000L
        repo.saveQuickPick(id, "Akşam yemeği", listOf("A", "B", "C"), "C", ResultMethod.INSTANT)

        val detail = repo.observeDetail(id).first()!!
        assertEquals("Akşam yemeği", detail.decision.title)
        assertEquals(listOf("A", "B", "C"), detail.options.map { it.label })
        assertEquals(listOf("C", "B"), detail.results.map { it.resultText })
        assertEquals(1_000L, detail.decision.createdAt)
        assertEquals(2_000L, detail.decision.updatedAt)

        val summaries = repo.observeSummaries().first()
        assertEquals(1, summaries.size)
        assertEquals("C", summaries.single().lastResult)
        db.close()
    }

    @Test
    fun compareDraftRoundTripPreservesScoresAndMissingOnes(): Unit = runBlocking {
        val db = inMemoryDb()
        val repo = DecisionRepository(db, clock)
        val draft = CompareDraft(
            title = "Laptop",
            options = listOf(OptionDraft("X", "💻"), OptionDraft("Y")),
            criteria = listOf(CriterionDraft("Fiyat", 5, "Maliyet", "Bütçem sınırlı"), CriterionDraft("Pil", 2)),
            scores = mapOf((0 to 0) to 4, (0 to 1) to 3, (1 to 0) to 2),
            note = "not",
            finalChoice = "X",
        )
        val id = repo.saveCompare(null, draft, ComputedSnapshot("X", false))
        val loaded = repo.loadCompareDraft(id)!!
        assertEquals(draft, loaded)
        // Puan (1,1) eksik kaldı: sıfır olarak kaydedilmedi.
        assertNull(loaded.scores[1 to 1])

        // Düzenleme: seçenek silinince ona ait puanlar da gider.
        val edited = draft.copy(options = listOf(OptionDraft("Y")), scores = mapOf((0 to 0) to 2), finalChoice = null)
        repo.saveCompare(id, edited, null)
        assertEquals(edited.copy(note = "not"), repo.loadCompareDraft(id))
        val detail = repo.observeDetail(id).first()!!
        assertEquals(DecisionType.COMPARE, detail.decision.type)
        assertEquals(1, detail.results.size)
        db.close()
    }

    @Test
    fun deleteCascadesAndDeleteAllClears(): Unit = runBlocking {
        val db = inMemoryDb()
        val repo = DecisionRepository(db, clock)
        val a = repo.saveQuickPick(null, "A", listOf("1", "2"), "1", ResultMethod.WHEEL)
        val b = repo.saveYesNo("Soru?", "Evet")
        repo.saveCompare(null, CompareDraft("C", listOf(OptionDraft("x"), OptionDraft("y")), listOf(CriterionDraft("k", 3)), mapOf((0 to 0) to 1, (1 to 0) to 2), null, null), null)
        assertEquals(3, repo.count())

        repo.delete(a)
        assertNull(repo.observeDetail(a).first())
        val c = db.query("SELECT COUNT(*) FROM decision_options WHERE decisionId = $a", null)
        c.moveToFirst(); assertEquals(0, c.getInt(0)); c.close()
        assertNotNull(repo.observeDetail(b).first())

        repo.deleteAll()
        assertEquals(0, repo.count())
        listOf("decision_options", "criteria", "option_scores", "decision_results").forEach { t ->
            val cur = db.query("SELECT COUNT(*) FROM $t", null)
            cur.moveToFirst(); assertEquals(0, cur.getInt(0), t); cur.close()
        }
        db.close()
    }

    @Test
    fun dataSurvivesReopeningDatabase(): Unit = runBlocking {
        val context = ApplicationProvider.getApplicationContext<Context>()
        val name = "persist-test.db"
        context.deleteDatabase(name)
        val db1 = Room.databaseBuilder(context, KararVerDatabase::class.java, name).allowMainThreadQueries().build()
        val id = DecisionRepository(db1, clock).saveYesNo("Kalıcı mı?", "Evet")
        db1.close()

        // Uygulama yeniden başlatılmış gibi yeni bir örnek açılır.
        val db2 = Room.databaseBuilder(context, KararVerDatabase::class.java, name)
            .addMigrations(*KararVerDatabase.MIGRATIONS).allowMainThreadQueries().build()
        val detail = DecisionRepository(db2, clock).observeDetail(id).first()
        assertEquals("Kalıcı mı?", detail?.decision?.title)
        assertEquals("Evet", detail?.results?.single()?.resultText)
        assertTrue(db2.isOpen)
        db2.close()
        context.deleteDatabase(name)
    }
}
