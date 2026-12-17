package com.magiclumos.bugunneoldu.core.time

import java.time.LocalDate
import java.time.LocalTime
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle
import java.util.Locale

/** Tarih biçimleri cihaz diline göre; Türkçe cihazda "17 Aralık 2026 Perşembe" gibi. */
object DateFormats {
    private fun locale(): Locale = Locale.getDefault()

    fun fullDate(date: LocalDate): String =
        DateTimeFormatter.ofPattern("d MMMM yyyy EEEE", locale()).format(date)

    fun dayMonth(date: LocalDate): String = DateTimeFormatter.ofPattern("d MMMM", locale()).format(date)

    fun dayMonthYear(date: LocalDate): String = DateTimeFormatter.ofPattern("d MMMM yyyy", locale()).format(date)

    fun shortDate(date: LocalDate): String = DateTimeFormatter.ofLocalizedDate(FormatStyle.MEDIUM).withLocale(locale()).format(date)

    fun dayName(date: LocalDate): String = DateTimeFormatter.ofPattern("EEEE", locale()).format(date)

    fun monthYear(month: YearMonth): String =
        DateTimeFormatter.ofPattern("LLLL yyyy", locale()).format(month).replaceFirstChar { it.titlecase(locale()) }

    fun time(time: LocalTime): String = DateTimeFormatter.ofPattern("HH:mm", locale()).format(time)
}
