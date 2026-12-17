package com.magiclumos.kararver.cloud

import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.datastore.preferences.core.stringPreferencesKey
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import java.util.UUID

/** Hesap/bulut/onay durumu. Varsayılanlar gizlilik dostudur: hiçbir onay verilmemiştir. */
data class CloudState(
    val userId: String? = null,
    val cloudSyncConsent: Boolean = false,
    val aiConsent: Boolean = false,
    val analyticsConsent: Boolean = false,
    val entitlement: EntitlementDto = EntitlementDto(),
    val entitlementCheckedAt: Long = 0,
    val lastSyncAt: Long = 0,
    val lastSyncConflicts: Int = 0,
    val lastSyncError: String? = null,
    val config: RemoteConfig? = null,
) {
    val signedIn get() = userId != null
}

class CloudPrefs(private val store: DataStore<Preferences>) {
    private object K {
        val userId = stringPreferencesKey("user_id")
        val syncUserId = stringPreferencesKey("sync_user_id")
        val cloudSync = booleanPreferencesKey("consent_cloud_sync")
        val ai = booleanPreferencesKey("consent_ai")
        val analytics = booleanPreferencesKey("consent_analytics")
        val installId = stringPreferencesKey("install_id")
        val entPremium = booleanPreferencesKey("ent_premium")
        val entState = stringPreferencesKey("ent_state")
        val entExpires = longPreferencesKey("ent_expires")
        val entFeatures = stringPreferencesKey("ent_features")
        val entProduct = stringPreferencesKey("ent_product")
        val entRenew = booleanPreferencesKey("ent_renew")
        val entChecked = longPreferencesKey("ent_checked")
        val cursor = stringPreferencesKey("sync_cursor")
        val lastSync = longPreferencesKey("last_sync")
        val lastConflicts = intPreferencesKey("last_conflicts")
        val lastError = stringPreferencesKey("last_sync_error")
        val cfgMin = intPreferencesKey("cfg_min")
        val cfgLatest = intPreferencesKey("cfg_latest")
        val cfgPolicy = stringPreferencesKey("cfg_policy")
        val cfgSync = booleanPreferencesKey("cfg_sync")
        val cfgAi = booleanPreferencesKey("cfg_ai")
        val cfgBilling = booleanPreferencesKey("cfg_billing")
    }

    val state: Flow<CloudState> = store.data.map { p ->
        CloudState(
            userId = p[K.userId],
            cloudSyncConsent = p[K.cloudSync] ?: false,
            aiConsent = p[K.ai] ?: false,
            analyticsConsent = p[K.analytics] ?: false,
            entitlement = EntitlementDto(
                premium = p[K.entPremium] ?: false,
                state = p[K.entState] ?: "none",
                productId = p[K.entProduct],
                expiresAt = p[K.entExpires],
                autoRenewing = p[K.entRenew] ?: false,
                features = p[K.entFeatures]?.split(',')?.filter { it.isNotBlank() }.orEmpty(),
            ),
            entitlementCheckedAt = p[K.entChecked] ?: 0,
            lastSyncAt = p[K.lastSync] ?: 0,
            lastSyncConflicts = p[K.lastConflicts] ?: 0,
            lastSyncError = p[K.lastError],
            config = p[K.cfgPolicy]?.let {
                RemoteConfig(p[K.cfgMin] ?: 0, p[K.cfgLatest] ?: 0, it,
                    RemoteConfig.Flags(p[K.cfgSync] ?: false, p[K.cfgAi] ?: false, p[K.cfgBilling] ?: false))
            },
        )
    }

    suspend fun current() = state.first()

    suspend fun setUser(id: String?) = store.edit { if (id == null) it.remove(K.userId) else it[K.userId] = id }
    suspend fun syncUserId(): String? = store.data.first()[K.syncUserId]
    suspend fun setSyncUserId(id: String?) = store.edit { if (id == null) it.remove(K.syncUserId) else it[K.syncUserId] = id }

    suspend fun setConsents(cloudSync: Boolean? = null, ai: Boolean? = null, analytics: Boolean? = null) = store.edit { p ->
        cloudSync?.let { p[K.cloudSync] = it }
        ai?.let { p[K.ai] = it }
        analytics?.let {
            p[K.analytics] = it
            // Onay geri alınınca kurulum kimliği atılır; yeniden onayda yeni, ilişkilendirilemez bir kimlik üretilir.
            if (!it) p.remove(K.installId)
        }
    }

    suspend fun installId(): String {
        store.data.first()[K.installId]?.let { return it }
        val id = UUID.randomUUID().toString()
        store.edit { it[K.installId] = id }
        return id
    }

    suspend fun setEntitlement(e: EntitlementDto, now: Long) = store.edit { p ->
        p[K.entPremium] = e.premium
        p[K.entState] = e.state
        p[K.entRenew] = e.autoRenewing
        p[K.entFeatures] = e.features.joinToString(",")
        p[K.entChecked] = now
        if (e.expiresAt != null) p[K.entExpires] = e.expiresAt else p.remove(K.entExpires)
        if (e.productId != null) p[K.entProduct] = e.productId else p.remove(K.entProduct)
    }

    suspend fun cursor(): String? = store.data.first()[K.cursor]
    suspend fun setCursor(c: String?) = store.edit { if (c == null) it.remove(K.cursor) else it[K.cursor] = c }

    suspend fun setSyncResult(at: Long, conflicts: Int, error: String?) = store.edit { p ->
        if (error == null) {
            p[K.lastSync] = at
            p[K.lastConflicts] = conflicts
            p.remove(K.lastError)
        } else {
            p[K.lastError] = error
        }
    }

    suspend fun setConfig(c: RemoteConfig) = store.edit { p ->
        p[K.cfgMin] = c.minSupportedVersionCode
        p[K.cfgLatest] = c.latestVersionCode
        p[K.cfgPolicy] = c.policyVersion
        p[K.cfgSync] = c.flags.cloudSync
        p[K.cfgAi] = c.flags.ai
        p[K.cfgBilling] = c.flags.billing
    }

    /** Hesap silindiğinde/oturum kapatıldığında hesapla ilgili her şeyi temizler (analitik onayı cihaz ayarıdır, kalır). */
    suspend fun clearAccount() = store.edit { p ->
        listOf(K.userId, K.cloudSync, K.ai, K.entPremium, K.entState, K.entExpires, K.entFeatures, K.entProduct,
            K.entRenew, K.entChecked, K.cursor, K.lastSync, K.lastConflicts, K.lastError).forEach { p.remove(it) }
    }
}
