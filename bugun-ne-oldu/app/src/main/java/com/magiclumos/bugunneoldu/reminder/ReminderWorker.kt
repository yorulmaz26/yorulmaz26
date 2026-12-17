package com.magiclumos.bugunneoldu.reminder

import android.content.Context
import androidx.hilt.work.HiltWorker
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import dagger.assisted.Assisted
import dagger.assisted.AssistedInject

@HiltWorker
class ReminderWorker @AssistedInject constructor(
    @Assisted context: Context,
    @Assisted params: WorkerParameters,
    private val settings: SettingsRepository,
    private val journal: JournalRepository,
    private val scheduler: ReminderScheduler,
    private val clock: AppClock,
) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        val s = settings.current()
        if (!s.reminderEnabled) return Result.success()
        // Bugün zaten kayıt yazıldıysa rahatsız etme.
        if (journal.countForDay(clock.today()) == 0) {
            ReminderNotifications.show(applicationContext)
        }
        scheduler.schedule(s.reminderHour, s.reminderMinute, fromWorker = true)
        return Result.success()
    }
}
