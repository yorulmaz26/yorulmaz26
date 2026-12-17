package com.magiclumos.kararver.cloud

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import com.magiclumos.kararver.BuildConfig
import com.magiclumos.kararver.R
import com.magiclumos.kararver.ai.AiRepository
import com.magiclumos.kararver.billing.BillingGateway
import com.magiclumos.kararver.billing.PlayBillingGateway
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.sync.SyncEngine
import com.magiclumos.kararver.telemetry.CrashReporter
import com.magiclumos.kararver.telemetry.Telemetry

/**
 * Hesap, senkronizasyon, ödeme, AI ve telemetri bileşenleri. [baseUrl] boşsa (backend yapılandırılmamış)
 * hiçbir ağ isteği yapılmaz ve bu özellikler arayüzde görünmez; uygulama tamamen çevrimdışı çalışır.
 */
class CloudContainer(
    context: Context,
    database: KararVerDatabase,
    store: DataStore<Preferences>,
    baseUrl: String = BuildConfig.API_BASE_URL,
    val googleWebClientId: String = BuildConfig.GOOGLE_WEB_CLIENT_ID,
    val sessions: SessionStore = KeystoreSessionStore(context),
    billingFactory: () -> BillingGateway = { PlayBillingGateway(context) },
    val clock: () -> Long = System::currentTimeMillis,
    versionCode: Int = BuildConfig.VERSION_CODE,
    apiFactory: ((String, SessionStore) -> ApiClient)? = null,
) {
    private val appContext = context.applicationContext
    val prefs = CloudPrefs(store)
    val api: ApiClient? = baseUrl.takeIf { it.isNotBlank() }?.let {
        apiFactory?.invoke(it, sessions) ?: ApiClient(it, sessions, versionCode, clock)
    }
    val account = AccountRepository(api, prefs, sessions, versionCode, clock)
    val sync = SyncEngine(database, api ?: ApiClient("http://localhost.invalid", sessions, versionCode, clock), prefs,
        conflictSuffix = { appContext.getString(R.string.sync_conflict_suffix) }, clock = clock)
    val ai = AiRepository(api)
    val telemetry = Telemetry(api, prefs, versionCode)
    val crashes = CrashReporter(context.filesDir, api, prefs, versionCode)
    val billing: BillingGateway by lazy(billingFactory)

    val enabled: Boolean get() = api != null

    init {
        account.syncEngine = sync
    }
}
