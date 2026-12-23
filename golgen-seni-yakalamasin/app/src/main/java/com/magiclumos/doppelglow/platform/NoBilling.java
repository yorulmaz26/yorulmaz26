package com.magiclumos.doppelglow.platform;

/** Satın alma yok (Google Play bulunamadı, test): butonlar gizlenir, hiçbir şey yapılmaz. */
public final class NoBilling implements Billing {
    @Override public boolean isAvailable() { return false; }
    @Override public String price(String productId) { return null; }
    @Override public void buy(String productId) {}
    @Override public void restore(boolean userInitiated) {}
    @Override public void onResume() {}
    @Override public void destroy() {}
}
