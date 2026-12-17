package com.magiclumos.bugunneoldu.data

import android.net.Uri
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.TestMediaProvider
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.domain.StatInput
import com.magiclumos.bugunneoldu.domain.Stats
import java.io.File
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class StatsTest {
    private val env = TestEnv()
    private val today = LocalDate.of(2026, 12, 17)

    @Before fun setUp() {
        Robolectric.setupContentProvider(TestMediaProvider::class.java, TestMediaProvider.AUTHORITY)
    }

    @After fun tearDown() = env.close()

    private fun row(d: LocalDate, mood: Mood? = null, fav: Boolean = false, photo: Boolean = false) = StatInput(d, mood, fav, photo)
    private fun day(s: String) = LocalDate.parse(s)

    @Test fun empty_hasNoData_andZeroes() {
        val s = Stats.compute(emptyList(), today)
        assertFalse(s.hasData)
        assertEquals(0, s.currentStreak)
        assertEquals(0, s.longestStreak)
        assertNull(s.firstDate)
        assertFalse(s.hasEnoughMoodData)
        assertTrue(s.yearly.isEmpty())
    }

    @Test fun totals_countEntriesButDaysAreDistinct() {
        val s = Stats.compute(
            listOf(row(today, fav = true, photo = true), row(today), row(today.minusDays(3), fav = true)),
            today,
        )
        assertEquals(3, s.total)
        assertEquals(2, s.daysWritten)
        assertEquals(1, s.photoEntries)
        assertEquals(2, s.favorites)
        assertEquals(today.minusDays(3), s.firstDate)
    }

    @Test fun streak_acrossMonthAndYearBoundary() {
        val rows = listOf("2025-12-30", "2025-12-31", "2026-01-01", "2026-01-02", "2026-01-05").map { row(day(it)) }
        val s = Stats.compute(rows, day("2026-01-05"))
        assertEquals(4, s.longestStreak)
        assertEquals(1, s.currentStreak)
    }

    @Test fun currentStreak_endingYesterday_isKept_endingEarlier_isZero() {
        val rows = (1..5L).map { row(today.minusDays(it)) } // dün ve öncesi
        assertEquals(5, Stats.compute(rows, today).currentStreak)
        assertEquals(0, Stats.compute(rows, today.plusDays(1)).currentStreak) // iki gün ara
        assertEquals(6, Stats.compute(rows + row(today), today).currentStreak)
        assertEquals(6, Stats.compute(rows + row(today), today).longestStreak)
    }

    @Test fun leapDay_isConsecutive() {
        val rows = listOf("2024-02-28", "2024-02-29", "2024-03-01").map { row(day(it)) }
        assertEquals(3, Stats.compute(rows, today).longestStreak)
    }

    @Test fun moods_needThreshold_andSortByCountThenOrder() {
        val two = listOf(row(today, Mood.HAPPY), row(today, Mood.SAD), row(today))
        assertFalse(Stats.compute(two, today).hasEnoughMoodData)
        val rows = listOf(
            row(today, Mood.SAD), row(today, Mood.HAPPY), row(today, Mood.SAD), row(today, Mood.GRATEFUL), row(today, Mood.HAPPY), row(today),
        )
        val s = Stats.compute(rows, today)
        assertTrue(s.hasEnoughMoodData)
        assertEquals(5, s.moodTagged)
        assertEquals(listOf(Mood.HAPPY to 2, Mood.SAD to 2, Mood.GRATEFUL to 1), s.moodCounts)
    }

    @Test fun monthlyAndYearly_counts() {
        val rows = listOf("2025-01-10", "2025-01-11", "2025-12-31", "2026-03-01").map { row(day(it)) }
        val s = Stats.compute(rows, today)
        assertEquals(listOf(2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1), s.monthlyByYear[2025])
        assertEquals(1, s.monthlyByYear[2026]!![2])
        assertEquals(listOf(2025 to 3, 2026 to 1), s.yearly)
    }

    @Test fun dao_excludesDrafts_andCountsOnlyImagesAsPhotos() = runTest {
        val repo = env.repo
        val withPhoto = repo.createEntry(EntryDraft(title = "a", entryDate = today, mood = Mood.HAPPY), isDraft = false)
        repo.addPhotos(withPhoto, listOf(Uri.fromFile(env.samplePhoto())))
        val withVideo = repo.createEntry(EntryDraft(title = "b", entryDate = today.minusDays(1)), isDraft = false)
        val video = File(env.context.cacheDir, "s.mp4").apply { writeBytes(ByteArray(4096) { it.toByte() }) }
        repo.attachVideo(withVideo, env.media.importVideo(TestMediaProvider.register("s.mp4", video, "video/mp4")))
        repo.setFavorite(withVideo, true)
        repo.createEntry(EntryDraft(title = "taslak", entryDate = today), isDraft = true)

        val rows = env.db.statsDao().observeRows().first()
        assertEquals(2, rows.size)
        val s = Stats.compute(rows.map { StatInput(it.entryDate, Mood.fromKey(it.mood), it.isFavorite, it.hasPhoto) }, today)
        assertEquals(1, s.photoEntries)
        assertEquals(1, s.favorites)
        assertEquals(2, s.currentStreak)
    }
}
