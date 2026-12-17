package com.magiclumos.bugunneoldu.core.text

import java.util.Locale

/**
 * SQLite'ın LIKE işleci yalnızca ASCII harflerde büyük/küçük harf duyarsızdır. Türkçe arama için
 * metin hem kayıtta (searchText sütunu) hem sorguda aynı biçimde sadeleştirilir:
 * Türkçe küçük harfe çevrilir, ardından şapkalı ve Türkçe harfler ASCII karşılıklarına indirgenir.
 * Böylece "İstanbul", "istanbul", "ISTANBUL" ve "şule"/"sule" birbirini bulur.
 */
object SearchNormalizer {
    private val turkish = Locale.forLanguageTag("tr-TR")
    private val folding = mapOf(
        'ı' to 'i', 'ş' to 's', 'ğ' to 'g', 'ü' to 'u', 'ö' to 'o', 'ç' to 'c',
        'â' to 'a', 'î' to 'i', 'û' to 'u', 'é' to 'e', 'è' to 'e', 'ê' to 'e', 'à' to 'a', 'á' to 'a',
        'ä' to 'a', 'ë' to 'e', 'ï' to 'i', 'ô' to 'o', 'ó' to 'o', 'ò' to 'o', 'ú' to 'u', 'ù' to 'u',
        'ñ' to 'n', 'ß' to 's',
    )

    fun normalize(text: String): String {
        // "I" Türkçede "ı" olur; "İ" de "i" (+ birleşik nokta) olabilir, birleşik işaretler atılır.
        val lower = text.lowercase(turkish)
        val sb = StringBuilder(lower.length)
        for (ch in lower) {
            if (ch == '\u0307') continue // birleşik nokta (İ → i̇)
            sb.append(folding[ch] ?: ch)
        }
        return sb.toString().replace(Regex("\\s+"), " ").trim()
    }

    /** Kayıt alanlarından aranabilir metin üretir. */
    fun forEntry(title: String, content: String, highlight: String): String =
        normalize(listOf(title, highlight, content).filter { it.isNotBlank() }.joinToString(" "))

    /** LIKE kalıbı için % ve _ karakterlerini kaçışlar (ESCAPE '\'). Boşsa null döner. */
    fun toLikeQuery(query: String): String? {
        val n = normalize(query)
        if (n.isEmpty()) return null
        val escaped = n.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
        return "%$escaped%"
    }
}
