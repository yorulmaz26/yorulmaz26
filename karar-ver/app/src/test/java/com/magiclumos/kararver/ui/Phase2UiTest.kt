package com.magiclumos.kararver.ui

import android.app.NotificationManager
import android.content.Context
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.AppContainer
import com.magiclumos.kararver.KararVerRoot
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.TemplateKind
import com.magiclumos.kararver.data.repo.CompareDraft
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.JournalUpdate
import com.magiclumos.kararver.data.repo.OptionDraft
import com.magiclumos.kararver.domain.ProConKind
import com.magiclumos.kararver.reminders.InMemoryReviewReminders
import com.magiclumos.kararver.testContainer
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import kotlin.test.assertEquals
import kotlin.test.assertTrue

@RunWith(AndroidJUnit4::class)
@Config(sdk = [35], qualifiers = "tr-rTR-w411dp-h891dp")
class Phase2UiTest {
    @get:Rule val rule = createComposeRule()

    private fun launch(container: AppContainer, openId: Long? = null) {
        rule.setContent { KararVerRoot(container, openDecisionId = openId) }
        rule.waitForIdle()
        if (openId != null) awaitTag("detail_list")
    }

    private fun awaitTag(tag: String) = awaitTrue { runCatching { rule.onNodeWithTag(tag).assertExists() }.isSuccess }

    private fun awaitTrue(condition: suspend () -> Boolean) {
        repeat(100) {
            rule.waitForIdle()
            if (runBlocking { condition() }) return
            Thread.sleep(50)
        }
        throw AssertionError("Koşul 5 sn içinde sağlanmadı")
    }

    private fun seedCompare(c: AppContainer): Long = runBlocking {
        c.decisions.saveCompare(
            null,
            CompareDraft(
                "Kurs", listOf(OptionDraft("Akşam"), OptionDraft("Hafta sonu")), listOf(CriterionDraft("Süre", 3)),
                mapOf((0 to 0) to 2, (1 to 0) to 4), note = "özel", finalChoice = "Hafta sonu", category = DecisionCategory.EDUCATION_WORK,
            ),
            null,
        )
    }

    @Test
    fun prosConsEndToEnd() {
        val c = testContainer()
        launch(c)
        rule.onNodeWithTag("home_list").performScrollToNode(hasTestTag("home_pros_cons"))
        rule.onNodeWithTag("home_pros_cons").performClick()
        rule.waitForIdle()
        rule.onNodeWithTag("pc_title").performTextInput("Ulaşım")
        rule.onNodeWithTag("pc_option_0").performTextInput("Tren")
        rule.onNodeWithTag("pc_option_1").performTextInput("Otobüs")
        rule.onNodeWithTag("pc_add_pro_0").performClick()
        rule.onNodeWithTag("pc_item_3").performTextInput("Hızlı")
        rule.onNodeWithTag("pc_edit").performScrollToNode(hasTestTag("pc_add_con_1"))
        rule.onNodeWithTag("pc_add_con_1").performClick()
        rule.onNodeWithTag("pc_edit").performScrollToNode(hasTestTag("pc_item_4"))
        rule.onNodeWithTag("pc_item_4").performTextInput("Aktarma var")
        rule.onNodeWithTag("pc_edit").performScrollToNode(hasTestTag("pc_compare"))
        rule.onNodeWithTag("pc_compare").performClick()
        rule.waitForIdle()
        rule.onNodeWithTag("pc_headline").assertIsDisplayed()
        rule.onNode(hasTestTag("pc_headline") and hasText("Tren", substring = true)).assertIsDisplayed()
        rule.onNodeWithTag("pc_result").performScrollToNode(hasTestTag("pc_save"))
        rule.onNodeWithTag("pc_save").performClick()
        awaitTrue { c.decisions.count() == 1 }
        val id = runBlocking { c.decisions.observeSummaries().first().single().id }
        val draft = runBlocking { c.decisions.loadProsConsDraft(id)!! }
        assertEquals("Ulaşım", draft.title)
        assertEquals(listOf(ProConKind.PRO to "Hızlı"), draft.options[0].items.map { it.kind to it.text })
        assertEquals(listOf(ProConKind.CON to "Aktarma var"), draft.options[1].items.map { it.kind to it.text })
    }

