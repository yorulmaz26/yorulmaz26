package com.magiclumos.bugunneoldu.ui

import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Looper
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasScrollAction
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onFirst
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipeUp
import androidx.compose.ui.text.TextLayoutResult
import com.magiclumos.bugunneoldu.MainActivity
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.di.BindingsModule
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.MemoryBookTest
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.pdf.MemoryBookGenerator
import com.magiclumos.bugunneoldu.pdf.MemoryBookOptions
import com.magiclumos.bugunneoldu.security.AppLockManager
import com.magiclumos.bugunneoldu.security.DeviceSecret
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import dagger.hilt.android.testing.HiltTestApplication
import dagger.hilt.android.testing.UninstallModules
import dagger.hilt.components.SingletonComponent
import java.io.File
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec
import javax.inject.Inject
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * Her desteklenen dilde (tr, en, de, fr, it, es) dar bir telefonda (320 dp) ana ekranlar gezilir:
 * Profil, Premium (ödeme), AI, Tema, Bulut, Veri yönetimi, Gizlilik, İstatistikler, Anı kitabı.
 * Görünen her metin düğümünün düzeni alınır; kırpılan/taşan metin varsa test başarısız olur.
 * Ayrıca anı kitabı PDF'i her dilde üretilir ve abonelik süre etiketleri kontrol edilir.
 * Ekran görüntüleri app/build/ui-screenshots/i18n_<dil>_* altına yazılır.
 */
@HiltAndroidTest
@UninstallModules(BindingsModule::class)
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(application = HiltTestApplication::class)
class LocalizedScreensTest {

    @Module
    @InstallIn(SingletonComponent::class)
    object FakeSecretModule {
        @Provides
        fun secret(): DeviceSecret = DeviceSecret { data ->
            Mac.getInstance("HmacSHA256").apply { init(SecretKeySpec("test".toByteArray(), "HmacSHA256")) }.doFinal(data)
        }
    }

    @get:Rule(order = 0) val hilt = HiltAndroidRule(this)
    @get:Rule(order = 1) val compose = createAndroidComposeRule<MainActivity>()

    @Inject lateinit var repo: JournalRepository
    @Inject lateinit var lock: AppLockManager
    @Inject lateinit var clock: AppClock
    @Inject lateinit var generator: MemoryBookGenerator

    private val outDir = File("build/ui-screenshots").apply { mkdirs() }
    private val overflows = mutableListOf<String>()

    @Before fun setUp() {
        hilt.inject()
        runBlocking { lock.disable() }
    }

    private fun s(id: Int) = compose.activity.getString(id)

    private fun idle() {
        repeat(5) {
            Thread.sleep(50)
            shadowOf(Looper.getMainLooper()).idle()
        }
        compose.waitForIdle()
    }

    private fun waitForText(text: String, timeout: Long = 8_000) = compose.waitUntil(timeout) {
        shadowOf(Looper.getMainLooper()).idle()
        compose.onAllNodesWithText(text, substring = true).fetchSemanticsNodes().isNotEmpty()
    }

    private fun shot(lang: String, name: String) {
        idle()
        val view = compose.activity.window.decorView
        val bmp = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        compose.runOnUiThread { view.draw(Canvas(bmp)) }
        File(outDir, "i18n_${lang}_$name.png").outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
    }

