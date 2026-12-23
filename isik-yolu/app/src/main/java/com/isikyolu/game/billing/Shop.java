package com.isikyolu.game.billing;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.os.SystemClock;

import com.isikyolu.engine.Economy;
import com.isikyolu.engine.Lives;
import com.isikyolu.engine.Progress;
import com.isikyolu.game.Game;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Gerçek parayla alınan ürünlerin durumu: reklamsız sürüm ve can doldurma.
 * <ul>
 * <li>Reklamsız sürüm Google Play hesabına bağlıdır: her açılışta Play'den sorgulanır; başka cihazda ya da
 * yeniden kurulumda geri gelir. Play iade/iptal ederse (ürün listeden düşerse) reklamlar geri döner.</li>
 * <li>Can doldurma tüketilir: her satın alma kodu (token) bir kez işlenir, sonra tüketilir. Canlar zaten doluysa
 * doldurma saklanır ve canlar bitince kendiliğinden kullanılır (ödenen hak kaybolmaz).</li>
 * </ul>
 * Durum ayrı bir dosyada (isik_yolu_magaza.xml) imzalı tutulur; "İlerlemeyi Sıfırla" bunu silmez.
 */
public final class Shop {
    static final String PREFS = "isik_yolu_magaza";
    private static final String KEY = "state", KEY_SIG = "state_sig";
    private static final int MAX_TOKENS = 64;
    /** Yeni verilmiş reklamsız sürüm, bu süre içinde gelen eski bir sorgu sonucuyla geri alınmaz. */
    private static final long REVOKE_GRACE_MS = 2 * 60_000L;

    /** Arayüz bildirimleri (MainActivity). Hepsi ana iş parçacığında çağrılır. */
    public interface Ui {
        /** Fiyatlar, sahiplik ya da bekleyen ödeme durumu değişti: düğmeler yenilenmeli. */
        void onShopChanged();
        void onAdsRemoved();
        void onLivesRefilled();
        /** Canlar doluyken can doldurma geldi: saklandı. */
        void onRefillBanked();
        void onPending();
        void onFlowResult(BillingProvider.Result r);
        void onRestoreFinished(boolean adsRemoved);
    }

    /** Satın alma düğmesinin durumu. */
    public enum Offer { BUY, OWNED, PENDING, LIVES_FULL, LOADING, UNAVAILABLE }

    private static SharedPreferences prefs;
    private static Context appCtx;
    private static boolean adsRemoved, restoreRequested;
    /** Bağlantısı başlatılmış sağlayıcı (testlerde sağlayıcı değişebilir). */
    private static BillingProvider started;
    private static int bank;
    private static long adsGrantedAt = Long.MIN_VALUE / 2;
    /** İşlenmiş can doldurma kodları (aynı satın alma iki kez verilmesin). */
    private static final LinkedHashSet<String> granted = new LinkedHashSet<>();
    private static final Set<String> pending = new HashSet<>(), inFlight = new HashSet<>();
    private static Ui ui;

    private Shop() {}

    /** Kayıtlı durumu yükler (Game.init çağırır). */
    public static synchronized void init(Context c) {
        Context app = c.getApplicationContext();
        if (appCtx == app && prefs != null) return;
        appCtx = app;
        started = null;
        prefs = app.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        load();
    }

    private static void load() {
        adsRemoved = false;
        bank = 0;
        granted.clear();
        pending.clear();
        inFlight.clear();
        String json = prefs.getString(KEY, null);
        if (json == null || !Progress.signature(json).equals(prefs.getString(KEY_SIG, ""))) return; // yok ya da elle değiştirilmiş
        try {
            JSONObject o = new JSONObject(json);
            adsRemoved = o.optBoolean("ads", false);
            bank = Math.max(0, Math.min(99, o.optInt("bank", 0)));
            JSONArray t = o.optJSONArray("tokens");
            if (t != null) for (int i = 0; i < t.length(); i++) granted.add(t.getString(i));
        } catch (Exception e) {
            adsRemoved = false;
            bank = 0;
            granted.clear();
        }
    }

    private static void persist() {
        if (prefs == null) return;
        try {
            JSONObject o = new JSONObject();
            o.put("ads", adsRemoved);
            o.put("bank", bank);
            o.put("tokens", new JSONArray(new ArrayList<>(granted)));
            String json = o.toString();
            // satın alma sonucu: hemen diske (commit), uygulama kapanırsa kaybolmasın
            prefs.edit().putString(KEY, json).putString(KEY_SIG, Progress.signature(json)).commit();
        } catch (Exception ignored) { }
    }

    /** Play bağlantısını başlatır; sonraki çağrılarda satın almaları yeniden sorgular. */
    public static void start(Context c) {
        init(c);
        BillingProvider b = Billing.get();
        if (started != b) {
            started = b;
            b.start(appCtx, LISTENER);
        } else b.refresh();
    }

    /** Uygulama öne geldi: Google'ın önerisiyle satın almalar yeniden sorgulanır. */
    public static void refresh() { if (started != null && started == Billing.get()) started.refresh(); }

    public static void setUi(Ui u) { ui = u; }

    public static Ui ui() { return ui; }

    public static boolean adsRemoved() { return adsRemoved; }

    public static int bankedRefills() { return bank; }

    public static boolean isPending(String id) { return pending.contains(id); }

    public static String price(String id) { return Billing.get().price(id); }

    public static boolean unavailable() { return Billing.get().unavailable(); }

