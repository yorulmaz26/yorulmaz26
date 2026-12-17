package com.magiclumos.bugunneoldu.data

import android.net.Uri
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.EventDraft
import com.magiclumos.bugunneoldu.data.repo.EventValidationException
import com.magiclumos.bugunneoldu.domain.EventCategory
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.domain.LifeEvent
import com.magiclumos.bugunneoldu.domain.Recurrence
import com.magiclumos.bugunneoldu.ui.memories.MemoriesViewModel
import com.magiclumos.bugunneoldu.ui.memories.MemoryItem
import java.time.LocalDate
import java.util.TimeZone
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class LifeEventTest {
    private val env = TestEnv()
    private val events = env.events

    @After fun tearDown() = env.close()

    private fun event(date: LocalDate, rec: Recurrence = Recurrence.YEARLY) =
        LifeEvent("x", "Doğum günü", "", date, EventCategory.BIRTHDAY, null, rec, null, 0)

    // ---- Tekrar kuralları (saf mantık) ----

    @Test fun yearlyAnniversaries() {
        val e = event(LocalDate.of(1990, 5, 12))
        assertNull(e.anniversaryIn(1990), "asıl yıl yıl dönümü değildir")
        assertNull(e.anniversaryIn(1985), "olaydan önceki yıllarda görünmez")
        assertEquals(LocalDate.of(2026, 5, 12), e.anniversaryIn(2026))
        assertTrue(e.occursOn(LocalDate.of(1990, 5, 12)))
        assertTrue(e.occursOn(LocalDate.of(2030, 5, 12)))
        assertFalse(e.occursOn(LocalDate.of(2030, 5, 13)))
        assertEquals(36, e.yearsSince(LocalDate.of(2026, 5, 12)))
    }

    @Test fun nonRecurringOnlyOnOriginalDate() {
        val e = event(LocalDate.of(2020, 9, 1), Recurrence.NONE)
        assertNull(e.anniversaryIn(2021))
        assertEquals(listOf(LocalDate.of(2020, 9, 1)), e.occurrencesBetween(LocalDate.of(2019, 1, 1), LocalDate.of(2030, 1, 1)))
    }

    @Test fun leapDayEvent_shownOnFeb28InNonLeapYears() {
        val e = event(LocalDate.of(2024, 2, 29))
        assertEquals(LocalDate.of(2025, 2, 28), e.anniversaryIn(2025))
        assertEquals(LocalDate.of(2028, 2, 29), e.anniversaryIn(2028))
        assertTrue(e.occursOn(LocalDate.of(2027, 2, 28)))
        assertFalse(e.occursOn(LocalDate.of(2028, 2, 28)))
    }

    @Test fun occurrencesAcrossYearBoundary() {
        val e = event(LocalDate.of(2000, 1, 2))
        assertEquals(
            listOf(LocalDate.of(2026, 1, 2), LocalDate.of(2027, 1, 2)),
            e.occurrencesBetween(LocalDate.of(2025, 12, 20), LocalDate.of(2027, 1, 10)),
        )
    }

    // ---- Depo ----

    @Test fun createEditDelete_withCoverFiles() = runTest {
        assertFailsWith<EventValidationException> { events.save(null, EventDraft(title = " ", date = LocalDate.of(2020, 1, 1))) }
        val c1 = events.importCover(Uri.fromFile(env.samplePhoto("c1.jpg")))
        val id = events.save(null, EventDraft("Mezuniyet", "Sonunda!", LocalDate.of(2018, 6, 30), EventCategory.GRADUATION, coverName = c1))
        val e = events.get(id)!!
        assertEquals("Mezuniyet", e.title)
        assertEquals(EventCategory.GRADUATION, e.category)
        assertTrue(e.cover!!.exists())

        val c2 = events.importCover(Uri.fromFile(env.samplePhoto("c2.jpg")))
        events.save(id, EventDraft("Mezuniyet töreni", "", LocalDate.of(2018, 7, 1), EventCategory.GRADUATION, recurrence = Recurrence.YEARLY, coverName = c2))
        assertFalse(env.media.fileFor(c1).exists(), "değiştirilen kapak silinir")
        val edited = events.get(id)!!
        assertEquals(LocalDate.of(2018, 7, 1), edited.date)
        assertEquals(Recurrence.YEARLY, edited.recurrence)

        events.delete(id)
        assertNull(events.get(id))
        assertFalse(env.media.fileFor(c2).exists())
    }

    @Test fun customCategories() = runTest {
        val a = events.addCategory("Gönüllülük")
        assertEquals(a.id, events.addCategory("gönüllülük ").id, "aynı ad tekrar oluşturulmaz")
        val id = events.save(null, EventDraft("Fidan dikimi", date = LocalDate.of(2025, 11, 11), customCategoryId = a.id))
        val e = events.get(id)!!
        assertEquals(EventCategory.CUSTOM, e.category)
        assertEquals("Gönüllülük", e.customCategory!!.name)

        events.deleteCategory(a.id)
        val after = events.get(id)!!
        assertEquals(EventCategory.OTHER, after.category, "kategori silinince olay silinmez, Diğer olur")
        assertNull(after.customCategory)
    }

    @Test fun linksToEntries_andCleanupOnDelete() = runTest {
        val entry = env.repo.createEntry(EntryDraft(title = "Tören günü", entryDate = LocalDate.of(2018, 6, 30)), false)
        val ev = events.save(null, EventDraft("Mezuniyet", date = LocalDate.of(2018, 6, 30)))
        events.link(ev, entry)
        events.link(ev, entry) // çift bağlantı oluşmaz
        assertEquals(listOf(entry), events.observeLinkedEntryIds(ev).first())
        assertEquals(listOf(ev), events.observeEventsForEntry(entry).first().map { it.id })

        events.unlink(ev, entry)
        assertTrue(events.observeLinkedEntryIds(ev).first().isEmpty())

        events.link(ev, entry)
        env.repo.deleteEntry(entry)
        assertTrue(events.observeLinkedEntryIds(ev).first().isEmpty(), "kayıt silinince bağlantı gider, olay kalır")
        events.get(ev)!!

        val entry2 = env.repo.createEntry(EntryDraft(title = "x", entryDate = LocalDate.of(2018, 6, 30)), false)
        events.link(ev, entry2)
        events.delete(ev)
        assertTrue(env.repo.getEntry(entry2) != null, "olay silinince günlük kaydı silinmez")
    }

    @Test fun calendarOccurrences_includeAnniversaries() = runTest {
        events.save(null, EventDraft("Annemin doğum günü", date = LocalDate.of(1965, 12, 20), category = EventCategory.BIRTHDAY, recurrence = Recurrence.YEARLY))
        events.save(null, EventDraft("Taşınma", date = LocalDate.of(2026, 12, 5), category = EventCategory.MOVING))
        events.save(null, EventDraft("Eski seyahat", date = LocalDate.of(2019, 12, 7), category = EventCategory.TRAVEL))
        val dec = events.observeOccurrences(LocalDate.of(2026, 12, 1), LocalDate.of(2026, 12, 31)).first()
        assertEquals(listOf(LocalDate.of(2026, 12, 5), LocalDate.of(2026, 12, 20)), dec.map { it.date })
        assertEquals(61, dec.last().years)
        assertTrue(dec.last().isAnniversary)
    }

    @Test fun datesDoNotShiftWithDeviceTimeZone() = runTest {
        val original = TimeZone.getDefault()
        try {
            TimeZone.setDefault(TimeZone.getTimeZone("Pacific/Kiritimati")) // UTC+14
            val id = events.save(null, EventDraft("Yılbaşı", date = LocalDate.of(2026, 1, 1)))
            TimeZone.setDefault(TimeZone.getTimeZone("Pacific/Pago_Pago")) // UTC-11
            assertEquals(LocalDate.of(2026, 1, 1), events.get(id)!!.date)
        } finally {
            TimeZone.setDefault(original)
        }
    }

    @Test fun deleteAllData_removesEventsAndCategories() = runTest {
        val c = events.addCategory("Özel")
        events.save(null, EventDraft("a", date = LocalDate.of(2020, 1, 1), customCategoryId = c.id))
        env.repo.deleteAll()
        assertTrue(env.db.eventDao().all().isEmpty())
        assertTrue(env.db.eventDao().allCategories().isEmpty())
    }

    // ---- Anılarım zaman çizelgesi ----

    private fun entry(id: String, date: LocalDate) = JournalEntry(id, id, "", "", date, 0, 0, null, false, false, emptyList())

    private fun parts(sep: MemoryItem?) = (sep as MemoryItem.Separator?)?.parts.orEmpty().map {
        when (it) {
            is MemoryItem.MonthHeader -> "H:${it.month}"
            is MemoryItem.Event -> "E:${it.event.date}"
            else -> "?"
        }
    }

    @Test fun timelineSeparators() {
        val evs = listOf(
            event(LocalDate.of(2026, 12, 25), Recurrence.NONE),
            event(LocalDate.of(2026, 12, 10), Recurrence.NONE),
            event(LocalDate.of(2026, 11, 2), Recurrence.NONE),
        ).sortedByDescending { it.date }
        val a = entry("a", LocalDate.of(2026, 12, 17))
        val b = entry("b", LocalDate.of(2026, 12, 10))
        val c = entry("c", LocalDate.of(2026, 10, 5))
        // Liste başı: 25 Aralık olayı, ardından aynı ay olduğu için başlık tekrarlanmaz.
        assertEquals(listOf("H:2026-12", "E:2026-12-25"), parts(MemoriesViewModel.timelineSeparator(null, a, evs)))
        // 10 Aralık olayı aynı günün kaydının önünde.
        assertEquals(listOf("E:2026-12-10"), parts(MemoriesViewModel.timelineSeparator(a, b, evs)))
        // Kasım olayı ve Ekim kaydı için başlıklar.
        assertEquals(listOf("H:2026-11", "E:2026-11-02", "H:2026-10"), parts(MemoriesViewModel.timelineSeparator(b, c, evs)))
        // Liste sonu: kalan olay yok.
        assertNull(MemoriesViewModel.timelineSeparator(c, null, evs))
        // Hiç kayıt yoksa bütün olaylar.
        assertEquals(3, parts(MemoriesViewModel.timelineSeparator(null, null, evs)).count { it.startsWith("E") })
    }
}
