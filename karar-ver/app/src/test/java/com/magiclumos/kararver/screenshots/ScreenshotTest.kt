package com.magiclumos.kararver.screenshots

import android.graphics.Bitmap
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.KararVerRoot
import com.magiclumos.kararver.ScriptedRandom
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.repo.CompareDraft
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.OptionDraft
import com.magiclumos.kararver.testContainer
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File

/**
 * Mağaza ve tasarım incelemesi için ekran görüntüleri üretir: app/build/screenshots klasörüne PNG olarak
 * (Robolectric yerel grafik modu; gerçek cihaz görüntüsünün yerini tutmaz.)
 */
@RunWith(AndroidJUnit4::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(sdk = [35], qualifiers = "w411dp-h891dp-xxhdpi")
class ScreenshotTest {
    @get:Rule val rule = createAndroidComposeRule<androidx.activity.ComponentActivity>()

    private fun save(name: String) {
        rule.waitForIdle()
        val view = rule.activity.window.decorView
        val bmp = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        rule.runOnUiThread { view.draw(android.graphics.Canvas(bmp)) }
        val dir = File(System.getProperty("user.dir"), "build/screenshots").apply { mkdirs() }
        File(dir, "$name.png").outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
    }

    @Test
    fun captureMainScreens() {
        val c = testContainer(ScriptedRandom(2))
        rule.setContent { KararVerRoot(c) }
        save("01_home")
        rule.onNodeWithTag("home_quick_pick").performClick()
        listOf("Pizza", "Mantı", "Salata", "Çorba", "Makarna").forEach {
            rule.onNodeWithTag("qp_input").performTextInput(it)
            rule.onNodeWithTag("qp_input").performImeAction()
        }
        rule.onNodeWithTag("qp_list").performScrollToNode(hasTestTag("qp_instant"))
        rule.onNodeWithTag("qp_instant").performClick()
        rule.onNodeWithTag("qp_list").performScrollToNode(hasTestTag("qp_result"))
        save("02_quick_pick")
    }

    private fun awaitTag(tag: String) {
        repeat(100) {
            rule.waitForIdle()
            if (runCatching { rule.onNodeWithTag(tag).assertExists() }.isSuccess) return
            Thread.sleep(50)
        }
    }

    @Test
    fun captureAdvancedScreens() {
        val c = testContainer()
        val id = kotlinx.coroutines.runBlocking {
            c.decisions.saveCompare(
                null,
                CompareDraft(
                    title = "Hangi telefon?",
                    options = listOf(OptionDraft("Model A", "📱"), OptionDraft("Model B"), OptionDraft("Model C")),
                    criteria = listOf(
                        CriterionDraft("Fiyat", 5, "Maliyet", "Bütçem sınırlı"),
                        CriterionDraft("Kamera", 3, "Özellikler"),
                        CriterionDraft("Pil", 4, "Özellikler"),
                    ),
                    scores = mapOf((0 to 0) to 3, (0 to 1) to 5, (0 to 2) to 4, (1 to 0) to 5, (1 to 1) to 3, (1 to 2) to 3, (2 to 0) to 4, (2 to 1) to 4, (2 to 2) to 4),
                    note = null, finalChoice = null, category = DecisionCategory.SHOPPING,
                ),
                null,
            )
        }
        rule.setContent { KararVerRoot(c, openDecisionId = id) }
        awaitTag("detail_list")
        rule.onNodeWithTag("detail_list").performScrollToNode(hasTestTag("detail_edit_compare"))
        rule.onNodeWithTag("detail_edit_compare").performClick()
        repeat(100) {
            rule.waitForIdle()
            if (runCatching { rule.onNode(hasTestTag("cmp_title") and hasText("Hangi telefon?")).assertExists() }.isSuccess) return@repeat
            Thread.sleep(50)
        }
        rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("cmp_calculate"))
        rule.onNodeWithTag("cmp_calculate").performClick()
        awaitTag("cmp_result")
        rule.onNodeWithTag("cmp_result").performScrollToNode(hasTestTag("cmp_chart"))
        save("03_compare_chart")
        rule.onNodeWithTag("cmp_result").performScrollToNode(hasTestTag("cmp_sensitivity"))
        save("04_compare_sensitivity")
    }
}
