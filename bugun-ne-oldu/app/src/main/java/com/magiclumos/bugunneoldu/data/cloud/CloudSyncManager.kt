package com.magiclumos.bugunneoldu.data.cloud

import android.app.Activity
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.SyncConflictEntity
import com.magiclumos.bugunneoldu.data.db.SyncMetaEntity
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.data.sync.ConflictChoice
import com.magiclumos.bugunneoldu.data.sync.QuotaExceededException
import com.magiclumos.bugunneoldu.data.sync.SyncEngine
import com.magiclumos.bugunneoldu.data.sync.SyncNetworkException
import com.magiclumos.bugunneoldu.data.sync.SyncReport
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/** Bulut ekranında gösterilen durum. */
data class CloudStatus(
    val configured: Boolean,
    val enabled: Boolean,
    val user: CloudUser?,
    val syncing: Boolean,
    val lastSuccessAt: Long?,
    /** SyncEngine.ERROR_* veya null. */
    val lastError: String?,
    val pendingChanges: Int,
    val conflicts: Int,
    val entitlement: Entitlement,
    val usage: CloudUsage?,
)

/** Arka plan senkron zamanlayıcısı (WorkManager); testlerde sahtesi verilir. */
interface SyncScheduler {
    /** Ağ gelince bir kez çalışır (kesilen senkronu sürdürür). */
    fun requestOnce()
    /** Premium: periyodik otomatik senkron. */
    fun setPeriodic(enabled: Boolean)
    fun cancelAll()
}

/**
 * Bulut yedekleme/senkron akışının tek giriş noktası. Bulut varsayılan KAPALIDIR; yalnızca kullanıcı açık onay
 * verip Google ile giriş yaptığında etkinleşir. Kapatma/çıkış yerel veriye dokunmaz.
 */
