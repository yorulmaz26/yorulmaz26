package com.besaniyelik.dunya.billing

import com.besaniyelik.dunya.progress.LifeService
import com.besaniyelik.dunya.progress.ProfileService

/** Google Play'de tanımlanacak ürün kimlikleri (Play Console > Para kazanma > Uygulama içi ürünler). */
object Products {
    /** Tek seferlik (tüketilmeyen): banner ve geçiş reklamlarını kalıcı olarak kaldırır. */
    const val REMOVE_ADS = "remove_ads"
    /** Tekrar alınabilen (tüketilen): canları hemen doldurur. */
    const val LIVES_REFILL = "lives_refill"
    val ALL = listOf(REMOVE_ADS, LIVES_REFILL)
    val CONSUMABLE = setOf(LIVES_REFILL)
}

/** Mağaza olayları; platform bunları oyunun ana iş parçacığında çağırır. */
interface BillingListener {
    /** Tüketilmeyen ürün sahipliği doğrulandı (yeni satın alma ya da geri yükleme). */
    fun onOwned(productId: String, restored: Boolean)
    /** Tüketilen ürün satın alındı ve tüketildi: ödül verilmeli (aynı jeton bir kez işlenir). */
    fun onConsumed(productId: String, token: String)
    /** Ödeme beklemede (ör. nakitle ödeme): onaylanınca onOwned / onConsumed gelir. */
    fun onPending(productId: String)
    /** Satın alma tamamlanmadı; [cancelled] oyuncu kendisi vazgeçti. */
    fun onFailed(productId: String, cancelled: Boolean)
    /** Geri yükleme sorgusu bitti: sahip olunan tüketilmeyen ürünler (başarısız sorguda null). */
    fun onRestoreResult(owned: Set<String>?)
    /** Ürün bilgileri (fiyatlar) güncellendi. */
    fun onProductsChanged() {}
}

/** Platformun mağaza altyapısı (Android: Google Play Billing). */
interface BillingService {
    fun supported(): Boolean = true
    fun start(listener: BillingListener)
    /** Oyuncunun para biriminde biçimlenmiş fiyat (ör. "₺49,99"); ürün yüklenmediyse null. */
    fun price(productId: String): String?
    fun launch(productId: String)
    fun restore()
    fun onResume() {}

    companion object {
        val NONE = object : BillingService {
            override fun supported() = false
            override fun start(listener: BillingListener) {}
            override fun price(productId: String): String? = null
            override fun launch(productId: String) {}
            override fun restore() {}
        }
    }
}

/**
 * Oyunun satın alma yöneticisi: mağaza olaylarını kayda işler ve oyunculara bildirir. Ödeme bilgisi oyuna hiç
 * gelmez; Google Play işler. Satın alma kaydı (reklamsız sürüm, işlenen jetonlar) yalnızca cihazdaki kayıtta durur;
 * reklamsız sürüm her açılışta Play'den doğrulanır (iade edilirse kalkar).
 */
class Store(private val service: BillingService, private val profile: ProfileService, private val lives: () -> LifeService) : BillingListener {
    private val data get() = profile.data.purchases
    /** Arayüz bildirimi: (anahtar, ürün) — ekran açık değilse yok sayılır. */
    var notify: ((String) -> Unit)? = null
    private var userRestore = false

    val supported get() = service.supported()
    val adsRemoved get() = data.adsRemoved
    fun price(id: String) = service.price(id)
    fun available(id: String) = supported && price(id) != null

    fun start() { if (supported) service.start(this) }
    fun buy(id: String) { if (available(id)) service.launch(id) else notify?.invoke("store.unavailable") }
    fun restore() { userRestore = true; if (supported) service.restore() else notify?.invoke("store.unavailable") }
    fun onResume() { if (supported) service.onResume() }

    override fun onOwned(productId: String, restored: Boolean) {
        if (productId != Products.REMOVE_ADS) return
        val was = data.adsRemoved
        data.adsRemoved = true
        profile.save()
        if (!was && !restored) notify?.invoke("purchase.success")
    }

    override fun onConsumed(productId: String, token: String) {
        if (token in data.tokens) return // aynı satın alma iki kez işlenmez
        data.tokens.add(token); while (data.tokens.size > 50) data.tokens.removeAt(0)
        if (productId == Products.LIVES_REFILL) { data.livesRefills++; lives().fillPurchased() }
        profile.save()
        notify?.invoke("purchase.success")
    }

    override fun onPending(productId: String) { notify?.invoke("purchase.pending") }

    override fun onFailed(productId: String, cancelled: Boolean) { if (!cancelled) notify?.invoke("purchase.failed") }

    override fun onRestoreResult(owned: Set<String>?) {
        val user = userRestore; userRestore = false
        if (owned == null) { if (user) notify?.invoke("store.unavailable"); return }
        // Play'in güncel kaydı esastır: iade edilen reklamsız sürüm geri alınır
        val has = Products.REMOVE_ADS in owned
        if (data.adsRemoved != has) { data.adsRemoved = has; profile.save() }
        if (user) notify?.invoke(if (has) "purchase.restored" else "purchase.nothing_to_restore")
    }

    override fun onProductsChanged() { notify?.invoke("") }

}
