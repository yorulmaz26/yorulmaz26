package com.isikyolu.game.billing;

import android.app.Activity;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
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
import com.isikyolu.game.BuildConfig;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Consumer;

/**
 * Google Play Faturalandırma Kitaplığı (sürüm 9) ile tek seferlik ürünler: reklamsız sürüm (tüketilmez) ve
 * can doldurma (tüketilir). Sunucu yoktur: satın almalar cihazda işlenir, onaylanır/tüketilir.
 * Google'ın önerisiyle açılışta ve uygulama öne geldiğinde satın almalar yeniden sorgulanır.
 */
public final class PlayBilling implements BillingProvider, PurchasesUpdatedListener {
    private static final String TAG = "PrismwayBilling";
    private static final long RETRY_MIN_MS = 15_000, RETRY_MAX_MS = 5 * 60_000;

    private final Handler main = new Handler(Looper.getMainLooper());
    private final Map<String, ProductDetails> details = new HashMap<>();
    private BillingClient client;
    private Listener listener;
    private boolean connecting, unavailable, loaded;
    private long retryMs = RETRY_MIN_MS;
    private final Runnable retry = this::connect;

    @Override public void start(Context app, Listener l) {
        listener = l;
        if (client == null) {
            client = BillingClient.newBuilder(app.getApplicationContext())
                    .setListener(this)
                    .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
                    .enableAutoServiceReconnection()
                    .build();
        }
        connect();
    }

    private void connect() {
        main.removeCallbacks(retry);
        if (client == null || connecting) return;
        if (client.isReady()) { refresh(); return; }
        connecting = true;
        client.startConnection(new BillingClientStateListener() {
            @Override public void onBillingSetupFinished(BillingResult r) {
                main.post(() -> {
                    connecting = false;
                    int code = r.getResponseCode();
                    if (code == BillingClient.BillingResponseCode.OK) {
                        unavailable = false;
                        retryMs = RETRY_MIN_MS;
                        refresh();
                    } else {
                        Log.w(TAG, "setup failed: " + code + " " + r.getDebugMessage());
                        // Play Store yok / hesap yok / Play dışından kurulum: kullanılamaz (öne gelişte yeniden denenir)
                        unavailable = code == BillingClient.BillingResponseCode.BILLING_UNAVAILABLE
                                || code == BillingClient.BillingResponseCode.FEATURE_NOT_SUPPORTED;
                        if (!unavailable) scheduleRetry(); // geçici hata: artan aralıklarla yeniden dene
                    }
                    notifyState();
                });
            }

            @Override public void onBillingServiceDisconnected() {
                // enableAutoServiceReconnection: sonraki istekte kitaplık kendisi yeniden bağlanır
                main.post(() -> { connecting = false; notifyState(); });
            }
        });
    }

    private void scheduleRetry() {
        main.removeCallbacks(retry);
        main.postDelayed(retry, retryMs);
        retryMs = Math.min(RETRY_MAX_MS, retryMs * 2);
    }

    private void notifyState() { if (listener != null) listener.onStateChanged(); }

    @Override public boolean unavailable() { return unavailable; }

    @Override public boolean productsLoaded() { return loaded; }

    /** Kullanıcıya sunulan teklif: tek seferlik üründe ilk uygun teklif (Console'da yalnızca temel satın alma seçeneği). */
    private static ProductDetails.OneTimePurchaseOfferDetails offer(ProductDetails pd) {
        if (pd == null) return null;
        List<ProductDetails.OneTimePurchaseOfferDetails> list = pd.getOneTimePurchaseOfferDetailsList();
        if (list != null && !list.isEmpty()) return list.get(0);
        return pd.getOneTimePurchaseOfferDetails();
    }

    @Override public String price(String productId) {
        ProductDetails.OneTimePurchaseOfferDetails o = offer(details.get(productId));
        return o == null ? null : o.getFormattedPrice();
    }

