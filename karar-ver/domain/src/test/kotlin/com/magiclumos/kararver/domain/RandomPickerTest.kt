package com.magiclumos.kararver.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs
import kotlin.test.assertTrue

class RandomPickerTest {

    @Test
    fun `deterministic source selects the given index`() {
        val picker = RandomPicker { bound -> bound - 1 }
        val r = picker.pick(listOf("A", "B", "C"))
        assertEquals(PickResult.Picked(2, "C"), r)
    }

    @Test
    fun `every option is a reachable candidate`() {
        val options = listOf("Pizza", "Döner", "Salata", "Makarna")
        val picker = RandomPicker(SeededRandomSource(42))
        val seen = mutableSetOf<Int>()
        repeat(500) { (picker.pick(options) as PickResult.Picked).index.let(seen::add) }
        assertEquals(options.indices.toSet(), seen)
    }

    @Test
    fun `distribution is roughly uniform with secure source`() {
        val picker = RandomPicker(SecureRandomSource())
        val counts = IntArray(3)
        val n = 30_000
        repeat(n) { counts[(picker.pick(listOf("a", "b", "c")) as PickResult.Picked).index]++ }
        counts.forEach { assertTrue(it in 9_000..11_000, "dağılım: ${counts.toList()}") }
    }

    @Test
    fun `two options is the minimum`() {
        val picker = RandomPicker(SeededRandomSource(1))
        assertEquals(PickResult.Invalid(PickError.TooFewOptions), picker.pick(listOf("tek")))
        assertEquals(PickResult.Invalid(PickError.TooFewOptions), picker.pick(emptyList()))
        assertIs<PickResult.Picked>(picker.pick(listOf("a", "b")))
    }

    @Test
    fun `blank option is rejected`() {
        val picker = RandomPicker(SeededRandomSource(1))
        assertEquals(PickResult.Invalid(PickError.BlankOption), picker.pick(listOf("a", "  ")))
    }

    @Test
    fun `yes no uses both outcomes`() {
        val picker = RandomPicker(SeededRandomSource(7))
        val results = (1..200).map { picker.yesNo() }.toSet()
        assertEquals(setOf(true, false), results)
        assertEquals(true, RandomPicker { 0 }.yesNo())
        assertEquals(false, RandomPicker { 1 }.yesNo())
    }
}
