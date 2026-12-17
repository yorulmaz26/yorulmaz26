package com.magiclumos.kararver.ui

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performScrollTo
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.AppContainer
import com.magiclumos.kararver.KararVerRoot
import com.magiclumos.kararver.ScriptedRandom
import com.magiclumos.kararver.data.settings.ThemeMode
import com.magiclumos.kararver.testContainer
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import kotlin.test.assertEquals
import kotlin.test.assertTrue

@RunWith(AndroidJUnit4::class)
@Config(sdk = [35], qualifiers = "tr-rTR-w411dp-h891dp")
class UiFlowsTest {
    @get:Rule val rule = createComposeRule()

    private fun launch(container: AppContainer) {
        rule.setContent { KararVerRoot(container) }
        // Ayarlar DataStore'dan eşzamansız okunur; ilk ekran (tanıtım veya ana sayfa) görünene kadar bekle.
        awaitTrue { rule.onAllNodesWithTag("onboarding").fetchSemanticsNodes().isNotEmpty() || rule.onAllNodesWithTag("home_list").fetchSemanticsNodes().isNotEmpty() }
    }

    /** Robolectric'te ana döngüyü ilerleterek koşulun sağlanmasını bekler. */
    private fun awaitTrue(condition: suspend () -> Boolean) {
        repeat(100) {
            rule.waitForIdle()
            if (runBlocking { condition() }) return
            Thread.sleep(50)
        }
        throw AssertionError("Koşul 5 sn içinde sağlanmadı")
    }

    private fun addOption(text: String) {
        rule.onNodeWithTag("qp_input").performTextInput(text)
        rule.onNodeWithTag("qp_input").performImeAction()
    }

    @Test
    fun onboardingLeadsToChosenMethodAndIsRemembered() {
        val c = testContainer(onboardingDone = false)
        launch(c)
        rule.onNodeWithTag("onboarding").assertIsDisplayed()
        rule.onNodeWithText("Atla").performClick()
        rule.onNodeWithTag("onb_luck").performClick()
        rule.onNodeWithText("Hızlı Seçim").assertIsDisplayed()
        awaitTrue { c.settings.settings.first().onboardingDone }
    }

    @Test
    fun quickPickInstantResultSaveAndAppearInHistoryThenDelete() {
        val c = testContainer(ScriptedRandom(1))
        launch(c)
        rule.onNodeWithTag("home_quick_pick").performClick()
        rule.onNodeWithTag("qp_instant").assertIsNotEnabled()
        addOption("Kahve")
        addOption("Çay")
        rule.onNodeWithTag("qp_list").performScrollToNode(hasTestTag("qp_instant"))
        rule.onNodeWithTag("qp_instant").performClick()
        rule.onNodeWithTag("qp_list").performScrollToNode(hasTestTag("qp_result"))
        rule.onNode(hasTestTag("qp_result")).assertIsDisplayed()
        rule.onNodeWithContentDescription("Seçilen: Çay").assertExists()

        rule.onNodeWithTag("qp_list").performScrollToNode(hasTestTag("qp_save"))
        rule.onNodeWithTag("qp_save").performClick()
        awaitTrue { c.decisions.count() == 1 }

        rule.onNodeWithContentDescription("Geri").performClick()
        rule.onNodeWithTag("home_list").performScrollToNode(hasTestTag("home_history"))
        rule.onNodeWithTag("home_history").performClick()
        rule.onNodeWithText("Hızlı seçim").assertIsDisplayed()
        rule.onNodeWithText("Sonuç: Çay").assertIsDisplayed()

        rule.onNodeWithContentDescription("Sil: Hızlı seçim").performClick()
        rule.onNodeWithText("Kararı sil?").assertIsDisplayed()
        rule.onNode(hasText("Sil") and !hasText("Sil: Hızlı seçim")).performClick()
        awaitTrue { c.decisions.count() == 0 }
        rule.onNodeWithTag("hist_empty").assertIsDisplayed()
    }

    @Test
    fun duplicateOptionShowsWarning() {
        launch(testContainer())
        rule.onNodeWithTag("home_quick_pick").performClick()
        addOption("Film")
        addOption("film")
        rule.onNodeWithText("Bu seçenek zaten var").assertIsDisplayed()
        rule.onNodeWithText("Yine de ekle").performClick()
        rule.onNodeWithText("Seçenekler (2)").assertIsDisplayed()
    }

