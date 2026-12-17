package com.magiclumos.kararver.domain

/**
 * Hassasiyet analizi. Varsayım: yalnızca incelenen ölçütün ağırlığı değişir; diğer ağırlıklar
 * ve tüm puanlar sabit kalır. Her olası ağırlık (1–5) için toplamlar yeniden hesaplanır.
 */
data class WeightScenario(
    val weight: Int,
    val totals: Map<String, Int>,
    val leaderKeys: List<String>,
) {
    val isTie: Boolean get() = leaderKeys.size > 1
}

data class CriterionSensitivity(
    val criterionKey: String,
    val currentWeight: Int,
    val scenarios: List<WeightScenario>,
    /** Mevcut liderlerin aynı kaldığı ağırlıklar. */
    val stableWeights: List<Int>,
) {
    /** Ağırlık 1–5 aralığında nasıl değişirse değişsin sonuç aynıysa true. */
    val isRobust: Boolean get() = stableWeights.size == scenarios.size
}

data class SensitivityReport(
    val currentLeaders: List<String>,
    val criteria: List<CriterionSensitivity>,
) {
    /** Ağırlığı değişince liderin değişebildiği ölçütler. */
    val sensitiveCriteria: List<String> get() = criteria.filterNot { it.isRobust }.map { it.criterionKey }
}

object SensitivityAnalysis {

    /** Geçersiz girdide (eksik puan vb.) null döner; önce [WeightedScoring.validate] çağrılmalıdır. */
    fun analyze(
        options: List<OptionInput>,
        criteria: List<CriterionInput>,
        scores: Map<Pair<String, String>, Int?>,
    ): SensitivityReport? {
        val base = WeightedScoring.compute(options, criteria, scores) as? ScoringOutcome.Computed ?: return null
        val current = base.leaderKeys
        val result = criteria.map { c ->
            val scenarios = (WeightedScoring.MIN_WEIGHT..WeightedScoring.MAX_WEIGHT).map { w ->
                val modified = criteria.map { if (it.key == c.key) it.copy(weight = w) else it }
                val totals = options.associate { o -> o.key to modified.sumOf { cc -> scores.getValue(o.key to cc.key)!! * cc.weight } }
                val best = totals.values.max()
                WeightScenario(w, totals, options.map { it.key }.filter { totals[it] == best })
            }
            CriterionSensitivity(
                criterionKey = c.key,
                currentWeight = c.weight,
                scenarios = scenarios,
                stableWeights = scenarios.filter { it.leaderKeys == current }.map { it.weight },
            )
        }
        return SensitivityReport(current, result)
    }

    /**
     * Sürekli analiz: [leader] ile [other] arasındaki farkın sıfırlandığı ağırlık (başa baş noktası).
     * fark(w) = (taban_L − taban_O) + w × (puan_L − puan_O). Puanlar eşitse ağırlık farkı etkilemez → null.
     */
    fun breakEvenWeight(
        criteria: List<CriterionInput>,
        scores: Map<Pair<String, String>, Int?>,
        criterionKey: String,
        leader: String,
        other: String,
    ): Double? {
        val sL = scores[leader to criterionKey] ?: return null
        val sO = scores[other to criterionKey] ?: return null
        if (sL == sO) return null
        val baseDiff = criteria.filter { it.key != criterionKey }.sumOf { c ->
            ((scores[leader to c.key] ?: return null) - (scores[other to c.key] ?: return null)) * c.weight
        }
        return -baseDiff.toDouble() / (sL - sO)
    }
}
