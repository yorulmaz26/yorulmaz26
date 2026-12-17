package com.magiclumos.kararver.domain

import java.util.Locale

/** Seçenek metinleri için yardımcılar (çok satırlı giriş, yinelenen tespiti). */
object OptionText {
    private val turkish: Locale = Locale.forLanguageTag("tr")

    /** Çok satırlı metni satır başına bir seçenek olacak şekilde ayırır; boş satırları atar. */
    fun parseLines(text: String): List<String> =
        text.lines().map { it.trim() }.filter { it.isNotEmpty() }

    /** Karşılaştırma anahtarı: baş/son boşluk ve çoklu boşluklar yok sayılır, büyük/küçük harf duyarsız. */
    fun normalize(label: String): String =
        label.trim().replace(Regex("\\s+"), " ").lowercase(turkish)

    /** [candidate], [existing] içinde zaten varsa true. */
    fun isDuplicate(existing: List<String>, candidate: String): Boolean {
        val key = normalize(candidate)
        return key.isNotEmpty() && existing.any { normalize(it) == key }
    }

    /** Listede birden fazla geçen seçeneklerin normalize edilmiş anahtarları. */
    fun duplicatesIn(labels: List<String>): Set<String> =
        labels.map { normalize(it) }.filter { it.isNotEmpty() }
            .groupingBy { it }.eachCount().filterValues { it > 1 }.keys
}
