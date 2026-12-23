package com.isikyolu.game.billing;

import android.app.Activity;
import android.content.Context;

import java.util.function.Consumer;

/** Satın almasız sağlayıcı (ör. Robolectric testleri): her şey "kullanılamıyor". */
public class NoBilling implements BillingProvider {
    @Override public void start(Context app, Listener l) {}
    @Override public boolean unavailable() { return true; }
    @Override public boolean productsLoaded() { return false; }
    @Override public String price(String productId) { return null; }
    @Override public boolean launch(Activity a, String productId) { return false; }
    @Override public void refresh() {}
    @Override public void acknowledge(String token, Consumer<Boolean> done) { done.accept(false); }
    @Override public void consume(String token, Consumer<Boolean> done) { done.accept(false); }
}
