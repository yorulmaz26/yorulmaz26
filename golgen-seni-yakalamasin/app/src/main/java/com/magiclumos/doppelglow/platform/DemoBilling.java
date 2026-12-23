package com.magiclumos.doppelglow.platform;

/**
 * YALNIZCA debug build testleri ve ekran görüntüleri için sahte mağaza: sabit fiyat gösterir, "satın al" denince
 * ödeme yapılmadan ürünü verir. Release build'de bağlanamaz (GameView yalnızca debuggable iken kullanır).
 */
public final class DemoBilling implements Billing {
    private final Listener listener;
    private int n;
    private final java.util.HashSet<String> owned = new java.util.HashSet<>();

    public DemoBilling(Listener listener) {
        this.listener = listener;
    }

    @Override public boolean isAvailable() { return true; }

    @Override public String price(String productId) {
        return com.magiclumos.doppelglow.core.Shop.REMOVE_ADS.equals(productId) ? "€2,99" : "€0,99";
    }

    @Override public void buy(String productId) {
        if (!com.magiclumos.doppelglow.core.Shop.isConsumable(productId)) owned.add(productId);
        listener.onPurchased(productId, "demo-" + System.nanoTime() + "-" + (++n));
        listener.onBillingStateChanged();
    }

    @Override public void restore(boolean userInitiated) {
        listener.onOwnedSynced(new java.util.HashSet<>(owned), userInitiated);
    }

    @Override public void onResume() {}
    @Override public void destroy() {}
}