    @Override public boolean launch(Activity a, String productId) {
        ProductDetails pd = details.get(productId);
        if (client == null || !client.isReady() || pd == null) { refresh(); return false; }
        BillingFlowParams.ProductDetailsParams.Builder pb = BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(pd);
        ProductDetails.OneTimePurchaseOfferDetails o = offer(pd);
        if (o != null && o.getOfferToken() != null && !o.getOfferToken().isEmpty()) pb.setOfferToken(o.getOfferToken());
        List<BillingFlowParams.ProductDetailsParams> list = new ArrayList<>();
        list.add(pb.build());
        BillingResult r = client.launchBillingFlow(a, BillingFlowParams.newBuilder().setProductDetailsParamsList(list).build());
        int code = r.getResponseCode();
        if (code == BillingClient.BillingResponseCode.OK) return true;
        Log.w(TAG, "launchBillingFlow failed: " + code + " " + r.getDebugMessage());
        if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) refresh();
        if (listener != null) listener.onFlowResult(result(code));
        return true; // sonuç kullanıcıya onFlowResult ile bildirildi
    }

    private static Result result(int code) {
        switch (code) {
            case BillingClient.BillingResponseCode.USER_CANCELED: return Result.CANCELED;
            case BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED: return Result.ALREADY_OWNED;
            case BillingClient.BillingResponseCode.BILLING_UNAVAILABLE:
            case BillingClient.BillingResponseCode.ITEM_UNAVAILABLE:
            case BillingClient.BillingResponseCode.FEATURE_NOT_SUPPORTED: return Result.UNAVAILABLE;
            case BillingClient.BillingResponseCode.NETWORK_ERROR:
            case BillingClient.BillingResponseCode.SERVICE_UNAVAILABLE:
            case BillingClient.BillingResponseCode.SERVICE_DISCONNECTED: return Result.NETWORK;
            default: return Result.ERROR;
        }
    }

    @Override public void onPurchasesUpdated(BillingResult r, List<Purchase> purchases) {
        main.post(() -> {
            int code = r.getResponseCode();
            if (code == BillingClient.BillingResponseCode.OK) {
                if (purchases != null && listener != null) listener.onOrders(convert(purchases), false);
            } else {
                if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) refresh();
                if (listener != null) listener.onFlowResult(result(code));
            }
        });
    }

    @Override public void refresh() {
        if (client == null) return;
        if (!client.isReady()) { connect(); return; }
        List<QueryProductDetailsParams.Product> products = new ArrayList<>();
        for (String id : PRODUCTS)
            products.add(QueryProductDetailsParams.Product.newBuilder().setProductId(id).setProductType(BillingClient.ProductType.INAPP).build());
        // ürün bilgisi saklanmaz, her seferinde yeniden alınır (Google: eski ProductDetails satın almayı bozabilir)
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(products).build(), (res, result) -> main.post(() -> {
            if (res.getResponseCode() == BillingClient.BillingResponseCode.OK && result != null) {
                details.clear();
                loaded = true;
                for (ProductDetails pd : result.getProductDetailsList()) details.put(pd.getProductId(), pd);
                if (details.size() < PRODUCTS.size()) Log.w(TAG, "products not active in Play Console: " + result.getUnfetchedProductList().size());
            } else Log.w(TAG, "queryProductDetails failed: " + res.getResponseCode() + " " + res.getDebugMessage());
            notifyState();
        }));
        client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build(), (res, list) -> main.post(() -> {
            if (res.getResponseCode() == BillingClient.BillingResponseCode.OK && list != null && listener != null)
                listener.onOrders(convert(list), true);
        }));
    }

    @Override public void acknowledge(String token, Consumer<Boolean> done) {
        if (client == null) { done.accept(false); return; }
        client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder().setPurchaseToken(token).build(),
                r -> main.post(() -> done.accept(r.getResponseCode() == BillingClient.BillingResponseCode.OK)));
    }

    @Override public void consume(String token, Consumer<Boolean> done) {
        if (client == null) { done.accept(false); return; }
        client.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(token).build(),
                (r, t) -> main.post(() -> done.accept(r.getResponseCode() == BillingClient.BillingResponseCode.OK)));
    }

    /** Kitaplığın satın almalarını sade biçime çevirir; imzası doğrulanamayanlar (lisans anahtarı verildiyse) atlanır. */
    private static List<Order> convert(List<Purchase> purchases) {
        List<Order> out = new ArrayList<>();
        for (Purchase p : purchases) {
            if (!PurchaseVerifier.verify(BuildConfig.PLAY_LICENSE_KEY, p.getOriginalJson(), p.getSignature())) {
                Log.w(TAG, "purchase signature check failed, ignored");
                continue;
            }
            int state = p.getPurchaseState();
            for (Purchase.Product item : p.getProductsList())
                out.add(new Order(item.getProductId(), p.getPurchaseToken(), state == Purchase.PurchaseState.PURCHASED,
                        state == Purchase.PurchaseState.PENDING, p.isAcknowledged()));
        }
        return out;
    }
}
