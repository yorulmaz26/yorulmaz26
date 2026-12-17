package com.magiclumos.kararver.vm

import android.content.Context
import androidx.lifecycle.SavedStateHandle
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.repo.CompareDraft
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.data.repo.JournalUpdate
import com.magiclumos.kararver.data.repo.OptionDraft
import com.magiclumos.kararver.data.repo.ProsConsDraft
import com.magiclumos.kararver.domain.ProConItem
import com.magiclumos.kararver.domain.ProConKind
import com.magiclumos.kararver.inMemoryDb
import com.magiclumos.kararver.reminders.InMemoryReviewReminders
import com.magiclumos.kararver.reminders.ReviewNotifications
import com.magiclumos.kararver.ui.history.DateRange
import com.magiclumos.kararver.ui.history.DecisionDetailViewModel
import com.magiclumos.kararver.ui.history.DecisionStats
import com.magiclumos.kararver.ui.history.HistoryFilter
import com.magiclumos.kararver.ui.share.buildShareText
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class Phase2LogicTest {
    @get:Rule val main = MainDispatcherRule()

    private val context = ApplicationProvider.getApplicationContext<Context>()
    private val db = inMemoryDb(context)
    private var now = 10 * HistoryFilter.DAY_MS
    private val repo = DecisionRepository(db) { now }

    private suspend fun compareWithNotes(): Long {
        val id = repo.saveCompare(
            null,
            CompareDraft(
                title = "Kurs seçimi",
                options = listOf(OptionDraft("Akşam kursu", "🌙"), OptionDraft("Hafta sonu")),
                criteria = listOf(CriterionDraft("Süre", 4, "Zaman", "Hafta içi yoğunum")),
                scores = mapOf((0 to 0) to 3, (1 to 0) to 5),
                note = "GİZLİ_NOT",
                finalChoice = "Hafta sonu",
                category = DecisionCategory.EDUCATION_WORK,
            ),
            null,
        )
        repo.updateJournal(id, JournalUpdate(DecisionCategory.EDUCATION_WORK, DecisionStatus.DECIDED, "GİZLİ_SONUÇ", null))
        return id
    }

    @Test
    fun shareTextExcludesPrivateNotesByDefault(): Unit = runBlocking {
        val id = compareWithNotes()
        val detail = repo.observeDetail(id).first()!!
        val plain = buildShareText(context.resources, detail, includeNotes = false)
        assertTrue("Kurs seçimi" in plain)
        assertTrue("🌙 Akşam kursu" in plain)
        assertTrue("Hafta sonu" in plain)
        assertFalse("GİZLİ_NOT" in plain)
        assertFalse("GİZLİ_SONUÇ" in plain)
        assertFalse("Hafta içi yoğunum" in plain) // ölçüt gerekçesi de kişisel sayılır

        val withNotes = buildShareText(context.resources, detail, includeNotes = true)
        assertTrue("GİZLİ_NOT" in withNotes)
        assertTrue("GİZLİ_SONUÇ" in withNotes)
    }

    @Test
    fun prosConsRoundTripAndShare(): Unit = runBlocking {
        val id = repo.saveProsCons(
            null,
            ProsConsDraft(
                title = "Ulaşım",
                options = listOf(
                    OptionDraft("Tren", items = listOf(ProConItem(ProConKind.PRO, "Konforlu", 4), ProConItem(ProConKind.CON, "Pahalı", 2))),
                    OptionDraft("Otobüs", items = listOf(ProConItem(ProConKind.PRO, "Ucuz", 3))),
                ),
                note = null, finalChoice = null, category = DecisionCategory.TRAVEL,
            ),
        )
        val draft = repo.loadProsConsDraft(id)!!
        assertEquals(DecisionCategory.TRAVEL, draft.category)
        assertEquals(listOf("Konforlu", "Pahalı"), draft.options[0].items.map { it.text })
        assertEquals(listOf(4, 2), draft.options[0].items.map { it.importance })
        val detail = repo.observeDetail(id).first()!!
        assertEquals(DecisionType.PROS_CONS, detail.decision.type)
        val text = buildShareText(context.resources, detail, includeNotes = false)
        assertTrue("+ Konforlu (4)" in text)
        assertTrue("− Pahalı (2)" in text)
    }

    @Test
    fun journalSchedulesAndCancelsReminder(): Unit = runBlocking {
        val id = compareWithNotes()
        val reminders = InMemoryReviewReminders()
        val vm = DecisionDetailViewModel(repo, reminders, SavedStateHandle(mapOf(DecisionDetailViewModel.ARG_ID to id))) { now }
        awaitUntil { vm.journal.value != null }
        assertEquals(DecisionStatus.DECIDED, vm.journal.value!!.status)

        vm.editJournal { copy(status = DecisionStatus.POSTPONED, outcomeNote = "Bekliyorum") }
        vm.setReminderInDays(30)
        vm.saveJournal().join()
        val due = now + 30 * HistoryFilter.DAY_MS
        assertEquals(due, reminders.scheduled[id])
        val saved = repo.getDecision(id)!!
        assertEquals(DecisionStatus.POSTPONED, saved.status)
        assertEquals("Bekliyorum", saved.outcomeNote)
        assertEquals(due, saved.reviewAt)
        assertEquals(listOf(id), repo.getScheduledReviews().map { it.id })

        vm.setReminderInDays(null)
        vm.saveJournal().join()
        assertNull(reminders.scheduled[id])
        assertNull(repo.getDecision(id)!!.reviewAt)

        vm.setReminderInDays(7)
        vm.saveJournal().join()
        var deleted = false
        vm.delete { deleted = true }.join()
        assertTrue(deleted)
        assertTrue(reminders.scheduled.isEmpty())
    }

    @Test
    fun notificationWithoutPermissionIsSkippedWithoutCrash() {
        // Robolectric'te POST_NOTIFICATIONS verilmemiştir (API 35).
        assertFalse(ReviewNotifications.canNotify(context))
        assertFalse(ReviewNotifications.show(context, 1, "Başlık"))
    }

    private fun row(id: Long, type: DecisionType, cat: DecisionCategory, status: DecisionStatus, daysAgo: Int) = DecisionSummaryRow(
        id = id, title = "K$id", type = type, createdAt = now - daysAgo * HistoryFilter.DAY_MS, updatedAt = now,
        category = cat, status = status, reviewAt = null, finalChoice = null, lastResult = null, lastResultTie = null,
    )

    private val rows = listOf(
        row(1, DecisionType.COMPARE, DecisionCategory.SHOPPING, DecisionStatus.DECIDED, 1),
        row(2, DecisionType.QUICK_PICK, DecisionCategory.DAILY, DecisionStatus.DECIDED, 3),
        row(3, DecisionType.QUICK_PICK, DecisionCategory.DAILY, DecisionStatus.OPEN, 20),
        row(4, DecisionType.PROS_CONS, DecisionCategory.TRAVEL, DecisionStatus.POSTPONED, 200),
        row(5, DecisionType.YES_NO, DecisionCategory.OTHER, DecisionStatus.ABANDONED, 400),
    )

    @Test
    fun historyFiltersCombine() {
        fun ids(f: HistoryFilter) = rows.filter { f.matches(it, now) }.map { it.id }
        assertEquals(listOf(1L, 2L, 3L, 4L, 5L), ids(HistoryFilter()))
        assertEquals(listOf(2L, 3L), ids(HistoryFilter(type = DecisionType.QUICK_PICK)))
        assertEquals(listOf(1L, 2L), ids(HistoryFilter(range = DateRange.WEEK)))
        assertEquals(listOf(1L, 2L, 3L), ids(HistoryFilter(range = DateRange.MONTH)))
        assertEquals(listOf(1L, 2L, 3L, 4L), ids(HistoryFilter(range = DateRange.YEAR)))
        assertEquals(listOf(2L), ids(HistoryFilter(category = DecisionCategory.DAILY, status = DecisionStatus.DECIDED)))
        assertEquals(emptyList(), ids(HistoryFilter(type = DecisionType.YES_NO, range = DateRange.WEEK)))
        assertFalse(HistoryFilter().isActive)
        assertTrue(HistoryFilter(range = DateRange.WEEK).isActive)
    }

    @Test
    fun statsAreSimpleCounts() {
        val s = DecisionStats.from(rows)
        assertEquals(5, s.total)
        assertEquals(2, s.completed)
        assertEquals(listOf(DecisionType.QUICK_PICK), s.mostUsedTypes)
        assertEquals(2, s.byCategory[DecisionCategory.DAILY])
        assertEquals(1, s.byStatus[DecisionStatus.ABANDONED])
        val empty = DecisionStats.from(emptyList())
        assertEquals(0, empty.total)
        assertTrue(empty.mostUsedTypes.isEmpty())
        val tie = DecisionStats.from(rows.take(2))
        assertEquals(listOf(DecisionType.QUICK_PICK, DecisionType.COMPARE), tie.mostUsedTypes)
    }

    private fun awaitUntil(cond: () -> Boolean) {
        repeat(200) {
            org.robolectric.shadows.ShadowLooper.idleMainLooper()
            if (cond()) return
            Thread.sleep(10)
        }
        throw AssertionError("koşul sağlanmadı")
    }
}
