package com.magiclumos.bugunneoldu.data.cloud

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.datastore.preferences.core.stringSetPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map

/**
 * Bulut, AI ve telemetri onayları. Hepsi varsayılan olarak KAPALI; her biri ayrı ayrı ve geri alınabilir.
 * Onay anı saklanır (gerektiğinde gösterilebilsin diye).
 */
data class CloudPrefsState(
    val cloudEnabled: Boolean = false,
    val cloudConsentAt: Long? = null,
    val aiConsentVersion: Int = 0,
    /** AI'a gönderilmesine izin verilen veri türleri: TEXT, TITLE, MOOD. */
    val aiDataTypes: Set<String> = emptySet(),
    val analyticsEnabled: Boolean = false,
    val crashReportsEnabled: Boolean = false,
    /**
     * Sunucunun son doğruladığı Premium bitiş anı (çevrimdışıyken yalnızca görünüm özellikleri için kullanılır).
     * Bulut ve AI gibi sunucu tarafı özellikler bu değere değil, her istekte sunucudaki yetkiye bakar.
     */
    val premiumUntil: Long? = null,
)

private val Context.cloudStore: DataStore<Preferences> by preferencesDataStore(name = "cloud_prefs")

@Singleton
class CloudPrefs @Inject constructor(@ApplicationContext context: Context) {
    private val store = context.cloudStore

    private object K {
        val cloudEnabled = booleanPreferencesKey("cloud_enabled")
        val cloudConsentAt = longPreferencesKey("cloud_consent_at")
        val aiConsentVersion = intPreferencesKey("ai_consent_version")
        val aiDataTypes = stringSetPreferencesKey("ai_data_types")
        val analytics = booleanPreferencesKey("analytics_enabled")
        val crash = booleanPreferencesKey("crash_reports_enabled")
        val premiumUntil = longPreferencesKey("premium_until")
    }

    val state: Flow<CloudPrefsState> = store.data.map { p ->
        CloudPrefsState(
            cloudEnabled = p[K.cloudEnabled] ?: false,
            cloudConsentAt = p[K.cloudConsentAt],
            aiConsentVersion = p[K.aiConsentVersion] ?: 0,
            aiDataTypes = p[K.aiDataTypes] ?: emptySet(),
            analyticsEnabled = p[K.analytics] ?: false,
            crashReportsEnabled = p[K.crash] ?: false,
            premiumUntil = p[K.premiumUntil],
        )
    }

    suspend fun current() = state.first()

    suspend fun setCloudEnabled(enabled: Boolean, now: Long) = store.edit {
        it[K.cloudEnabled] = enabled
        if (enabled) it[K.cloudConsentAt] = now else it.remove(K.cloudConsentAt)
    }

    suspend fun setAiConsent(version: Int, dataTypes: Set<String>) = store.edit {
        it[K.aiConsentVersion] = version
        it[K.aiDataTypes] = dataTypes
    }

    suspend fun revokeAiConsent() = store.edit {
        it[K.aiConsentVersion] = 0
        it[K.aiDataTypes] = emptySet()
    }

    suspend fun setTelemetry(analytics: Boolean, crashReports: Boolean) = store.edit {
        it[K.analytics] = analytics
        it[K.crash] = crashReports
    }

    suspend fun setPremiumUntil(until: Long?) = store.edit {
        if (until == null) it.remove(K.premiumUntil) else it[K.premiumUntil] = until
    }

    suspend fun clear() = store.edit { it.clear() }
}
