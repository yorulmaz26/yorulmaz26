package com.magiclumos.doppelglow.platform;

/**
 * Uygulama içi satın alma katmanı soyutlaması (reklam katmanı {@link Ads} gibi). Oyun kodu yalnızca bunu bilir;
 * Google Play yoksa (emülatör, test) {@link NoBilling} kullanılır ve satın alma butonları gizlenir.
 * Tüm {@link Listener} çağrıları ana iş parçacığında yapılır.
 */
public interface Billing {
    int MSG_UNAVAILABLE = 1, MSG_ERROR = 2, MSG_RESTORE_FAILED = 3;

    /** Google Play'e bağlı ve ürün bilgileri (fiyatlar) yüklendi mi? */
    boolean isAvailable();

    /** Ürünün yerel para birimiyle biçimlendirilmiş fiyatı (ör. "₺49,99"); bilinmiyorsa null. */
    String price(String productId);

    /** Google Play satın alma penceresini açar. */
    void buy(String productId);

    /** Sahip olunan satın almaları Google Play'den yeniden sorgular (kullanıcı "geri yükle" dediyse mesaj gösterilir). */
    void restore(boolean userInitiated);

    void onResume();

    void destroy();

    interface Listener {
        /**
         * Google Play ödemesi tamamlanmış bir ürünü bildirir. Ödül verilip kalıcı kaydedildiyse (veya daha önce verildiyse)
         * true döner; ancak o zaman satın alma tüketilir/onaylanır. Aynı jetonla tekrar çağrılabilir.
         */
        boolean onPurchased(String productId, String purchaseToken);

        /** Ödeme bekliyor (ör. nakit/havale): onaylanınca {@link #onPurchased} gelir. */
        void onPurchasePending(String productId);

        /** Sahip olunan kalıcı ürünler başarıyla sorgulandı. */
        void onOwnedSynced(java.util.Set<String> owned, boolean userInitiated);

        /** Fiyatlar yüklendi veya bağlantı durumu değişti: arayüz yenilenmeli. */
        void onBillingStateChanged();

        /** Kullanıcıya gösterilecek hata (MSG_*). Kullanıcı iptali bildirilmez. */
        void onBillingMessage(int code);
    }
}
