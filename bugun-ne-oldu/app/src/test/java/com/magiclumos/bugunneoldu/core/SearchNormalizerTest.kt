package com.magiclumos.bugunneoldu.core

import com.magiclumos.bugunneoldu.core.text.SearchNormalizer
import kotlin.test.assertEquals
import kotlin.test.assertNull
import org.junit.Test

class SearchNormalizerTest {
    @Test fun turkishCaseAndLettersFold() {
        assertEquals("istanbul", SearchNormalizer.normalize("İSTANBUL"))
        assertEquals("istanbul", SearchNormalizer.normalize("İstanbul"))
        assertEquals("isik", SearchNormalizer.normalize("IŞIK"))
        assertEquals("sule ile cay ictik", SearchNormalizer.normalize("Şule ile  Çay içtik"))
        assertEquals("gunes oglu", SearchNormalizer.normalize("Güneş Oğlu"))
    }

    @Test fun likeQueryEscapesWildcards() {
        assertEquals("%100\\% mutlu%", SearchNormalizer.toLikeQuery("100% Mutlu"))
        assertEquals("%a\\_b%", SearchNormalizer.toLikeQuery("a_b"))
        assertNull(SearchNormalizer.toLikeQuery("   "))
    }

    @Test fun entryTextCombinesFields() {
        assertEquals("deniz kenari harika bir gun", SearchNormalizer.forEntry("Deniz Kenarı", "bir gün", "Harika"))
    }
}
