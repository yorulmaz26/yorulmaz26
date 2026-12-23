package com.besaniyelik.dunya

import com.besaniyelik.dunya.ads.AdDirector
import com.besaniyelik.dunya.billing.*
import com.besaniyelik.dunya.progress.*
import org.junit.jupiter.api.DisplayName
import org.junit.jupiter.api.Test
import java.nio.file.Files
import kotlin.test.*

/** Deneme mağazası: satın almalar elle sonuçlandırılır. */
class TestBilling(var prices: Map<String, String> = mapOf(Products.REMOVE_ADS to "₺49,99", Products.LIVES_REFILL to "₺9,99")) : BillingService {
    var listener: BillingListener? = null
    val launched = ArrayList<String>()
    var restores = 0
    override fun start(listener: BillingListener) { this.listener = listener }
    override fun price(productId: String) = prices[productId]
    override fun launch(productId: String) { launched += productId }
    override fun restore() { restores++ }
}

/** Uygulama içi satın almalar: reklamsız sürüm, can paketi, geri yükleme ve iade. */
class PurchaseTest {
    private class Env {
        val dir = Files.createTempDirectory("satin").toFile()
        val profile = ProfileService(SaveManager(FileSaveStorage(dir)), FixedClock(20000))
        val lives = LifeService(profile, FakeTime())
        val billing = TestBilling()
        val store = Store(billing, profile) { lives }
        val ads = TestAds()
        var time = 10_000_000L
        val director = AdDirector(ads, profile) { time }.also { it.store = store }
        val notes = ArrayList<String>()
        init { store.notify = { notes += it }; store.start() }
        fun reload() = ProfileService(SaveManager(FileSaveStorage(dir)), FixedClock(20000))
    }

    @DisplayName("Reklamsız sürüm: geçiş reklamı ve afiş kalkar, isteğe bağlı ödüllü reklam kalır; kayıtta kalıcı")
    @Test fun removeAds() {
        val e = Env()
        for (id in 1..20) e.profile.onLevelResult(LevelResult(testLevel(id), true, 3, 30, 30, 0, 1800, 20, 6, 0, false))
        repeat(5) { e.director.onBreakEarned() }
        e.time += 30 * 60_000L // oturumun ilk dakikaları geçti
        assertTrue(e.director.interstitialDue(), "satın almadan önce koşullar sağlanınca geçiş reklamı var")
        e.store.buy(Products.REMOVE_ADS)
        assertEquals(listOf(Products.REMOVE_ADS), e.billing.launched)
        e.billing.listener!!.onOwned(Products.REMOVE_ADS, restored = false)
        assertTrue(e.store.adsRemoved)
        assertFalse(e.director.interstitialDue(), "reklamsız sürümde geçiş reklamı yok")
        var cont = 0; e.director.atBreak { cont++ }; assertEquals(1, cont); assertEquals(0, e.ads.interstitialShown)
        e.director.setBanner(true); assertEquals(0, e.director.bannerHeightPx)
        assertTrue(e.director.rewardedReady, "ödüllü reklam isteğe bağlı olarak kullanılabilir kalır")
        assertTrue("purchase.success" in e.notes)
        assertTrue(e.reload().data.purchases.adsRemoved, "kayıtta kalıcı")
    }

    @DisplayName("Can paketi: canları doldurur; aynı satın alma jetonu iki kez ödül vermez")
    @Test fun livesRefill() {
        val e = Env(); e.lives.update()
        while (e.lives.lives > 0) e.lives.tryStart(50)
        e.store.buy(Products.LIVES_REFILL)
        e.billing.listener!!.onConsumed(Products.LIVES_REFILL, "jeton-1")
        assertEquals(GameConfig.MAX_LIVES, e.lives.lives)
        while (e.lives.lives > 0) e.lives.tryStart(50)
        e.billing.listener!!.onConsumed(Products.LIVES_REFILL, "jeton-1") // tekrar gelen aynı satın alma
        assertEquals(0, e.lives.lives, "aynı jeton tekrar işlenmez")
        e.billing.listener!!.onConsumed(Products.LIVES_REFILL, "jeton-2")
        assertEquals(GameConfig.MAX_LIVES, e.lives.lives)
        assertEquals(2, e.reload().data.purchases.livesRefills)
    }

    @DisplayName("Geri yükleme: Play'deki kayıt esastır (yeni cihaz geri gelir, iade edilen kalkar); sorgu hatası bir şey değiştirmez")
    @Test fun restoreAndRefund() {
        val e = Env()
        e.store.restore(); assertEquals(1, e.billing.restores)
        e.billing.listener!!.onRestoreResult(setOf(Products.REMOVE_ADS))
        assertTrue(e.store.adsRemoved); assertEquals("purchase.restored", e.notes.last())
        e.billing.listener!!.onRestoreResult(null) // çevrimdışı: değişmez
        assertTrue(e.store.adsRemoved)
        e.billing.listener!!.onRestoreResult(emptySet()) // iade edildi
        assertFalse(e.store.adsRemoved)
    }

    @DisplayName("Mağaza yokken ya da fiyat gelmemişken satın alma başlatılmaz; bekleyen ödeme ödül vermez")
    @Test fun unavailableAndPending() {
        val e = Env()
        e.billing.prices = emptyMap()
        e.store.buy(Products.REMOVE_ADS)
        assertTrue(e.billing.launched.isEmpty()); assertEquals("store.unavailable", e.notes.last())
        e.billing.listener!!.onPending(Products.REMOVE_ADS)
        assertFalse(e.store.adsRemoved); assertEquals("purchase.pending", e.notes.last())
        e.billing.listener!!.onFailed(Products.REMOVE_ADS, cancelled = true)
        assertEquals("purchase.pending", e.notes.last(), "vazgeçmek hata bildirimi göstermez")
        val none = Store(BillingService.NONE, e.profile) { e.lives }
        assertFalse(none.supported); assertFalse(none.available(Products.REMOVE_ADS))
    }
}
