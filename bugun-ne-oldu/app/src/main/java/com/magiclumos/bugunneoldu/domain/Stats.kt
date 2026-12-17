package com.magiclumos.bugunneoldu.domain

import java.time.LocalDate
import java.time.temporal.ChronoUnit

/** İstatistik girdisi: kayıt başına hafif satır (taslaklar hariç). */
data class StatInput(val date: LocalDate, val mood: Mood?, val isFavorite: Boolean, val hasPhoto: Boolean)

/**
 * Yalnızca kullanıcının kendi kayıtlarından hesaplanan özet. Tanımlar (arayüzde de açıklanır):
 *  - Toplam anı: kaydedilmiş (taslak olmayan) kayıt sayısı.
 *  - Yazılan gün: en az bir kaydın olduğu farklı takvim günü sayısı.
 *  - Seri: ardışık takvim günleri. Güncel seri bugün ya da dün biter (bugün henüz yazılmadıysa seri bozulmuş sayılmaz).
 *  - Ruh hâli dağılımı yalnızca ruh hâli seçilmiş kayıtlardan hesaplanır; tıbbi/psikolojik bir değerlendirme değildir.
 */
data class Stats(
    val total: Int,
    val daysWritten: Int,
    val photoEntries: Int,
    val favorites: Int,
    val currentStreak: Int,
    val longestStreak: Int,
    val firstDate: LocalDate?,
    /** En sık seçilenden aza; yalnızca seçilmiş ruh hâlleri. */
    val moodCounts: List<Pair<Mood, Int>>,
    val moodTagged: Int,
    /** Yıl → 12 aylık kayıt sayısı (Ocak..Aralık). */
    val monthlyByYear: Map<Int, List<Int>>,
    /** Yıl → kayıt sayısı (artan yıl). */
    val yearly: List<Pair<Int, Int>>,
) {
    val hasData: Boolean get() = total > 0

    /** Ruh hâli dağılımı için en az bu kadar ruh hâli seçilmiş kayıt gerekir; altında "yeterli veri yok" denir. */
    val hasEnoughMoodData: Boolean get() = moodTagged >= MIN_MOOD_ENTRIES

    companion object {
        const val MIN_MOOD_ENTRIES = 3

        fun compute(rows: List<StatInput>, today: LocalDate): Stats {
            val days = rows.map { it.date }.toSortedSet()
            var longest = 0
            var run = 0
            var prev: LocalDate? = null
            for (d in days) {
                run = if (prev != null && ChronoUnit.DAYS.between(prev, d) == 1L) run + 1 else 1
                longest = maxOf(longest, run)
                prev = d
            }
            var current = 0
            var cursor = if (today in days) today else today.minusDays(1)
            while (cursor in days) {
                current++
                cursor = cursor.minusDays(1)
            }
            val moods = rows.mapNotNull { it.mood }
            val byYear = rows.groupBy { it.date.year }
            return Stats(
                total = rows.size,
                daysWritten = days.size,
                photoEntries = rows.count { it.hasPhoto },
                favorites = rows.count { it.isFavorite },
                currentStreak = current,
                longestStreak = longest,
                firstDate = days.firstOrNull(),
                moodCounts = moods.groupingBy { it }.eachCount().toList()
                    .sortedWith(compareByDescending<Pair<Mood, Int>> { it.second }.thenBy { it.first.ordinal }),
                moodTagged = moods.size,
                monthlyByYear = byYear.mapValues { (_, list) ->
                    val counts = IntArray(12)
                    list.forEach { counts[it.date.monthValue - 1]++ }
                    counts.toList()
                },
                yearly = byYear.map { (y, l) -> y to l.size }.sortedBy { it.first },
            )
        }
    }
}
