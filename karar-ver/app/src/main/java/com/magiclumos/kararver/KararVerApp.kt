package com.magiclumos.kararver

import android.app.Application
import android.content.Context
import com.magiclumos.kararver.cloud.AccountRepository
import com.magiclumos.kararver.cloud.Features
import com.magiclumos.kararver.reminders.ReviewNotifications
import com.magiclumos.kararver.sync.SyncWorker
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

class KararVerApp : Application() {
    lateinit var container: AppContainer
        private set
    private val appScope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    override fun onCreate() {
        super.onCreate()
        container = AppContainer(this)
        ReviewNotifications.createChannel(this)
        val cloud = container.cloud
        cloud.crashes.install()
        if (cloud.enabled) {
            // Açılışta: uzak yapılandırma (özellik bayrakları, sürüm uyumluluğu), bekleyen çökme özeti, onaylıysa analitik.
            appScope.launch {
                cloud.account.refreshConfig()
                cloud.crashes.flush()
                cloud.telemetry.track("app_open")
                cloud.telemetry.flush()
                val st = cloud.prefs.current()
                if (st.signedIn) runCatching { cloud.account.refreshMe() }
                val s = cloud.prefs.current()
                SyncWorker.schedule(
                    this@KararVerApp,
                    s.cloudSyncConsent && AccountRepository.hasFeature(s, Features.ADVANCED_SYNC, System.currentTimeMillis()),
                )
            }
        }
    }
}

val Context.appContainer: AppContainer
    get() = (applicationContext as KararVerApp).container
