package com.magiclumos.bugunneoldu.data.db

import androidx.room.ColumnInfo
import androidx.room.Embedded
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey
import androidx.room.Relation
import java.time.LocalDate

/**
 * Günlük kaydı. [id] UUID'dir: yedekten geri yüklemede ve ileride cihazlar arası eşitlemede
 * aynı kaydın çiftlenmemesi için cihazdan bağımsız kimlik kullanılır.
 * [entryDate] takvim günüdür (epochDay olarak saklanır), saat dilimi değişse de kaymaz.
 */
@Entity(
    tableName = "journal_entries",
    indices = [Index("entryDate"), Index("isFavorite"), Index("mood"), Index("updatedAt")],
)
data class JournalEntryEntity(
    @PrimaryKey val id: String,
    val title: String,
    val content: String,
    @ColumnInfo(defaultValue = "") val highlight: String,
    val entryDate: LocalDate,
    val createdAt: Long,
    val updatedAt: Long,
    val mood: String?,
    val isFavorite: Boolean,
    val isDraft: Boolean,
    /** Türkçe-duyarsız arama için sadeleştirilmiş başlık + metin (bkz. SearchNormalizer). */
    val searchText: String,
)

@Entity(
    tableName = "media_attachments",
    foreignKeys = [
        ForeignKey(
            entity = JournalEntryEntity::class,
            parentColumns = ["id"],
            childColumns = ["entryId"],
            onDelete = ForeignKey.CASCADE,
        ),
    ],
    indices = [Index("entryId")],
)
data class MediaAttachmentEntity(
    @PrimaryKey val id: String,
    val entryId: String,
    /** Uygulama özel medya klasörüne göre dosya adı (ör. "3f2a….jpg"). Mutlak yol saklanmaz. */
    val localPath: String,
    val displayOrder: Int,
    val createdAt: Long,
)

data class EntryWithMedia(
    @Embedded val entry: JournalEntryEntity,
    @Relation(parentColumn = "id", entityColumn = "entryId")
    val media: List<MediaAttachmentEntity>,
)

data class DaySummaryRow(
    val entryDate: LocalDate,
    val count: Int,
    val mood: String?,
)
