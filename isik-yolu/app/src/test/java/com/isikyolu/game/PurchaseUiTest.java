package com.isikyolu.game;

import static org.junit.Assert.*;
import static org.robolectric.Shadows.shadowOf;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.os.Looper;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import com.isikyolu.engine.Lives;
import com.isikyolu.engine.Progress;
import com.isikyolu.game.billing.Billing;
import com.isikyolu.game.billing.BillingProvider;
import com.isikyolu.game.billing.Shop;
import com.isikyolu.game.screens.GameScreen;
import com.isikyolu.game.screens.MarketScreen;
import com.isikyolu.game.screens.MenuScreen;
import com.isikyolu.game.screens.SettingsScreen;
import com.isikyolu.game.ui.Overlay;

import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.Robolectric;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.annotation.Config;
import org.robolectric.annotation.GraphicsMode;
import org.robolectric.annotation.LooperMode;

import java.io.File;
import java.io.FileOutputStream;
import java.time.Duration;
import java.util.function.BooleanSupplier;

/**
 * Google Play satın almalarının arayüzü (sahte Play ile; gerçek ödeme yapılmaz): Premium sekmesi, reklamsız sürümün
 * reklamları kaldırması, "can kalmadı" penceresinden can doldurma, ayarlardan geri yükleme ve Play yokken davranış.
 */
