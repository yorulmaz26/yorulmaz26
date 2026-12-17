package com.magiclumos.bugunneoldu.pdf

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import androidx.core.content.res.ResourcesCompat
import androidx.exifinterface.media.ExifInterface
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.domain.JournalEntry
import dagger.hilt.android.qualifiers.ApplicationContext
import java.io.File
import java.io.IOException
import java.io.OutputStream
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.withContext
import kotlin.coroutines.coroutineContext

/** PDF için seçenekler. [entries] tarih sırasıyla, kullanıcının seçtiği kayıtlardır. */
data class MemoryBookOptions(
    val title: String,
    val periodLabel: String,
    val fileName: String,
    val entries: List<JournalEntry>,
    val includePhotos: Boolean = true,
    val maxPhotosPerEntry: Int = 2,
)

/** Sayfa hedefi: gerçekte PdfDocument; testlerde sayfaları bitmap'e çizen bir uygulama kullanılabilir. */
interface PageSink {
    fun begin(number: Int, width: Int, height: Int): Canvas
    fun end()
    fun writeTo(out: OutputStream)
    fun close()
}

class PdfPageSink : PageSink {
    private val doc = PdfDocument()
    private var page: PdfDocument.Page? = null

    override fun begin(number: Int, width: Int, height: Int): Canvas {
        val p = doc.startPage(PdfDocument.PageInfo.Builder(width, height, number).create())
        page = p
        return p.canvas
    }

    override fun end() {
        page?.let(doc::finishPage)
        page = null
    }

    override fun writeTo(out: OutputStream) = doc.writeTo(out)
    override fun close() = doc.close()
}

class NotEnoughSpaceException : IOException("Yetersiz depolama alanı")

/**
 * Anı kitabını cihazda, ağ kullanmadan üretir (android.graphics.pdf.PdfDocument, A4 = 595×842 pt).
 *  - Yazı tipi uygulamanın gömülü Nunito Sans'ı; Türkçe karakterler (ç, ğ, ı, İ, ö, ş, ü) içerir.
 *  - Uzun metinler satır bazında sayfalara bölünür; fotoğraflar küçültülerek (inSampleSize) tek tek çözülür
 *    ve çizildikten hemen sonra bırakılır, böylece bellekte aynı anda tek fotoğraf bulunur.
 *  - Dosya önce uygulamanın önbelleğindeki exports klasörüne yazılır; kullanıcı izin vermeden hiçbir yere gönderilmez.
 */