    public static Offer offer(String id) {
        if (BillingProvider.REMOVE_ADS.equals(id) && adsRemoved) return Offer.OWNED;
        if (pending.contains(id)) return Offer.PENDING;
        BillingProvider b = Billing.get();
        if (b.unavailable()) return Offer.UNAVAILABLE;
        if (b.price(id) == null) return b.productsLoaded() ? Offer.UNAVAILABLE : Offer.LOADING;
        if (BillingProvider.LIVES_REFILL.equals(id)) {
            Lives.update(Game.progress(), Game.clock());
            if (Game.progress().lives >= Lives.MAX) return Offer.LIVES_FULL;
        }
        return Offer.BUY;
    }

    /** Satın alma penceresini açar; ürün şu an alınamıyorsa false. */
    public static boolean buy(Activity a, String id) {
        if (offer(id) != Offer.BUY) return false;
        return Billing.get().launch(a, id);
    }

    /** "Satın alımları geri yükle": Play'den yeniden sorgular, sonuç {@link Ui#onRestoreFinished} ile gelir. */
    public static void restore() {
        restoreRequested = true;
        if (started != Billing.get()) { if (appCtx != null) start(appCtx); return; }
        started.refresh();
    }

    /** Canlar bittiyse saklanan doldurmayı kullanır. */
    public static boolean useBankedRefill() {
        if (bank <= 0) return false;
        if (!Economy.refillLives(Game.progress(), Game.clock())) return false;
        bank--;
        persist();
        Game.save();
        return true;
    }

    private static final BillingProvider.Listener LISTENER = new BillingProvider.Listener() {
        @Override public void onStateChanged() { if (ui != null) ui.onShopChanged(); }

        @Override public void onOrders(List<BillingProvider.Order> orders, boolean complete) { handle(orders, complete); }

        @Override public void onFlowResult(BillingProvider.Result r) { if (ui != null) ui.onFlowResult(r); }
    };

    /** Satın almaları işler: hak verilir, kaydedilir, sonra Play'e onay/tüketim bildirilir. */
    static void handle(List<BillingProvider.Order> orders, boolean complete) {
        boolean removeAdsSeen = false, newlyAds = false, changed = false;
        int refilled = 0, banked = 0;
        Set<String> nowPending = new HashSet<>(), purchasedIds = new HashSet<>();
        List<String> toAck = new ArrayList<>(), toConsume = new ArrayList<>();
        for (BillingProvider.Order o : orders) {
            if (o.pending) { nowPending.add(o.productId); continue; }
            if (!o.purchased) continue;
            purchasedIds.add(o.productId);
            if (BillingProvider.REMOVE_ADS.equals(o.productId)) {
                removeAdsSeen = true;
                if (!adsRemoved) { adsRemoved = true; newlyAds = true; adsGrantedAt = SystemClock.elapsedRealtime(); }
                if (!o.acknowledged) toAck.add(o.token);
            } else if (BillingProvider.LIVES_REFILL.equals(o.productId)) {
                if (!granted.contains(o.token)) {
                    granted.add(o.token);
                    trimTokens();
                    if (Economy.refillLives(Game.progress(), Game.clock())) refilled++;
                    else { bank = Math.min(99, bank + 1); banked++; }
                }
                toConsume.add(o.token); // listede hâlâ varsa henüz tüketilmemiştir
            }
        }
        boolean newPending = false;
        for (String id : nowPending) if (!pending.contains(id)) newPending = true;
        int before = pending.size();
        if (complete) pending.clear();
        else pending.removeAll(purchasedIds);
        pending.addAll(nowPending);
        if (pending.size() != before) changed = true;
        // iade ya da iptal: tam listede reklamsız sürüm yoksa reklamlar geri gelir
        if (complete && !removeAdsSeen && adsRemoved && !nowPending.contains(BillingProvider.REMOVE_ADS)
                && SystemClock.elapsedRealtime() - adsGrantedAt > REVOKE_GRACE_MS) {
            adsRemoved = false;
            changed = true;
        }
        if (newlyAds || refilled > 0 || banked > 0) changed = true;
        if (changed || newlyAds || refilled > 0 || banked > 0) persist();
        if (refilled > 0 || banked > 0) Game.save();
        for (String t : toAck) {
            if (!inFlight.add(t)) continue;
            Billing.get().acknowledge(t, ok -> inFlight.remove(t)); // başarısızsa sonraki sorguda yeniden denenir
        }
        for (String t : toConsume) {
            if (!inFlight.add(t)) continue;
            Billing.get().consume(t, ok -> inFlight.remove(t));
        }
        if (ui != null) {
            ui.onShopChanged();
            if (newlyAds) ui.onAdsRemoved();
            if (refilled > 0) ui.onLivesRefilled();
            if (banked > 0) ui.onRefillBanked();
            if (newPending) ui.onPending();
        }
        if (complete && restoreRequested) {
            restoreRequested = false;
            if (ui != null) ui.onRestoreFinished(adsRemoved);
        }
    }

    private static void trimTokens() {
        Iterator<String> it = granted.iterator();
        while (granted.size() > MAX_TOKENS && it.hasNext()) { it.next(); it.remove(); }
    }

    /** Testler için: uygulama yeniden açılmış gibi kayıtlı durumu dosyadan yeniden yükler. */
    public static void reloadForTests() {
        adsGrantedAt = Long.MIN_VALUE / 2;
        started = null;
        if (prefs != null) load();
    }

    /** Testler için: kayıtlı durumu ve bağlantıyı sıfırlar. */
    public static void resetForTests() {
        started = null;
        restoreRequested = false;
        ui = null;
        adsGrantedAt = Long.MIN_VALUE / 2;
        if (prefs != null) prefs.edit().clear().commit();
        prefs = null;
        appCtx = null;
        adsRemoved = false;
        bank = 0;
        granted.clear();
        pending.clear();
        inFlight.clear();
    }
}
