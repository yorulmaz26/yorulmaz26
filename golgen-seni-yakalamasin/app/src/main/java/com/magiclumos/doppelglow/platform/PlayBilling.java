package com.magiclumos.doppelglow.platform;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;
import android.util.Base64;
import android.util.Log;

import com.android.billingclient.api.AcknowledgePurchaseParams;
import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.ConsumeParams;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.PurchasesUpdatedListener;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;
import com.magiclumos.doppelglow.core.Shop;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Google Play Billing ile uygulama içi satın almalar.
 *
 * <p>Akış: bağlan → ürün fiyatlarını yükle → sahip olunanları sorgula (geri yükleme, iade kontrolü, bekleyen ödemeler).
 * Satın alma tamamlanınca önce ödül verilip diske yazılır, SONRA tüketilebilir ürün tüketilir / kalıcı ürün onaylanır
 * (acknowledge). Onaylanmayan satın almaları Google 3 gün içinde otomatik iade eder; bu yüzden her açılışta onaysız
 * kalanlar yeniden onaylanır. Uygulamanın sunucusu yoktur; satın alma bilgileri yalnızca Google Play ile cihaz arasında kalır.
 *
 * <p>İmza doğrulaması: Play Console'daki "Lisans anahtarı" (Base64 RSA ortak anahtarı) derlemede verilirse
 * (-PplayLicenseKey=...) her satın almanın Google imzası cihazda doğrulanır; verilmezse atlanır.
 */
public final class PlayBilling implements Billing, PurchasesUpdatedListener, BillingClientStateListener {
    private static final String TAG = "GolgenBilling";
    private static final int MAX_RETRY = 6;

    private final Activity activity;
    private final Listener listener;
    private final String licenseKey;
    private final BillingClient client;
    private final Handler main = new Handler(Looper.getMainLooper());
    private final Map<String, ProductDetails> details = new HashMap<>();
    private boolean ready, connecting, destroyed;
    private int retry;
    private boolean restorePending;

    public PlayBilling(Activity activity, Listener listener, String licenseKey) {
        this.activity = activity;
        this.listener = listener;
        this.licenseKey = licenseKey == null ? "" : licenseKey.trim();
        client = BillingClient.newBuilder(activity)
                .setListener(this)
                .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
                .build();
        connect();
    }

    private void connect() {
        if (destroyed || ready || connecting) return;
        connecting = true;
        try {
            client.startConnection(this);
        } catch (RuntimeException e) {
            connecting = false;
            Log.w(TAG, "bağlantı başlatılamadı", e);
        }
    }

    @Override
    public void onBillingSetupFinished(BillingResult r) {
        main.post(() -> {
            connecting = false;
            if (destroyed) return;
            if (r.getResponseCode() == BillingClient.BillingResponseCode.OK) {
                ready = true;
                retry = 0;
                Log.i(TAG, "Google Play Billing bağlı");
                queryProducts();
                queryPurchases(restorePending);
                restorePending = false;
            } else {
                Log.w(TAG, "Billing kurulamadı: " + r.getResponseCode() + " " + r.getDebugMessage());
                scheduleRetry();
            }
            listener.onBillingStateChanged();
        });
    }

    @Override
    public void onBillingServiceDisconnected() {
        main.post(() -> {
            ready = false;
            connecting = false;
            scheduleRetry();
            listener.onBillingStateChanged();
        });
    }

    private void scheduleRetry() {
        if (destroyed || retry >= MAX_RETRY) return;
        long delay = 1500L << retry++;
        main.postDelayed(this::connect, delay);
    }

