package com.magiclumos.bugunneoldu.data

import android.net.Uri
import androidx.paging.testing.asSnapshot
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.domain.EntryFilter
import com.magiclumos.bugunneoldu.domain.Mood
import java.time.LocalDate
import java.time.YearMonth
import kotlin.test.assertEquals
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
class JournalDaoTest {
    private val env = TestEnv()
    private val repo = env.repo
    private val d17 = LocalDate.of(2026, 12, 17)
    private val d16 = LocalDate.of(2026, 12, 16)

    @After fun tearDown() = env.close()

    private suspend fun create(
        title: String = "",
        content: String = "",
        date: LocalDate = d17,
        mood: Mood? = null,
        draft: Boolean = false,
    ): String {
        env.clock.advanceMillis(1000)
        return repo.createEntry(EntryDraft(title, content, "", date, mood), isDraft = draft)
    }

    private suspend fun list(filter: EntryFilter = EntryFilter()) =
        repo.pagedEntries(filter).asSnapshot()

    @Test fun textEntryPersistsAndIsListed() = runTest {
        val id = create(title = "İlk gün", content = "Merhaba")
        val e = repo.getEntry(id)!!
        assertEquals("İlk gün", e.title)
        assertEquals(d17, e.entryDate)
        assertFalse(e.isDraft)
        assertEquals(listOf(id), list().map { it.id })
    }

    @Test fun multipleEntriesSameDayNewestFirst() = runTest {
        val a = create(title = "Sabah")
        val b = create(title = "Akşam")
        val c = create(title = "Dün", date = d16)
        assertEquals(listOf(b, a, c), list().map { it.id })
        assertEquals(listOf(b, a), repo.observeEntriesForDay(d17).first().map { it.id })
        assertEquals(2, repo.countForDay(d17))
    }

    @Test fun favoritesFilter() = runTest {
        val a = create(title = "a")
        create(title = "b")
        repo.setFavorite(a, true)
        assertEquals(listOf(a), list(EntryFilter(favoritesOnly = true)).map { it.id })
        assertTrue(repo.getEntry(a)!!.isFavorite)
        repo.setFavorite(a, false)
        assertTrue(list(EntryFilter(favoritesOnly = true)).isEmpty())
    }

    @Test fun moodFilter() = runTest {
        val a = create(title = "a", mood = Mood.GRATEFUL)
        create(title = "b", mood = Mood.TIRED)
        assertEquals(listOf(a), list(EntryFilter(mood = Mood.GRATEFUL)).map { it.id })
    }

    @Test fun dateRangeFilterIsInclusive() = runTest {
        val a = create(title = "a", date = LocalDate.of(2026, 12, 1))
        val b = create(title = "b", date = LocalDate.of(2026, 12, 10))
        create(title = "c", date = LocalDate.of(2026, 12, 11))
        val ids = list(EntryFilter(from = LocalDate.of(2026, 12, 1), to = LocalDate.of(2026, 12, 10))).map { it.id }
        assertEquals(listOf(b, a), ids)
    }

    @Test fun photosFilterAndCascadeDelete() = runTest {
        val withPhoto = create(title = "foto")
        create(title = "yazı")
        val r = repo.addPhotos(withPhoto, listOf(Uri.fromFile(env.samplePhoto())))
        assertEquals(1, r.added)
        assertEquals(listOf(withPhoto), list(EntryFilter(photosOnly = true)).map { it.id })

        val file = repo.getEntry(withPhoto)!!.photos.single().file
        assertTrue(file.exists())
        repo.deleteEntry(withPhoto)
        assertNull(repo.getEntry(withPhoto))
        assertFalse(file.exists(), "fiziksel dosya da silinmeli")
        assertEquals(0, env.dao.mediaCount())
    }

    @Test fun turkishInsensitiveSearchInTitleAndContent() = runTest {
        val a = create(title = "İstanbul'da bir gün")
        val b = create(content = "Şule ile çay içtik")
        create(title = "Başka")
        assertEquals(listOf(a), list(EntryFilter(query = "istanbul")).map { it.id })
        assertEquals(listOf(a), list(EntryFilter(query = "İSTANBUL")).map { it.id })
        assertEquals(listOf(b), list(EntryFilter(query = "sule")).map { it.id })
        assertEquals(listOf(b), list(EntryFilter(query = "ÇAY")).map { it.id })
        assertTrue(list(EntryFilter(query = "%")).isEmpty(), "joker karakter tüm kayıtları döndürmemeli")
    }

    @Test fun searchFollowsEdits() = runTest {
        val a = create(title = "eski")
        repo.updateEntry(a, EntryDraft("yeni başlık", "", "", d17, null))
        assertTrue(list(EntryFilter(query = "eski")).isEmpty())
        assertEquals(listOf(a), list(EntryFilter(query = "yeni")).map { it.id })
    }

    @Test fun combinedFilters() = runTest {
        val a = create(title = "deniz", mood = Mood.HAPPY)
        create(title = "deniz", mood = Mood.SAD)
        repo.setFavorite(a, true)
        assertEquals(listOf(a), list(EntryFilter(query = "deniz", favoritesOnly = true, mood = Mood.HAPPY)).map { it.id })
    }

    @Test fun monthSummariesUseLatestMood() = runTest {
        create(title = "1", mood = Mood.TIRED)
        create(title = "2", mood = Mood.EXCITED)
        create(title = "3")
        create(title = "x", date = LocalDate.of(2026, 11, 30))
        val month = repo.observeMonth(YearMonth.of(2026, 12)).first()
        assertEquals(setOf(d17), month.keys)
        assertEquals(3, month[d17]!!.count)
        assertEquals(Mood.EXCITED, month[d17]!!.mood)
    }

    @Test fun updatePreservesDraftFlagUnlessGiven() = runTest {
        val id = create(title = "taslak", draft = true)
        repo.updateEntry(id, EntryDraft("taslak 2", "", "", d17, null))
        assertTrue(repo.getEntry(id)!!.isDraft)
        repo.updateEntry(id, EntryDraft("bitti", "", "", d17, null), isDraft = false)
        assertFalse(repo.getEntry(id)!!.isDraft)
    }
}
