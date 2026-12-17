package com.magiclumos.bugunneoldu

import android.Manifest
import android.app.Application
import android.app.NotificationManager
import android.content.Context
import androidx.test.core.app.ApplicationProvider
import androidx.work.ListenableWorker
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.WorkerFactory
import androidx.work.WorkerParameters
import androidx.work.testing.TestListenableWorkerBuilder
import androidx.work.testing.WorkManagerTestInitHelper
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import com.magiclumos.bugunneoldu.reminder.ReminderNotifications
import com.magiclumos.bugunneoldu.reminder.ReminderScheduler
import com.magiclumos.bugunneoldu.reminder.ReminderWorker
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

@RunWith(RobolectricTestRunner::class)
class ReminderWorkerTest {
    private val context: Context = ApplicationProvider.getApplicationContext()
    private lateinit var env: TestEnv
    private val settings = SettingsRepository(context)
    private lateinit var scheduler: ReminderScheduler
    private val notifications get() = shadowOf(context.getSystemService(NotificationManager::class.java)).allNotifications

    @Before fun setUp() {
        WorkManagerTestInitHelper.initializeTestWorkManager(context)
        env = TestEnv()
        scheduler = ReminderScheduler(context, env.appClock)
        ReminderNotifications.ensureChannel(context)
        runBlocking { settings.setReminder(true, 21, 0) }
    }

    @After fun tearDown() {
        env.close()
        runBlocking { settings.setReminder(false, 21, 0) }
    }

    private fun worker(): ReminderWorker = TestListenableWorkerBuilder<ReminderWorker>(context)
        .setWorkerFactory(object : WorkerFactory() {
            override fun createWorker(appContext: Context, workerClassName: String, workerParameters: WorkerParameters): ListenableWorker =
                ReminderWorker(appContext, workerParameters, settings, env.repo, scheduler, env.appClock)
        })
        .build()

    private fun pendingReminders() =
        WorkManager.getInstance(context).getWorkInfosForUniqueWork(ReminderScheduler.WORK_NAME).get()
            .filter { it.state == WorkInfo.State.ENQUEUED }

    @Test fun showsNotificationWhenNothingWrittenTodayAndReschedules() = runBlocking {
        shadowOf(context as Application).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        val result = worker().doWork()
        assertEquals(ListenableWorker.Result.success(), result)
        assertEquals(1, notifications.size)
        assertEquals(
            "Bugün senin için nasıldı? Güzel bir anını kaydetmeyi unutma.",
            notifications.single().extras.getString("android.text"),
        )
        assertEquals(1, pendingReminders().size, "bir sonraki gün planlanmalı")
    }

    @Test fun skipsWhenAlreadyWroteToday() = runBlocking {
        shadowOf(context as Application).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        env.repo.createEntry(EntryDraft("bugün", "", "", env.appClock.today(), null), false)
        worker().doWork()
        assertTrue(notifications.isEmpty())
        assertEquals(1, pendingReminders().size)
    }

    @Test fun permissionDeniedDoesNotCrashAndKeepsSchedule() = runBlocking {
        shadowOf(context as Application).denyPermissions(Manifest.permission.POST_NOTIFICATIONS)
        assertEquals(ListenableWorker.Result.success(), worker().doWork())
        assertTrue(notifications.isEmpty())
        assertEquals(1, pendingReminders().size)
    }

    @Test fun disabledReminderDoesNothing() = runBlocking {
        settings.setReminder(false, 21, 0)
        shadowOf(context as Application).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        worker().doWork()
        assertTrue(notifications.isEmpty())
        assertTrue(pendingReminders().isEmpty())
    }

    @Test fun cancelRemovesScheduledWork() {
        scheduler.schedule(21, 0)
        assertEquals(1, pendingReminders().size)
        scheduler.cancel()
        assertTrue(pendingReminders().isEmpty())
    }
}
