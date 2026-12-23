package com.example.gezegenkacisi

/** Google Play'de tanımlanan uygulama içi ürünler (Play Console'daki ürün kimlikleriyle birebir aynı olmalı). */
object Products {
    /** Tek seferlik, tüketilmeyen: banner ve geçiş reklamlarını kalıcı olarak kapatır. */
    const val REMOVE_ADS = "remove_ads"

    /** Tüketilebilir: canları hemen doldurur (her satın alınışta yeniden alınabilir). */
    const val LIVES_REFILL = "lives_refill"

    val ALL = listOf(REMOVE_ADS, LIVES_REFILL)
}

/** Mağazadan oyuna gelen kısa bilgiler (ekranda kısa mesaj olarak gösterilir). */
enum class StoreMessage { PENDING, FAILED, UNAVAILABLE, RESTORED, NOTHING_TO_RESTORE, THANKS_NO_ADS, ALREADY_OWNED }

interface StoreListener {
    /** Reklamsız sürüm sahipliği belirlendi ya da değişti (iade edilirse false olur). */
    fun onAdsRemoved(removed: Boolean)
    /** Can doldurma satın alındı ve tüketildi: canlar doldurulmalı. */
    fun onLivesRefilled()
    fun onStoreMessage(message: StoreMessage)
}

/** Oyunun mağazayla konuştuğu arayüz (gerçek uygulamada Google Play Faturalandırma; testlerde sahte). */
interface StoreBridge {
    var listener: StoreListener?
    /** Ürünün yerel para birimindeki fiyatı ("₺29,99"); mağaza henüz yanıt vermediyse null. */
    fun price(productId: String): String?
    /** Satın alma penceresini açar. Mağaza hazır değilse false. */
    fun buy(productId: String): Boolean
    /** Önceki satın alımları Google Play'den yeniden okur (geri yükleme). */
    fun restore()
}

/**
 * Satın alma kararları: hangi satın alım ne kazandırır. Faturalandırma kütüphanesinden bağımsızdır, birim testi yapılır.
 * [state]: 1 = satın alındı, 2 = beklemede (Purchase.PurchaseState ile aynı değerler), diğerleri bilinmiyor.
 */
object PurchaseRules {
    const val PURCHASED = 1
    const val PENDING = 2

    enum class Action { GRANT_NO_ADS, GRANT_NO_ADS_AND_ACKNOWLEDGE, CONSUME_THEN_REFILL, WAIT_PENDING, IGNORE }

    fun decide(productId: String, state: Int, acknowledged: Boolean): Action = when {
        state == PENDING -> Action.WAIT_PENDING
        state != PURCHASED -> Action.IGNORE
        productId == Products.REMOVE_ADS -> if (acknowledged) Action.GRANT_NO_ADS else Action.GRANT_NO_ADS_AND_ACKNOWLEDGE
        productId == Products.LIVES_REFILL -> Action.CONSUME_THEN_REFILL
        else -> Action.IGNORE
    }

    /** Google Play'den okunan sahiplik listesine göre reklamsız sürüm sahipliği (iade edilmişse listede olmaz). */
    fun ownsNoAds(owned: List<Pair<String, Int>>): Boolean =
        owned.any { (id, state) -> id == Products.REMOVE_ADS && state == PURCHASED }
}