@RunWith(RobolectricTestRunner.class)
@Config(sdk = 34, qualifiers = "w392dp-h850dp-xxhdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@LooperMode(LooperMode.Mode.PAUSED)
public class PurchaseUiTest {
    private MainActivity act;
    private FakeAds ads;
    private FakeBilling play;

    @Before public void setUp() {
        com.isikyolu.game.i18n.L.override = "tr";
        ads = new FakeAds();
        com.isikyolu.game.ads.Ads.setForTests(ads);
    }

    @After public void tearDown() {
        com.isikyolu.game.i18n.L.override = null;
        com.isikyolu.game.ads.Ads.resetForTests();
        Shop.resetForTests();
        Billing.resetForTests();
    }

    private void idle(long ms) { shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(ms)); }

    private void waitFor(String what, BooleanSupplier cond) throws InterruptedException {
        for (int i = 0; i < 700 && !cond.getAsBoolean(); i++) { Thread.sleep(15); idle(20); }
        assertTrue("beklenen durum oluşmadı: " + what, cond.getAsBoolean());
    }

    private void start(boolean withPlay) throws Exception {
        if (withPlay) { play = new FakeBilling(); Billing.setForTests(play); }
        act = Robolectric.buildActivity(MainActivity.class).setup().get();
        idle(100);
        waitFor("bölümler yüklendi", () -> Game.levels() != null);
        waitFor("ana menü", () -> act.currentScreen() instanceof MenuScreen);
        idle(800);
        Progress p = Game.progress();
        p.tutorialSeen = true;
        for (int i = 1; i <= 20; i++) { p.stars[i] = 3; p.bestMoves[i] = Game.levels().get(i).optimal; }
    }

    private void shot(String name) {
        String dir = System.getProperty("screens.dir");
        if (dir == null) return;
        View root = act.getWindow().getDecorView();
        Bitmap b = Bitmap.createBitmap(root.getWidth(), root.getHeight(), Bitmap.Config.ARGB_8888);
        Canvas frame = new Canvas(b);
        for (int i = 0; i < 45; i++) { idle(16); root.draw(frame); }
        b.eraseColor(0);
        root.draw(new Canvas(b));
        new File(dir).mkdirs();
        try (FileOutputStream o = new FileOutputStream(new File(dir, name + ".png"))) { b.compress(Bitmap.CompressFormat.PNG, 100, o); }
        catch (Exception e) { throw new RuntimeException(e); }
    }

    private Overlay topOverlay() {
        ViewGroup r = act.overlayLayer();
        for (int i = r.getChildCount() - 1; i >= 0; i--)
            if (r.getChildAt(i) instanceof Overlay && !((Overlay) r.getChildAt(i)).isClosing()) return (Overlay) r.getChildAt(i);
        return null;
    }

    private void closeOverlays() {
        Overlay o;
        while ((o = topOverlay()) != null) { o.dismiss(); idle(400); }
    }

    private static View findText(View v, String prefix) {
        if (v == null) return null;
        if (v instanceof TextView && v.isShown() && ((TextView) v).getText().toString().startsWith(prefix)) return v;
        if (v instanceof ViewGroup) for (int i = 0; i < ((ViewGroup) v).getChildCount(); i++) {
            View r = findText(((ViewGroup) v).getChildAt(i), prefix);
            if (r != null) return r;
        }
        return null;
    }

    /** Metne en yakın tıklanabilir ata (düğme). */
    private static View clickableFor(View v) {
        while (v != null && !v.isClickable()) v = v.getParent() instanceof View ? (View) v.getParent() : null;
        return v;
    }

    private void tap(View root, String text) {
        View t = findText(root, text);
        assertNotNull("bulunamadı: " + text, t);
        View c = clickableFor(t);
        assertNotNull("tıklanamıyor: " + text, c);
        c.performClick();
        idle(300);
    }

    @Test public void premiumTabRemovesAdsEverywhere() throws Exception {
        start(true);
        act.goLevels();
        idle(600);
        assertTrue("reklamsız sürümden önce banner var", act.bannerHeight() > 0);
        Game.progress().lives = Lives.MAX;
        act.goMarket(MarketScreen.TAB_PREMIUM);
        idle(700);
        assertNotNull("canlar doluyken doldurma alınamaz", findText(act.currentScreen(), "Canlar dolu"));
        Game.progress().lives = 2;
        act.goMarket(MarketScreen.TAB_PREMIUM);
        idle(700);
        assertNotNull(findText(act.currentScreen(), "Reklamsız Sürüm"));
        assertNotNull("Play'den gelen fiyat", findText(act.currentScreen(), "₺49,99"));
        assertNotNull("can doldurma fiyatı", findText(act.currentScreen(), "₺19,99"));
        assertNotNull(findText(act.currentScreen(), "Satın Alımları Geri Yükle"));
        shot("21_premium");
        tap(act.currentScreen(), "₺49,99");
        assertEquals("Play satın alma penceresi açıldı", java.util.List.of(BillingProvider.REMOVE_ADS), play.launched);
        // Play satın almayı bitirdi
        play.complete(BillingProvider.REMOVE_ADS, "t-ads", false);
        idle(500);
        assertNotNull("teşekkür bildirimi", findText(act.overlayLayer(), "Reklamsız sürüm etkin"));
        assertNotNull("kart sahip olunduğunu gösterir", findText(act.currentScreen(), "Sahipsin"));
        assertEquals(java.util.List.of("t-ads"), play.acked);
        shot("22_premium_sahip");
        // banner kaldırıldı, geçiş reklamı gösterilmez
        act.goLevels();
        idle(600);
        assertEquals("reklamsız sürümde banner yok", 0, act.bannerHeight());
        Progress p = Game.progress();
        p.adLevelsSince = 10;
        p.adLastWall = 0;
        p.adLastReward = 0;
        boolean[] next = {false};
        act.afterLevel(15, () -> next[0] = true);
        assertTrue(next[0]);
        assertEquals("reklamsız sürümde geçiş reklamı yok", 0, ads.interstitials);
        // ayarlar: "Reklamları Kaldır" gizli, durum satırı var
        act.goSettings();
        idle(600);
        assertNull(findText(act.currentScreen(), "Reklamları Kaldır"));
        assertNotNull(findText(act.currentScreen(), "Satın Alımları Geri Yükle"));
        // Play iade etti: sonraki açılışta reklamlar geri gelir
        play.revoke(BillingProvider.REMOVE_ADS);
        Shop.reloadForTests();
        Shop.start(act);
        idle(300);
        assertFalse(Shop.adsRemoved());
        act.goLevels();
        idle(600);
        assertTrue("iade sonrası banner geri gelir", act.bannerHeight() > 0);
    }

    @Test public void noLivesDialogRefillOpensTheLevel() throws Exception {
        start(true);
        Progress p = Game.progress();
        p.lives = 0;
        p.attemptLevel = 0;
        act.goLevel(15);
        idle(600);
        Overlay o = topOverlay();
        assertNotNull("can kalmadı penceresi", o);
        assertNotNull("gerçek parayla doldurma düğmesi", findText(o, "Canları doldur · ₺19,99"));
        shot("23_can_kalmadi_doldur");
        tap(o, "Canları doldur · ₺19,99");
        assertEquals(java.util.List.of(BillingProvider.LIVES_REFILL), play.launched);
        // kullanıcı vazgeçti: pencere açık kalır, bilgi verilir
        play.flowResult(BillingProvider.Result.CANCELED);
        idle(200);
        assertNotNull(findText(act.overlayLayer(), "Satın alma iptal edildi"));
        assertNotNull(topOverlay());
        // ödeme tamamlandı: canlar dolar, pencere kapanır, bölüm açılır
        play.complete(BillingProvider.LIVES_REFILL, "t-refill", false);
        idle(800);
        assertTrue("bölüm açıldı", act.currentScreen() instanceof GameScreen);
        assertTrue("canlar dolduruldu", p.lives >= Lives.MAX - 1);
        assertEquals("tüketildi (yeniden alınabilir)", java.util.List.of("t-refill"), play.consumed);
        assertNotNull(findText(act.overlayLayer(), "Canlar dolduruldu"));
    }

    @Test public void bankedRefillIsUsedInsteadOfTheDialog() throws Exception {
        start(true);
        Progress p = Game.progress();
        p.lives = Lives.MAX;
        play.complete(BillingProvider.LIVES_REFILL, "t-bank", false); // canlar doluyken geldi: saklanır
        idle(300);
        assertEquals(1, Shop.bankedRefills());
        act.goMarket(2);
        idle(600);
        assertNotNull("saklanan doldurma bilgisi", findText(act.currentScreen(), "Saklanan doldurma: 1"));
        p.lives = 0;
        p.attemptLevel = 0;
        act.goLevel(15);
        idle(600);
        assertTrue("pencere yerine saklanan doldurma kullanıldı", act.currentScreen() instanceof GameScreen);
        assertEquals(0, Shop.bankedRefills());
    }

    @Test public void restoreFromSettings() throws Exception {
        start(true);
        act.goSettings();
        idle(600);
        assertNotNull(findText(act.currentScreen(), "Reklamları Kaldır"));
        // başka cihazda satın alınmış (Play'de var, bu cihazda kayıt yok)
        play.owned.add(new BillingProvider.Order(BillingProvider.REMOVE_ADS, "t-other", true, false, true));
        tap(act.currentScreen(), "Satın Alımları Geri Yükle");
        idle(400);
        assertTrue(Shop.adsRemoved());
        assertNotNull(findText(act.overlayLayer(), "Reklamsız sürüm etkin"));
        assertNull("düğme kalktı", findText(act.currentScreen(), "Reklamları Kaldır"));
        assertTrue(act.currentScreen() instanceof SettingsScreen);
    }

    @Test public void withoutGooglePlayNothingIsOffered() throws Exception {
        start(false); // NoBilling: Play Faturalandırma yok (ör. Play dışından kurulum)
        Progress p = Game.progress();
        p.lives = 0;
        p.attemptLevel = 0;
        act.goLevel(15);
        idle(600);
        assertNotNull(topOverlay());
        assertNull("Play yokken gerçek para düğmesi yok", findText(topOverlay(), "Canları doldur"));
        closeOverlays();
        p.lives = 3;
        act.goMarket(2);
        idle(600);
        assertNull("can sekmesinde gerçek para kartı yok", findText(act.currentScreen(), "Can Doldurma Paketi"));
        act.goMarket(MarketScreen.TAB_PREMIUM);
        idle(600);
        assertNotNull("açıklama", findText(act.currentScreen(), "Satın alma şu an kullanılamıyor"));
        tap(act.currentScreen(), "Kullanılamıyor");
        assertNotNull(findText(act.overlayLayer(), "Satın alma şu an kullanılamıyor."));
        assertFalse(Shop.adsRemoved());
    }
}
