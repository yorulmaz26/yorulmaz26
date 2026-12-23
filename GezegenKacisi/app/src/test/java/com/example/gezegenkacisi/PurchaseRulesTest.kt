package com.example.gezegenkacisi

import com.example.gezegenkacisi.PurchaseRules.Action
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Satın alma kararları: neyin ne zaman verildiği, onaylandığı ve tüketildiği. */
class PurchaseRulesTest {
    private val P = PurchaseRules.PURCHASED
    private val W = PurchaseRules.PENDING

    @Test fun removeAdsIsGrantedAndAcknowledgedOnce() {
        assertEquals(Action.GRANT_NO_ADS_AND_ACKNOWLEDGE, PurchaseRules.decide(Products.REMOVE_ADS, P, acknowledged = false))
        assertEquals("onaylanmış satın alım yeniden onaylanmaz", Action.GRANT_NO_ADS, PurchaseRules.decide(Products.REMOVE_ADS, P, acknowledged = true))
    }

    @Test fun livesRefillIsConsumedBeforeGranting() {
        assertEquals(Action.CONSUME_THEN_REFILL, PurchaseRules.decide(Products.LIVES_REFILL, P, acknowledged = false))
    }

    @Test fun pendingPaymentGrantsNothing() {
        assertEquals(Action.WAIT_PENDING, PurchaseRules.decide(Products.REMOVE_ADS, W, false))
        assertEquals(Action.WAIT_PENDING, PurchaseRules.decide(Products.LIVES_REFILL, W, false))
    }

    @Test fun unknownStateOrProductIsIgnored() {
        assertEquals(Action.IGNORE, PurchaseRules.decide(Products.REMOVE_ADS, 0, false))
        assertEquals(Action.IGNORE, PurchaseRules.decide("baska_urun", P, false))
    }

    @Test fun restoreReadsOwnershipFromPlay() {
        assertTrue(PurchaseRules.ownsNoAds(listOf(Products.REMOVE_ADS to P)))
        assertFalse("bekleyen ödeme sahiplik sayılmaz", PurchaseRules.ownsNoAds(listOf(Products.REMOVE_ADS to W)))
        assertFalse("iade edilen ürün listede yok", PurchaseRules.ownsNoAds(emptyList()))
        assertFalse(PurchaseRules.ownsNoAds(listOf(Products.LIVES_REFILL to P)))
    }

    @Test fun productIdsMatchPlayConsole() {
        assertEquals(listOf("remove_ads", "lives_refill"), Products.ALL)
    }
}
