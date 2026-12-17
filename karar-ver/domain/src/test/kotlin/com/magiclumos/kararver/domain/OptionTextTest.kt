package com.magiclumos.kararver.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class OptionTextTest {
    @Test
    fun `multi line input gives one option per line`() {
        assertEquals(listOf("Elma", "Armut", "Kiraz"), OptionText.parseLines("Elma\n\n  Armut \r\nKiraz\n"))
    }

    @Test
    fun `duplicate detection ignores case and spacing with Turkish rules`() {
        assertTrue(OptionText.isDuplicate(listOf("İstanbul"), " istanbul "))
        assertTrue(OptionText.isDuplicate(listOf("Iğdır"), "ığdır"))
        assertTrue(OptionText.isDuplicate(listOf("Film  izle"), "film izle"))
        assertFalse(OptionText.isDuplicate(listOf("Film"), "Dizi"))
        assertFalse(OptionText.isDuplicate(listOf("Film"), "   "))
    }

    @Test
    fun `duplicatesIn lists repeated keys`() {
        assertEquals(setOf("a"), OptionText.duplicatesIn(listOf("A", "b", "a ")))
    }
}
