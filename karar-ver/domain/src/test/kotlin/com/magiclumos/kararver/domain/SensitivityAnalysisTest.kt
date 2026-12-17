package com.magiclumos.kararver.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SensitivityAnalysisTest {
    private val options = listOf(OptionInput("a", "A"), OptionInput("b", "B"))
    // A: fiyat 5, konfor 1 ; B: fiyat 2, konfor 5
    private val scores = mapOf(("a" to "f") to 5, ("a" to "k") to 1, ("b" to "f") to 2, ("b" to "k") to 5)

    @Test
    fun `scenario totals are exact for each weight`() {
        val criteria = listOf(CriterionInput("f", "Fiyat", 4), CriterionInput("k", "Konfor", 2))
        // Mevcut: A = 20+2 = 22, B = 8+10 = 18 → A lider
        val r = SensitivityAnalysis.analyze(options, criteria, scores)!!
        assertEquals(listOf("a"), r.currentLeaders)
        val konfor = r.criteria.first { it.criterionKey == "k" }
        // Konfor ağırlığı w: A = 20 + w, B = 8 + 5w → w=3: A23 B23 beraber; w=4: A24 B28 → B
        assertEquals(mapOf("a" to 21, "b" to 13), konfor.scenarios[0].totals)
        assertEquals(listOf("a"), konfor.scenarios[1].leaderKeys)
        assertEquals(listOf("a", "b"), konfor.scenarios[2].leaderKeys)
        assertTrue(konfor.scenarios[2].isTie)
        assertEquals(listOf("b"), konfor.scenarios[3].leaderKeys)
        assertEquals(listOf(1, 2), konfor.stableWeights)
        assertEquals(listOf("f", "k"), r.sensitiveCriteria)
    }

    @Test
    fun `robust criterion when leader never changes`() {
        val criteria = listOf(CriterionInput("f", "Fiyat", 5), CriterionInput("k", "Konfor", 1))
        val s = mapOf(("a" to "f") to 5, ("a" to "k") to 5, ("b" to "f") to 1, ("b" to "k") to 1)
        val r = SensitivityAnalysis.analyze(options, criteria, s)!!
        assertTrue(r.criteria.all { it.isRobust })
        assertEquals(emptyList(), r.sensitiveCriteria)
    }

    @Test
    fun `break even weight solves the linear equation`() {
        val criteria = listOf(CriterionInput("f", "Fiyat", 4), CriterionInput("k", "Konfor", 2))
        // fark(w) = (A_f - B_f)*4 + w*(1-5) = 12 - 4w → w = 3
        assertEquals(3.0, SensitivityAnalysis.breakEvenWeight(criteria, scores, "k", "a", "b"))
        val equal = mapOf(("a" to "f") to 3, ("a" to "k") to 2, ("b" to "f") to 1, ("b" to "k") to 2)
        assertNull(SensitivityAnalysis.breakEvenWeight(criteria, equal, "k", "a", "b"))
    }

    @Test
    fun `invalid input gives no report`() {
        val criteria = listOf(CriterionInput("f", "Fiyat", 4))
        assertNull(SensitivityAnalysis.analyze(options, criteria, mapOf(("a" to "f") to 1)))
    }
}
