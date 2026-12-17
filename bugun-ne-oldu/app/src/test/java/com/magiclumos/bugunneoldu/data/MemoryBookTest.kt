package com.magiclumos.bugunneoldu.data

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.net.Uri
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.pdf.MemoryBookGenerator
import com.magiclumos.bugunneoldu.pdf.MemoryBookOptions
import com.magiclumos.bugunneoldu.pdf.PageSink
import com.magiclumos.bugunneoldu.ui.book.BookPeriod
import com.magiclumos.bugunneoldu.ui.book.BookPhase
import com.magiclumos.bugunneoldu.ui.book.MemoryBookViewModel
import java.io.File
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.async
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import kotlinx.coroutines.withTimeout
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "tr-rTR")
class MemoryBookTest {
    private val env = TestEnv()
    private val sinks = mutableListOf<BitmapPageSink>()
    private val generator = MemoryBookGenerator(env.context, env.media).apply {
        sinkFactory = { BitmapPageSink().also { sinks += it } }
    }

    /**
     * Robolectric PdfDocument'in yerel kodunu çalıştıramaz ("document is closed"). Yerleşim, sayfalama ve çizim
     * aynı kodla bitmap sayfalara yapılır; gerçek PDF yazımı cihazda/CI'da androidTest ile doğrulanır.
     */
    class BitmapPageSink : PageSink {
        val pages = mutableListOf<Bitmap>()
        var closed = false
        override fun begin(number: Int, width: Int, height: Int): Canvas {
            val b = Bitmap.createBitmap(width * 2, height * 2, Bitmap.Config.ARGB_8888)
            pages += b
            return Canvas(b).apply { scale(2f, 2f) }
        }
        override fun end() = Unit
        override fun writeTo(out: java.io.OutputStream) = out.write("%PDF-test pages=${pages.size}".toByteArray())
        override fun close() { closed = true }
    }

    private fun near(c: Int, target: Int = Color.rgb(0x75, 0x62, 0xA8)) =
        Math.abs(Color.red(c) - Color.red(target)) < 16 && Math.abs(Color.green(c) - Color.green(target)) < 16 &&
            Math.abs(Color.blue(c) - Color.blue(target)) < 16

    private fun savePages(prefix: String, sink: BitmapPageSink) {
        val dir = File("build/memory-book-pages").apply { mkdirs() }
        sink.pages.forEachIndexed { i, b -> File(dir, "${prefix}_${i + 1}.png").outputStream().use { b.compress(Bitmap.CompressFormat.PNG, 100, it) } }
    }

    @Before fun setUp() = Dispatchers.setMain(Dispatchers.Unconfined)

    @After fun tearDown() {
        Dispatchers.resetMain()
        env.close()
    }

    private fun photo(name: String, w: Int = 3000, h: Int = 2000): File {
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        Canvas(bmp).drawColor(Color.rgb(0x75, 0x62, 0xA8))
        return File(env.context.cacheDir, name).apply { outputStream().use { bmp.compress(Bitmap.CompressFormat.JPEG, 80, it) } }
    }

    private val longText = (1..120).joinToString(" ") { "Çağrı ile İstanbul'da şöyle güzel bir gün geçirdik, ılık rüzgâr ve öğle güneşi. $it" }

    @Test fun sampleSize_keepsLongSideAtLeastTarget() {
        assertEquals(1, MemoryBookGenerator.sampleSizeFor(800, 600))
        assertEquals(2, MemoryBookGenerator.sampleSizeFor(3000, 2000))
        assertEquals(4, MemoryBookGenerator.sampleSizeFor(4032, 3024))
        assertEquals(8, MemoryBookGenerator.sampleSizeFor(9000, 100))
    }

    @Test fun decodeScaled_limitsSize_andHandlesMissing() {
        val bmp = assertNotNull(MemoryBookGenerator.decodeScaled(photo("big.jpg", 3000, 2000)))
        assertTrue(maxOf(bmp.width, bmp.height) <= MemoryBookGenerator.MAX_PHOTO_PX)
        assertNull(MemoryBookGenerator.decodeScaled(File(env.context.cacheDir, "yok.jpg")))
        assertNull(MemoryBookGenerator.decodeScaled(File(env.context.cacheDir, "bozuk.jpg").apply { writeText("not an image") }))
    }

    @Test fun generatesMultiPagePdf_withCover_photos_andProgress() = runBlocking<Unit> {
        val repo = env.repo
        val a = repo.createEntry(EntryDraft("Uzun gün", longText, "Öğretmenimle karşılaştım", LocalDate.of(2026, 12, 1), Mood.GRATEFUL), false)
        repo.addPhotos(a, (1..3).map { Uri.fromFile(photo("p$it.jpg")) })
        repo.createEntry(EntryDraft("Kısa not", "Şişli'de çay içtik.", "", LocalDate.of(2026, 12, 2)), false)
        val entries = repo.entriesBetween(LocalDate.of(2026, 12, 1), LocalDate.of(2026, 12, 31), false)
        // Bir fotoğraf dosyası kaybolmuş olsun: PDF yine üretilmeli.
        entries.first().photos[1].file.delete()
        val progress = mutableListOf<Pair<Int, Int>>()
        val file = generator.generate(
            MemoryBookOptions("Aylık Anı Kitabım", "Aralık 2026", "test.pdf", entries, includePhotos = true, maxPhotosPerEntry = 2),
        ) { d, t -> progress += d to t }
        assertTrue(file.isFile)
        val sink = sinks.single()
        assertTrue(sink.closed)
        assertTrue(sink.pages.size >= 3, "kapak + uzun metin en az 3 sayfa olmalı, ${sink.pages.size}")
        assertEquals("%PDF-test pages=${sink.pages.size}", file.readText())
        assertEquals(listOf(0 to 2, 1 to 2, 2 to 2), progress)
        assertEquals(file.parentFile, env.media.exportsDir)
        // Elle görsel inceleme için sayfalar PNG olarak kaydedilir.
        savePages("sample", sink)
    }