    @Test
    fun yesNoIsRandomAndCanBeSaved() {
        val c = testContainer(ScriptedRandom(0, 1))
        launch(c)
        rule.onNodeWithTag("home_yes_no").performClick()
        rule.onNodeWithTag("yn_ask").performClick()
        rule.onNodeWithText("Evet").assertIsDisplayed()
        rule.onNodeWithText("Bir kez daha sor").performClick()
        rule.onNodeWithText("Hayır").assertIsDisplayed()
        rule.onNodeWithText("Bu sonuç tamamen rastgeledir", substring = true).assertExists()
        rule.onNodeWithTag("yn_save").performScrollTo().performClick()
        awaitTrue { c.decisions.count() == 1 }
    }

    @Test
    fun compareShowsMissingScoresThenWinnerWithBreakdown() {
        val c = testContainer()
        launch(c)
        rule.onNodeWithTag("home_list").performScrollToNode(hasTestTag("home_compare"))
        rule.onNodeWithTag("home_compare").performClick()
        rule.onNodeWithTag("cmp_title").performTextInput("Hangi kurs?")
        rule.onNodeWithTag("cmp_option_0").performTextInput("A")
        rule.onNodeWithTag("cmp_option_1").performTextInput("B")
        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("cmp_criterion_0"))
        rule.onNodeWithTag("cmp_criterion_0").performTextInput("Süre")
        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("score_0_0_2"))
        rule.onNodeWithTag("score_0_0_2").performClick()
        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("cmp_calculate"))
        rule.onNodeWithTag("cmp_calculate").performClick()
        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("cmp_errors"))
        rule.onNodeWithText("• B → Süre").assertIsDisplayed()

        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("score_1_0_4"))
        rule.onNodeWithTag("score_1_0_4").performClick()
        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("cmp_calculate"))
        rule.onNodeWithTag("cmp_calculate").performClick()
        rule.onNodeWithTag("cmp_headline").assertIsDisplayed()
        rule.onNodeWithText("En yüksek puan: B").assertIsDisplayed()
        rule.onNodeWithText("Süre: 4 × 3 = 12").assertIsDisplayed()
        rule.onNodeWithTag("cmp_result").performScrollToNode(hasTestTag("cmp_save"))
        rule.onNodeWithTag("cmp_save").performClick()
        awaitTrue { c.decisions.count() == 1 }
    }

    @Test
    fun settingsThemeAndDeleteAllData() {
        val c = testContainer()
        runBlocking { c.decisions.saveYesNo("x", "Evet") }
        launch(c)
        rule.onNodeWithTag("home_settings").performClick()
        rule.onNodeWithText("Koyu").performClick()
        awaitTrue { c.settings.settings.first().themeMode == ThemeMode.DARK }
        rule.onNodeWithTag("set_reduce_motion").performScrollTo()
        rule.onNodeWithTag("set_reduce_motion").performClick()
        awaitTrue { c.settings.settings.first().reduceMotion }

        rule.onNodeWithTag("set_delete_all").performClick()
        rule.onNodeWithText("Evet, hepsini sil").performClick()
        // Silme sırası: hatırlatmalar → kararlar → şablonlar → ayarlar; sonuncusunu bekle.
        awaitTrue { c.decisions.count() == 0 && c.settings.settings.first().themeMode == ThemeMode.SYSTEM }
        val s = runBlocking { c.settings.settings.first() }
        assertEquals(ThemeMode.SYSTEM, s.themeMode)
        assertTrue(s.onboardingDone)
    }

    @Test
    fun iconButtonsHaveAccessibleLabels() {
        launch(testContainer())
        rule.onNodeWithContentDescription("Ayarlar").assertExists()
        rule.onNodeWithTag("home_quick_pick").performClick()
        addOption("Bir")
        rule.onNodeWithContentDescription("Kaldır: Bir").assertExists()
        rule.onNodeWithContentDescription("Yukarı taşı: Bir").assertExists()
        rule.onNodeWithContentDescription("Geri").assertExists()
    }
}