@Singleton
class MemoryBookGenerator @Inject constructor(
    @ApplicationContext private val context: Context,
    private val mediaStore: MediaFileStore,
) {
    /** Testlerde değiştirilebilir. */
    internal var sinkFactory: () -> PageSink = { PdfPageSink() }

    suspend fun generate(options: MemoryBookOptions, onProgress: (done: Int, total: Int) -> Unit = { _, _ -> }): File =
        withContext(Dispatchers.IO) {
            mediaStore.clearExports()
            val dir = mediaStore.exportsDir
            if (dir.usableSpace in 0 until MIN_FREE_BYTES) throw NotEnoughSpaceException()
            val out = File(dir, options.fileName)
            val doc = sinkFactory()
            try {
                val writer = PageWriter(doc, Fonts(context))
                writer.cover(options)
                val total = options.entries.size
                onProgress(0, total)
                options.entries.forEachIndexed { i, entry ->
                    coroutineContext.ensureActive()
                    writer.entry(entry, options)
                    onProgress(i + 1, total)
                }
                writer.finish()
                coroutineContext.ensureActive()
                out.outputStream().use { doc.writeTo(it) }
                out
            } catch (t: Throwable) {
                out.delete()
                throw t
            } finally {
                doc.close()
            }
        }

    private class Fonts(context: Context) {
        val regular: Typeface = load(context, R.font.nunito_sans_400, Typeface.NORMAL)
        val semibold: Typeface = load(context, R.font.nunito_sans_600, Typeface.NORMAL)
        val bold: Typeface = load(context, R.font.nunito_sans_800, Typeface.BOLD)

        private fun load(context: Context, res: Int, fallbackStyle: Int): Typeface =
            runCatching { ResourcesCompat.getFont(context, res) }.getOrNull() ?: Typeface.create(Typeface.SANS_SERIF, fallbackStyle)
    }

    private inner class PageWriter(private val doc: PageSink, private val fonts: Fonts) {
        private var page: Canvas? = null
        private var pageNumber = 0
        private var y = 0f
        private val contentWidth = PAGE_W - 2 * MARGIN
        private val bottom = PAGE_H - MARGIN - FOOTER

        private fun paint(face: Typeface, size: Float, color: Int) = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = face
            textSize = size
            this.color = color
        }

        private val dateP = paint(fonts.semibold, 10f, PRIMARY)
        private val titleP = paint(fonts.bold, 16f, TEXT)
        private val bodyP = paint(fonts.regular, 11f, TEXT)
        private val highlightP = paint(fonts.semibold, 11f, TEXT)
        private val metaP = paint(fonts.regular, 9f, MUTED)
        private val footerP = paint(fonts.regular, 8.5f, MUTED)

        private val canvas: Canvas get() = page!!

        private fun newPage() {
            closePage()
            pageNumber++
            page = doc.begin(pageNumber, PAGE_W.toInt(), PAGE_H.toInt())
            canvas.drawColor(Color.WHITE)
            y = MARGIN
        }

        private fun closePage() {
            val p = page ?: return
            if (pageNumber > 1) {
                val text = context.getString(R.string.pdf_page_footer, pageNumber)
                val w = footerP.measureText(text)
                p.drawText(text, (PAGE_W - w) / 2, PAGE_H - MARGIN / 2, footerP)
            }
            doc.end()
            page = null
        }

        private fun ensure(height: Float) {
            if (page == null || y + height > bottom) newPage()
        }

        fun finish() = closePage()

        fun cover(options: MemoryBookOptions) {
            newPage()
            val c = canvas
            c.drawRect(0f, 0f, PAGE_W, PAGE_H, Paint().apply { color = BACKGROUND })
            c.drawRect(0f, 0f, PAGE_W, 10f, Paint().apply { color = PRIMARY })
            var cy = PAGE_H * 0.32f
            cy = drawCentered(context.getString(R.string.app_name), paint(fonts.semibold, 14f, PRIMARY), cy)
            cy += 18f
            cy = drawCentered(options.title, paint(fonts.bold, 30f, TEXT), cy)
            cy += 10f
            cy = drawCentered(options.periodLabel, paint(fonts.semibold, 16f, MUTED), cy)
            cy += 26f
            c.drawRoundRect(RectF(PAGE_W / 2 - 40f, cy, PAGE_W / 2 + 40f, cy + 4f), 2f, 2f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = ACCENT })
            cy += 26f
            val count = context.resources.getQuantityString(R.plurals.pdf_entry_count, options.entries.size, options.entries.size)
            drawCentered(count, paint(fonts.regular, 12f, MUTED), cy)
            drawCentered(context.getString(R.string.pdf_cover_footer), paint(fonts.regular, 9f, MUTED), PAGE_H - MARGIN - 12f)
            closePage()
        }

        private fun drawCentered(text: String, p: TextPaint, top: Float): Float {
            val layout = layout(text, p, contentWidth, Layout.Alignment.ALIGN_CENTER)
            canvas.save()
            canvas.translate(MARGIN, top)
            layout.draw(canvas)
            canvas.restore()
            return top + layout.height
        }

        fun entry(entry: JournalEntry, options: MemoryBookOptions) {
            // Tarih satırı ile başlığın en az ilk satırı birlikte kalsın.
            ensure(60f)
            if (y > MARGIN) {
                canvas.drawLine(MARGIN, y, PAGE_W - MARGIN, y, Paint().apply { color = DIVIDER; strokeWidth = 0.8f })
                y += 18f
            }
            val dateLine = buildString {
                append(DateFormats.fullDate(entry.entryDate))
                entry.mood?.let { append("  ·  ").append(context.getString(it.labelRes)) }
                if (entry.isFavorite) append("  ·  ").append(context.getString(R.string.pdf_favorite))
            }
            text(dateLine, dateP, after = 6f)
            if (entry.title.isNotBlank()) text(entry.title, titleP, after = 8f)
            if (entry.highlight.isNotBlank()) highlight(entry.highlight)
            if (entry.content.isNotBlank()) text(entry.content, bodyP, after = 8f, lineSpacing = 1.3f)
            if (options.includePhotos) {
                entry.photos.sortedBy { it.displayOrder }.take(options.maxPhotosPerEntry).forEach { photo(it.file) }
                val extra = entry.photos.size - options.maxPhotosPerEntry
                if (extra > 0) text(context.resources.getQuantityString(R.plurals.pdf_more_photos, extra, extra), metaP, after = 6f)
            }
            val notes = buildList {
                if (entry.videos.isNotEmpty()) add(context.resources.getQuantityString(R.plurals.pdf_videos, entry.videos.size, entry.videos.size))
                if (entry.audios.isNotEmpty()) add(context.resources.getQuantityString(R.plurals.pdf_audios, entry.audios.size, entry.audios.size))
            }
            if (notes.isNotEmpty()) text(context.getString(R.string.pdf_media_note, notes.joinToString(", ")), metaP, after = 6f)
            y += 14f
        }

        private fun highlight(text: String) {
            val layout = layout(text, highlightP, contentWidth - 14f, lineSpacing = 1.25f)
            drawLayoutAcrossPages(layout, MARGIN + 14f) { top, h ->
                canvas.drawRoundRect(RectF(MARGIN, top, MARGIN + 3f, top + h), 1.5f, 1.5f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = ACCENT })
            }
            y += 10f
        }

        private fun text(text: String, p: TextPaint, after: Float, lineSpacing: Float = 1.15f) {
            drawLayoutAcrossPages(layout(text, p, contentWidth, lineSpacing = lineSpacing), MARGIN)
            y += after
        }

        /** Uzun metni satır satır böler; sığmayan satırlar bir sonraki sayfaya geçer. */
        private fun drawLayoutAcrossPages(layout: StaticLayout, x: Float, decorate: ((top: Float, height: Float) -> Unit)? = null) {
            var line = 0
            while (line < layout.lineCount) {
                ensure(layout.getLineBottom(line) - layout.getLineTop(line).toFloat())
                val startTop = layout.getLineTop(line)
                var end = line
                while (end + 1 < layout.lineCount && y + (layout.getLineBottom(end + 1) - startTop) <= bottom) end++
                val h = (layout.getLineBottom(end) - startTop).toFloat()
                decorate?.invoke(y, h)
                canvas.save()
                canvas.translate(x, y - startTop)
                canvas.clipRect(0f, startTop.toFloat(), layout.width.toFloat(), layout.getLineBottom(end).toFloat())
                layout.draw(canvas)
                canvas.restore()
                y += h
                line = end + 1
                if (line < layout.lineCount) newPage()
            }
        }

        private fun photo(file: File) {
            val bmp = decodeScaled(file)
            if (bmp == null) {
                text(context.getString(R.string.pdf_photo_missing), metaP, after = 6f)
                return
            }
            try {
                val scale = minOf(contentWidth / bmp.width, MAX_PHOTO_H / bmp.height)
                val w = bmp.width * scale
                val h = bmp.height * scale
                ensure(h + 10f)
                val left = MARGIN + (contentWidth - w) / 2
                canvas.drawBitmap(bmp, null, RectF(left, y, left + w, y + h), Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG))
                y += h + 10f
            } finally {
                bmp.recycle()
            }
        }

        private fun layout(
            text: String,
            p: TextPaint,
            width: Float,
            align: Layout.Alignment = Layout.Alignment.ALIGN_NORMAL,
            lineSpacing: Float = 1.15f,
        ): StaticLayout = StaticLayout.Builder.obtain(text, 0, text.length, p, width.toInt())
            .setAlignment(align)
            .setLineSpacing(0f, lineSpacing)
            .setIncludePad(false)
            .build()
    }

    companion object {
        const val PAGE_W = 595f
        const val PAGE_H = 842f
        const val MARGIN = 48f
        private const val FOOTER = 18f
        private const val MAX_PHOTO_H = 320f
        /** Fotoğrafın en uzun kenarı en çok bu kadar piksele küçültülür (~2× baskı yoğunluğu, makul dosya boyutu). */
        const val MAX_PHOTO_PX = 1000
        private const val MIN_FREE_BYTES = 20L * 1024 * 1024

        private val PRIMARY = Color.rgb(0x75, 0x62, 0xA8)
        private val ACCENT = Color.rgb(0xE9, 0xB9, 0x82)
        private val TEXT = Color.rgb(0x29, 0x25, 0x36)
        private val MUTED = Color.rgb(0x6B, 0x66, 0x7A)
        private val DIVIDER = Color.rgb(0xE4, 0xDF, 0xEC)
        private val BACKGROUND = Color.rgb(0xF8, 0xF6, 0xF2)

        fun sampleSizeFor(width: Int, height: Int, maxPx: Int = MAX_PHOTO_PX): Int {
            var sample = 1
            while (maxOf(width, height) / (sample * 2) >= maxPx) sample *= 2
            return sample
        }

        /** Belleğe yalnızca küçültülmüş hâli alınır; EXIF yönü uygulanır. Dosya yoksa/okunamazsa null. */
        fun decodeScaled(file: File, maxPx: Int = MAX_PHOTO_PX): Bitmap? {
            if (!file.isFile) return null
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(file.path, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
            val opts = BitmapFactory.Options().apply { inSampleSize = sampleSizeFor(bounds.outWidth, bounds.outHeight, maxPx) }
            val decoded = runCatching { BitmapFactory.decodeFile(file.path, opts) }.getOrNull() ?: return null
            val longSide = maxOf(decoded.width, decoded.height)
            val m = Matrix()
            if (longSide > maxPx) m.postScale(maxPx.toFloat() / longSide, maxPx.toFloat() / longSide)
            val rotation = runCatching { ExifInterface(file.path).rotationDegrees }.getOrDefault(0)
            if (rotation != 0) m.postRotate(rotation.toFloat())
            if (m.isIdentity) return decoded
            val out = Bitmap.createBitmap(decoded, 0, 0, decoded.width, decoded.height, m, true)
            if (out !== decoded) decoded.recycle()
            return out
        }
    }
}
