package com.magiclumos.bugunneoldu.data.backup

import kotlinx.serialization.Serializable

/**
 * Yedek arşivi (ZIP) biçimi — ayrıntı: docs/BACKUP_FORMAT.md
 *
 *   manifest.json   BackupManifest
 *   entries.json    List<BackupEntry>
 *   capsules.json   List<BackupCapsule>        (formatVersion ≥ 2)
 *   events.json     BackupEvents               (formatVersion ≥ 2)
 *   media/<dosya>   fotoğraf, video, ses, küçük resim, kapsül fotoğrafı, olay kapağı
 *
 * v1 yedeklerinde capsules.json/events.json yoktur ve medya alanlarında yalnızca fotoğraf bulunur;
 * eksik alanlar varsayılan değerlerle (IMAGE, boş liste) okunur. Ayarlar ve PIN yedeğe DAHİL EDİLMEZ.
 */
@Serializable
data class BackupManifest(
    val format: String = FORMAT_ID,
    val formatVersion: Int,
    val appVersion: String,
    val exportedAt: String,
    val entryCount: Int,
    val mediaCount: Int,
    val capsuleCount: Int = 0,
    val eventCount: Int = 0,
) {
    companion object {
        const val FORMAT_ID = "bugun-ne-oldu-backup"
        const val CURRENT_VERSION = 2
    }
}

@Serializable
data class BackupEntry(
    val id: String,
    val title: String = "",
    val content: String = "",
    val highlight: String = "",
    /** ISO yerel tarih (yyyy-MM-dd) — takvim günü. */
    val entryDate: String,
    val createdAt: Long,
    val updatedAt: Long,
    val mood: String? = null,
    val isFavorite: Boolean = false,
    val isDraft: Boolean = false,
    val media: List<BackupMedia> = emptyList(),
)

@Serializable
data class BackupMedia(
    val id: String,
    /** Arşiv içindeki yol, her zaman "media/<ad>" biçiminde. */
    val file: String,
    val displayOrder: Int,
    val createdAt: Long,
    /** v2: IMAGE | AUDIO | VIDEO. v1 yedeklerinde yoktur → IMAGE. */
    val mediaType: String = "IMAGE",
    val mimeType: String? = null,
    val durationMs: Long? = null,
    val sizeBytes: Long? = null,
    /** v2: video küçük resmi, "media/<ad>". */
    val thumbnail: String? = null,
)

@Serializable
data class BackupCapsule(
    val id: String,
    val title: String,
    val message: String,
    val photo: String? = null,
    val openDate: String,
    val createdAt: Long,
    val updatedAt: Long,
    val notifiedAt: Long? = null,
    val openedAt: Long? = null,
)

@Serializable
data class BackupEvents(
    val categories: List<BackupCategory> = emptyList(),
    val events: List<BackupEvent> = emptyList(),
    val links: List<BackupLink> = emptyList(),
)

@Serializable
data class BackupCategory(val id: String, val name: String, val createdAt: Long)

@Serializable
data class BackupEvent(
    val id: String,
    val title: String,
    val description: String = "",
    val eventDate: String,
    val category: String,
    val customCategoryId: String? = null,
    val recurrence: String = "NONE",
    val cover: String? = null,
    val createdAt: Long,
    val updatedAt: Long,
)

@Serializable
data class BackupLink(val eventId: String, val entryId: String, val createdAt: Long)
