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
    val videos: List<VideoClip> = emptyList(),
    val audios: List<AudioClip> = emptyList(),
) {
    val hasMeaningfulContent: Boolean
        get() = title.isNotBlank() || content.isNotBlank() || highlight.isNotBlank() ||
            photos.isNotEmpty() || videos.isNotEmpty() || audios.isNotEmpty()

    /** Kartta gösterilecek ilk görsel: önce fotoğraf, yoksa video küçük resmi. */
    val coverImage: File? get() = photos.firstOrNull()?.file ?: videos.firstOrNull()?.thumbnail
}

enum class MediaType { IMAGE, AUDIO, VIDEO }

/** Uygulamanın özel depolama alanına kopyalanmış fotoğraf. */
data class Photo(
    val id: String,
    val entryId: String,
    val file: File,
    val displayOrder: Int,
)

/** Uygulama klasörüne kopyalanmış video. [thumbnail] üretilemediyse null. */
data class VideoClip(
    val id: String,
    val entryId: String,
    val file: File,
    val thumbnail: File?,
    val mimeType: String?,
    val durationMs: Long?,
    val sizeBytes: Long?,
    val displayOrder: Int,
)

/** Sesli günlük kaydı. */
data class AudioClip(
    val id: String,
    val entryId: String,
    val file: File,
    val mimeType: String?,
    val durationMs: Long?,
    val sizeBytes: Long?,
    val displayOrder: Int,
    val createdAt: Long,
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