    @Test fun withoutPhotos_isSmaller() = runBlocking<Unit> {
        val id = env.repo.createEntry(EntryDraft("Foto", "", "", LocalDate.of(2026, 12, 1)), false)
        env.repo.addPhotos(id, listOf(Uri.fromFile(photo("x.jpg"))))
        val entries = env.repo.entriesBetween(LocalDate.of(2026, 12, 1), LocalDate.of(2026, 12, 31), false)
        generator.generate(MemoryBookOptions("T", "P", "a.pdf", entries, includePhotos = true))
        generator.generate(MemoryBookOptions("T", "P", "b.pdf", entries, includePhotos = false))
        // Fotoğraflı sürümde fotoğraf rengi (marka moru) sayfada görünür, fotoğrafsızda görünmez.
        fun hasPhotoPixels(s: BitmapPageSink) = s.pages.drop(1).any { b -> (0 until b.height step 8).any { y -> near(b.getPixel(b.width / 2, y)) } }
        assertTrue(hasPhotoPixels(sinks[0]))
        assertFalse(hasPhotoPixels(sinks[1]))
        // Yeni üretim öncekini temizler: önbellekte tek PDF kalır.
        assertEquals(listOf("b.pdf"), env.media.exportsDir.list()!!.toList())
    }

    @Test fun cancellation_deletesPartialFile() = runBlocking<Unit> {
        repeat(30) { env.repo.createEntry(EntryDraft("Anı $it", longText, "", LocalDate.of(2026, 12, 1)), false) }
        val entries = env.repo.entriesBetween(LocalDate.of(2026, 12, 1), LocalDate.of(2026, 12, 31), false)
        val job = async(Dispatchers.Default) {
            generator.generate(MemoryBookOptions("T", "P", "c.pdf", entries)) { d, _ -> if (d == 2) throw CancellationException("iptal") }
        }
        val result = runCatching { job.await() }
        assertTrue(result.exceptionOrNull() is CancellationException)
        assertFalse(File(env.media.exportsDir, "c.pdf").exists())
        assertTrue(sinks.single().closed)
    }

    @Test fun deleteAll_removesExports() = runBlocking<Unit> {
        File(env.media.exportsDir, "eski.pdf").writeText("x")
        env.repo.deleteAll()
        assertTrue(env.media.exportsDir.list().isNullOrEmpty())
    }

    @Test fun viewModel_excludesDrafts_supportsSelection_generatesAndSaves() = runBlocking<Unit> {
        env.repo.createEntry(EntryDraft("Aralık anısı", "metin", "", LocalDate.of(2026, 12, 3)), false)
        val fav = env.repo.createEntry(EntryDraft("Favori", "metin", "", LocalDate.of(2026, 12, 5)), false)
        env.repo.setFavorite(fav, true)
        env.repo.createEntry(EntryDraft("Taslak", "metin", "", LocalDate.of(2026, 12, 6)), true)
        env.repo.createEntry(EntryDraft("Kasım", "metin", "", LocalDate.of(2026, 11, 6)), false)
        val vm = MemoryBookViewModel(env.context, env.repo, generator, env.appClock)
        suspend fun awaitLoaded() = withTimeout(5_000) { while (vm.state.value.loading) kotlinx.coroutines.delay(10) }
        awaitLoaded()
        assertEquals(listOf("Aralık anısı", "Favori"), vm.state.value.entries.map { it.title })
        vm.setFavoritesOnly(true); awaitLoaded()
        assertEquals(listOf("Favori"), vm.state.value.entries.map { it.title })
        vm.setFavoritesOnly(false); vm.setPeriod(BookPeriod.YEAR); awaitLoaded()
        assertEquals(3, vm.state.value.entries.size)
        assertEquals("Bugun-Ne-Oldu-2026.pdf", vm.fileName())
        vm.next() // gelecek yıla geçilemez
        assertEquals(2026, vm.state.value.year)

        vm.selectAll(false)
        vm.generate()
        assertEquals(R.string.book_nothing_selected, vm.state.value.message)
        vm.toggle(fav)
        vm.generate()
        withTimeout(10_000) { while (vm.state.value.phase !is BookPhase.Ready) kotlinx.coroutines.delay(20) }
        val ready = assertIs<BookPhase.Ready>(vm.state.value.phase)

        val target = File(env.context.cacheDir, "kaydedilen.pdf")
        vm.saveTo(Uri.fromFile(target))
        withTimeout(5_000) { while (vm.state.value.message != R.string.book_saved) kotlinx.coroutines.delay(10) }
        assertTrue(target.readBytes().contentEquals(ready.file.readBytes()))
    }
}
