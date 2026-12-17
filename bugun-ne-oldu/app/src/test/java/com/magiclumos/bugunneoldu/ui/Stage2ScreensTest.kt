package com.magiclumos.bugunneoldu.ui

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Shader
import android.os.Looper
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasScrollAction
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onFirst
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import coil3.imageDecoderEnabled
import coil3.request.allowHardware
import com.magiclumos.bugunneoldu.MainActivity
import com.magiclumos.bugunneoldu.core.di.BindingsModule
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.CapsuleDao
import com.magiclumos.bugunneoldu.data.db.JournalDao
import com.magiclumos.bugunneoldu.data.db.MediaAttachmentEntity
import com.magiclumos.bugunneoldu.data.db.TimeCapsuleEntity
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.EventDraft
import com.magiclumos.bugunneoldu.data.repo.EventRepository
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.EventCategory
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.domain.Recurrence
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
import java.util.UUID
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec
import javax.inject.Inject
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
 * 2. aşama ekranlarının gerçek MainActivity ve gezinmeyle görsel/erişilebilirlik kontrolü:
 * Geçmişte Bugün, zaman kapsülleri, yaşam olayları, video/ses içeren kayıt ve editör, takvim olay işareti.
 * Ekran görüntüleri app/build/ui-screenshots/stage2_* altına yazılır.
 */
@HiltAndroidTest
@UninstallModules(BindingsModule::class)
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(application = HiltTestApplication::class, qualifiers = "tr-rTR-w393dp-h852dp-xxhdpi")
class Stage2ScreensTest {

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
    @Inject lateinit var dao: JournalDao
    @Inject lateinit var capsuleDao: CapsuleDao
    @Inject lateinit var events: EventRepository
    @Inject lateinit var media: MediaFileStore
    @Inject lateinit var clock: AppClock
    @Inject lateinit var lock: AppLockManager

    private val outDir = File("build/ui-screenshots").apply { mkdirs() }

    @Before fun setUp() {
        hilt.inject()
        // preferencesDataStore süreç genelinde tek örnektir; başka bir testte açılan kilit buraya taşınmasın.
        runBlocking { lock.disable() }
        coil3.SingletonImageLoader.setUnsafe { ctx ->
            coil3.ImageLoader.Builder(ctx).allowHardware(false).imageDecoderEnabled(false).build()
        }
    }

    private fun idle() {
        repeat(10) {
            Thread.sleep(100)
            shadowOf(Looper.getMainLooper()).idle()
        }
        compose.waitForIdle()
    }

    private fun shot(name: String) {
        idle()
        val view = compose.activity.window.decorView
        val bmp = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        compose.runOnUiThread { view.draw(Canvas(bmp)) }
        File(outDir, "stage2_$name.png").outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
    }

    private fun waitForText(text: String, timeout: Long = 8_000) = compose.waitUntil(timeout) {
        shadowOf(Looper.getMainLooper()).idle()
        compose.onAllNodesWithText(text, substring = true).fetchSemanticsNodes().isNotEmpty()
    }

    private fun node(text: String): SemanticsNodeInteraction = compose.onAllNodesWithText(text, substring = true).onFirst()
    private fun back() = compose.onAllNodes(hasContentDescription("Geri")).onFirst().performClick()
    private fun scrollTo(text: String) =
        compose.onAllNodes(hasScrollAction()).onFirst().performScrollToNode(hasText(text, substring = true))

    private fun jpeg(from: Int, to: Int): String {
        val bmp = Bitmap.createBitmap(800, 600, Bitmap.Config.ARGB_8888)
        Canvas(bmp).drawRect(0f, 0f, 800f, 600f, Paint().apply {
            shader = LinearGradient(0f, 0f, 800f, 600f, from, to, Shader.TileMode.CLAMP)
        })
        val name = "${UUID.randomUUID()}.jpg"
        File(media.mediaDir, name).outputStream().use { bmp.compress(Bitmap.CompressFormat.JPEG, 90, it) }
        return name
    }

