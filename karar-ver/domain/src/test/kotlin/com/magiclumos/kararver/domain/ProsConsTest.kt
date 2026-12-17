package com.magiclumos.kararver.domain

import kotlin.test.Test
import kotlin.test.assertEquals

class ProsConsTest {
    @Test
    fun `summary sums importance and ignores blank items`() {
        val s = ProsCons.summarize(
            "a",
            listOf(
                ProConItem(ProConKind.PRO, "Ucuz", 5),
                ProConItem(ProConKind.PRO, "  ", 5),
                ProConItem(ProConKind.CON, "Uzak", 2),
                ProConItem(ProConKind.CON, "Gürültülü", 9),
            ),
        )
        assertEquals(1, s.proCount); assertEquals(2, s.conCount)
        assertEquals(5, s.proWeight); assertEquals(7, s.conWeight); assertEquals(-2, s.balance)
    }

    @Test
    fun `leaders handle ties and empty`() {
        val a = ProsConsSummary("a", 1, 0, 3, 0)
        val b = ProsConsSummary("b", 2, 1, 5, 2)
        val c = ProsConsSummary("c", 0, 1, 0, 1)
        assertEquals(listOf("a", "b"), ProsCons.leaders(listOf(a, b, c)))
        assertEquals(emptyList(), ProsCons.leaders(listOf(ProsConsSummary("x", 0, 0, 0, 0))))
    }
}
