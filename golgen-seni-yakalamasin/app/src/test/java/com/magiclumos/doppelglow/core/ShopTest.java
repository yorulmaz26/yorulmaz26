package com.magiclumos.doppelglow.core;

import static org.junit.Assert.*;
import org.junit.Test;

/** Uygulama içi satın alma ödülleri: reklamsız sürüm, can doldurma, çift ödül koruması, iade ve kayıt. */
public class ShopTest {
    private static Progress fresh(EnergyTest.Clock c) {
        Progress p = new Progress();
        p.energy.tick(c);
        return p;
    }

    @Test public void productIdsMatchPlayConsole() {
        assertEquals("remove_ads", Shop.REMOVE_ADS);
        assertEquals("lives_refill", Shop.LIVES_REFILL);
        assertTrue(Shop.isConsumable(Shop.LIVES_REFILL));
        assertFalse(Shop.isConsumable(Shop.REMOVE_ADS));
        assertFalse(Shop.isKnown("bilinmeyen"));
    }

    @Test public void removeAdsIsPermanentAndIdempotent() {
        EnergyTest.Clock c = new EnergyTest.Clock();
        Progress p = fresh(c);
        assertFalse(p.adsRemoved);
        assertEquals(Shop.Grant.ADS_REMOVED, Shop.grant(p, Shop.REMOVE_ADS, "t1", c));
        assertTrue(p.adsRemoved);
        assertEquals(Shop.Grant.ALREADY_OWNED, Shop.grant(p, Shop.REMOVE_ADS, "t1", c));
        assertTrue(p.adsRemoved);
    }

    @Test public void livesRefillFillsToMax() {
        EnergyTest.Clock c = new EnergyTest.Clock();
        Progress p = fresh(c);
        for (int i = 0; i < GameConfig.MAX_LIVES; i++) assertTrue(p.energy.consume(c));
        assertEquals(0, p.energy.lives);
        int diamonds = p.diamonds;
        assertEquals(Shop.Grant.LIVES_REFILLED, Shop.grant(p, Shop.LIVES_REFILL, "tokA", c));
        assertEquals(GameConfig.MAX_LIVES, p.energy.lives);
        assertEquals(0, p.energy.msToNext(c));
        assertEquals(diamonds, p.diamonds);
    }

    @Test public void sameTokenIsNeverGrantedTwice() {
        EnergyTest.Clock c = new EnergyTest.Clock();
        Progress p = fresh(c);
        p.energy.consume(c); p.energy.consume(c);
        assertEquals(Shop.Grant.LIVES_REFILLED, Shop.grant(p, Shop.LIVES_REFILL, "tokA", c));
        p.energy.consume(c);
        // Tüketim başarısız olup Google Play aynı satın almayı tekrar bildirirse
        assertEquals(Shop.Grant.DUPLICATE, Shop.grant(p, Shop.LIVES_REFILL, "tokA", c));
        assertEquals(GameConfig.MAX_LIVES - 1, p.energy.lives);
        // Yeni satın alma (yeni jeton) yine verilir
        assertEquals(Shop.Grant.LIVES_REFILLED, Shop.grant(p, Shop.LIVES_REFILL, "tokB", c));
        assertEquals(GameConfig.MAX_LIVES, p.energy.lives);
        assertEquals(Shop.Grant.DUPLICATE, Shop.grant(p, Shop.LIVES_REFILL, "", c));
    }

    @Test public void fullLivesGiveDiamondsInstead() {
        EnergyTest.Clock c = new EnergyTest.Clock();
        Progress p = fresh(c);
        assertEquals(GameConfig.MAX_LIVES, p.energy.lives);
        assertEquals(Shop.Grant.DIAMONDS_INSTEAD, Shop.grant(p, Shop.LIVES_REFILL, "tokFull", c));
        assertEquals(GameConfig.LIFE_REFILL_COST, p.diamonds);
    }

    @Test public void unknownProductGivesNothing() {
        EnergyTest.Clock c = new EnergyTest.Clock();
        Progress p = fresh(c);
        assertEquals(Shop.Grant.UNKNOWN, Shop.grant(p, "coins_1000", "x", c));
        assertFalse(p.adsRemoved);
        assertEquals(0, p.diamonds);
    }

    @Test public void tokenListIsBounded() {
        EnergyTest.Clock c = new EnergyTest.Clock();
        Progress p = fresh(c);
        for (int i = 0; i < 50; i++) Shop.grant(p, Shop.LIVES_REFILL, "tok" + i, c);
        assertEquals(Shop.MAX_TOKENS, p.iapTokens.split(",").length);
        assertTrue(Shop.hasToken(p, "tok49"));
        assertFalse(Shop.hasToken(p, "tok0"));
    }

    @Test public void syncRevokesRefundAndRestoresOnNewDevice() {
        Progress p = new Progress();
        assertTrue(Shop.syncOwned(p, true));     // yeni cihaz / yeniden kurulum: geri yüklendi
        assertTrue(p.adsRemoved);
        assertFalse(Shop.syncOwned(p, true));
        assertTrue(Shop.syncOwned(p, false));    // iade edildi
        assertFalse(p.adsRemoved);
    }

    @Test public void purchasesSurviveSaveLoadAndReset() {
        EnergyTest.Clock c = new EnergyTest.Clock();
        Progress p = fresh(c);
        Shop.grant(p, Shop.REMOVE_ADS, "t", c);
        Shop.grant(p, Shop.LIVES_REFILL, "tokS", c);
        MemoryStore s = new MemoryStore();
        p.save(s);
        Progress q = new Progress();
        q.load(s);
        assertFalse(q.saveTampered);
        assertTrue(q.adsRemoved);
        assertTrue(Shop.hasToken(q, "tokS"));
        q.resetAll();                             // ilerleme sıfırlama satın almaları silmez
        assertTrue(q.adsRemoved);
        assertTrue(Shop.hasToken(q, "tokS"));
    }

    @Test public void editingSaveToRemoveAdsIsDetected() {
        Progress p = new Progress();
        MemoryStore s = new MemoryStore();
        p.save(s);
        s.putInt("adsRemoved", 1);                // kayıt dosyası elle değiştirildi
        Progress q = new Progress();
        q.load(s);
        assertTrue(q.saveTampered);
        assertFalse(q.adsRemoved);
    }

    @Test public void oldVersionSaveWithoutShopKeysStillValid() {
        Progress p = new Progress();
        MemoryStore s = new MemoryStore();
        p.save(s);
        s.map.remove("adsRemoved");
        s.map.remove("iapTokens");
        // 1.1.0 kaydının imzası yeni anahtarlar olmadan hesaplanmıştı
        java.util.TreeMap<String, String> raw = new java.util.TreeMap<>();
        for (java.util.Map.Entry<String, Object> e : s.map.entrySet()) {
            if (e.getKey().equals(Progress.SIG_KEY)) continue;
            raw.put(e.getKey(), (e.getValue() instanceof Integer ? "i" : "s") + e.getValue());
        }
        s.putString(Progress.SIG_KEY, Progress.signature(raw));
        Progress q = new Progress();
        q.load(s);
        assertFalse(q.saveTampered);
        assertFalse(q.adsRemoved);
        assertEquals("", q.iapTokens);
    }
}
