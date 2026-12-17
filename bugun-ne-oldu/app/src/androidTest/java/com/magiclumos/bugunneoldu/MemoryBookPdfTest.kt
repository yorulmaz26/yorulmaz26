package com.magiclumos.bugunneoldu

import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.pdf.MemoryBookGenerator
import com.magiclumos.bugunneoldu.pdf.MemoryBookOptions
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import java.time.LocalDate
import javax.inject.Inject
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** Robolectric PdfDocument'i çalıştıramadığı için gerçek PDF yazımı burada, cihaz/emülatörde doğrulanır. */
@HiltAndroidTest
@RunWith(AndroidJUnit4::class)
class MemoryBookPdfTest {
    @get:Rule val hilt = HiltAndroidRule(this)

    @Inject lateinit var repo: JournalRepository
    @Inject lateinit var generator: MemoryBookGenerator

    @Before fun setUp() {
        hilt.inject()
        runBlocking { repo.deleteAll() }
    }

    @After fun tearDown() {
        runBlocking { repo.deleteAll() }
    }

    @Test fun writesRealMultiPagePdf() = runBlocking<Unit> {
        val long = (1..150).joinToString(" ") { "Çağrı ile İstanbul'da güzel bir gün, ılık rüzgâr ve öğle güneşi. $it" }
        repo.createEntry(EntryDraft("Uzun gün", long, "Öğretmenimle karşılaştım", LocalDate.of(2026, 1, 5), Mood.GRATEFUL), false)
        repo.createEntry(EntryDraft("Kısa", "Şişli'de çay.", "", LocalDate.of(2026, 1, 6)), false)
        val entries = repo.entriesBetween(LocalDate.of(2026, 1, 1), LocalDate.of(2026, 1, 31), false)
        val file = generator.generate(MemoryBookOptions("Aylık Anı Kitabım", "Ocak 2026", "cihaz-testi.pdf", entries))
        assertEquals("%PDF", String(file.readBytes().copyOfRange(0, 4), Charsets.US_ASCII))
        ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
            PdfRenderer(fd).use { renderer ->
                assertTrue("kapak + en az 2 içerik sayfası", renderer.pageCount >= 3)
                renderer.openPage(0).use { assertEquals(595, it.width); assertEquals(842, it.height) }
            }
        }
    }
}
