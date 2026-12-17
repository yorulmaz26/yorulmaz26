package com.magiclumos.bugunneoldu.data.telemetry

import android.content.Context
import android.os.Bundle
import com.google.firebase.analytics.FirebaseAnalytics
import com.google.firebase.crashlytics.FirebaseCrashlytics
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.data.cloud.CloudPrefs
import com.magiclumos.bugunneoldu.data.cloud.CloudServices
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.launch

/**
 * Gönderilebilecek olayların TAMAMI. Parametreler yalnızca sabit değerler/boolean'dır; serbest metin,
 * günlük içeriği, başlık, tarih, kimlik veya konum hiçbir zaman olaya giremez.
 */
sealed class TelemetryEvent(val name: String, val params: Map<String, String> = emptyMap()) {
    data object CloudEnabled : TelemetryEvent("cloud_enabled")
    data object PremiumPurchased : TelemetryEvent("premium_purchased")
    data class AiUsed(val task: String) : TelemetryEvent("ai_used", mapOf("task" to task))
    data object BackupExported : TelemetryEvent("backup_exported")
    data class ThemeChanged(val theme: String) : TelemetryEvent("theme_changed", mapOf("theme" to theme))

    companion object {
        /** Parametre değerleri yalnızca bu kümelerden olabilir (veri en aza indirme). */
        val ALLOWED_VALUES: Map<String, Set<String>> = mapOf(
            "task" to setOf("SUMMARY", "YEAR_SUMMARY", "SEARCH", "TITLES", "SPELLING"),
            "theme" to setOf("classic", "ocean", "forest", "sunset", "rose"),
        )

        /** İzin listesinde olmayan parametreleri atar. */
        fun sanitize(params: Map<String, String>): Map<String, String> =
            params.filter { (k, v) -> ALLOWED_VALUES[k]?.contains(v) == true }
    }
}

/** Telemetri arka ucu; testlerde sahtesi kullanılır. */
interface TelemetryBackend {
    fun apply(analytics: Boolean, crashReports: Boolean)
    fun log(name: String, params: Map<String, String>)
}

/** Firebase Analytics + Crashlytics. Firebase yapılandırılmamışsa hiçbir şey yapmaz. */
class FirebaseTelemetryBackend @Inject constructor(
    @ApplicationContext private val context: Context,
    private val services: CloudServices,
) : TelemetryBackend {
    override fun apply(analytics: Boolean, crashReports: Boolean) {
        if (!services.configured) return
        val fa = FirebaseAnalytics.getInstance(context)
        fa.setAnalyticsCollectionEnabled(analytics)
        if (!analytics) fa.resetAnalyticsData()
        val cr = FirebaseCrashlytics.getInstance()
        cr.isCrashlyticsCollectionEnabled = crashReports
        // Kapatıldıysa cihazda bekleyen raporlar da silinir. Kullanıcı kimliği/özel anahtar hiç ayarlanmaz;
        // raporlar yalnızca yığın izi ve cihaz/sürüm bilgisi içerir.
        if (!crashReports) cr.deleteUnsentReports()
    }

    override fun log(name: String, params: Map<String, String>) {
        if (!services.configured) return
        FirebaseAnalytics.getInstance(context).logEvent(name, Bundle().apply { params.forEach { (k, v) -> putString(k, v) } })
    }
}

/** İsteğe bağlı (opt-in) telemetri: iki ayar da varsayılan KAPALI ve ayrı ayrı yönetilir. */
@Singleton
class Telemetry @Inject constructor(
    private val prefs: CloudPrefs,
    private val backend: TelemetryBackend,
    @ApplicationScope private val scope: CoroutineScope,
) {
    @Volatile private var analyticsOn = false

    fun start() {
        scope.launch {
            prefs.state.map { it.analyticsEnabled to it.crashReportsEnabled }.distinctUntilChanged().collect { (a, c) ->
                analyticsOn = a
                runCatching { backend.apply(a, c) }
            }
        }
    }

    suspend fun setPreferences(analytics: Boolean, crashReports: Boolean) {
        prefs.setTelemetry(analytics, crashReports)
        analyticsOn = analytics
        runCatching { backend.apply(analytics, crashReports) }
    }

    fun event(e: TelemetryEvent) {
        if (!analyticsOn) return
        runCatching { backend.log(e.name, TelemetryEvent.sanitize(e.params)) }
    }
}
