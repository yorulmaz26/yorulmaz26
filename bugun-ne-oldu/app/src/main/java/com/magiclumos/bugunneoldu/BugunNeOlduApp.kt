package com.magiclumos.bugunneoldu

import android.app.Application
import androidx.hilt.work.HiltWorkerFactory
import androidx.work.Configuration
import com.magiclumos.bugunneoldu.capsule.CapsuleNotifications
import com.magiclumos.bugunneoldu.capsule.CapsuleScheduler
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import com.magiclumos.bugunneoldu.reminder.ReminderNotifications
import com.magiclumos.bugunneoldu.reminder.ReminderScheduler
import com.magiclumos.bugunneoldu.security.AppLockManager
import dagger.hilt.android.HiltAndroidApp
import javax.inject.Inject
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

@HiltAndroidApp
class BugunNeOlduApp : Application(), Configuration.Provider {

    @Inject lateinit var workerFactory: HiltWorkerFactory
    @Inject lateinit var lockManager: AppLockManager
    @Inject lateinit var settings: SettingsRepository
    @Inject lateinit var scheduler: ReminderScheduler
    @Inject lateinit var journal: JournalRepository
    @Inject lateinit var capsuleScheduler: CapsuleScheduler
    @Inject @ApplicationScope lateinit var appScope: CoroutineScope
    @Inject lateinit var telemetry: com.magiclumos.bugunneoldu.data.telemetry.Telemetry

    override val workManagerConfiguration: Configuration
        get() = Configuration.Builder().setWorkerFactory(workerFactory).build()

    override fun onCreate() {
        super.onCreate()
        ReminderNotifications.ensureChannel(this)
        CapsuleNotifications.ensureChannel(this)
        lockManager.start()
        telemetry.start()
        appScope.launch {
            // Hatırlatma her açılışta yeniden hesaplanır (saat dilimi/yaz saati değişikliklerine karşı).
            val s = settings.current()
            if (s.reminderEnabled) scheduler.schedule(s.reminderHour, s.reminderMinute)
            runCatching { journal.cleanOrphanMedia() }
            // Kapsül bildirimi her açılışta yeniden planlanır (tarih/saat dilimi değişmiş olabilir).
            runCatching { capsuleScheduler.scheduleNext(fromWorker = false) }
        }
    }
}
