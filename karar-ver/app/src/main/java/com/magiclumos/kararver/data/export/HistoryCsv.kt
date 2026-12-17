package com.magiclumos.kararver.data.export

import com.magiclumos.kararver.data.db.DecisionEntity
import com.magiclumos.kararver.data.repo.DecisionRepository
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter

/**
 * Geçmişin CSV dışa aktarımı (Premium). Tamamen cihazda üretilir; dosyayı kullanıcı seçtiği konuma kaydeder.
 * RFC 4180 kaçışı yapılır ve hesap tablolarında formül olarak çalışabilecek hücreler (=, +, -, @ ile başlayan)
 * etkisizleştirilir (CSV injection önlemi).
 */
object HistoryCsv {
    val HEADER = listOf("id", "type", "category", "status", "title", "created", "updated", "final_choice", "options", "note")
    private val iso = DateTimeFormatter.ISO_OFFSET_DATE_TIME

    suspend fun build(repo: DecisionRepository, includeNotes: Boolean, zone: ZoneId = ZoneId.systemDefault()): String {
        val rows = repo.allDecisions().map { d -> row(d, repo.loadQuickPickOptions(d.id).map { it.label }, includeNotes, zone) }
        return render(listOf(HEADER) + rows)
    }

    fun row(d: DecisionEntity, options: List<String>, includeNotes: Boolean, zone: ZoneId): List<String> = listOf(
        d.uuid, d.type.name, d.category.name, d.status.name, d.title,
        iso.format(Instant.ofEpochMilli(d.createdAt).atZone(zone)), iso.format(Instant.ofEpochMilli(d.updatedAt).atZone(zone)),
        d.finalChoice.orEmpty(), options.joinToString(" | "),
        if (includeNotes) d.note.orEmpty() else "",
    )

    fun render(rows: List<List<String>>): String = buildString {
        append('\uFEFF') // Excel'in UTF-8'i tanıması için BOM
        rows.forEach { r -> append(r.joinToString(",") { cell(it) }).append("\r\n") }
    }

    fun cell(raw: String): String {
        val v = if (raw.isNotEmpty() && raw[0] in "=+-@\t\r") "'$raw" else raw
        return if (v.any { it == ',' || it == '"' || it == '\n' || it == '\r' }) "\"" + v.replace("\"", "\"\"") + "\"" else v
    }
}
