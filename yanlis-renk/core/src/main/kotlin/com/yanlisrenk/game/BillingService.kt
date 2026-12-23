package com.yanlisrenk.game

/**
 * Uygulama içi satın alma hizmeti (Android: Google Play Faturalandırma). Geri çağrılar oyun iş parçacığında çalışır.
 * Ödül, mağaza satın almayı ONAYLADIKTAN sonra [onPurchased] ile verilir; oyun ödülü kaydettikten sonra
 * hizmet satın almayı tüketir/onaylar (çökme olursa bir sonraki açılışta geri yüklemeyle tamamlanır).
 */
interface BillingService {
    /** Faturalandırma kullanılabilir mi (Play Store bağlı, ürünler yüklendi). */
    val available: Boolean
    /** Ürünün yerel para birimiyle biçimlenmiş fiyatı (ör. "₺49,99"); bilinmiyorsa null. */
    fun price(productId: String): String?
    /** Satın alma akışını başlatır. Sonuç [onResult]: OK, CANCELLED, PENDING, ALREADY_OWNED, ERROR. */
    fun purchase(productId: String, onResult: (Result) -> Unit)
    /** Sahip olunan / tamamlanmamış satın almaları sorgular; her biri [onPurchased] üzerinden yeniden bildirilir. */
    fun restore(onDone: (ok: Boolean, removeAdsOwned: Boolean) -> Unit)
    /** Onaylanmış satın alma bildirimi: (ürün, jeton). Oyun ödülü verip true döndürürse hizmet satın almayı kapatır. */
    var onPurchased: ((productId: String, token: String) -> Unit)?
    /** Hazır olunca (fiyatlar yüklendiğinde) ekranları yenilemek için. */
    var onReady: (() -> Unit)?

    enum class Result { OK, CANCELLED, PENDING, ALREADY_OWNED, ERROR, UNAVAILABLE }
}

/** Faturalandırması olmayan platform (masaüstü vb.): satın alma düğmeleri gizlenir. */
object NoBilling : BillingService {
    override val available = false
    override fun price(productId: String): String? = null
    override fun purchase(productId: String, onResult: (BillingService.Result) -> Unit) = onResult(BillingService.Result.UNAVAILABLE)
    override fun restore(onDone: (Boolean, Boolean) -> Unit) = onDone(false, false)
    override var onPurchased: ((String, String) -> Unit)? = null
    override var onReady: (() -> Unit)? = null
}

/** Reklamsız sürümde banner ve geçiş reklamlarını kapatan sarmalayıcı; ödüllü (isteğe bağlı) reklamlar ve gizlilik seçenekleri aynen kalır. */
class AdFreeAds(private val inner: AdService) : AdService {
    override val bannerHeightPx: Int get() = 0
    override fun setBannerVisible(visible: Boolean) = inner.setBannerVisible(false)
    override fun isInterstitialReady() = false
    override fun showInterstitial(onClosed: () -> Unit) = onClosed()
    override fun isRewardedReady() = inner.isRewardedReady()
    override fun showRewarded(onResult: (Boolean) -> Unit) = inner.showRewarded(onResult)
    override val privacyOptionsRequired: Boolean get() = inner.privacyOptionsRequired
    override fun showPrivacyOptions() = inner.showPrivacyOptions()
}
