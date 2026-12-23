package com.isikyolu.game;

import static org.junit.Assert.*;

import android.content.Context;

import com.isikyolu.engine.Lives;
import com.isikyolu.engine.Progress;
import com.isikyolu.game.billing.Billing;
import com.isikyolu.game.billing.BillingProvider;
import com.isikyolu.game.billing.PurchaseVerifier;
import com.isikyolu.game.billing.Shop;

import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.RuntimeEnvironment;
import org.robolectric.annotation.Config;

import java.nio.charset.StandardCharsets;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.Signature;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;

/** Google Play satın almaları (sahte Play ile; gerçek ödeme yok): hak verme, onay/tüketim, iade, bekleyen ödeme. */
@RunWith(RobolectricTestRunner.class)
@Config(sdk = 34)
public class ShopTest {
    private static final String ADS = BillingProvider.REMOVE_ADS, REFILL = BillingProvider.LIVES_REFILL;
    private FakeBilling play;
    private Context ctx;
    private final List<String> events = new ArrayList<>();

    @Before public void setUp() {
        ctx = RuntimeEnvironment.getApplication();
        play = new FakeBilling();
        Billing.setForTests(play);
        Game.init(ctx);
        Shop.start(ctx);
        Shop.setUi(new Shop.Ui() {
            @Override public void onShopChanged() { }
            @Override public void onAdsRemoved() { events.add("ads"); }
            @Override public void onLivesRefilled() { events.add("refilled"); }
            @Override public void onRefillBanked() { events.add("banked"); }
            @Override public void onPending() { events.add("pending"); }
            @Override public void onFlowResult(BillingProvider.Result r) { events.add("flow:" + r); }
            @Override public void onRestoreFinished(boolean adsRemoved) { events.add("restore:" + adsRemoved); }
        });
    }

    @After public void tearDown() {
        Shop.resetForTests();
        Billing.resetForTests();
    }

    private Progress p() { return Game.progress(); }

    @Test public void removeAdsIsGrantedAcknowledgedAndKeptAfterRestart() {
        assertFalse(Shop.adsRemoved());
        assertEquals(Shop.Offer.BUY, Shop.offer(ADS));
        play.complete(ADS, "t-ads", false);
        assertTrue(Shop.adsRemoved());
        assertEquals(List.of("ads"), events);
        assertEquals("Play'e onay bildirildi (3 gün içinde yapılmazsa iade)", List.of("t-ads"), play.acked);
        assertEquals(Shop.Offer.OWNED, Shop.offer(ADS));
        // satın alma anında başlamış eski bir sorgu (listede henüz yok) hakkı geri almaz
        play.owned.clear();
        play.refresh();
        assertTrue("yeni satın alma yarışta geri alınmaz", Shop.adsRemoved());
        // yeniden açılış: kayıttan gelir; onaylanmış satın alma yeniden onaylanmaz
        play.complete(ADS, "t-ads", false);
        play.acknowledge("t-ads", ok -> { });
        int acks = play.acked.size();
        Shop.reloadForTests();
        assertTrue(Shop.adsRemoved());
        Shop.start(ctx);
        assertTrue(Shop.adsRemoved());
        assertEquals(acks, play.acked.size());
    }

    @Test public void refundOrOtherAccountBringsAdsBack() {
        play.complete(ADS, "t", false);
        Shop.reloadForTests();
        Shop.start(ctx);
        assertTrue(Shop.adsRemoved());
        play.revoke(ADS); // Play iade etti
        Shop.reloadForTests();
        Shop.start(ctx);
        assertFalse("tam listede yoksa reklamlar geri gelir", Shop.adsRemoved());
        assertEquals(Shop.Offer.BUY, Shop.offer(ADS));
    }

    @Test public void livesRefillIsGrantedOnceAndConsumed() {
        p().lives = 0;
        play.complete(REFILL, "t1", false);
        assertEquals(Lives.MAX, p().lives);
        assertEquals(List.of("t1"), play.consumed);
        assertTrue(events.contains("refilled"));
        // aynı satın alma ikinci kez bildirilirse (ör. tüketim bitmeden sorgu) yeniden verilmez
        p().lives = 0;
        play.listener.onOrders(List.of(new BillingProvider.Order(REFILL, "t1", true, false, false)), false);
        assertEquals(0, p().lives);
        // yeniden açılışta da aynı kod verilmez
        Shop.reloadForTests();
        play.listener.onOrders(List.of(new BillingProvider.Order(REFILL, "t1", true, false, false)), true);
        assertEquals(0, p().lives);
        // yeni bir satın alma yine çalışır
        play.complete(REFILL, "t2", false);
        assertEquals(Lives.MAX, p().lives);
    }

