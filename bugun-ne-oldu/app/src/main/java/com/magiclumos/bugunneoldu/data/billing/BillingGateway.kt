package com.magiclumos.bugunneoldu.data.billing

import android.app.Activity
import kotlinx.coroutines.flow.Flow

/** Play'de tanımlı abonelik ürününün kimliği (arka uçtaki PREMIUM_PRODUCT_ID ile aynı). */
const val PREMIUM_PRODUCT_ID = "premium"

/**
 * Play'den gelen bir abonelik teklifi. Fiyat metni HER ZAMAN Play'in yerelleştirilmiş [formattedPrice] değeridir;
 * uygulamada sabit fiyat yoktur.
 */
data class PremiumOffer(
    val productId: String,
    val basePlanId: String,
    val offerId: String?,
    val offerToken: String,
    /** Yinelenen (son) fiyat aşaması, ör. "₺49,99". */
    val formattedPrice: String,
    /** ISO-8601 süre, ör. "P1M", "P1Y". */
    val billingPeriod: String,
    /** Ücretsiz deneme süresi varsa ISO-8601 süre. */
    val freeTrialPeriod: String?,
    /** İndirimli giriş fiyatı varsa (fiyat, süre, döngü sayısı). */
    val introPrice: String?,
    val introPeriod: String?,
    val introCycles: Int,
)

enum class StorePurchaseState { PURCHASED, PENDING, UNSPECIFIED }

/** Play'in bildirdiği satın alma. Yetki vermek için tek başına YETERLİ DEĞİLDİR; sunucu doğrulaması şarttır. */
data class StorePurchase(
    val purchaseToken: String,
    val productIds: List<String>,
    val state: StorePurchaseState,
    val acknowledged: Boolean,
    val obfuscatedAccountId: String?,
)

/** Satın alma akışından ve Play'den gelen güncellemeler. */
sealed interface PurchaseEvent {
    data class Updated(val purchases: List<StorePurchase>) : PurchaseEvent
    data object Canceled : PurchaseEvent
    data object AlreadyOwned : PurchaseEvent
    data class Failed(val error: BillingError) : PurchaseEvent
}

enum class BillingError {
    /** Play Store yok/güncel değil, hesap yok ya da bölgede ödeme yok. */
    UNAVAILABLE,
    NETWORK,
    /** Ürün Play Console'da yayınlanmamış ya da bu kullanıcıya sunulmuyor. */
    PRODUCT_UNAVAILABLE,
    /** Yapılandırma hatası (ör. imzasız/yanlış paket); geliştiriciye yöneliktir. */
    DEVELOPER,
    UNKNOWN,
}

class BillingException(val error: BillingError) : Exception(error.name)

/** Play Billing kütüphanesinin üzerindeki ince soyutlama; testlerde sahtesi kullanılır. */
interface BillingGateway {
    val events: Flow<PurchaseEvent>

    /** Premium teklifleri; Play'e ulaşılamazsa [BillingException] fırlatır. */
    suspend fun offers(): List<PremiumOffer>

    /** Play satın alma sayfasını açar. Sonuç [events] üzerinden gelir. */
    suspend fun launch(activity: Activity, offer: PremiumOffer, obfuscatedAccountId: String)

    /** Bu Google hesabındaki etkin abonelik satın almaları (geri yükleme, cihaz değişimi). */
    suspend fun activePurchases(): List<StorePurchase>
}
