package com.magiclumos.bugunneoldu.data.billing

import android.app.Activity
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.data.cloud.CloudException
import com.magiclumos.bugunneoldu.data.cloud.CloudServices
import com.magiclumos.bugunneoldu.data.cloud.CloudSyncManager
import com.magiclumos.bugunneoldu.data.cloud.CloudUser
import com.magiclumos.bugunneoldu.data.cloud.Entitlement
import java.security.MessageDigest
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/** Premium ekranında gösterilen işlem aşaması. */
sealed interface PremiumPhase {
    data object Idle : PremiumPhase
    data object Purchasing : PremiumPhase
    /** Ödeme beklemede (ör. nakit/havale). Yetki VERİLMEZ; Play onaylayınca otomatik doğrulanır. */
    data object Pending : PremiumPhase
    data object Verifying : PremiumPhase
    data object Success : PremiumPhase
    data object Canceled : PremiumPhase
    data object NothingToRestore : PremiumPhase
    data class Failed(val reason: PremiumError) : PremiumPhase
}

enum class PremiumError {
    NOT_CONFIGURED, SIGN_IN_CANCELLED, BILLING_UNAVAILABLE, PRODUCT_UNAVAILABLE, NETWORK,
    /** Bu satın alma başka bir uygulama hesabına bağlı. */
    OWNED_BY_OTHER_ACCOUNT,
    /** Sunucu doğruladı ama abonelik etkin değil (süresi dolmuş, askıda, iade edilmiş). */
    NOT_ACTIVE,
    VERIFY_FAILED, UNKNOWN,
}

data class PremiumState(
    val configured: Boolean,
    val user: CloudUser?,
    val offers: List<PremiumOffer>,
    val offersLoading: Boolean,
    val offersError: PremiumError?,
    val phase: PremiumPhase,
    val entitlement: Entitlement,
    val premiumActive: Boolean,
)

/**
 * Premium satın alma akışı. Kurallar:
 * - Fiyatlar yalnızca Play'den gelir; uygulamada sabit fiyat yoktur.
 * - Yetki yalnızca sunucunun Play'den doğruladığı yanıtla verilir; istemcideki "satın alındı" bilgisi yetmez.
 * - Bekleyen ödemede yetki verilmez. İptal/hata durumunda hiçbir şey değişmez.
 * - Premium biterse hiçbir veri silinmez veya kilitlenmez; yalnızca Premium özellikler kapanır.
 */
