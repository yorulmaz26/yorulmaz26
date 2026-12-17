package com.magiclumos.bugunneoldu.data.backup

import kotlinx.serialization.Serializable

/**
 * Yedek arşivi (ZIP) biçimi — ayrıntı: docs/BACKUP_FORMAT.md
 *
 *   manifest.json   BackupManifest
 *   entries.json    List<BackupEntry>
 *   media/<dosya>   fotoğraflar; BackupMedia.file bu yolu gösterir
 *
 * Ayarlar ve PIN yedeğe DAHİL EDİLMEZ.
 */
@Serializable
data class BackupManifest(
    val format: String = FORMAT_ID,
    val formatVersion: Int,
    val appVersion: String,
    val exportedAt: String,
    val entryCount: Int,
    val mediaCount: Int,
) {
    companion object {
        const val FORMAT_ID = "bugun-ne-oldu-backup"
        const val CURRENT_VERSION = 1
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
)