    private void queryProducts() {
        List<QueryProductDetailsParams.Product> list = new ArrayList<>();
        for (String id : Shop.PRODUCTS) {
            list.add(QueryProductDetailsParams.Product.newBuilder()
                    .setProductId(id)
                    .setProductType(BillingClient.ProductType.INAPP)
                    .build());
        }
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(list).build(),
                (r, result) -> main.post(() -> {
                    if (r.getResponseCode() != BillingClient.BillingResponseCode.OK || result == null) {
                        Log.w(TAG, "ürünler alınamadı: " + r.getResponseCode() + " " + r.getDebugMessage());
                        return;
                    }
                    for (ProductDetails d : result.getProductDetailsList()) details.put(d.getProductId(), d);
                    if (details.isEmpty()) Log.w(TAG, "Play Console'da etkin ürün yok (remove_ads, lives_refill)");
                    listener.onBillingStateChanged();
                }));
    }

    private void queryPurchases(boolean userInitiated) {
        client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build(),
                (r, purchases) -> main.post(() -> {
                    if (r.getResponseCode() != BillingClient.BillingResponseCode.OK) {
                        if (userInitiated) listener.onBillingMessage(MSG_RESTORE_FAILED);
                        return;
                    }
                    Set<String> owned = new HashSet<>();
                    if (purchases != null) {
                        for (Purchase p : purchases) {
                            if (p.getPurchaseState() == Purchase.PurchaseState.PURCHASED && verified(p)) owned.addAll(p.getProducts());
                            handle(p);
                        }
                    }
                    listener.onOwnedSynced(owned, userInitiated);
                }));
    }

    @Override
    public void onPurchasesUpdated(BillingResult r, List<Purchase> purchases) {
        main.post(() -> {
            int code = r.getResponseCode();
            if (code == BillingClient.BillingResponseCode.OK && purchases != null) {
                for (Purchase p : purchases) handle(p);
            } else if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) {
                queryPurchases(false);
            } else if (code != BillingClient.BillingResponseCode.USER_CANCELED) {
                Log.w(TAG, "satın alma hatası: " + code + " " + r.getDebugMessage());
                listener.onBillingMessage(MSG_ERROR);
            }
        });
    }

    private void handle(Purchase p) {
        int state = p.getPurchaseState();
        if (state == Purchase.PurchaseState.PENDING) {
            for (String id : p.getProducts()) listener.onPurchasePending(id);
            return;
        }
        if (state != Purchase.PurchaseState.PURCHASED) return;
        if (!verified(p)) {
            Log.w(TAG, "imza doğrulanamadı, satın alma yok sayıldı");
            return;
        }
        String token = p.getPurchaseToken();
        for (String id : p.getProducts()) {
            if (!Shop.isKnown(id)) continue;
            if (!listener.onPurchased(id, token)) continue;
            if (Shop.isConsumable(id)) {
                client.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(token).build(),
                        (res, t) -> Log.i(TAG, "tüketildi " + id + ": " + res.getResponseCode()));
            } else if (!p.isAcknowledged()) {
                client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder().setPurchaseToken(token).build(),
                        res -> Log.i(TAG, "onaylandı " + id + ": " + res.getResponseCode()));
            }
        }
    }

    /** Google imzasını lisans anahtarıyla doğrular (anahtar verilmediyse doğrulama atlanır). */
    private boolean verified(Purchase p) {
        if (licenseKey.isEmpty()) return true;
        try {
            java.security.PublicKey key = java.security.KeyFactory.getInstance("RSA")
                    .generatePublic(new java.security.spec.X509EncodedKeySpec(Base64.decode(licenseKey, Base64.DEFAULT)));
            java.security.Signature sig = java.security.Signature.getInstance("SHA1withRSA");
            sig.initVerify(key);
            sig.update(p.getOriginalJson().getBytes(java.nio.charset.StandardCharsets.UTF_8));
            return sig.verify(Base64.decode(p.getSignature(), Base64.DEFAULT));
        } catch (Exception e) {
            Log.w(TAG, "imza doğrulama hatası", e);
            return false;
        }
    }

    @Override
    public boolean isAvailable() {
        return ready && !details.isEmpty();
    }

    @Override
    public String price(String productId) {
        ProductDetails d = details.get(productId);
        if (d == null) return null;
        ProductDetails.OneTimePurchaseOfferDetails o = d.getOneTimePurchaseOfferDetails();
        return o == null ? null : o.getFormattedPrice();
    }

    @Override
    public void buy(String productId) {
        ProductDetails d = details.get(productId);
        if (!ready || d == null) {
            listener.onBillingMessage(MSG_UNAVAILABLE);
            retry = 0;
            connect();
            return;
        }
        BillingFlowParams params = BillingFlowParams.newBuilder()
                .setProductDetailsParamsList(Collections.singletonList(
                        BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(d).build()))
                .build();
        BillingResult r = client.launchBillingFlow(activity, params);
        int code = r.getResponseCode();
        if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) queryPurchases(false);
        else if (code != BillingClient.BillingResponseCode.OK && code != BillingClient.BillingResponseCode.USER_CANCELED) {
            Log.w(TAG, "satın alma penceresi açılamadı: " + code + " " + r.getDebugMessage());
            listener.onBillingMessage(MSG_ERROR);
        }
    }

    @Override
    public void restore(boolean userInitiated) {
        if (ready) {
            queryPurchases(userInitiated);
        } else {
            restorePending = restorePending || userInitiated;
            retry = 0;
            connect();
            if (userInitiated) listener.onBillingMessage(MSG_UNAVAILABLE);
        }
    }

    @Override
    public void onResume() {
        // Uygulama dışında tamamlanan (bekleyen) ödemeler ve iadeler için
        if (ready) queryPurchases(false);
        else { retry = 0; connect(); }
    }

    @Override
    public void destroy() {
        destroyed = true;
        main.removeCallbacksAndMessages(null);
        try { client.endConnection(); } catch (RuntimeException ignored) { }
    }
}
