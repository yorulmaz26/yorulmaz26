package com.yanlisrenk.logic.iap

/**
 * Gerçek parayla satın alınan ürünler (Google Play Faturalandırma).
 * Ürün kimlikleri Play Console'da Para kazanma → Ürünler → Uygulama içi ürünler bölümünde AYNEN oluşturulmalıdır.
 */
object IapCatalog {
    /** Kalıcı (tüketilmeyen): banner ve geçiş reklamlarını kaldırır. Ödüllü reklamlar isteğe bağlı olarak kalır. */
    const val REMOVE_ADS = "miscolor_remove_ads"
    /** Tüketilen: canları hemen doldurur (canlar doluysa envantere 1 "Tam Can" eklenir). */
    const val LIVES_REFILL = "miscolor_lives_refill"
    /** Tüketilen: envantere 5 adet "Tam Can" ekler. */
    const val LIVES_PACK5 = "miscolor_lives_pack5"

    val ALL = listOf(REMOVE_ADS, LIVES_REFILL, LIVES_PACK5)
    val CONSUMABLES = setOf(LIVES_REFILL, LIVES_PACK5)
    fun isConsumable(id: String) = id in CONSUMABLES
}
