package com.magiclumos.kararver.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs
import kotlin.test.assertTrue

class WeightedScoringTest {
    private val options = listOf(OptionInput("a", "Ev A"), OptionInput("b", "Ev B"))
    private val criteria = listOf(CriterionInput("fiyat", "Fiyat", 5), CriterionInput("konum", "Konum", 2))

    @Test
    fun `weighted totals are score times weight summed`() {
        val scores = mapOf(("a" to "fiyat") to 4, ("a" to "konum") to 2, ("b" to "fiyat") to 3, ("b" to "konum") to 5)
        val r = assertIs<ScoringOutcome.Computed>(WeightedScoring.compute(options, criteria, scores))
        // A: 4*5 + 2*2 = 24 ; B: 3*5 + 5*2 = 25
        assertEquals(listOf("b", "a"), r.ranking.map { it.optionKey })
        assertEquals(listOf(25, 24), r.ranking.map { it.total })
        assertEquals(listOf("b"), r.leaderKeys)
        assertEquals(35, r.maxPossible)
        assertEquals(listOf(15, 10), r.ranking.first().lines.map { it.contribution })
    }

    @Test
    fun `tie is reported without forcing a winner`() {
        val scores = mapOf(("a" to "fiyat") to 3, ("a" to "konum") to 3, ("b" to "fiyat") to 3, ("b" to "konum") to 3)
        val r = assertIs<ScoringOutcome.Computed>(WeightedScoring.compute(options, criteria, scores))
        assertTrue(r.isTie)
        assertEquals(listOf("a", "b"), r.leaderKeys)
    }

    @Test
    fun `missing scores are errors not zeros`() {
        val scores = mapOf(("a" to "fiyat") to 4, ("a" to "konum") to null, ("b" to "fiyat") to 3)
        val r = assertIs<ScoringOutcome.Invalid>(WeightedScoring.compute(options, criteria, scores))
        assertEquals(
            listOf(ScoringError.MissingScore("a", "konum"), ScoringError.MissingScore("b", "konum")),
            r.errors,
        )
    }

    @Test
    fun `single or empty option lists are rejected`() {
        val r1 = assertIs<ScoringOutcome.Invalid>(WeightedScoring.compute(options.take(1), criteria, mapOf(("a" to "fiyat") to 1, ("a" to "konum") to 1)))
        assertEquals(listOf<ScoringError>(ScoringError.TooFewOptions), r1.errors)
        val r2 = assertIs<ScoringOutcome.Invalid>(WeightedScoring.compute(emptyList(), emptyList(), emptyMap()))
        assertEquals(listOf(ScoringError.TooFewOptions, ScoringError.NoCriteria), r2.errors)
    }

    @Test
    fun `blank labels invalid weights and out of range scores are reported`() {
        val opts = listOf(OptionInput("a", " "), OptionInput("b", "B"))
        val crit = listOf(CriterionInput("c", "", 9))
        val r = assertIs<ScoringOutcome.Invalid>(WeightedScoring.compute(opts, crit, mapOf(("a" to "c") to 0, ("b" to "c") to 3)))
        assertEquals(
            listOf(
                ScoringError.BlankOption("a"),
                ScoringError.BlankCriterion("c"),
                ScoringError.InvalidWeight("c", 9),
                ScoringError.ScoreOutOfRange("a", "c", 0),
            ),
            r.errors,
        )
    }
}