    @Test
    fun compareShowsChartTableAndSensitivity() {
        val c = testContainer()
        val id = seedCompare(c)
        launch(c, id)
        rule.onNodeWithTag("detail_list").performScrollToNode(hasTestTag("detail_edit_compare"))
        rule.onNodeWithTag("detail_edit_compare").performClick()
        // Taslak veritabanından yüklenene kadar bekle.
        awaitTrue { runCatching { rule.onNode(hasTestTag("cmp_title") and hasText("Kurs")).assertExists() }.isSuccess }
        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("cmp_calculate"))
        rule.onNodeWithTag("cmp_calculate").performClick()
        rule.waitForIdle()
        rule.onNodeWithTag("cmp_result").performScrollToNode(hasTestTag("cmp_headline"))
        rule.onNode(hasTestTag("cmp_headline") and hasText("Hafta sonu", substring = true)).assertIsDisplayed()
        for (tag in listOf("cmp_chart", "cmp_table", "cmp_sensitivity")) {
            rule.onNodeWithTag("cmp_result").performScrollToNode(hasTestTag(tag))
            rule.onNodeWithTag(tag).assertIsDisplayed()
        }
    }

    @Test
    @Config(sdk = [32])
    fun journalWithNotificationsOffStillSavesReminder() {
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        shadowOf(ctx.getSystemService(NotificationManager::class.java)).setNotificationsEnabled(false)
        val reminders = InMemoryReviewReminders()
        val c = testContainer(reminders = reminders)
        val id = seedCompare(c)
        launch(c, id)
        rule.onNodeWithTag("detail_list").performScrollToNode(hasTestTag("status_POSTPONED"))
        rule.onNodeWithTag("status_POSTPONED").performClick()
        rule.onNodeWithTag("detail_list").performScrollToNode(hasTestTag("journal_outcome"))
        rule.onNodeWithTag("journal_outcome").performTextInput("Gelecek ay bakacağım")
        rule.onNodeWithTag("detail_list").performScrollToNode(hasTestTag("reminder_30"))
        rule.onNodeWithTag("reminder_30").performClick()
        rule.waitForIdle()
        rule.onNodeWithText("Bildirim izni yok", substring = true).assertExists()
        rule.onNodeWithTag("detail_list").performScrollToNode(hasTestTag("journal_save"))
        rule.onNodeWithTag("journal_save").performClick()
        awaitTrue { reminders.scheduled.containsKey(id) }
        val d = runBlocking { c.decisions.getDecision(id)!! }
        assertEquals(DecisionStatus.POSTPONED, d.status)
        assertEquals("Gelecek ay bakacağım", d.outcomeNote)
        assertEquals(d.reviewAt, reminders.scheduled[id])
    }

    @Test
    fun dueReviewAppearsOnHomeAndOpensDetail() {
        val c = testContainer()
        val id = seedCompare(c)
        runBlocking {
            c.decisions.updateJournal(id, JournalUpdate(DecisionCategory.EDUCATION_WORK, DecisionStatus.DECIDED, null, System.currentTimeMillis() - 1000))
        }
        launch(c)
        awaitTrue { runCatching { rule.onNodeWithTag("home_due_reviews").assertExists() }.isSuccess }
        rule.onNodeWithText("Bu karar nasıl sonuçlandı? Kurs").performClick()
        awaitTag("detail_list")
        rule.onNodeWithTag("detail_list").performScrollToNode(hasTestTag("journal"))
        rule.onNodeWithTag("journal").assertExists()
    }

    @Test
    fun createDuplicateAndUseTemplate() {
        val c = testContainer()
        launch(c)
        rule.onNodeWithTag("home_list").performScrollToNode(hasTestTag("home_templates"))
        rule.onNodeWithTag("home_templates").performClick()
        rule.waitForIdle()
        rule.onNodeWithTag("tpl_new").performClick()
        rule.waitForIdle()
        rule.onNodeWithTag("tpl_name").performTextInput("Akşam planı")
        rule.onNodeWithTag("tpl_kind_QUICK_PICK").performClick()
        rule.onNodeWithTag("tpl_editor").performScrollToNode(hasTestTag("tpl_opt_0"))
        rule.onNodeWithTag("tpl_opt_0").performTextInput("Sinema")
        rule.onNodeWithTag("tpl_opt_1").performTextInput("Yürüyüş")
        rule.onNodeWithTag("tpl_editor").performScrollToNode(hasTestTag("tpl_save"))
        rule.onNodeWithTag("tpl_save").performClick()
        awaitTrue { c.templates.count() == 1 }
        val t = runBlocking { c.templates.observe().first().single() }
        assertEquals(TemplateKind.QUICK_PICK, t.kind)
        awaitTrue { runCatching { rule.onNodeWithTag("tpl_dup_${t.id}").assertExists() }.isSuccess }
        rule.onNodeWithTag("tpl_dup_${t.id}").performClick()
        awaitTrue { c.templates.count() == 2 }
        assertTrue(runBlocking { c.templates.observe().first() }.any { it.name == "Akşam planı (kopya)" })
        rule.onNodeWithTag("tpl_useu_${t.id}").performClick()
        rule.waitForIdle()
        rule.onNodeWithText("Sinema").assertExists()
        rule.onNodeWithText("Yürüyüş").assertExists()
    }
}
