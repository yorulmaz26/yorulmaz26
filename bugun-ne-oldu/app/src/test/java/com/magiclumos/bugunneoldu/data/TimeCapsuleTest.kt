package com.magiclumos.bugunneoldu.data

import android.Manifest
import android.app.Application
import android.app.NotificationManager
import android.content.Context
import android.net.Uri
import androidx.work.ListenableWorker
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.WorkerFactory
import androidx.work.WorkerParameters
import androidx.work.testing.TestListenableWorkerBuilder
import androidx.work.testing.WorkManagerTestInitHelper
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.capsule.CapsuleNotifications
import com.magiclumos.bugunneoldu.capsule.CapsuleScheduler
import com.magiclumos.bugunneoldu.capsule.CapsuleWorker
import com.magiclumos.bugunneoldu.data.repo.CapsuleValidationException
import com.magiclumos.bugunneoldu.data.repo.CapsuleValidationException.Reason
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Saat: 17 Aralık 2026 13:00 (İstanbul). */
@RunWith(RobolectricTestRunner::class)
class TimeCapsuleTest {
    private lateinit var env: TestEnv
    private val repo get() = env.capsules
    private val today = LocalDate.of(2026, 12, 17)
    private val context: Context get() = env.context
    private val notifications get() = shadowOf(context.getSystemService(NotificationManager::class.java)).allNotifications

    @Before fun setUp() {
        WorkManagerTestInitHelper.initializeTestWorkManager(androidx.test.core.app.ApplicationProvider.getApplicationContext())
        env = TestEnv()
        CapsuleNotifications.ensureChannel(context)
    }

    @After fun tearDown() = env.close()

    private fun advanceDays(n: Long) = env.clock.advanceMillis(n * 24 * 60 * 60 * 1000)

    @Test fun openDateMustBeInFuture() = runBlocking {
        assertEquals(Reason.DATE_NOT_IN_FUTURE, assertFailsWith<CapsuleValidationException> { repo.create("t", "m", null, today) }.reason)
        assertEquals(Reason.DATE_NOT_IN_FUTURE, assertFailsWith<CapsuleValidationException> { repo.create("t", "m", null, today.minusDays(3)) }.reason)
        assertEquals(Reason.EMPTY_TITLE, assertFailsWith<CapsuleValidationException> { repo.create(" ", "m", null, today.plusDays(1)) }.reason)
        assertEquals(Reason.EMPTY_MESSAGE, assertFailsWith<CapsuleValidationException> { repo.create("t", "", null, today.plusDays(1)) }.reason)
        repo.create("Yarına", "Merhaba", null, today.plusDays(1))
        assertEquals(1, env.capsuleReschedules, "oluşturulunca bildirim planlanır")
    }

    @Test fun sealedCapsuleHidesContent_untilOpenDay() = runBlocking {
        val photo = Uri.fromFile(env.samplePhoto("kapsul.jpg"))
        val name = repo.importPhoto(photo)
        val id = repo.create("Gelecek ben", "Gizli mektup", name, today.plusDays(2))

        val sealed = repo.observe(id, today).first()!!
        assertFalse(sealed.isOpen)
        assertEquals("", sealed.message, "mühürlüyken metin dışarı verilmez")
        assertNull(sealed.photo)
        assertEquals("Gelecek ben", sealed.title)

        // Bir gün önce hâlâ kapalı; açılış gününde açık.
        assertFalse(repo.observe(id, today.plusDays(1)).first()!!.isOpen)
        val open = repo.observe(id, today.plusDays(2)).first()!!
        assertTrue(open.isOpen)
        assertEquals("Gizli mektup", open.message)
        assertTrue(open.photo!!.exists())
    }

    @Test fun markOpened_onlyAfterOpenDay_andReadyUnreadFlow() = runBlocking {
        val id = repo.create("t", "m", null, today.plusDays(1))
        repo.markOpened(id)
        assertNull(env.db.capsuleDao().get(id)!!.openedAt, "mühürlü kapsül açılmış sayılmaz")
        assertTrue(repo.observeReadyUnread(env.appClock.today()).first().isEmpty())

        advanceDays(1)
        assertEquals(1, repo.observeReadyUnread(env.appClock.today()).first().size)
        repo.markOpened(id)
        assertNotNull(env.db.capsuleDao().get(id)!!.openedAt)
        assertTrue(repo.observeReadyUnread(env.appClock.today()).first().isEmpty())
    }

