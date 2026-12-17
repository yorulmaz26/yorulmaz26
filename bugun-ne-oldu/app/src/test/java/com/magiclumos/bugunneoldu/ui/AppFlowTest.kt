package com.magiclumos.bugunneoldu.ui

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Shader
import android.net.Uri
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onFirst
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextReplacement
import androidx.lifecycle.ProcessLifecycleOwner
import androidx.test.core.app.ApplicationProvider
import com.magiclumos.bugunneoldu.MainActivity
import com.magiclumos.bugunneoldu.core.di.BindingsModule
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.Mood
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
import android.os.Looper
import coil3.imageDecoderEnabled
import coil3.request.allowHardware
import java.io.File
import java.time.Duration
import org.robolectric.Shadows.shadowOf
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec
import javax.inject.Inject
import kotlinx.coroutines.runBlocking
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/**
 * Uygulamanın gerçek MainActivity'si, gerçek Room veritabanı ve gerçek gezinmesiyle uçtan uca akış (JVM/Robolectric).
 * Her adımda ekran görüntüsü app/build/ui-screenshots altına kaydedilir.
 */
@HiltAndroidTest
@UninstallModules(BindingsModule::class)
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(application = HiltTestApplication::class, qualifiers = "tr-rTR-w393dp-h852dp-xxhdpi")
class AppFlowTest {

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

    private val outDir = File("build/ui-screenshots").apply { mkdirs() }

    @Before fun setUp() {
        hilt.inject()
        // Yalnızca testte: Robolectric ImageDecoder'ı desteklemez (BitmapFactory kullanılır) ve ekran görüntüsü
        // yazılım tuvaline çizildiği için donanım bitmap'leri kapatılır.
        coil3.SingletonImageLoader.setUnsafe { ctx ->
            coil3.ImageLoader.Builder(ctx).allowHardware(false).imageDecoderEnabled(false).build()
        }
    }

    private fun shot(name: String) {
        // Coil görselleri arka planda çözer; sonuçların ana iş parçacığına ulaşması için kısa bekleme.
        repeat(10) {
            Thread.sleep(100)
            shadowOf(Looper.getMainLooper()).idle()
        }
        compose.waitForIdle()
        // captureToImage Robolectric'te yeniden çizim beklerken takılabildiği için görünüm doğrudan çizilir.
        val view = compose.activity.window.decorView
        val bmp = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        compose.runOnUiThread { view.draw(Canvas(bmp)) }
        File(outDir, "$name.png").outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
    }

    private fun waitForText(text: String, timeout: Long = 5_000) {
        compose.waitUntil(timeout) {
            shadowOf(Looper.getMainLooper()).idle()
            compose.onAllNodesWithText(text, substring = true).fetchSemanticsNodes().isNotEmpty()
        }
    }

