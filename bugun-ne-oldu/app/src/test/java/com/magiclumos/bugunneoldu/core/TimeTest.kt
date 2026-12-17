package com.magiclumos.bugunneoldu.core

import com.magiclumos.bugunneoldu.core.time.LocalDates
import com.magiclumos.bugunneoldu.core.time.ReminderTime
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.time.ZonedDateTime
import java.util.TimeZone
import kotlin.test.assertEquals
import org.junit.Test

class TimeTest {
    private val hour = 3_600_000L

    @Test fun reminderLaterToday() {
        val now = ZonedDateTime.of(2026, 12, 17, 20, 0, 0, 0, ZoneId.of("Europe/Istanbul"))
        assertEquals(hour, ReminderTime.delayUntilNext(now, LocalTime.of(21, 0)))
    }

    @Test fun reminderPassedSchedulesTomorrow() {
        val now = ZonedDateTime.of(2026, 12, 17, 21, 30, 0, 0, ZoneId.of("Europe/Istanbul"))
        assertEquals(23 * hour + 30 * 60_000, ReminderTime.delayUntilNext(now, LocalTime.of(21, 0)))
    }

    @Test fun reminderExactlyNowSchedulesTomorrow() {
        val now = ZonedDateTime.of(2026, 12, 17, 21, 0, 0, 0, ZoneId.of("Europe/Istanbul"))
        assertEquals(24 * hour, ReminderTime.delayUntilNext(now, LocalTime.of(21, 0)))
    }

    @Test fun reminderAcrossDstSpringForwardKeepsLocalTime() {
        // Berlin'de 29 Mart 2026 02:00'de saat 03:00'e atlar: gün 23 saattir.
        val now = ZonedDateTime.of(2026, 3, 28, 21, 0, 0, 0, ZoneId.of("Europe/Berlin"))
        assertEquals(23 * hour, ReminderTime.delayUntilNext(now, LocalTime.of(21, 0)))
    }

    @Test fun reminderAcrossDstFallBackKeepsLocalTime() {
        val now = ZonedDateTime.of(2026, 10, 24, 21, 0, 0, 0, ZoneId.of("Europe/Berlin"))
        assertEquals(25 * hour, ReminderTime.delayUntilNext(now, LocalTime.of(21, 0)))
    }

    @Test fun pickerMillisRoundTripIndependentOfDeviceZone() {
        val original = TimeZone.getDefault()
        try {
            for (tz in listOf("Pacific/Kiritimati", "America/Los_Angeles", "Europe/Istanbul", "UTC")) {
                TimeZone.setDefault(TimeZone.getTimeZone(tz))
                val d = LocalDate.of(2024, 2, 29)
                assertEquals(d, LocalDates.fromPickerMillis(LocalDates.toPickerMillis(d)), tz)
            }
        } finally {
            TimeZone.setDefault(original)
        }
    }
}
