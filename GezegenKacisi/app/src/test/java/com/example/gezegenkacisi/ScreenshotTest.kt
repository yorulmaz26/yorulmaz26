package com.example.gezegenkacisi

import android.app.Activity
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import org.junit.Assume.assumeTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File
import java.io.FileOutputStream

/**
 * Arayüz görüntüleri (Robolectric, gerçek Android çizimi). Normal test çalışmasında atlanır;
 * çalıştırmak için: SHOTS_DIR=/klasör ./gradlew :app:testDebugUnitTest --tests '*ScreenshotTest*'
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], qualifiers = "w360dp-h800dp-xxhdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class ScreenshotTest {
    private class FakeStore : StoreBridge {
        override var listener: StoreListener? = null
        override fun price(productId: String) = if (productId == Products.REMOVE_ADS) "₺149,99" else "₺29,99"
        override fun buy(productId: String) = true
        override fun restore() {}
    }

    @Test fun screens() {
        val dir = System.getenv("SHOTS_DIR")
        assumeTrue(!dir.isNullOrEmpty())
        val langs = (System.getenv("SHOTS_LANGS") ?: "tr,en,de").split(",")
        for (lang in langs) for (noAds in listOf(false, true)) {
            val act = Robolectric.buildActivity(Activity::class.java).create().start().get()
            act.getSharedPreferences("gezegen_kacisi", Context.MODE_PRIVATE).edit().clear()
                .putString("language", lang).putBoolean("no_ads", noAds).putInt("coins", 40).commit()
            val v = GameView(act)
            act.setContentView(v)
            v.store = FakeStore()
            v.measure(View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(2400, View.MeasureSpec.EXACTLY))
            v.layout(0, 0, 1080, 2400)
            fun call(name: String, vararg a: Any?) = GameView::class.java.declaredMethods.first { it.name == name && it.parameterCount == a.size }
                .apply { isAccessible = true }.invoke(v, *a)
            fun set(name: String, value: Any?) = GameView::class.java.getDeclaredField(name).apply { isAccessible = true }.set(v, value)
            fun step(sec: Float) { var t = 0f; while (t < sec) { call("update", 1f / 60f); t += 1f / 60f } }
            fun shot(name: String) {
                val b = Bitmap.createBitmap(1080, 2400, Bitmap.Config.ARGB_8888); v.draw(Canvas(b))
                File(dir).mkdirs()
                FileOutputStream(File(dir, "${lang}_${if (noAds) "noads" else "ads"}_$name.png")).use { b.compress(Bitmap.CompressFormat.PNG, 100, it) }
            }
            set("netBaseMs", -1L)
            call("finishSplash"); step(0.5f)
            val st = GameView::class.java.declaredClasses.first { it.simpleName == "State" }
            set("state", st.enumConstants.first { (it as Enum<*>).name == "SETTINGS" }); step(0.2f); shot("settings")
            if (!noAds) {
                val lives = GameView::class.java.getDeclaredField("lives").apply { isAccessible = true }.get(v)!!
                repeat(4) { lives.javaClass.getMethod("spend").invoke(lives) }
                call("openLevel", 12); step(0.4f); shot("no_lives")
            }
        }
    }
}