    /** Hem Compose saatini hem ana Looper saatini ilerletir (ViewModel'deki debounce/delay için). */
    private fun advance(ms: Long) {
        compose.mainClock.advanceTimeBy(ms)
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(ms))
        compose.waitForIdle()
    }

    private fun node(text: String): SemanticsNodeInteraction = compose.onAllNodesWithText(text).onFirst()

    private fun samplePhoto(name: String, from: Int, to: Int): Uri {
        val bmp = Bitmap.createBitmap(800, 600, Bitmap.Config.ARGB_8888)
        Canvas(bmp).drawRect(0f, 0f, 800f, 600f, Paint().apply {
            shader = LinearGradient(0f, 0f, 800f, 600f, from, to, Shader.TileMode.CLAMP)
        })
        val f = File(ApplicationProvider.getApplicationContext<android.content.Context>().cacheDir, name)
        f.outputStream().use { bmp.compress(Bitmap.CompressFormat.JPEG, 90, it) }
        return Uri.fromFile(f)
    }

    @Test fun fullJournalFlow() {
        // 1) Boş durum: sahte içerik yok, ilk kayda yönlendirme var.
        waitForText("Hafızan seni bekliyor")
        shot("01_home_empty")

        // 2) Alt menüden yeni kayıt: metin + ruh hâli.
        node("Yeni Kayıt").performClick()
        waitForText("Yeni kayıt")
        val fields = compose.onAllNodes(hasSetTextAction())
        fields[0].performTextInput("Deniz kenarında yürüyüş")
        fields[1].performTextInput("Akşamüstü sahilde uzun bir yürüyüş yaptık. Hava serindi ama gün batımı çok güzeldi.")
        fields[2].performTextInput("Gün batımında martıları izlemek")
        node("Minnettarım").performClick()
        advance(1_500)
        waitForText("Otomatik kaydedildi", 10_000)
        shot("02_editor")

        // 3) Kaydet → detay ekranı.
        compose.onNodeWithText("Kaydet").performClick()
        compose.waitUntil(5_000) {
            shadowOf(Looper.getMainLooper()).idle()
            compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Düzenle")).fetchSemanticsNodes().isNotEmpty()
        }
        shot("03_detail")

        // 4) Favoriye ekle ve geri dön.
        compose.onNodeWithContentDescription("Favorilere ekle").performClick()
        compose.waitUntil(5_000) {
            shadowOf(Looper.getMainLooper()).idle()
            compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Favorilerden çıkar")).fetchSemanticsNodes().isNotEmpty()
        }
        compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Geri")).onFirst().performClick()

        // Daha zengin ekranlar için fotoğraflı ek kayıtlar.
        runBlocking {
            val today = clock.today()
            val a = repo.createEntry(EntryDraft("Kahvaltı", "Annemle uzun bir kahvaltı.", "", today.minusDays(1), Mood.HAPPY), false)
            repo.addPhotos(a, listOf(samplePhoto("p1.jpg", 0xFFE9B982.toInt(), 0xFF7562A8.toInt()), samplePhoto("p2.jpg", 0xFFB9A8D8.toInt(), 0xFFF8F6F2.toInt())))
            repo.createEntry(EntryDraft("Yoğun bir gün", "Proje teslimi vardı.", "", today.minusDays(3), Mood.STRESSED), false)
            val b = repo.createEntry(EntryDraft("", "", "", today.minusDays(6), Mood.EXCITED), false)
            repo.addPhotos(b, listOf(samplePhoto("p3.jpg", 0xFF7562A8.toInt(), 0xFFE9B982.toInt())))
        }
        waitForText("Son anıların")
        waitForText("Gün batımında martıları izlemek")
        shot("04_home_with_entries")

        // 5) Anılarım: arama (Türkçe harf duyarsız) ve filtre.
        node("Anılarım").performClick()
        waitForText("Kahvaltı")
        shot("05_memories")
        compose.onNode(hasSetTextAction()).performTextInput("DENİZ")
        advance(500)
        compose.waitUntil(5_000) { shadowOf(Looper.getMainLooper()).idle(); compose.onAllNodesWithText("Kahvaltı").fetchSemanticsNodes().isEmpty() }
        node("Deniz kenarında yürüyüş").assertExists()
        compose.onNode(hasSetTextAction()).performTextReplacement("bulunmayan kelime")
        advance(500)
        waitForText("Sonuç bulunamadı")
        compose.onNode(hasSetTextAction()).performTextReplacement("")
        node("Fotoğraflı").performClick()
        advance(500)
        compose.waitUntil(5_000) { shadowOf(Looper.getMainLooper()).idle(); compose.onAllNodesWithText("Yoğun bir gün").fetchSemanticsNodes().isEmpty() }
        node("Kahvaltı").assertExists()
        node("Fotoğraflı").performClick()

        // 5b) Anı kitabı (PDF): dönem seçimi ve anı listesi. (PDF yazımı cihaz testinde doğrulanır.)
        compose.onNodeWithContentDescription("Anı kitabı oluştur (PDF)").performClick()
        waitForText("Seçilen anılar")
        waitForText("anı ile PDF oluştur")
        shot("05b_memory_book")
        compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Geri")).onFirst().performClick()
        waitForText("Kahvaltı")

        // 6) Takvim: bugün seçili, kayıt listeleniyor.
        node("Takvim").performClick()
        waitForText("Deniz kenarında yürüyüş")
        shot("06_calendar")

        // 7) Profil.
        node("Profilim").performClick()
        waitForText("Günlük hatırlatma")
        shot("07_profile")

        // 7b) İstatistikler: özet kartlar, aylık grafik, ruh hâli dağılımı (4 ruh hâli seçili kayıt ≥ eşik).
        compose.onAllNodes(androidx.compose.ui.test.hasScrollAction()).onFirst()
            .performScrollToNode(androidx.compose.ui.test.hasText("İstatistikler"))
        node("İstatistikler").performClick()
        waitForText("Güncel seri")
        compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Toplam anı: 4")).onFirst().assertExists()
        shot("07b_stats")
        compose.onAllNodes(androidx.compose.ui.test.hasScrollAction()).onFirst()
            .performScrollToNode(androidx.compose.ui.test.hasText("Nasıl hesaplanıyor?"))
        shot("07c_stats_moods")
        compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Geri")).onFirst().performClick()
        waitForText("Veri yönetimi")

        // 7d) Bulut: yapılandırma yoksa uygulama yerel çalışır, hiçbir ağ/hesap adımı gösterilmez.
        compose.onAllNodes(androidx.compose.ui.test.hasScrollAction()).onFirst()
            .performScrollToNode(androidx.compose.ui.test.hasText("Bulut yedekleme"))
        node("Bulut yedekleme").performClick()
        waitForText("Bulut bu sürümde etkin değil")
        shot("07d_cloud_not_configured")
        compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Geri")).onFirst().performClick()
        waitForText("Veri yönetimi")
        compose.onAllNodes(androidx.compose.ui.test.hasScrollAction()).onFirst()
            .performScrollToNode(androidx.compose.ui.test.hasText("Premium"))
        node("Premium").performClick()
        waitForText("Premium bu sürümde kullanılamıyor")
        // Ücretsiz özelliklerin kalıcı olarak ücretsiz olduğu açıkça yazılı; sabit fiyat yok.
        compose.onAllNodes(androidx.compose.ui.test.hasText("klasik tema her zaman ücretsiz", substring = true)).onFirst().assertExists()
        shot("07e_premium_not_configured")
        compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Geri")).onFirst().performClick()
        waitForText("Veri yönetimi")
        compose.onAllNodes(androidx.compose.ui.test.hasScrollAction()).onFirst()
            .performScrollToNode(androidx.compose.ui.test.hasText("AI asistanı"))
        node("AI asistanı").performClick()
        waitForText("AI özellikleri bu sürümde kullanılamıyor", 5_000)
        compose.onAllNodes(androidx.compose.ui.test.hasText("Tanı koymaz", substring = true)).onFirst().assertExists()
        shot("07f_ai_not_configured")
        compose.onAllNodes(androidx.compose.ui.test.hasContentDescription("Geri")).onFirst().performClick()
        waitForText("Veri yönetimi")

        // 8) Kilit: etkinleştir, arka plana geçince kilitlenir, PIN ile açılır.
        runBlocking { lock.enable("2468") }
        compose.runOnUiThread { lock.onStop(ProcessLifecycleOwner.get()) }
        waitForText("Devam etmek için PIN'ini gir")
        compose.onAllNodesWithText("Deniz kenarında yürüyüş").fetchSemanticsNodes().let { check(it.isEmpty()) { "kilitliyken içerik görünmemeli" } }
        shot("08_lock")
        "0000".forEach { node(it.toString()).performClick() }
        node("Kilidi aç").performClick()
        waitForText("Hatalı PIN", 10_000)
        "2468".forEach { node(it.toString()).performClick() }
        node("Kilidi aç").performClick()
        // Kilitliyken içerik gizlenir; profil içeriğinin geri gelmesi kilidin açıldığını gösterir.
        waitForText("Veri yönetimi", 10_000)
        check(compose.onAllNodesWithText("Kilidi aç").fetchSemanticsNodes().isEmpty()) { "kilit ekranı kapanmalı" }
    }
}
