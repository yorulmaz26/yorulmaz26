package com.magiclumos.bugunneoldu.reminder

import android.content.Context
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.core.time.ReminderTime
import dagger.hilt.android.qualifiers.ApplicationContext
import java.time.LocalTime
import java.util.concurrent.TimeUnit
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Günlük hatırlatma WorkManager ile planlanır: her çalışma bir sonrakini yeni bir gecikmeyle planlar.
 * Sabit 24 saatlik periyot yerine her seferinde yerel saate göre hesaplandığı için yaz/kış saati ve
 * saat dilimi değişikliklerinde kayma birikmez. WorkManager tam dakikada çalışmayı garanti etmez;
 * Android pil optimizasyonu nedeniyle birkaç dakika gecikebilir (arayüzde de böyle anlatılır).
 */
@Singleton
class ReminderScheduler @Inject constructor(
    @ApplicationContext private val context: Context,
    private val clock: AppClock,
) {
    /**
     * [fromWorker]: çalışmakta olan hatırlatma işinin içinden çağrıldığında REPLACE çalışan işi iptal ederdi;
     * bu yüzden yeni iş mevcut işin arkasına eklenir (APPEND_OR_REPLACE).
     */
    fun schedule(hour: Int, minute: Int, fromWorker: Boolean = false) {
        val delay = ReminderTime.delayUntilNext(clock.now(), LocalTime.of(hour, minute))
        val request = OneTimeWorkRequestBuilder<ReminderWorker>()
            .setInitialDelay(delay, TimeUnit.MILLISECONDS)
            .addTag(WORK_NAME)
            .build()
        WorkManager.getInstance(context).enqueueUniqueWork(
            WORK_NAME,
            if (fromWorker) ExistingWorkPolicy.APPEND_OR_REPLACE else ExistingWorkPolicy.REPLACE,
            request,
        )
    }

    fun cancel() {
        WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
    }

    companion object {
        const val WORK_NAME = "daily_reminder"
    }
}