    private fun seed() = runBlocking {
        val today = clock.today()
        val trip = repo.createEntry(
            EntryDraft("Kapadokya gezisi", "Balonlar gün doğarken havalandı. Çok erken kalktık ama değdi.", "Gün doğumunda balonlar", today.minusYears(1), Mood.EXCITED),
            false,
        )
        val video = "${UUID.randomUUID()}.mp4".also { File(media.mediaDir, it).writeBytes(ByteArray(2048)) }
        val audio = "${UUID.randomUUID()}.m4a".also { File(media.mediaDir, it).writeBytes(ByteArray(1024)) }
        dao.insertMedia(
            listOf(
                MediaAttachmentEntity(UUID.randomUUID().toString(), trip, jpeg(0xFFE9B982.toInt(), 0xFF7562A8.toInt()), 0, 1),
                MediaAttachmentEntity(UUID.randomUUID().toString(), trip, video, 0, 2, "VIDEO", "video/mp4", 34_000, 2048, jpeg(0xFF7562A8.toInt(), 0xFFB9A8D8.toInt())),
                MediaAttachmentEntity(UUID.randomUUID().toString(), trip, audio, 0, 3, "AUDIO", "audio/mp4", 65_000, 1024),
            ),
        )
        repo.createEntry(EntryDraft("Bugün", "Sakin bir gün.", "", today, Mood.PEACEFUL), false)
        val birthday = events.save(null, EventDraft("Ayşe'nin doğum günü", "", today.minusYears(30), EventCategory.BIRTHDAY, null, Recurrence.YEARLY))
        val trip0 = events.save(null, EventDraft("İlk büyük gezi", "Arkadaşlarla Kapadokya", today.minusYears(1), EventCategory.TRAVEL))
        events.link(trip0, trip)
        events.save(null, EventDraft("Yeni eve taşındık", "", today.minusYears(3).plusDays(20), EventCategory.MOVING, null, Recurrence.YEARLY))
        val now = clock.nowMillis()
        capsuleDao.insert(TimeCapsuleEntity("c-ready", "Bir yıl önceki ben", "Umarım hâlâ sabah yürüyüşlerine devam ediyorsundur.", null, today, now, now, null, null))
        capsuleDao.insert(TimeCapsuleEntity("c-sealed", "Mezuniyet günü için", "Gizli mesaj", null, today.plusMonths(6), now, now, null, null))
        birthday
    }

    @Test fun stage2Screens() {
        seed()
        waitForText("Geçmişte Bugün")
        waitForText("Bir zaman kapsülün açıldı")
        shot("01_home")
        scrollTo("Kapadokya gezisi")
        shot("02_home_on_this_day")

        // Yaşam olayı detayı (bugünkü yıl dönümü kartından).
        node("Ayşe'nin doğum günü").performClick()
        waitForText("Bir sonraki")
        shot("03_event_detail")
        back()

        // Geçmişte Bugün → video/ses/olay içeren kayıt detayı.
        waitForText("Geçmişte Bugün")
        scrollTo("Kapadokya gezisi")
        node("Kapadokya gezisi").performClick()
        compose.waitUntil(8_000) { shadowOf(Looper.getMainLooper()).idle(); compose.onAllNodes(hasContentDescription("Düzenle")).fetchSemanticsNodes().isNotEmpty() }
        shot("04_detail_media")
        scrollTo("İlk büyük gezi")
        shot("05_detail_audio_events")

        // Editör: video şeridi ve sesli not bölümü.
        compose.onAllNodes(hasContentDescription("Düzenle")).onFirst().performClick()
        waitForText("Kapadokya gezisi")
        scrollTo("Ses kaydı")
        shot("06_editor_voice_video")
        compose.onAllNodes(hasContentDescription("Kapat")).onFirst().performClick()
        idle()
        back()

        // Zaman kapsülleri: hazır kapsül bandından liste, mühürlü kapsül, yeni kapsül.
        waitForText("Bir zaman kapsülün açıldı")
        node("Oku").performClick()
        waitForText("Mezuniyet günü için")
        shot("07_capsules")
        node("Mezuniyet günü için").performClick()
        idle()
        shot("08_capsule_sealed")
        back()
        waitForText("Açılmayı bekleyenler")
        // Erişilebilirlik: buton, ekran okuyucunun okuyacağı birleştirilmiş ağaçta etiketiyle bulunmalı.
        compose.onAllNodes(hasContentDescription("Kapsül oluştur")).onFirst().performClick()
        idle()
        shot("09_capsule_new")
        back()
        idle()
        back()

        // Takvim: olay işareti ve seçili günün olay kartı; olay listesi ve editör.
        node("Takvim").performClick()
        waitForText("Ayşe'nin doğum günü")
        shot("10_calendar_event")
        compose.onAllNodes(hasContentDescription("Önemli olaylar")).onFirst().performClick()
        waitForText("Yeni eve taşındık")
        shot("11_events_list")
        compose.onAllNodes(hasContentDescription("Olay ekle")).onFirst().performClick()
        idle()
        shot("12_event_editor")
    }
}
