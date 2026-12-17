package com.magiclumos.kararver.domain

enum class ProConKind { PRO, CON }

data class ProConItem(val kind: ProConKind, val text: String, val importance: Int)

data class ProsConsSummary(
    val optionKey: String,
    val proCount: Int,
    val conCount: Int,
    /** Artıların önem toplamı */
    val proWeight: Int,
    /** Eksilerin önem toplamı */
    val conWeight: Int,
) {
    /** Net denge = artı önem toplamı − eksi önem toplamı (kullanıcının öznel önem düzeylerine dayanır). */
    val balance: Int get() = proWeight - conWeight
}

object ProsCons {
    const val MIN_IMPORTANCE = 1
    const val MAX_IMPORTANCE = 5

    fun summarize(optionKey: String, items: List<ProConItem>): ProsConsSummary {
        val valid = items.filter { it.text.isNotBlank() }
        val pros = valid.filter { it.kind == ProConKind.PRO }
        val cons = valid.filter { it.kind == ProConKind.CON }
        return ProsConsSummary(
            optionKey = optionKey,
            proCount = pros.size,
            conCount = cons.size,
            proWeight = pros.sumOf { it.importance.coerceIn(MIN_IMPORTANCE, MAX_IMPORTANCE) },
            conWeight = cons.sumOf { it.importance.coerceIn(MIN_IMPORTANCE, MAX_IMPORTANCE) },
        )
    }

    /** En yüksek net dengeye sahip seçenek(ler); hiç madde yoksa boş. Eşitlikte birden fazla döner. */
    fun leaders(summaries: List<ProsConsSummary>): List<String> {
        if (summaries.isEmpty() || summaries.all { it.proCount + it.conCount == 0 }) return emptyList()
        val best = summaries.maxOf { it.balance }
        return summaries.filter { it.balance == best }.map { it.optionKey }
    }
}
