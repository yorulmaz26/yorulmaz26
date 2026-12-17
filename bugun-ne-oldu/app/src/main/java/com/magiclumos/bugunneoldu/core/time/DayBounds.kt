package com.magiclumos.bugunneoldu.core.time

import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.time.ZonedDateTime
import java.time.temporal.ChronoUnit

/** Hatırlatma zamanlaması: yaz/kış saati geçişlerinde de doğru yerel saati bulur. */
object ReminderTime {
    /** [now]'dan sonraki ilk [time] anına kadar geçen milisaniye. */
    fun delayUntilNext(now: ZonedDateTime, time: LocalTime): Long {
        var next = now.with(time).truncatedTo(ChronoUnit.MINUTES)
        if (!next.isAfter(now)) next = now.toLocalDate().plusDays(1).atTime(time).atZone(now.zone)
        return ChronoUnit.MILLIS.between(now, next)
    }
}

object LocalDates {
    /** Tarih seçicisinin (UTC gece yarısı milisaniye) değerini takvim gününe çevirir. */
    fun fromPickerMillis(utcMillis: Long): LocalDate =
        java.time.Instant.ofEpochMilli(utcMillis).atZone(ZoneId.of("UTC")).toLocalDate()

    fun toPickerMillis(date: LocalDate): Long =
        date.atStartOfDay(ZoneId.of("UTC")).toInstant().toEpochMilli()

    fun atLocalTime(date: LocalDate, time: LocalTime, zone: ZoneId): ZonedDateTime = date.atTime(time).atZone(zone)
}
