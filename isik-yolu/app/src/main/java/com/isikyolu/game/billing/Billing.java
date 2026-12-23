package com.isikyolu.game.billing;

/** Etkin satın alma sağlayıcısı. Testler {@link #setForTests} ile sahte sağlayıcı kurar. */
public final class Billing {
    private Billing() {}

    private static BillingProvider provider;

    public static void setForTests(BillingProvider p) { provider = p; }

    public static void resetForTests() { provider = null; }

    public static BillingProvider get() {
        if (provider == null) {
            if ("robolectric".equals(android.os.Build.FINGERPRINT)) provider = new NoBilling(); // JVM testleri: Play yok
            else provider = new PlayBilling();
        }
        return provider;
    }
}
