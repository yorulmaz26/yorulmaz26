package com.magiclumos.kararver.domain

/** Ölçüt: önem ağırlığı [WeightedScoring.MIN_WEIGHT]..[WeightedScoring.MAX_WEIGHT]. */
data class CriterionInput(val key: String, val name: String, val weight: Int)

data class OptionInput(val key: String, val label: String)

/** Bir seçeneğin bir ölçütteki puan dökümü: puan × ağırlık = katkı. */
data class ScoreLine(
    val criterionKey: String,
    val criterionName: String,
    val score: Int,
    val weight: Int,
) {
    val contribution: Int get() = score * weight
}

data class OptionBreakdown(
    val optionKey: String,
    val label: String,
    val lines: List<ScoreLine>,
) {
    val total: Int get() = lines.sumOf { it.contribution }
}

sealed interface ScoringError {
    data object TooFewOptions : ScoringError
    data object NoCriteria : ScoringError
    data class BlankOption(val optionKey: String) : ScoringError
    data class BlankCriterion(val criterionKey: String) : ScoringError
    data class InvalidWeight(val criterionKey: String, val weight: Int) : ScoringError
    data class MissingScore(val optionKey: String, val criterionKey: String) : ScoringError
    data class ScoreOutOfRange(val optionKey: String, val criterionKey: String, val score: Int) : ScoringError
}

sealed interface ScoringOutcome {
    data class Invalid(val errors: List<ScoringError>) : ScoringOutcome

    /**
     * @param ranking toplam puana göre azalan sırada (eşitlerde giriş sırası korunur)
     * @param leaderKeys en yüksek toplamı alan seçenekler; birden fazlaysa sonuç beraberedir
     * @param maxPossible her ölçütte en yüksek puan verilseydi alınacak toplam
     */
    data class Computed(
        val ranking: List<OptionBreakdown>,
        val leaderKeys: List<String>,
        val maxPossible: Int,
    ) : ScoringOutcome {
        val isTie: Boolean get() = leaderKeys.size > 1
    }
}

/**
 * Ağırlıklı toplam: her seçenek için Σ (ölçüt puanı × ölçüt ağırlığı).
 * Eksik puanlar sıfır sayılmaz; hesaplama yapılmadan hata olarak döndürülür.
 * Eşitlikte zorla kazanan üretilmez.
 */
object WeightedScoring {
    const val MIN_WEIGHT = 1
    const val MAX_WEIGHT = 5
    const val MIN_SCORE = 1
    const val MAX_SCORE = 5

    fun validate(
        options: List<OptionInput>,
        criteria: List<CriterionInput>,
        scores: Map<Pair<String, String>, Int?>,
    ): List<ScoringError> {
        val errors = mutableListOf<ScoringError>()
        if (options.size < 2) errors += ScoringError.TooFewOptions
        if (criteria.isEmpty()) errors += ScoringError.NoCriteria
        options.filter { it.label.isBlank() }.forEach { errors += ScoringError.BlankOption(it.key) }
        criteria.filter { it.name.isBlank() }.forEach { errors += ScoringError.BlankCriterion(it.key) }
        criteria.filter { it.weight !in MIN_WEIGHT..MAX_WEIGHT }
            .forEach { errors += ScoringError.InvalidWeight(it.key, it.weight) }
        for (o in options) for (c in criteria) {
            val s = scores[o.key to c.key]
            when {
                s == null -> errors += ScoringError.MissingScore(o.key, c.key)
                s !in MIN_SCORE..MAX_SCORE -> errors += ScoringError.ScoreOutOfRange(o.key, c.key, s)
            }
        }
        return errors
    }

    fun compute(
        options: List<OptionInput>,
        criteria: List<CriterionInput>,
        scores: Map<Pair<String, String>, Int?>,
    ): ScoringOutcome {
        val errors = validate(options, criteria, scores)
        if (errors.isNotEmpty()) return ScoringOutcome.Invalid(errors)
        val breakdowns = options.map { o ->
            OptionBreakdown(
                optionKey = o.key,
                label = o.label.trim(),
                lines = criteria.map { c ->
                    ScoreLine(c.key, c.name.trim(), scores.getValue(o.key to c.key)!!, c.weight)
                },
            )
        }
        val best = breakdowns.maxOf { it.total }
        return ScoringOutcome.Computed(
            ranking = breakdowns.sortedByDescending { it.total },
            leaderKeys = breakdowns.filter { it.total == best }.map { it.optionKey },
            maxPossible = criteria.sumOf { it.weight * MAX_SCORE },
        )
    }
}
