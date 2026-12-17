package com.magiclumos.bugunneoldu.core.time

import java.time.Clock
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Tek zaman kaynağı. Günlük tarihi (entryDate) her zaman cihazın o anki saat dilimindeki takvim günüdür;
 * createdAt/updatedAt ise saat diliminden bağımsız epoch milisaniyedir. Testlerde sabit Clock verilir.
 */
@Singleton
open class AppClock @Inject constructor() {
    open fun clock(): Clock = Clock.systemDefaultZone()
    fun nowMillis(): Long = clock().millis()
    fun zone(): ZoneId = clock().zone
    fun today(): LocalDate = LocalDate.now(clock())
    fun now(): ZonedDateTime = ZonedDateTime.now(clock())
}

class FixedAppClock(private val fixed: Clock) : AppClock() {
    override fun clock(): Clock = fixed
}
