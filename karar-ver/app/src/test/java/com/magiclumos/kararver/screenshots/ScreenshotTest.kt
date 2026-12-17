package com.magiclumos.kararver.screenshots

import android.graphics.Bitmap
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithContentDescription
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
@Config(sdk = [35], qualifiers = "tr-rTR-w411dp-h891dp-xxhdpi")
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

    /** Diyaloglar ayrı pencerede çizildiği için düğümden yakalanır. */
    private fun saveNode(tag: String, name: String) {
        rule.waitForIdle()
        rule.onNodeWithTag(tag).assertExists()
        val view = org.robolectric.shadows.ShadowDialog.getLatestDialog().window!!.decorView
        val bmp = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        rule.runOnUiThread {
            android.graphics.Canvas(bmp).apply { drawColor(android.graphics.Color.WHITE); view.draw(this) }
        }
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

    /** Hesap, Premium ve AI ekranları (sahte backend ile; gerçek sunucu gerekmez). */
    @Test
    fun captureCloudScreens() {
        val backend = com.magiclumos.kararver.cloud.FakeBackend()
        try {
            val c = testContainer(cloud = { db -> com.magiclumos.kararver.testCloud(db, backend.url) })
            kotlinx.coroutines.runBlocking {
                c.cloud.account.refreshConfig()
                c.cloud.account.signInWithGoogle("valid:u1")
                c.cloud.account.setCloudSyncConsent(true, "2026-12")
            }
            rule.setContent { KararVerRoot(c) }
            awaitTag("home_list")
            rule.onNodeWithContentDescription("Ayarlar").performClick()
            rule.onNodeWithTag("settings_list").performScrollToNode(hasTestTag("set_account"))
            save("05_settings_account")
            rule.onNodeWithTag("set_account").performClick()
            awaitTag("account")
            save("06_account")
            rule.activity.onBackPressedDispatcher.let { d -> rule.runOnUiThread { d.onBackPressed() } }
            awaitTag("settings_list")
            rule.onNodeWithTag("settings_list").performScrollToNode(hasTestTag("set_premium"))
            rule.onNodeWithTag("set_premium").performClick()
            awaitTag("premium")
            save("07_premium")

            // Premium + AI onayı → karşılaştırmada AI önizlemesi ve öneriler
            kotlinx.coroutines.runBlocking {
                c.cloud.account.verifyPurchase("karar_ver_premium", "tok")
                c.cloud.account.setAiConsent(true, "2026-12")
            }
            backend.aiResponse = com.magiclumos.kararver.cloud.AiResponse(
                "ok", null,
                listOf(
                    com.magiclumos.kararver.cloud.AiSuggestion("Toplam sahip olma maliyeti", "criterion", reason = "Fiyat dışındaki giderleri de görürsün."),
                    com.magiclumos.kararver.cloud.AiSuggestion("Yedek parça ve servis", "criterion"),
                    com.magiclumos.kararver.cloud.AiSuggestion("Kullanım sıklığı", "criterion"),
                ),
                "Bütçeni ve kullanım amacını bilmiyorum.", "Bunlar yalnızca fikirdir; kararı sen verirsin.", "test",
            )
            rule.runOnUiThread { rule.activity.onBackPressedDispatcher.onBackPressed() }
            rule.runOnUiThread { rule.activity.onBackPressedDispatcher.onBackPressed() }
            awaitTag("home_list")
            rule.onNodeWithTag("home_compare").performClick()
            awaitTag("cmp_title")
            rule.onNodeWithTag("cmp_title").performTextInput("Hangi bisiklet?")
            rule.onNodeWithTag("cmp_option_0").performTextInput("Şehir bisikleti")
            rule.onNodeWithTag("cmp_option_1").performTextInput("Dağ bisikleti")
            rule.onNodeWithTag("cmp_edit").performScrollToNode(hasTestTag("ai_criteria"))
            rule.onNodeWithTag("ai_criteria").performClick()
            awaitTag("ai_send")
            saveNode("ai_dialog", "08_ai_preview")
            rule.onNodeWithTag("ai_send").performClick()
            awaitTag("ai_sug_0")
            rule.onNodeWithTag("ai_sug_0").performClick()
            saveNode("ai_dialog", "09_ai_suggestions")
        } finally {
            backend.shutdown()
        }
    }
}
