package com.isikyolu.game.billing;

import android.app.Activity;
import android.content.Context;

import java.util.List;
import java.util.function.Consumer;

/**
 * Gerçek parayla satın alma sağlayıcısı. Uygulama yalnızca bu arayüzü bilir: gerçek uygulamada
 * Google Play Faturalandırma ({@link PlayBilling}), testlerde sahte sağlayıcı kullanılır.
 * Ürün kimlikleri Play Console'da (Para kazanma > Ürünler > Uygulama içi ürünler) aynen oluşturulmalıdır.
 */
public interface BillingProvider {
    /** Reklamsız sürüm: tüketilmeyen (bir kez alınır, kalıcı) ürün. */
    String REMOVE_ADS = "remove_ads";
    /** Canları doldur: tüketilebilir (tekrar tekrar alınabilir) ürün. */
    String LIVES_REFILL = "lives_refill";
    List<String> PRODUCTS = List.of(REMOVE_ADS, LIVES_REFILL);

    /** Play'in bildirdiği bir satın alma (kütüphaneden bağımsız sade biçim). */
    final class Order {
        public final String productId, token;
        public final boolean purchased, pending, acknowledged;

        public Order(String productId, String token, boolean purchased, boolean pending, boolean acknowledged) {
            this.productId = productId;
            this.token = token;
            this.purchased = purchased;
            this.pending = pending;
            this.acknowledged = acknowledged;
        }
    }

    /** Satın alma akışının kullanıcıya gösterilecek sonucu (başarılı satın almalar {@link Listener#onOrders} ile gelir). */
    enum Result { CANCELED, ALREADY_OWNED, UNAVAILABLE, NETWORK, ERROR }

    interface Listener {
        /** Bağlantı ya da ürün bilgisi değişti (fiyatlar yüklendi, Play kullanılamıyor…). */
        void onStateChanged();

        /**
         * Yeni ya da sorgulanan satın almalar. {@code complete} true ise liste, kullanıcının sahip olduğu
         * ürünlerin Play'deki tam listesidir (sorgu sonucu); false ise yalnızca yeni gelenlerdir.
         */
        void onOrders(List<Order> orders, boolean complete);

        /** Satın alma akışı başarısız bitti ya da iptal edildi. */
        void onFlowResult(Result r);
    }

    /** Bağlantıyı başlatır (uygulama bağlamıyla; birden çok kez çağrılabilir). */
    void start(Context app, Listener l);

    /** Play Faturalandırma bu cihazda/hesapta kullanılamıyor (ör. Play Store yok, APK Play dışından kurulmuş). */
    boolean unavailable();

    /** Ürün bilgileri Play'den en az bir kez alındı mı (alındıysa fiyatı olmayan ürün Console'da etkin değildir). */
    boolean productsLoaded();

    /** Ürünün yerel para birimiyle biçimlenmiş fiyatı; ürün bilgisi henüz yoksa null. */
    String price(String productId);

    /** Satın alma penceresini açar; açılamadıysa false. */
    boolean launch(Activity a, String productId);

    /** Ürün bilgilerini ve sahip olunan satın almaları Play'den yeniden sorgular (açılışta, öne gelişte, geri yüklemede). */
    void refresh();

    /** Tüketilmeyen ürünün işlendiğini Play'e bildirir (3 gün içinde yapılmazsa Play parayı iade eder). */
    void acknowledge(String token, Consumer<Boolean> done);

    /** Tüketilebilir ürünü tüketir (onay yerine geçer, ürün yeniden alınabilir olur). */
    void consume(String token, Consumer<Boolean> done);
}
