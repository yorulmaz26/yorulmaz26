package com.magiclumos.kararver.domain

/** Rastgele seçim hataları; kullanıcıya gösterilecek metin UI katmanında üretilir. */
sealed interface PickError {
    data object TooFewOptions : PickError
    data object BlankOption : PickError
}

sealed interface PickResult {
    data class Picked(val index: Int, val label: String) : PickResult
    data class Invalid(val error: PickError) : PickResult
}

/**
 * Eşit olasılıklı rastgele seçim. Sonuç animasyondan bağımsızdır: önce burada belirlenir,
 * çark animasyonu yalnızca bu sonucu görselleştirir.
 */
class RandomPicker(private val random: RandomSource) {

    fun pick(options: List<String>): PickResult {
        val cleaned = options.map { it.trim() }
        if (cleaned.any { it.isEmpty() }) return PickResult.Invalid(PickError.BlankOption)
        if (cleaned.size < MIN_OPTIONS) return PickResult.Invalid(PickError.TooFewOptions)
        val index = random.nextInt(cleaned.size)
        return PickResult.Picked(index, cleaned[index])
    }

    /** Evet (true) / Hayır (false), her biri %50. */
    fun yesNo(): Boolean = random.nextInt(2) == 0

    companion object {
        const val MIN_OPTIONS = 2
        const val MAX_OPTIONS = 50
        const val MAX_LABEL_LENGTH = 80
    }
}
