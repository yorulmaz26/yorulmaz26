package com.magiclumos.bugunneoldu.core.text

import java.util.Locale

object MediaFormats {
    /** 65_000 → "1:05", 3_725_000 → "1:02:05". */
    fun duration(ms: Long?): String {
        val total = ((ms ?: 0L).coerceAtLeast(0L) + 500) / 1000
        val h = total / 3600
        val m = (total % 3600) / 60
        val s = total % 60
        return if (h > 0) String.format(Locale.ROOT, "%d:%02d:%02d", h, m, s) else String.format(Locale.ROOT, "%d:%02d", m, s)
    }

    /** Türkçe ondalık ayırıcıyla: 1_572_864 → "1,5 MB". */
    fun size(bytes: Long?): String {
        val b = (bytes ?: 0L).coerceAtLeast(0L).toDouble()
        val tr = Locale.forLanguageTag("tr-TR")
        return when {
            b >= 1024.0 * 1024 * 1024 -> String.format(tr, "%.1f GB", b / (1024.0 * 1024 * 1024))
            b >= 1024.0 * 1024 -> String.format(tr, "%.1f MB", b / (1024.0 * 1024))
            b >= 1024 -> String.format(tr, "%.0f KB", b / 1024)
            else -> String.format(tr, "%.0f B", b)
        }
    }
}
