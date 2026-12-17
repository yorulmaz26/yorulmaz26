package com.magiclumos.kararver.ui.share

import android.content.ClipData
import androidx.core.graphics.withTranslation
import androidx.core.graphics.createBitmap
import android.content.Context
import android.content.Intent
import android.content.res.Resources
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import androidx.core.content.FileProvider
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.repo.DecisionDetail
import com.magiclumos.kararver.domain.ProConKind
import com.magiclumos.kararver.ui.components.categoryName
import com.magiclumos.kararver.ui.components.statusName
import java.io.File

/**
 * Tek bir kararın paylaşım özeti. Kişisel notlar (karar notu ve sonradan değerlendirme)
 * yalnızca [includeNotes] true ise eklenir; varsayılan olarak dışarıda kalır.
 * Tüm geçmişi toplu paylaşma özelliği bilinçli olarak yoktur.
 */
fun buildShareText(res: Resources, detail: DecisionDetail, includeNotes: Boolean): String {
    val d = detail.decision
    val sb = StringBuilder()
    sb.appendLine("🧭 ${d.title}")
    sb.appendLine(res.getString(R.string.share_meta, res.getString(categoryName(d.category)), res.getString(statusName(d.status))))
    if (detail.options.isNotEmpty() && d.type != DecisionType.YES_NO) {
        sb.appendLine()
        sb.appendLine(res.getString(R.string.hist_options_header) + ":")
        val pc = detail.prosCons.groupBy { it.optionId }
        detail.options.forEach { o ->
            sb.appendLine("• " + listOfNotNull(o.emoji, o.label).joinToString(" "))
            pc[o.id].orEmpty().forEach { item ->
                val sign = if (item.kind == ProConKind.PRO.name) "+" else "−"
                sb.appendLine("   $sign ${item.text} (${item.importance})")
            }
        }
    }
    if (detail.criteria.isNotEmpty()) {
        sb.appendLine(res.getString(R.string.hist_criteria_header) + ": " + detail.criteria.joinToString { "${it.name} (${it.weight})" })
    }
    detail.results.firstOrNull()?.let { r ->
        sb.appendLine()
        sb.appendLine(if (r.isTie) res.getString(R.string.hist_tie) + ": " + r.resultText else res.getString(R.string.hist_result, r.resultText))
    }
    d.finalChoice?.let { sb.appendLine(res.getString(R.string.hist_final_choice, it)) }
    if (includeNotes) {
        d.note?.let { sb.appendLine().appendLine(res.getString(R.string.hist_note) + ": " + it) }
        d.outcomeNote?.let { sb.appendLine(res.getString(R.string.journal_outcome) + ": " + it) }
    }
    sb.appendLine()
    sb.append(res.getString(R.string.share_footer))
    return sb.toString().trim()
}

fun shareText(context: Context, text: String) {
    val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
    context.startActivity(Intent.createChooser(send, context.getString(R.string.share_title)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
}

/** Metni sade bir kart görseline çizer ve uygulama önbelleğine (cache/shared) PNG olarak yazar. */
fun renderShareImage(context: Context, text: String): File {
    val width = 1080
    val pad = 72
    val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE; textSize = 44f; typeface = Typeface.DEFAULT }
    val layout = StaticLayout.Builder.obtain(text, 0, text.length, paint, width - pad * 2)
        .setAlignment(Layout.Alignment.ALIGN_NORMAL).setLineSpacing(8f, 1f).build()
    val height = layout.height + pad * 2 + 24
    val bmp = createBitmap(width, height)
    val canvas = Canvas(bmp)
    canvas.drawColor(Color.rgb(0x14, 0x24, 0x3A))
    canvas.drawRect(0f, 0f, width.toFloat(), 16f, Paint().apply { color = Color.rgb(0x20, 0xB8, 0xA6) })
    canvas.withTranslation(pad.toFloat(), pad.toFloat()) { layout.draw(this) }
    val dir = File(context.cacheDir, "shared").apply { mkdirs() }
    // Eski paylaşım görselleri temizlenir; önbellekte birikmez.
    dir.listFiles()?.forEach { it.delete() }
    val file = File(dir, "karar-${System.currentTimeMillis()}.png")
    file.outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
    bmp.recycle()
    return file
}

fun shareImage(context: Context, file: File) {
    val uri = FileProvider.getUriForFile(context, context.packageName + ".fileprovider", file)
    val send = Intent(Intent.ACTION_SEND).setType("image/png")
        .putExtra(Intent.EXTRA_STREAM, uri)
        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    send.clipData = ClipData.newRawUri(null, uri)
    context.startActivity(Intent.createChooser(send, context.getString(R.string.share_title)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
}
