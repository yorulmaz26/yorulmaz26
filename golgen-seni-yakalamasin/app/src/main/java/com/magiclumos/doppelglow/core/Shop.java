package com.magiclumos.doppelglow.core;

/**
 * Uygulama içi satın alma ürünleri ve ödül verme kuralları (Google Play Billing'den bağımsız, test edilebilir).
 *
 * <ul>
 *   <li>{@link #REMOVE_ADS}: tek seferlik, kalıcı (tüketilmez). Banner ve geçiş reklamları kalkar;
 *       isteğe bağlı ödüllü videolar (oyuncu isterse) kalır.</li>
 *   <li>{@link #LIVES_REFILL}: tüketilebilir. Bölüm canlarını hemen doldurur ({@link GameConfig#MAX_LIVES}).
 *       Canlar zaten doluysa (ör. satın alma sürerken yenilendiyse) karşılığı elmas olarak verilir; ödeme boşa gitmez.</li>
 * </ul>
 *
 * Aynı satın alma (jeton) iki kez ödüllendirilmez: tüketim (consume) başarısız olup Google Play satın almayı
 * tekrar bildirse bile jeton listesinden tanınır. Ürün kimlikleri Play Console'da AYNEN bu şekilde açılmalıdır.
 */
public final class Shop {
    private Shop() {}

    public static final String REMOVE_ADS = "remove_ads";
    public static final String LIVES_REFILL = "lives_refill";
    public static final String[] PRODUCTS = {REMOVE_ADS, LIVES_REFILL};

    /** Ödüllendirilen tüketilebilir satın alma jetonlarından saklanacak en fazla sayı (en yeniler). */
    static final int MAX_TOKENS = 20;

    public enum Grant {
        /** Reklamlar şimdi kaldırıldı. */
        ADS_REMOVED,
        /** Reklamsız sürüm zaten vardı (geri yükleme / tekrar bildirim). */
        ALREADY_OWNED,
        /** Canlar dolduruldu. */
        LIVES_REFILLED,
        /** Canlar zaten doluydu: karşılığında elmas verildi. */
        DIAMONDS_INSTEAD,
        /** Bu jeton daha önce ödüllendirildi (yalnızca tüketim tekrar denenir). */
        DUPLICATE,
        /** Bilinmeyen ürün: hiçbir şey verilmez, tüketilmez. */
        UNKNOWN
    }

    public static boolean isKnown(String productId) {
        for (String p : PRODUCTS) if (p.equals(productId)) return true;
        return false;
    }

    public static boolean isConsumable(String productId) {
        return LIVES_REFILL.equals(productId);
    }

    /** Google Play'in "satın alındı" (PURCHASED) bildirdiği bir ürünü verir. Aynı jeton için tekrar çağrılması güvenlidir. */
    public static Grant grant(Progress p, String productId, String token, TimeSource t) {
        if (REMOVE_ADS.equals(productId)) {
            if (p.adsRemoved) return Grant.ALREADY_OWNED;
            p.adsRemoved = true;
            return Grant.ADS_REMOVED;
        }
        if (LIVES_REFILL.equals(productId)) {
            if (token == null || token.isEmpty() || hasToken(p, token)) return Grant.DUPLICATE;
            rememberToken(p, token);
            p.energy.tick(t);
            if (p.energy.lives >= Energy.MAX) {
                p.diamonds += GameConfig.LIFE_REFILL_COST;
                return Grant.DIAMONDS_INSTEAD;
            }
            p.energy.refill(t);
            return Grant.LIVES_REFILLED;
        }
        return Grant.UNKNOWN;
    }

    /**
     * Google Play'den sahip olunan ürünler başarıyla sorgulandığında çağrılır. İade edilen veya iptal edilen
     * reklamsız sürüm burada geri alınır; geri yüklenen (yeni cihaz / yeniden kurulum) burada verilir.
     * @return reklam durumu değiştiyse true
     */
    public static boolean syncOwned(Progress p, boolean ownsRemoveAds) {
        if (p.adsRemoved == ownsRemoveAds) return false;
        p.adsRemoved = ownsRemoveAds;
        return true;
    }

    static boolean hasToken(Progress p, String token) {
        if (p.iapTokens.isEmpty()) return false;
        for (String s : p.iapTokens.split(",")) if (s.equals(token)) return true;
        return false;
    }

    static void rememberToken(Progress p, String token) {
        String clean = token.replace(",", "");
        java.util.ArrayList<String> list = new java.util.ArrayList<>();
        if (!p.iapTokens.isEmpty()) java.util.Collections.addAll(list, p.iapTokens.split(","));
        list.add(clean);
        while (list.size() > MAX_TOKENS) list.remove(0);
        p.iapTokens = String.join(",", list);
    }
}
