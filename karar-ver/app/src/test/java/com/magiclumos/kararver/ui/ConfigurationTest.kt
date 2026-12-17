package com.magiclumos.kararver.ui

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.KararVerRoot
import com.magiclumos.kararver.MainActivity
import com.magiclumos.kararver.testContainer
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

/** Ekran döndürme / yeniden oluşturma: girilen seçenekler ve ekran korunur. */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class RecreationTest {
    @get:Rule val rule = createAndroidComposeRule<MainActivity>()

    @Test
    fun quickPickSurvivesActivityRecreation() {
        rule.onNodeWithText("Atla").performClick()
        rule.onNodeWithTag("onb_luck").performClick()
        rule.onNodeWithTag("qp_input").performTextInput("Deniz")
        rule.onNodeWithTag("qp_input").performImeAction()
        rule.onNodeWithTag("qp_input").performTextInput("Dağ")
        rule.onNodeWithTag("qp_input").performImeAction()

        RuntimeEnvironment.setQualifiers("+land")
        rule.activityRule.scenario.recreate()
        rule.waitForIdle()

        rule.onNodeWithText("Seçenekler (2)").assertIsDisplayed()
        rule.onNodeWithText("Deniz").assertIsDisplayed()
    }
}

/** Küçük ekran + büyük yazı: ana girişlere kaydırarak ulaşılabilir. */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [35], qualifiers = "tr-rTR-w320dp-h480dp")
class SmallScreenLargeFontTest {
    @get:Rule val rule = createComposeRule()

    @Test
    fun homeEntriesReachableWithLargeFont() {
        RuntimeEnvironment.setFontScale(2.0f)
        rule.setContent { KararVerRoot(testContainer()) }
        listOf("home_quick_pick", "home_yes_no", "home_compare", "home_history").forEach { tag ->
            rule.onNodeWithTag("home_list").performScrollToNode(hasTestTag(tag))
            rule.onNodeWithTag(tag).assertIsDisplayed()
        }
    }
}

/** Koyu tema ile açılış. */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [35], qualifiers = "tr-rTR-night")
class DarkThemeTest {
    @get:Rule val rule = createComposeRule()

    @Test
    fun rendersInDarkMode() {
        rule.setContent { KararVerRoot(testContainer()) }
        rule.onNodeWithTag("home_quick_pick").assertIsDisplayed()
    }
}
