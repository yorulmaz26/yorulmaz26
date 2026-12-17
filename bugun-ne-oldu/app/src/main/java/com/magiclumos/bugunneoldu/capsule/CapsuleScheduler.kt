package com.magiclumos.bugunneoldu.capsule

import android.content.Context
import androidx.hilt.work.HiltWorker
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.repo.CapsuleRepository
import com.magiclumos.bugunneoldu.data.repo.CapsuleScheduleHook
import dagger.Lazy
import dagger.assisted.Assisted
import dagger.assisted.AssistedInject
import dagger.hilt.android.qualifiers.ApplicationContext
import java.time.Duration
import java.time.LocalDate
import java.time.LocalTime
import java.util.concurrent.TimeUnit
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

/**
 * Kapsül açılış bildirimi: bekleyen en yakın açılış gününün saat 09:00'una (yerel) tek seferlik iş planlanır.
 * Çalışınca günü gelen kapsüller için TEK bildirim gösterilir ve sonraki kapsül planlanır.
 * WorkManager tam dakikada çalışmayı garanti etmez (Doze/pil optimizasyonu); bildirim gecikebilir.
 * Bildirim izni yoksa kapsül yine açılır ve ana sayfada uygulama içi kart olarak görünür.
 */
@Singleton
class CapsuleScheduler @Inject constructor(
    @ApplicationContext private val context: Context,
    private val clock: AppClock,
    private val repository: Lazy<CapsuleRepository>,
    @ApplicationScope private val appScope: CoroutineScope,
) : CapsuleScheduleHook {

    override fun reschedule() {
        appScope.launch { runCatching { scheduleNext(fromWorker = false) } }
    }

    suspend fun scheduleNext(fromWorker: Boolean) {
        val wm = WorkManager.getInstance(context)
        val next = repository.get().nextPendingOpenDate()
        if (next == null) {
            if (!fromWorker) wm.cancelUniqueWork(WORK_NAME)
            return
        }
        val delay = delayUntil(next)
        val request = OneTimeWorkRequestBuilder<CapsuleWorker>()
            .setInitialDelay(delay, TimeUnit.MILLISECONDS)
            .build()
        wm.enqueueUniqueWork(
            WORK_NAME,
            if (fromWorker) ExistingWorkPolicy.APPEND_OR_REPLACE else ExistingWorkPolicy.REPLACE,
            request,
        )
    }

    /** Açılış gününün 09:00'una kalan süre; geçmişse 0 (hemen). */
    fun delayUntil(openDate: LocalDate): Long {
        val target = openDate.atTime(NOTIFY_AT).atZone(clock.zone())
        return Duration.between(clock.now(), target).toMillis().coerceAtLeast(0)
    }

    companion object {
        const val WORK_NAME = "time_capsule_open"
        val NOTIFY_AT: LocalTime = LocalTime.of(9, 0)
    }
}

@HiltWorker
class CapsuleWorker @AssistedInject constructor(
    @Assisted context: Context,
    @Assisted params: WorkerParameters,
    private val repository: CapsuleRepository,
    private val scheduler: CapsuleScheduler,
) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        val due = repository.dueForNotification()
        if (due.isNotEmpty()) {
            CapsuleNotifications.show(applicationContext, due.size)
            // Bildirim izni olmasa da işaretlenir: kapsül uygulama içinde zaten "açıldı" olarak görünür.
            repository.markNotified(due.map { it.id })
        }
        scheduler.scheduleNext(fromWorker = true)
        return Result.success()
    }
}