    /** Ekrandaki tüm metin düğümlerinin düzenini alır; satır sınırı/genişlik nedeniyle kırpılanları kaydeder. */
    private fun checkOverflow(screen: String) {
        idle()
        val nodes = compose.onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsActions.GetTextLayoutResult), useUnmergedTree = true)
            .fetchSemanticsNodes()
        for (n in nodes) {
            val results = mutableListOf<TextLayoutResult>()
            n.config.getOrNull(SemanticsActions.GetTextLayoutResult)?.action?.invoke(results)
            val text = n.config.getOrNull(SemanticsProperties.Text)?.joinToString { it.text }
                ?: n.config.getOrNull(SemanticsProperties.EditableText)?.text ?: "?"
            // hasVisualOverflow burada güvenilir değil: MultiParagraph genişliği içerik değil kısıt genişliğidir.
            // Gerçek kırpma: üç nokta, kutudan taşan satır ya da kutuya sığmayan yükseklik (1 px tolerans).
            val cut = results.any { r ->
                (0 until r.lineCount).any { r.isLineEllipsized(it) || r.getLineRight(it) > r.size.width + 1f } ||
                    r.multiParagraph.height > r.size.height + 1f
            }
            if (cut) overflows += "$screen: \"$text\" " + results.joinToString { r ->
                "mp=${r.multiParagraph.width}x${r.multiParagraph.height} size=${r.size} lines=${r.lineCount} " +
                    "ell=${(0 until r.lineCount).any { r.isLineEllipsized(it) }} c=${r.layoutInput.constraints}"
            }
        }
    }

    /** Kaydırılabilir içeriği sonuna kadar kaydırarak her konumda taşma kontrolü yapar. */
    private fun checkWholeScreen(lang: String, screen: String) {
        checkOverflow(screen)
        shot(lang, screen)
        val scrollables = compose.onAllNodes(hasScrollAction()).fetchSemanticsNodes()
        if (scrollables.isEmpty()) return
        repeat(6) {
            compose.onAllNodes(hasScrollAction()).onFirst().performTouchInput { swipeUp() }
            checkOverflow(screen)
        }
        shot(lang, "${screen}_end")
    }

    private fun openFromProfile(title: Int) {
        compose.onAllNodes(hasScrollAction()).onFirst().performScrollToNode(hasText(s(title)))
        compose.onAllNodesWithText(s(title)).onFirst().performClick()
        idle()
    }

    /** Profil ekranı: üst çubuk başlığı ve alt menü etiketi aynı metni taşır. */
    private fun waitForProfile() = compose.waitUntil(8_000) {
        shadowOf(Looper.getMainLooper()).idle()
        compose.onAllNodesWithText(s(R.string.nav_profile)).fetchSemanticsNodes().size >= 2
    }

    private fun back() {
        compose.onAllNodes(hasContentDescription(s(R.string.action_back))).onFirst().performClick()
        waitForProfile()
    }

    private fun runLocale(lang: String) {
        runBlocking {
            repo.createEntry(EntryDraft("Deniz", "Kullanıcı içeriği çevrilmez.", "", clock.today(), Mood.HAPPY), false)
        }
        // Ana ekran ve alt gezinme.
        waitForText(s(R.string.nav_profile))
        checkWholeScreen(lang, "01_home")

        compose.onAllNodesWithText(s(R.string.nav_profile)).onFirst().performClick()
        waitForProfile()
        checkWholeScreen(lang, "02_profile")

        val screens = listOf(
            R.string.premium_title to "03_premium",
            R.string.ai_title to "04_ai",
            R.string.theme_title to "05_theme",
            R.string.cloud_title to "06_cloud",
            R.string.data_title to "07_data",
            R.string.privacy_title to "08_privacy",
            R.string.stats_title to "09_stats",
            R.string.book_title to "10_book",
        )
        for ((title, name) in screens) {
            // Profil listesi en üste döner, böylece hedef satıra her seferinde aşağı doğru kaydırılır.
            openFromProfile(title)
            checkWholeScreen(lang, name)
            back()
        }

        // Kullanıcı içeriği otomatik çevrilmez: Türkçe kayıt metni her dilde olduğu gibi kalır.
        assertTrue(runBlocking { repo.observeRecent(100).first() }.any { it.content == "Kullanıcı içeriği çevrilmez." })

        assertTrue(overflows.isEmpty(), "[$lang] kırpılan metinler:\n" + overflows.distinct().joinToString("\n"))
        checkBillingLabels(lang)
        checkMemoryBook(lang)
    }

    /** Abonelik süre etiketleri: tek birimlik süre sayısız, diğerleri sayıyla; fiyatın kendisi Play'den gelir. */
    private fun checkBillingLabels(lang: String) {
        val r = compose.activity.resources
        for (n in listOf(1, 2, 3, 6, 12)) {
            for (id in listOf(R.plurals.period_days, R.plurals.period_weeks, R.plurals.period_months, R.plurals.period_years)) {
                val label = r.getQuantityString(id, n, n)
                assertTrue(label.contains(n.toString()), "[$lang] $label sayıyı içermeli")
            }
            val pin = r.getQuantityString(R.plurals.lock_wrong_pin, n, n)
            assertTrue(pin.contains(n.toString()), "[$lang] $pin")
        }
        val price = s(R.string.premium_price_per).format("€4.99", s(R.string.period_unit_month))
        assertTrue(price.contains("€4.99") && price.contains(s(R.string.period_unit_month)), "[$lang] $price")
    }

    /** Anı kitabı her dilde üretilir; başlık ve tarih metinleri yerel dilde, sayfa çizimi hatasız. */
    private fun checkMemoryBook(lang: String) = runBlocking {
        val sink = MemoryBookTest.BitmapPageSink()
        generator.sinkFactory = { sink }
        val entries = repo.observeRecent(100).first()
        val file = generator.generate(
            MemoryBookOptions(s(R.string.book_title_month), s(R.string.book_period_month), "i18n_$lang.pdf", entries, includePhotos = false),
        )
        assertTrue(file.isFile)
        assertTrue(sink.pages.size >= 2, "[$lang] kapak + kayıt sayfası")
        sink.pages.first().let { b ->
            File(outDir, "i18n_${lang}_11_book_cover.png").outputStream().use { b.compress(Bitmap.CompressFormat.PNG, 100, it) }
        }
        assertEquals(true, sink.closed)
    }

    @Test @Config(qualifiers = "tr-rTR-w320dp-h640dp-xhdpi") fun turkish() = runLocale("tr")
    @Test @Config(qualifiers = "en-rUS-w320dp-h640dp-xhdpi") fun english() = runLocale("en")
    @Test @Config(qualifiers = "de-rDE-w320dp-h640dp-xhdpi") fun german() = runLocale("de")
    @Test @Config(qualifiers = "fr-rFR-w320dp-h640dp-xhdpi") fun french() = runLocale("fr")
    @Test @Config(qualifiers = "it-rIT-w320dp-h640dp-xhdpi") fun italian() = runLocale("it")
    @Test @Config(qualifiers = "es-rES-w320dp-h640dp-xhdpi") fun spanish() = runLocale("es")
}