    @Test public void refillWhileFullIsSavedAndUsedWhenLivesRunOut() {
        p().lives = Lives.MAX;
        assertEquals("canlar doluyken satın alma önerilmez", Shop.Offer.LIVES_FULL, Shop.offer(REFILL));
        // yine de gelirse (ör. başka cihazda ödenen bekleyen ödeme tamamlandı) kaybolmaz: saklanır
        play.complete(REFILL, "t", false);
        assertEquals(1, Shop.bankedRefills());
        assertTrue(events.contains("banked"));
        assertTrue(play.consumed.contains("t"));
        Shop.reloadForTests();
        assertEquals("saklanan doldurma kalıcı", 1, Shop.bankedRefills());
        assertFalse("canlar doluyken kullanılmaz", Shop.useBankedRefill());
        p().lives = 0;
        assertTrue(Shop.useBankedRefill());
        assertEquals(Lives.MAX, p().lives);
        assertEquals(0, Shop.bankedRefills());
        assertFalse(Shop.useBankedRefill());
    }

    @Test public void pendingPaymentGrantsOnlyWhenPaid() {
        p().lives = 0;
        play.complete(REFILL, "tp", true);
        assertEquals("ödeme beklerken can verilmez", 0, p().lives);
        assertEquals(Shop.Offer.PENDING, Shop.offer(REFILL));
        assertTrue(events.contains("pending"));
        assertTrue("bekleyen satın alma tüketilmez", play.consumed.isEmpty());
        play.complete(REFILL, "tp", false);
        assertEquals(Lives.MAX, p().lives);
        assertEquals(Shop.Offer.LIVES_FULL, Shop.offer(REFILL));

        play.complete(ADS, "ta", true);
        assertFalse(Shop.adsRemoved());
        assertEquals(Shop.Offer.PENDING, Shop.offer(ADS));
        play.refresh();
        assertEquals("bekleme sorguda da sürer", Shop.Offer.PENDING, Shop.offer(ADS));
        assertTrue("bekleyen satın alma onaylanmaz", play.acked.isEmpty());
        play.complete(ADS, "ta", false);
        assertTrue(Shop.adsRemoved());
    }

    @Test public void tamperedStateIsIgnoredButPlayRestoresIt() {
        play.complete(ADS, "t", false);
        android.content.SharedPreferences sp = ctx.getSharedPreferences("isik_yolu_magaza", Context.MODE_PRIVATE);
        String json = sp.getString("state", null);
        assertNotNull(json);
        sp.edit().putString("state", json.replace("\"bank\":0", "\"bank\":50")).commit();
        Shop.reloadForTests();
        assertFalse("imzası tutmayan kayıt yok sayılır", Shop.adsRemoved());
        assertEquals(0, Shop.bankedRefills());
        Shop.start(ctx);
        assertTrue("Play'deki satın alma geri gelir", Shop.adsRemoved());
    }

    @Test public void offerStates() {
        play.unavailable = true;
        assertEquals(Shop.Offer.UNAVAILABLE, Shop.offer(ADS));
        assertEquals(Shop.Offer.UNAVAILABLE, Shop.offer(REFILL));
        play.unavailable = false;
        play.loaded = false;
        assertEquals(Shop.Offer.LOADING, Shop.offer(ADS));
        play.loaded = true;
        play.prices.remove(REFILL); // Console'da etkin değil
        p().lives = 0;
        assertEquals(Shop.Offer.UNAVAILABLE, Shop.offer(REFILL));
        assertEquals(Shop.Offer.BUY, Shop.offer(ADS));
    }

    @Test public void restoreReportsResult() {
        Shop.restore();
        assertEquals(List.of("restore:false"), events);
        events.clear();
        play.owned.add(new BillingProvider.Order(ADS, "other-device", true, false, true));
        Shop.restore();
        assertTrue(Shop.adsRemoved());
        assertEquals(List.of("ads", "restore:true"), events);
    }

    @Test public void purchaseSignatureVerification() throws Exception {
        KeyPairGenerator g = KeyPairGenerator.getInstance("RSA");
        g.initialize(2048);
        KeyPair kp = g.generateKeyPair();
        String key = Base64.getEncoder().encodeToString(kp.getPublic().getEncoded());
        String data = "{\"productId\":\"remove_ads\",\"purchaseToken\":\"abc\"}";
        Signature s = Signature.getInstance("SHA1withRSA");
        s.initSign(kp.getPrivate());
        s.update(data.getBytes(StandardCharsets.UTF_8));
        String sig = Base64.getEncoder().encodeToString(s.sign());
        assertTrue(PurchaseVerifier.verify(key, data, sig));
        assertFalse("değiştirilmiş veri", PurchaseVerifier.verify(key, data.replace("abc", "abd"), sig));
        assertFalse("imza yok", PurchaseVerifier.verify(key, data, ""));
        assertFalse("bozuk anahtar", PurchaseVerifier.verify("bozuk", data, sig));
        assertTrue("anahtar verilmediyse doğrulama kapalı", PurchaseVerifier.verify("", data, null));
    }
}
