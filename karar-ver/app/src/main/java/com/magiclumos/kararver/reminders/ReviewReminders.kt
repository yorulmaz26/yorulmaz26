package com.magiclumos.kararver.reminders

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import com.magiclumos.kararver.MainActivity
import com.magiclumos.kararver.R
import com.magiclumos.kararver.appContainer
import java.util.concurrent.TimeUnit

/** “Bu karar nasıl sonuçlandı?” hatırlatmalarını planlar. */
interface ReviewReminders {
    fun schedule(decisionId: Long, atMillis: Long)
    fun cancel(decisionId: Long)
    fun cancelAll()
}

/**
 * WorkManager tabanlı uygulama. İşler WorkManager'ın kendi veritabanında saklanır ve cihaz yeniden
 * başlatıldığında otomatik olarak yeniden planlanır. Hatırlatma zamanı ayrıca kararın `reviewAt`
 * alanında tutulur; bildirim izni olmasa bile uygulama içinde “Değerlendirme bekleyenler” listesinde görünür.
 */
class WorkManagerReviewReminders(
    private val context: Context,
    private val clock: () -> Long = System::currentTimeMillis,
) : ReviewReminders {
    private val wm get() = WorkManager.getInstance(context)

    override fun schedule(decisionId: Long, atMillis: Long) {
        val delay = (atMillis - clock()).coerceAtLeast(0)
        val request = OneTimeWorkRequestBuilder<ReviewReminderWorker>()
            .setInitialDelay(delay, TimeUnit.MILLISECONDS)
            .setInputData(workDataOf(KEY_ID to decisionId))
            .addTag(TAG)
            .build()
        wm.enqueueUniqueWork(name(decisionId), ExistingWorkPolicy.REPLACE, request)
    }

    override fun cancel(decisionId: Long) {
        wm.cancelUniqueWork(name(decisionId))
    }

    override fun cancelAll() {
        wm.cancelAllWorkByTag(TAG)
    }

    companion object {
        const val TAG = "review-reminder"
        const val KEY_ID = "decision_id"
        fun name(id: Long) = "review-$id"
    }
}

class ReviewReminderWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        val id = inputData.getLong(WorkManagerReviewReminders.KEY_ID, -1)
        val decision = applicationContext.appContainer.decisions.getDecision(id) ?: return Result.success()
        // Hatırlatma kaldırıldıysa veya değiştirildiyse bildirim gösterilmez.
        if (decision.reviewAt == null || decision.reviewAt > System.currentTimeMillis() + 60_000) return Result.success()
        ReviewNotifications.show(applicationContext, id, decision.title)
        return Result.success()
    }
}

object ReviewNotifications {
    const val CHANNEL_ID = "decision_review"
    const val EXTRA_DECISION_ID = "open_decision_id"

    fun createChannel(context: Context) {
        val channel = NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.notif_channel_name),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply { description = context.getString(R.string.notif_channel_desc) }
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    /** İzin verilmemiş veya bildirimler kapalıysa false; uygulama çökmez. */
    fun canNotify(context: Context): Boolean {
        val granted = Build.VERSION.SDK_INT < 33 ||
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        return granted && NotificationManagerCompat.from(context).areNotificationsEnabled()
    }

    fun show(context: Context, decisionId: Long, title: String): Boolean {
        if (!canNotify(context)) return false
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_DECISION_ID, decisionId)
        val pending = PendingIntent.getActivity(
            context, decisionId.toInt(), intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        // Kilit ekranında karar başlığı gizlenir (yalnızca genel metin gösterilir).
        val publicVersion = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(R.string.notif_review_title))
            .build()
        val n = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(R.string.notif_review_title))
            .setContentText(context.getString(R.string.notif_review_body, title))
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(publicVersion)
            .setContentIntent(pending)
            .setAutoCancel(true)
            .build()
        return try {
            NotificationManagerCompat.from(context).notify(decisionId.toInt(), n)
            true
        } catch (_: SecurityException) {
            // İzin, kontrol ile gönderim arasında geri alınmış olabilir.
            false
        }
    }
}

/** Testler ve önizleme için bellek içi uygulama. */
class InMemoryReviewReminders : ReviewReminders {
    val scheduled = mutableMapOf<Long, Long>()
    override fun schedule(decisionId: Long, atMillis: Long) { scheduled[decisionId] = atMillis }
    override fun cancel(decisionId: Long) { scheduled.remove(decisionId) }
    override fun cancelAll() { scheduled.clear() }
}
