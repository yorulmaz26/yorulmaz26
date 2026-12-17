package com.magiclumos.kararver.cloud

import com.magiclumos.kararver.sync.SyncEngine
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonObject

/** Premium özellik anahtarları (sunucudaki yetki matrisiyle aynı). */
object Features {
    const val UNLIMITED_TEMPLATES = "unlimited_templates"
    const val ADVANCED_EXPORT = "advanced_export"
    const val EXTRA_THEMES = "extra_themes"
    const val ADVANCED_SYNC = "advanced_sync"
    const val AI_ASSIST = "ai_assist"

    /** Ücretsiz kullanıcının oluşturabileceği kendi şablon sayısı (mevcut şablonlar hiçbir zaman silinmez/kilitlenmez). */
    const val FREE_TEMPLATE_LIMIT = 10
}

/**
 * İsteğe bağlı hesap: oturum, onaylar, yetki, uzak yapılandırma, hesap silme ve dışa aktarma.
 * Misafir kullanım bu sınıfa hiç dokunmadan tamamen çalışır.
 */
class AccountRepository(
    private val api: ApiClient?,
    private val prefs: CloudPrefs,
    private val sessions: SessionStore,
    private val versionCode: Int,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    lateinit var syncEngine: SyncEngine

    val available: Boolean get() = api != null
    val state = prefs.state

    init {
        api?.onSessionEnded = { prefs.clearAccount() }
    }

    private fun requireApi() = api ?: throw ApiException("not_configured", 0)

    suspend fun refreshConfig(): RemoteConfig? {
        val a = api ?: return null
        return runCatching { a.get("/v1/config?versionCode=$versionCode", RemoteConfig.serializer(), auth = false) }
            .getOrNull()?.also { prefs.setConfig(it) }
    }

    suspend fun signInWithGoogle(idToken: String) {
        val a = requireApi()
        val dto = a.post("/v1/auth/google", GoogleSignInRequest(idToken), GoogleSignInRequest.serializer(), SessionDto.serializer(), auth = false)
        a.storeSession(dto)
        prefs.setUser(dto.user.id)
        refreshMe()
    }

    /** Sunucudaki onayları ve yetkiyi yerel önbelleğe alır. */
    suspend fun refreshMe() {
        val me = requireApi().get("/v1/me", MeDto.serializer())
        prefs.setUser(me.id)
        prefs.setConsents(cloudSync = me.consents.cloudSync, ai = me.consents.ai)
        prefs.setEntitlement(me.entitlement, clock())
    }

    suspend fun setCloudSyncConsent(enabled: Boolean, policyVersion: String) {
        val res = requireApi().put("/v1/me/consents", ConsentsUpdate(cloudSync = enabled, policyVersion = policyVersion), ConsentsUpdate.serializer(), ConsentsDto.serializer())
        prefs.setConsents(cloudSync = res.cloudSync)
        // Onay geri alınınca sunucu tüm senkron verisini siler; yerel kayıtlar korunur, meta veri sıfırlanır.
        if (!res.cloudSync) syncEngine.resetLocalSyncState()
    }

    suspend fun setAiConsent(enabled: Boolean, policyVersion: String) {
        val res = requireApi().put("/v1/me/consents", ConsentsUpdate(ai = enabled, policyVersion = policyVersion), ConsentsUpdate.serializer(), ConsentsDto.serializer())
        prefs.setConsents(ai = res.ai)
    }

    suspend fun setAnalyticsConsent(enabled: Boolean) = prefs.setConsents(analytics = enabled)

    suspend fun signOut() {
        val s = sessions.load()
        val a = api
        if (s != null && a != null) {
            runCatching { a.post("/v1/auth/logout", RefreshRequest(s.refreshToken), RefreshRequest.serializer(), Unit.serializer(), auth = false) }
        }
        sessions.clear()
        // Yerel kararlar cihazda kalır. Aynı hesapla tekrar girilirse meta veriler geçerli kalır.
        prefs.clearAccount()
    }

    /** Hesabı ve sunucudaki tüm verileri kalıcı siler. Yerel veriler cihazda kalır (ayrıca silinebilir). */
    suspend fun deleteAccount() {
        requireApi().delete("/v1/me")
        sessions.clear()
        syncEngine.resetLocalSyncState()
        prefs.setSyncUserId(null)
        prefs.clearAccount()
    }

    /** KVKK erişim hakkı: sunucudaki tüm verinin JSON dökümü. */
    suspend fun exportServerData(): String {
        val a = requireApi()
        val obj = a.get("/v1/me/export", JsonObject.serializer())
        return a.json.encodeToString(JsonObject.serializer(), obj)
    }

    suspend fun verifyPurchase(productId: String, purchaseToken: String): EntitlementDto {
        val e = requireApi().post("/v1/billing/verify", VerifyPurchaseRequest(productId, purchaseToken), VerifyPurchaseRequest.serializer(), EntitlementDto.serializer())
        prefs.setEntitlement(e, clock())
        return e
    }

    companion object {
        /**
         * Önbellekteki yetkinin geçerli olup olmadığı. Sunucuya ulaşılamazsa (çevrimdışı) son bilinen yetki,
         * bitiş tarihine kadar kullanılır; böylece ödeme yapmış kullanıcı çevrimdışı cezalandırılmaz.
         */
        fun hasFeature(state: CloudState, feature: String, now: Long): Boolean {
            val e = state.entitlement
            if (!state.signedIn || !e.premium || feature !in e.features) return false
            return e.expiresAt == null || e.expiresAt > now
        }
    }
}
