package com.isikyolu.game;

import android.app.Activity;
import android.content.Context;

import com.isikyolu.game.billing.BillingProvider;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Consumer;

/**
 * Testler için sahte Google Play: fiyatlar hazır, satın alma penceresi açılınca kaydedilir;
 * {@link #complete} Play'in satın almayı bitirmesini taklit eder. Gerçek para harcanmaz.
 */
public class FakeBilling implements BillingProvider {
    public final Map<String, String> prices = new HashMap<>();
    public boolean unavailable, loaded = true;
    public Listener listener;
    public final List<String> launched = new ArrayList<>(), acked = new ArrayList<>(), consumed = new ArrayList<>();
    /** Play'de kullanıcının sahip olduğu (tüketilmemiş) satın almalar: sorgu bunları döndürür. */
    public final List<Order> owned = new ArrayList<>();
    public int refreshes, starts;

    public FakeBilling() {
        prices.put(REMOVE_ADS, "₺49,99");
        prices.put(LIVES_REFILL, "₺19,99");
    }

    @Override public void start(Context app, Listener l) { starts++; listener = l; refresh(); }
    @Override public boolean unavailable() { return unavailable; }
    @Override public boolean productsLoaded() { return loaded; }
    @Override public String price(String productId) { return unavailable || !loaded ? null : prices.get(productId); }
    @Override public boolean launch(Activity a, String productId) { launched.add(productId); return true; }

    @Override public void refresh() {
        refreshes++;
        if (listener == null) return;
        listener.onStateChanged();
        listener.onOrders(new ArrayList<>(owned), true);
    }

    /** Play satın almayı bitirdi (ya da ödeme beklemede): PurchasesUpdatedListener gibi yalnızca yeni satın alma bildirilir. */
    public Order complete(String productId, String token, boolean pending) {
        owned.removeIf(o -> o.token.equals(token));
        Order o = new Order(productId, token, !pending, pending, false);
        owned.add(o);
        listener.onOrders(List.of(o), false);
        return o;
    }

    /** Play iade etti / ürün hesaptan düştü. */
    public void revoke(String productId) { owned.removeIf(o -> o.productId.equals(productId)); }

    @Override public void acknowledge(String token, Consumer<Boolean> done) {
        acked.add(token);
        for (int i = 0; i < owned.size(); i++) {
            Order o = owned.get(i);
            if (o.token.equals(token)) owned.set(i, new Order(o.productId, o.token, o.purchased, o.pending, true));
        }
        done.accept(true);
    }

    @Override public void consume(String token, Consumer<Boolean> done) {
        consumed.add(token);
        owned.removeIf(o -> o.token.equals(token));
        done.accept(true);
    }

    public void flowResult(Result r) { listener.onFlowResult(r); }
}
