package com.magiclumos.kararver.screenshots

import android.graphics.Bitmap
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.KararVerRoot
import com.magiclumos.kararver.ScriptedRandom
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
}
