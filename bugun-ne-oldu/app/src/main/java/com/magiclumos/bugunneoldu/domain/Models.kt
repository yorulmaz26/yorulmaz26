package com.magiclumos.bugunneoldu.domain

import java.io.File
import java.time.LocalDate

/** Uygulama içinde kullanılan günlük kaydı. [entryDate] takvim günüdür; zaman damgaları epoch milisaniyedir (UTC). */
data class JournalEntry(
    val id: String,
    val title: String,
    val content: String,
    val highlight: String,
    val entryDate: LocalDate,
    val createdAt: Long,
    val updatedAt: Long,
    val mood: Mood?,
    val isFavorite: Boolean,
    val isDraft: Boolean,
    val photos: List<Photo>,
) {
    val hasMeaningfulContent: Boolean
        get() = title.isNotBlank() || content.isNotBlank() || highlight.isNotBlank() || photos.isNotEmpty()
}

/** Uygulamanın özel depolama alanına kopyalanmış fotoğraf. */
data class Photo(
    val id: String,
    val entryId: String,
    val file: File,
    val displayOrder: Int,
)

/** Anılarım filtreleri. Boş/null alanlar filtre uygulanmadığı anlamına gelir. */
data class EntryFilter(
    val query: String = "",
    val favoritesOnly: Boolean = false,
    val photosOnly: Boolean = false,
    val mood: Mood? = null,
    val from: LocalDate? = null,
    val to: LocalDate? = null,
) {
    val isActive: Boolean
        get() = query.isNotBlank() || favoritesOnly || photosOnly || mood != null || from != null || to != null
}

/** Takvimde bir günün özeti: kayıt sayısı ve (varsa) o günün son seçilen ruh hâli. */
data class DaySummary(val date: LocalDate, val count: Int, val mood: Mood?)