    @Test fun changeOpenDate_rules() = runBlocking {
        val id = repo.create("t", "m", null, today.plusDays(10))
        repo.changeOpenDate(id, today.plusDays(30))
        assertEquals(today.plusDays(30), env.db.capsuleDao().get(id)!!.openDate)
        assertFailsWith<CapsuleValidationException> { repo.changeOpenDate(id, today) }
        // Açıldıktan sonra tarih değiştirilemez.
        advanceDays(30)
        assertEquals(Reason.ALREADY_OPEN, assertFailsWith<CapsuleValidationException> { repo.changeOpenDate(id, today.plusDays(100)) }.reason)
    }

    @Test fun deleteRemovesPhotoFile() = runBlocking {
        val name = repo.importPhoto(Uri.fromFile(env.samplePhoto("k2.jpg")))
        val id = repo.create("t", "m", name, today.plusDays(1))
        val file = env.media.fileFor(name)
        assertTrue(file.exists())
        repo.delete(id)
        assertFalse(file.exists())
        assertNull(env.db.capsuleDao().get(id))
    }

    @Test fun orphanCleanup_keepsCapsulePhoto() = runBlocking {
        val name = repo.importPhoto(Uri.fromFile(env.samplePhoto("k3.jpg")))
        repo.create("t", "m", name, today.plusDays(1))
        env.clock.advanceMillis(3 * 60 * 60 * 1000L)
        env.repo.cleanOrphanMedia()
        assertTrue(env.media.fileFor(name).exists())
    }

    @Test fun deleteAllData_removesCapsules() = runBlocking {
        repo.create("t", "m", null, today.plusDays(1))
        env.repo.deleteAll()
        assertTrue(env.db.capsuleDao().all().isEmpty())
    }

    // ---- Bildirim ----

    private fun scheduler() = CapsuleScheduler(context, env.appClock, { env.capsules }, CoroutineScope(Dispatchers.Unconfined))

    private fun worker(): CapsuleWorker = TestListenableWorkerBuilder<CapsuleWorker>(context)
        .setWorkerFactory(object : WorkerFactory() {
            override fun createWorker(appContext: Context, workerClassName: String, workerParameters: WorkerParameters): ListenableWorker =
                CapsuleWorker(appContext, workerParameters, env.capsules, scheduler())
        })
        .build()

    private fun pending() = WorkManager.getInstance(context).getWorkInfosForUniqueWork(CapsuleScheduler.WORK_NAME).get()
        .filter { it.state == WorkInfo.State.ENQUEUED }

    @Test fun schedulerTargetsNineAmLocalOnOpenDay() {
        // Şimdi 17 Aralık 13:00 → 18 Aralık 09:00 = 20 saat.
        assertEquals(20L * 60 * 60 * 1000, scheduler().delayUntil(today.plusDays(1)))
        // Geçmişte kalmış açılış hemen çalışır.
        assertEquals(0L, scheduler().delayUntil(today))
    }

    @Test fun worker_notifiesOnceForDueCapsules_andSchedulesNext() = runBlocking {
        shadowOf(context as Application).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        val a = repo.create("A", "m", null, today.plusDays(1))
        repo.create("B", "m", null, today.plusDays(1))
        repo.create("C", "m", null, today.plusDays(40))

        assertEquals(ListenableWorker.Result.success(), worker().doWork())
        assertTrue(notifications.isEmpty(), "gün gelmeden bildirim yok")

        advanceDays(1)
        worker().doWork()
        assertEquals(1, notifications.size, "aynı gün açılan kapsüller için tek bildirim")
        assertEquals("Geçmişten sana 2 mektup var.", notifications.single().extras.getString("android.text"))
        assertNotNull(env.db.capsuleDao().get(a)!!.notifiedAt)
        assertEquals(1, pending().size, "sıradaki kapsül (C) planlanır")

        worker().doWork()
        assertEquals(1, notifications.size, "aynı kapsül için ikinci kez bildirim gönderilmez")
    }

    @Test fun worker_withoutNotificationPermission_stillOpensCapsuleInApp() = runBlocking {
        shadowOf(context as Application).denyPermissions(Manifest.permission.POST_NOTIFICATIONS)
        repo.create("A", "m", null, today.plusDays(1))
        advanceDays(1)
        worker().doWork()
        assertTrue(notifications.isEmpty())
        assertEquals(1, repo.observeReadyUnread(env.appClock.today()).first().size, "ana sayfa kartı görünür")
    }
}