@Singleton
class CloudSyncManager @Inject constructor(
    private val services: CloudServices,
    private val db: AppDatabase,
    private val media: MediaFileStore,
    private val prefs: CloudPrefs,
    private val clock: AppClock,
    private val scheduler: SyncScheduler,
) {
    private val dao = db.syncDao()
    private val syncing = MutableStateFlow(false)
    private val entitlementState = MutableStateFlow(Entitlement.FREE)
    private val usageState = MutableStateFlow<CloudUsage?>(null)
    private val mutex = Mutex()
    private var engine: Pair<String, SyncEngine>? = null

    val entitlement: StateFlow<Entitlement> = entitlementState.asStateFlow()

    val status: Flow<CloudStatus> = combine(
        combine(prefs.state, services.auth.user, syncing) { p, u, s -> Triple(p, u, s) },
        combine(dao.observeMeta(SyncEngine.META_LAST_SUCCESS), dao.observeMeta(SyncEngine.META_LAST_ERROR)) { a, b -> a to b },
        combine(dao.observeOutboxCount(), dao.observeConflicts()) { a, b -> a to b.size },
        entitlementState,
        usageState,
    ) { (p, u, s), (last, err), (pending, conflicts), ent, usage ->
        CloudStatus(
            configured = services.configured, enabled = p.cloudEnabled && u != null, user = u, syncing = s,
            lastSuccessAt = last?.toLongOrNull(), lastError = err, pendingChanges = pending, conflicts = conflicts,
            entitlement = ent, usage = usage,
        )
    }

    val conflicts: Flow<List<SyncConflictEntity>> = dao.observeConflicts()

    private fun engineFor(uid: String): SyncEngine =
        engine?.takeIf { it.first == uid }?.second
            ?: SyncEngine(db, media, services.remoteStore(uid)) { clock.nowMillis() }.also { engine = uid to it }

    /**
     * Kullanıcı açık onay verdikten sonra çağrılır: Google ile giriş → kullanıcı belgesi → tüm yerel kayıtlar sıraya → senkron.
     * Farklı bir hesaba geçildiyse önceki hesabın senkron durumu temizlenir (veri iki hesaba karışmaz).
     */
    suspend fun enable(activity: Activity) {
        if (!services.configured) throw CloudException(CloudException.Kind.NOT_CONFIGURED)
        val user = services.auth.user.value ?: services.auth.signIn(activity)
        services.backend.ensureUserDoc(user.uid, clock.nowMillis())
        val engine = engineFor(user.uid)
        if (dao.meta(META_UID) != user.uid) {
            engine.reset()
            dao.setMeta(SyncMetaEntity(META_UID, user.uid))
        }
        engine.enqueueAll()
        prefs.setCloudEnabled(true, clock.nowMillis())
        refreshAccount()
        scheduler.requestOnce()
    }

    /** "Şimdi yedekle": herkes için. Hata durumda giden kutusu korunur, tekrar denenebilir. */
    suspend fun syncNow(): SyncReport? = mutex.withLock {
        val user = services.auth.user.value ?: return@withLock null
        if (!prefs.current().cloudEnabled) return@withLock null
        syncing.value = true
        try {
            engineFor(user.uid).sync()
        } catch (e: QuotaExceededException) {
            null
        } catch (e: SyncNetworkException) {
            scheduler.requestOnce() // ağ gelince kendiliğinden sürdür
            null
        } finally {
            syncing.value = false
            runCatching { refreshAccount() }
        }
    }

    /** Yetki ve kullanım bilgisini sunucudan okur; otomatik senkronu Premium'a göre açar/kapatır. */
    suspend fun refreshAccount() {
        val user = services.auth.user.value ?: return
        val ent = runCatching { services.backend.entitlement(user.uid) }.getOrNull() ?: return
        applyEntitlement(ent)
        usageState.value = runCatching { services.backend.usage(user.uid) }.getOrNull()
    }

    /**
     * Sunucudan gelen yetkiyi uygular (doğrulama yanıtı veya okunan belge). İstemci kendi başına yetki üretmez.
     * Çevrimdışı görünüm için bitiş anı saklanır; Premium değilse önbellek silinir (iade/askı hemen yansır).
     */
    suspend fun applyEntitlement(e: Entitlement) {
        entitlementState.update { e }
        prefs.setPremiumUntil(if (e.premium) (e.expiryTime ?: (clock.nowMillis() + OFFLINE_GRACE_MS)) else null)
        scheduler.setPeriodic(e.premium && prefs.current().cloudEnabled)
    }

    /** Görünüm özellikleri (temalar) için Premium: sunucu yetkisi ya da son doğrulanan sürenin içinde olmak. */
    val premiumActive: Flow<Boolean> = combine(entitlementState, prefs.state) { e, p ->
        e.premium || (p.premiumUntil?.let { it > clock.nowMillis() } ?: false)
    }

    suspend fun resolve(type: String, id: String, choice: ConflictChoice) {
        val user = services.auth.user.value ?: return
        engineFor(user.uid).resolve(type, id, choice)
        scheduler.requestOnce()
    }

    /** Bulutu kapatır ve çıkış yapar. Bulut verisi ve yerel veri silinmez. */
    suspend fun signOut() {
        scheduler.cancelAll()
        services.auth.user.value?.let { engineFor(it.uid).reset() }
        engine = null
        prefs.setCloudEnabled(false, clock.nowMillis())
        services.auth.signOut()
        prefs.setPremiumUntil(null)
        entitlementState.value = Entitlement.FREE
        usageState.value = null
    }

    /** Yerel "Tüm verileri sil" sonrası: bulut kapatılır ki silinen veriler buluttan geri inmesin. */
    suspend fun disableAfterLocalWipe() {
        scheduler.cancelAll()
        engine = null
        prefs.setCloudEnabled(false, clock.nowMillis())
    }

    /** Hesabı ve buluttaki tüm veriyi siler (yeniden giriş istenir). Cihazdaki veri kalır. */
    suspend fun deleteAccount(activity: Activity) {
        services.auth.reauthenticate(activity)
        services.backend.deleteAccount()
        signOut()
    }

    private companion object {
        const val META_UID = "uid"
        const val OFFLINE_GRACE_MS = 24L * 60 * 60 * 1000
    }
}
