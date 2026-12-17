package com.magiclumos.kararver.ui

import android.content.Context
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.unit.LayoutDirection
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.KararVerRoot
import com.magiclumos.kararver.R
import com.magiclumos.kararver.testContainer
import com.magiclumos.kararver.ui.components.formatDateTime
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.ParameterizedRobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import java.util.Locale

/** Her dilde ana ekranlar açılır, metinler çevrilmiştir ve büyük yazıyla kaydırarak erişilebilir. */
@RunWith(ParameterizedRobolectricTestRunner::class)
@Config(sdk = [35])
class LocalizationUiTest(private val lang: String, private val settingsTitle: String) {
    @get:Rule val rule = createComposeRule()

    companion object {
        @JvmStatic
        @ParameterizedRobolectricTestRunner.Parameters(name = "{0}")
        fun params() = listOf(
            arrayOf("tr", "Ayarlar"), arrayOf("en", "Settings"), arrayOf("de", "Einstellungen"),
            arrayOf("fr", "Réglages"), arrayOf("es", "Ajustes"), arrayOf("it", "Impostazioni"),
        )
    }

    @Test
    fun mainScreensRenderTranslatedWithLargeFont() {
        RuntimeEnvironment.setQualifiers("$lang-w360dp-h640dp")
        RuntimeEnvironment.setFontScale(1.5f)
        val ctx = ApplicationProvider.getApplicationContext<Context>()
        assertEquals(settingsTitle, ctx.getString(R.string.set_title))
        rule.setContent { KararVerRoot(testContainer()) }
        rule.waitUntil(5_000) { rule.onAllNodesWithTag("home_list").fetchSemanticsNodes().isNotEmpty() }
        listOf("home_quick_pick", "home_yes_no", "home_compare", "home_history").forEach { tag ->
            rule.onNodeWithTag("home_list").performScrollToNode(hasTestTag(tag))
            rule.onNodeWithTag(tag).assertIsDisplayed()
        }
        rule.onNodeWithTag("home_list").performScrollToNode(hasTestTag("home_quick_pick"))
        rule.onNodeWithTag("home_quick_pick").performClick()
        rule.onNodeWithTag("qp_input").assertIsDisplayed()
    }

    @Test
    fun pluralsAndPlaceholdersResolve() {
        RuntimeEnvironment.setQualifiers(lang)
        val res = ApplicationProvider.getApplicationContext<Context>().resources
        val one = res.getQuantityString(R.plurals.cloud_conflicts, 1, 1)
        val many = res.getQuantityString(R.plurals.cloud_conflicts, 3, 3)
        assertTrue(one.contains("1")); assertTrue(many.contains("3"))
        assertTrue(res.getString(R.string.premium_price, "4,99 €", "x").contains("4,99 €"))
    }
}

@RunWith(AndroidJUnit4::class)
@Config(sdk = [35], qualifiers = "ar-ldrtl")
class RtlLayoutTest {
    @get:Rule val rule = createComposeRule()

    @Test
    fun appRendersRightToLeft() {
        // Sağdan sola dil (ör. Arapça) seçildiğinde düzen aynalanır; çeviri yoksa varsayılan metinler kullanılır.
        var dir: LayoutDirection? = null
        rule.setContent {
            dir = LocalLayoutDirection.current
            KararVerRoot(testContainer())
        }
        rule.waitUntil(5_000) { rule.onAllNodesWithTag("home_list").fetchSemanticsNodes().isNotEmpty() }
        assertEquals(LayoutDirection.Rtl, dir)
        rule.onNodeWithTag("home_quick_pick").assertIsDisplayed()
    }
}

class LocaleFormattingTest {
    @Test
    fun datesFollowLocale() {
        val t = 1_767_225_600_000L // 2026-01-01
        val de = formatDateTime(t, Locale.GERMANY)
        val us = formatDateTime(t, Locale.US)
        assertNotEquals(de, us)
        assertTrue(de.contains("2026"))
        assertTrue(us.contains("2026"))
    }

    @Test
    fun numbersFollowLocale() {
        assertEquals("3,5", String.format(Locale.GERMANY, "%.1f", 3.5))
        assertEquals("3.5", String.format(Locale.US, "%.1f", 3.5))
    }
}
