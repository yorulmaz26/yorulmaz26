package com.magiclumos.bugunneoldu.core.time

import java.time.LocalDate
import java.time.LocalTime
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle
import java.util.Locale

/**
 * Tarih biçimleri cihaz diline göre: alan sırası ve ayraçlar dile özgü en iyi kalıptan seçilir
 * (tr "17 Aralık 2026 Perşembe", en "Thursday, December 17, 2026", de "Donnerstag, 17. Dezember 2026").
 */
object DateFormats {
    private fun locale(): Locale = Locale.getDefault()

    /** ICU'nun dile özgü en iyi kalıbı; bulunamazsa verilen yedek kalıp. */
    private fun best(skeleton: String, fallback: String): DateTimeFormatter {
        val l = locale()
        val pattern = runCatching { android.text.format.DateFormat.getBestDateTimePattern(l, skeleton) }.getOrNull()
        return DateTimeFormatter.ofPattern(pattern ?: fallback, l)
    }

    fun fullDate(date: LocalDate): String = best("EEEEdMMMMyyyy", "d MMMM yyyy EEEE").format(date)

    fun dayMonth(date: LocalDate): String = best("dMMMM", "d MMMM").format(date)

    fun dayMonthYear(date: LocalDate): String = best("dMMMMyyyy", "d MMMM yyyy").format(date)

    fun shortDate(date: LocalDate): String = DateTimeFormatter.ofLocalizedDate(FormatStyle.MEDIUM).withLocale(locale()).format(date)

    fun dayName(date: LocalDate): String = DateTimeFormatter.ofPattern("EEEE", locale()).format(date)

    fun monthYear(month: YearMonth): String =
        DateTimeFormatter.ofPattern("LLLL yyyy", locale()).format(month).replaceFirstChar { it.titlecase(locale()) }

    /** Dile göre 12/24 saat ("21:00" / "9:00 PM"). */
    fun time(time: LocalTime): String = DateTimeFormatter.ofLocalizedTime(FormatStyle.SHORT).withLocale(locale()).format(time)
}
