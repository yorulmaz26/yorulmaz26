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
    indices = [Index("entryId"), Index("mediaType")],
)
data class MediaAttachmentEntity(
    @PrimaryKey val id: String,
    val entryId: String,
    /** Uygulama özel medya klasörüne göre dosya adı (ör. "3f2a….jpg"). Mutlak yol saklanmaz. */
    val localPath: String,
    /** Aynı türdeki ekler arasındaki sıra (fotoğraflar, videolar ve ses kayıtları ayrı sıralanır). */
    val displayOrder: Int,
    val createdAt: Long,
    /** IMAGE / AUDIO / VIDEO — bkz. MediaType. v1'den gelen satırlar migration ile IMAGE olur. */
    @ColumnInfo(defaultValue = "IMAGE") val mediaType: String = MediaTypes.IMAGE,
    val mimeType: String? = null,
    /** Ses/video süresi (ms); fotoğrafta null. */
    val durationMs: Long? = null,
    /** Dosya boyutu (bayt); v1'den gelen fotoğraflarda bilinmediği için null olabilir. */
    val sizeBytes: Long? = null,
    /** Video için üretilen küçük resim dosyası (medya klasöründe). */
    val thumbnailPath: String? = null,
)

/** Veritabanında saklanan medya türü anahtarları (enum adlarıyla aynı, değiştirilmemeli). */
object MediaTypes {
    const val IMAGE = "IMAGE"
    const val AUDIO = "AUDIO"
    const val VIDEO = "VIDEO"
}

/**
 * Zaman kapsülü: günlük kayıtlarından AYRI bir modeldir. [openDate] takvim günüdür;
 * o gün (yerel saatle) başladığında kapsül açılabilir hale gelir.
 */
@Entity(tableName = "time_capsules", indices = [Index("openDate")])
data class TimeCapsuleEntity(
    @PrimaryKey val id: String,
    val title: String,
    val message: String,
    /** İsteğe bağlı fotoğraf (medya klasöründe dosya adı). */
    val photoPath: String?,
    val openDate: LocalDate,
    val createdAt: Long,
    val updatedAt: Long,
    /** Açılma bildirimi gönderildiği an (tekrar bildirim gönderilmesin diye). */
    val notifiedAt: Long?,
    /** Kullanıcının kapsülü açıp ilk kez okuduğu an. */
    val openedAt: Long?,
)

@Entity(tableName = "event_categories")
data class EventCategoryEntity(
    @PrimaryKey val id: String,
    val name: String,
    val createdAt: Long,
)

/**
 * Önemli yaşam olayı. [category] yerleşik bir kategori anahtarıdır; kullanıcı kendi kategorisini seçtiyse
 * "CUSTOM" olur ve [customCategoryId] doldurulur. Özel kategori silinirse olay "OTHER" gibi gösterilir.
 */
@Entity(
    tableName = "life_events",
    foreignKeys = [
        ForeignKey(
            entity = EventCategoryEntity::class,
            parentColumns = ["id"],
            childColumns = ["customCategoryId"],
            onDelete = ForeignKey.SET_NULL,
        ),
    ],
    indices = [Index("eventDate"), Index("customCategoryId")],
)
data class LifeEventEntity(
    @PrimaryKey val id: String,
    val title: String,
    val description: String,
    val eventDate: LocalDate,
    val category: String,
    val customCategoryId: String?,
    /** NONE veya YEARLY. */
    val recurrence: String,
    val coverPath: String?,
    val createdAt: Long,
    val updatedAt: Long,
)

/** Olay ↔ günlük kaydı bağlantısı (çoka çok). İki taraftan biri silinince bağlantı da silinir. */
@Entity(
    tableName = "event_entry_links",
    primaryKeys = ["eventId", "entryId"],
    foreignKeys = [
        ForeignKey(entity = LifeEventEntity::class, parentColumns = ["id"], childColumns = ["eventId"], onDelete = ForeignKey.CASCADE),
        ForeignKey(entity = JournalEntryEntity::class, parentColumns = ["id"], childColumns = ["entryId"], onDelete = ForeignKey.CASCADE),
    ],
    indices = [Index("entryId")],
)
data class EventEntryLinkEntity(
    val eventId: String,
    val entryId: String,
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