@Singleton
class PremiumManager @Inject constructor(
    private val services: CloudServices,
    private val cloud: CloudSyncManager,
    private val billingLazy: dagger.Lazy<BillingGateway>,
    @ApplicationScope private val scope: CoroutineScope,
) {
    private val offers = MutableStateFlow<List<PremiumOffer>>(emptyList())
    private val offersLoading = MutableStateFlow(false)
    private val offersError = MutableStateFlow<PremiumError?>(null)
    private val phase = MutableStateFlow<PremiumPhase>(PremiumPhase.Idle)
    private val verifyMutex = Mutex()
    private var listening = false

    /** Billing istemcisi yalnızca gerçekten gerektiğinde oluşturulur (bulut yapılandırılmamışsa hiç). */
    private val billing: BillingGateway
        get() = billingLazy.get().also { startListening(it) }

    val premiumActive: Flow<Boolean> = cloud.premiumActive

    val state: Flow<PremiumState> = combine(
        combine(offers, offersLoading, offersError) { o, l, e -> Triple(o, l, e) },
        phase,
        services.auth.user,
        cloud.entitlement,
        cloud.premiumActive,
    ) { (o, l, e), ph, user, ent, active ->
        PremiumState(services.configured, user, o, l, e, ph, ent, active)
    }

    @Synchronized
    private fun startListening(gateway: BillingGateway) {
        if (listening) return
        listening = true
        scope.launch {
            gateway.events.collect { event ->
                when (event) {
                    is PurchaseEvent.Updated -> handlePurchases(event.purchases, userInitiated = true)
                    PurchaseEvent.Canceled -> phase.value = PremiumPhase.Canceled
                    // Bu Google hesabında zaten var: geri yükleme ile sunucuya doğrulat.
                    PurchaseEvent.AlreadyOwned -> runCatching { restore() }
                    is PurchaseEvent.Failed -> phase.value = PremiumPhase.Failed(event.error.toPremium())
                }
            }
        }
    }

    suspend fun loadOffers() {
        if (!services.configured) {
            offersError.value = PremiumError.NOT_CONFIGURED
            return
        }
        offersLoading.value = true
        offersError.value = null
        try {
            offers.value = billing.offers()
        } catch (e: BillingException) {
            offersError.value = e.error.toPremium()
        } catch (e: Exception) {
            offersError.value = PremiumError.UNKNOWN
        } finally {
            offersLoading.value = false
        }
    }

    /** Satın alma: önce uygulama hesabına giriş (sunucu doğrulaması hesaba bağlanır), sonra Play sayfası. */
    suspend fun buy(activity: Activity, offer: PremiumOffer) {
        if (!services.configured) return fail(PremiumError.NOT_CONFIGURED)
        val user = try {
            services.auth.user.value ?: services.auth.signIn(activity)
        } catch (e: CloudException) {
            return fail(if (e.kind == CloudException.Kind.CANCELLED) PremiumError.SIGN_IN_CANCELLED else e.toPremium())
        }
        phase.value = PremiumPhase.Purchasing
        try {
            billing.launch(activity, offer, accountIdFor(user.uid))
        } catch (e: BillingException) {
            fail(e.error.toPremium())
        }
    }

    /** "Satın alımı geri yükle": cihaz değişimi/yeniden kurulum. Play'deki etkin abonelikleri sunucuya doğrulatır. */
    suspend fun restore(activity: Activity? = null) {
        if (!services.configured) return fail(PremiumError.NOT_CONFIGURED)
        if (services.auth.user.value == null) {
            if (activity == null) return fail(PremiumError.SIGN_IN_CANCELLED)
            try {
                services.auth.signIn(activity)
            } catch (e: CloudException) {
                return fail(if (e.kind == CloudException.Kind.CANCELLED) PremiumError.SIGN_IN_CANCELLED else e.toPremium())
            }
        }
        phase.value = PremiumPhase.Verifying
        val purchases = try {
            billing.activePurchases()
        } catch (e: BillingException) {
            return fail(e.error.toPremium())
        }
        if (purchases.none { PREMIUM_PRODUCT_ID in it.productIds }) {
            // Play'de yoksa sunucudaki son durumu yine de oku (ör. başka cihazdan alınmış ve doğrulanmış).
            cloud.refreshAccount()
            phase.value = if (cloud.entitlement.value.premium) PremiumPhase.Success else PremiumPhase.NothingToRestore
            return
        }
        handlePurchases(purchases, userInitiated = true)
    }

    /**
     * Uygulama açılışında sessizce: giriş yapılmışsa sunucu yetkisini tazele ve onaylanmamış satın almaları
     * yeniden doğrulat (sunucu onayı başarısız olduysa 3 günlük iade süresi dolmadan tekrar denenir).
     */
    suspend fun syncOnStart() {
        if (!services.configured || services.auth.user.value == null) return
        cloud.refreshAccount()
        val unacked = runCatching { billing.activePurchases() }.getOrDefault(emptyList())
            .filter { !it.acknowledged || !cloud.entitlement.value.premium }
        if (unacked.isNotEmpty()) handlePurchases(unacked, userInitiated = false)
    }

    fun clearPhase() = phase.update { PremiumPhase.Idle }

    private suspend fun handlePurchases(purchases: List<StorePurchase>, userInitiated: Boolean) = verifyMutex.withLock {
        val premium = purchases.filter { PREMIUM_PRODUCT_ID in it.productIds }
        val purchased = premium.filter { it.state == StorePurchaseState.PURCHASED }
        if (purchased.isEmpty()) {
            if (userInitiated && premium.any { it.state == StorePurchaseState.PENDING }) phase.value = PremiumPhase.Pending
            return@withLock
        }
        val uid = services.auth.user.value?.uid
        if (uid == null) {
            if (userInitiated) phase.value = PremiumPhase.Failed(PremiumError.SIGN_IN_CANCELLED)
            return@withLock
        }
        if (userInitiated) phase.value = PremiumPhase.Verifying
        var last: PremiumError? = null
        for (p in purchased) {
            // Başka bir uygulama hesabıyla alınmış satın alma bu hesaba bağlanmaz (sunucu da reddeder).
            val expected = accountIdFor(uid)
            if (p.obfuscatedAccountId != null && p.obfuscatedAccountId != expected) {
                last = PremiumError.OWNED_BY_OTHER_ACCOUNT
                continue
            }
            try {
                val ent = services.backend.verifyPurchase(PREMIUM_PRODUCT_ID, p.purchaseToken)
                cloud.applyEntitlement(ent)
                if (ent.premium) {
                    if (userInitiated) phase.value = PremiumPhase.Success
                    return@withLock
                }
                last = PremiumError.NOT_ACTIVE
            } catch (e: CloudException) {
                last = e.toPremium()
            }
        }
        if (userInitiated) phase.value = PremiumPhase.Failed(last ?: PremiumError.VERIFY_FAILED)
    }

    private fun fail(e: PremiumError) {
        phase.value = PremiumPhase.Failed(e)
    }

    companion object {
        /** Arka uçtaki obfuscatedAccountId(uid) ile birebir aynı: sha256("bno:" + uid) onaltılık. uid'in kendisi gönderilmez. */
        fun accountIdFor(uid: String): String =
            MessageDigest.getInstance("SHA-256").digest("bno:$uid".toByteArray()).joinToString("") { "%02x".format(it) }

        /** Play'in abonelik yönetim sayfası (iptal, ödeme yöntemi güncelleme). */
        fun manageUrl(packageName: String) =
            "https://play.google.com/store/account/subscriptions?sku=$PREMIUM_PRODUCT_ID&package=$packageName"
    }
}

private fun BillingError.toPremium() = when (this) {
    BillingError.UNAVAILABLE -> PremiumError.BILLING_UNAVAILABLE
    BillingError.NETWORK -> PremiumError.NETWORK
    BillingError.PRODUCT_UNAVAILABLE -> PremiumError.PRODUCT_UNAVAILABLE
    BillingError.DEVELOPER, BillingError.UNKNOWN -> PremiumError.UNKNOWN
}

private fun CloudException.toPremium() = when (kind) {
    CloudException.Kind.NOT_CONFIGURED -> PremiumError.NOT_CONFIGURED
    CloudException.Kind.CANCELLED -> PremiumError.SIGN_IN_CANCELLED
    CloudException.Kind.NETWORK, CloudException.Kind.UNAVAILABLE, CloudException.Kind.TIMEOUT -> PremiumError.NETWORK
    CloudException.Kind.PERMISSION, CloudException.Kind.OWNED_BY_OTHER_ACCOUNT -> PremiumError.OWNED_BY_OTHER_ACCOUNT
    CloudException.Kind.INVALID -> PremiumError.VERIFY_FAILED
    else -> PremiumError.UNKNOWN
}
