package com.magiclumos.bugunneoldu.data

import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class OnThisDayTest {
    private val env = TestEnv()
    private val repo = env.repo

    @After fun tearDown() = env.close()

    private suspend fun add(date: LocalDate, title: String = date.toString()) =
        repo.createEntry(EntryDraft(title = title, entryDate = date), isDraft = false)

    private suspend fun onThisDay(today: LocalDate) = repo.observeOnThisDay(today).first().map { it.title }

    @Test fun matchesSameMonthDayInPreviousYears_newestFirst() = runTest {
        add(LocalDate.of(2025, 12, 16))
        add(LocalDate.of(2020, 12, 16))
        add(LocalDate.of(2024, 12, 16))
        add(LocalDate.of(2025, 12, 15)) // farklı gün
        add(LocalDate.of(2025, 11, 16)) // farklı ay
        add(LocalDate.of(2026, 12, 16)) // bu yıl: "geçmiş" değil
        add(LocalDate.of(1969, 12, 16)) // 1970 öncesi (negatif epochDay)
        assertEquals(listOf("2025-12-16", "2024-12-16", "2020-12-16", "1969-12-16"), onThisDay(LocalDate.of(2026, 12, 16)))
    }

    @Test fun noMatch_returnsEmpty() = runTest {
        add(LocalDate.of(2025, 3, 1))
        assertTrue(onThisDay(LocalDate.of(2026, 12, 16)).isEmpty())
    }

    @Test fun leapDay_onFeb28OfNonLeapYear_includesFeb29() = runTest {
        add(LocalDate.of(2024, 2, 29), "artık gün")
        add(LocalDate.of(2025, 2, 28), "28 şubat")
        add(LocalDate.of(2024, 2, 28), "28 şubat 2024")
        // 2027 artık yıl değil: 28 Şubat'ta 29 Şubat anıları da gösterilir.
        assertEquals(setOf("artık gün", "28 şubat", "28 şubat 2024"), onThisDay(LocalDate.of(2027, 2, 28)).toSet())
        // 2028 artık yıl: 28 Şubat'ta yalnızca 28 Şubat, 29 Şubat'ta yalnızca 29 Şubat.
        assertEquals(setOf("28 şubat", "28 şubat 2024"), onThisDay(LocalDate.of(2028, 2, 28)).toSet())
        assertEquals(listOf("artık gün"), onThisDay(LocalDate.of(2028, 2, 29)))
        // 1 Mart'ta 29 Şubat gösterilmez.
        assertTrue(onThisDay(LocalDate.of(2027, 3, 1)).isEmpty())
    }

    @Test fun keys() {
        assertEquals(listOf("12-16"), JournalRepository.onThisDayKeys(LocalDate.of(2026, 12, 16)))
        assertEquals(listOf("02-28", "02-29"), JournalRepository.onThisDayKeys(LocalDate.of(2026, 2, 28)))
        assertEquals(listOf("02-28"), JournalRepository.onThisDayKeys(LocalDate.of(2028, 2, 28)))
        assertEquals(listOf("02-29"), JournalRepository.onThisDayKeys(LocalDate.of(2028, 2, 29)))
    }

    @Test fun deletedEntryDisappears() = runTest {
        val id = add(LocalDate.of(2025, 12, 16))
        assertEquals(1, onThisDay(LocalDate.of(2026, 12, 16)).size)
        repo.deleteEntry(id)
        assertTrue(onThisDay(LocalDate.of(2026, 12, 16)).isEmpty())
    }
}
