package com.magiclumos.bugunneoldu.data.db

import androidx.room.Entity
import androidx.room.PrimaryKey

/**
 * Giden kutusu: yerel her değişiklik SQLite tetikleyicisiyle buraya yazılır (bkz. [SyncTriggers]).
 * Aynı varlık için tek satır tutulur; [changedAt] son değişikliği gösterir.
 */
@Entity(tableName = "sync_outbox", primaryKeys = ["entityType", "entityId"])
data class SyncOutboxEntity(
    val entityType: String,
    val entityId: String,
    val changedAt: Long,
)

/** Tek satırlık denetim tablosu: [applying] = 1 iken (uzaktan gelen uygulanırken) tetikleyiciler susar. */
@Entity(tableName = "sync_control")
data class SyncControlEntity(
    @PrimaryKey val id: Int = 1,
    val applying: Int = 0,
)

/** Varlığın buluttaki son bilinen sürümü (iyimser kilit için baseRev). */
@Entity(tableName = "sync_state", primaryKeys = ["entityType", "entityId"])
data class SyncStateEntity(
    val entityType: String,
    val entityId: String,
    val baseRev: Long,
)

/** Kullanıcının çözmesi gereken çakışma: iki sürüm de saklanır, hiçbiri sessizce kaybolmaz. */
@Entity(tableName = "sync_conflicts", primaryKeys = ["entityType", "entityId"])
data class SyncConflictEntity(
    val entityType: String,
    val entityId: String,
    /** Yerel sürüm (JSON); yerelde silinmişse null. */
    val localJson: String?,
    /** Uzak sürüm (JSON); uzakta silinmişse null. */
    val remoteJson: String?,
    val remoteRev: Long,
    val detectedAt: Long,
)

/** Medya yükleme durumu: kesilen yükleme oturumu kaldığı yerden sürer, yüklenen dosya tekrar gönderilmez. */
@Entity(tableName = "media_uploads")
data class MediaUploadEntity(
    @PrimaryKey val fileName: String,
    val sessionUri: String?,
    val uploadedAt: Long?,
)

/** Anahtar/değer: çekme imleçleri, son başarılı yedek zamanı, son hata. */
@Entity(tableName = "sync_meta")
data class SyncMetaEntity(
    @PrimaryKey val key: String,
    val value: String,
)
