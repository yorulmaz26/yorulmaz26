package com.magiclumos.kararver.data.db

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey

/** Karar türü; veritabanında metin olarak saklanır (sıra değişse de güvenli). */
enum class DecisionType { QUICK_PICK, YES_NO, COMPARE, PROS_CONS }

/** Karar kategorisi (v2). Hazır kategoriler genel ve tarafsızdır. */
enum class DecisionCategory { DAILY, SHOPPING, EDUCATION_WORK, TRAVEL, HOBBY, OTHER }

/** Karar günlüğü durumu (v2). OPEN: henüz karar verilmedi. */
enum class DecisionStatus { OPEN, DECIDED, POSTPONED, ABANDONED }

/** Sonucun hangi yöntemle üretildiği. */
enum class ResultMethod { WHEEL, INSTANT, YES_NO, WEIGHTED }

/**
 * Bir karar kaydı. Alt kayıtlar (seçenekler, ölçütler, puanlar, sonuçlar) karar silindiğinde
 * CASCADE ile birlikte silinir. Tarihler epoch milisaniye.
 */
@Entity(tableName = "decisions", indices = [Index("updatedAt"), Index(value = ["uuid"], unique = true)])
data class DecisionEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val title: String,
    val type: DecisionType,
    val note: String? = null,
    /** Kullanıcının kendi verdiği nihai karar (karşılaştırmada); hesaplanan sonuçtan bağımsız. */
    val finalChoice: String? = null,
    val createdAt: Long,
    val updatedAt: Long,
    // --- v2: karar günlüğü ---
    @ColumnInfo(defaultValue = "OTHER") val category: DecisionCategory = DecisionCategory.OTHER,
    @ColumnInfo(defaultValue = "OPEN") val status: DecisionStatus = DecisionStatus.OPEN,
    /** Durumun DECIDED/POSTPONED/ABANDONED olarak işaretlendiği an. */
    val decidedAt: Long? = null,
    /** “Bu karar nasıl sonuçlandı?” sonradan değerlendirme notu. */
    val outcomeNote: String? = null,
    /** Değerlendirme hatırlatma zamanı (null: hatırlatma yok). */
    val reviewAt: Long? = null,
    // --- v3: bulut senkronizasyonu (yalnızca kullanıcı onay verirse kullanılır) ---
    /** Cihazlar arası kalıcı kimlik. */
    val uuid: String = java.util.UUID.randomUUID().toString(),
    /** Sunucudaki son bilinen sürüm (0: hiç gönderilmedi). */
    @ColumnInfo(defaultValue = "0") val syncVersion: Long = 0,
    /** Son senkronize edilen updatedAt; updatedAt farklıysa kayıt “kirli”dir. */
    val syncedAt: Long? = null,
)

@Entity(
    tableName = "decision_options",
    foreignKeys = [ForeignKey(DecisionEntity::class, ["id"], ["decisionId"], onDelete = ForeignKey.CASCADE)],
    indices = [Index("decisionId")],
)
data class DecisionOptionEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val decisionId: Long,
    val label: String,
    val position: Int,
    /** v2: isteğe bağlı emoji. */
    val emoji: String? = null,
)

@Entity(
    tableName = "criteria",
    foreignKeys = [ForeignKey(DecisionEntity::class, ["id"], ["decisionId"], onDelete = ForeignKey.CASCADE)],
    indices = [Index("decisionId")],
)
data class CriterionEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val decisionId: Long,
    val name: String,
    /** Önem ağırlığı 1–5. */
    val weight: Int,
    val position: Int,
    /** v2: ölçüt grubu (ör. “Maliyet”). */
    val groupName: String? = null,
    /** v2: “Bu ölçüt neden önemli?” notu. */
    val rationale: String? = null,
)

/** Seçenek × ölçüt puanı (1–5). Seçenek veya ölçüt silinince puan da silinir. */
@Entity(
    tableName = "option_scores",
    primaryKeys = ["optionId", "criterionId"],
    foreignKeys = [
        ForeignKey(DecisionOptionEntity::class, ["id"], ["optionId"], onDelete = ForeignKey.CASCADE),
        ForeignKey(CriterionEntity::class, ["id"], ["criterionId"], onDelete = ForeignKey.CASCADE),
    ],
    indices = [Index("criterionId")],
)
data class OptionScoreEntity(
    val optionId: Long,
    val criterionId: Long,
    val score: Int,
)

/** Kararın bir sonucu (her çark çevirişi veya hesaplama anlık görüntüsü). */
@Entity(
    tableName = "decision_results",
    foreignKeys = [ForeignKey(DecisionEntity::class, ["id"], ["decisionId"], onDelete = ForeignKey.CASCADE)],
    indices = [Index("decisionId")],
)
data class DecisionResultEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val decisionId: Long,
    val method: ResultMethod,
    /** Sonuç metni; beraberlikte liderler " · " ile birleştirilir. */
    val resultText: String,
    @ColumnInfo(defaultValue = "0") val isTie: Boolean = false,
    val createdAt: Long,
)

/** v2: Artı/eksi maddesi; seçenek silinince silinir. */
@Entity(
    tableName = "pros_cons",
    foreignKeys = [ForeignKey(DecisionOptionEntity::class, ["id"], ["optionId"], onDelete = ForeignKey.CASCADE)],
    indices = [Index("optionId")],
)
data class ProConEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val optionId: Long,
    /** PRO veya CON */
    val kind: String,
    val text: String,
    /** Önem 1–5 */
    val importance: Int,
    val position: Int,
)

enum class TemplateKind { QUICK_PICK, COMPARE, PROS_CONS }

/** v2: Kullanıcı tanımlı şablon. Hazır şablonlar kodda tanımlıdır ve veritabanına yazılmaz. */
@Entity(tableName = "templates", indices = [Index(value = ["uuid"], unique = true)])
data class TemplateEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val name: String,
    val category: DecisionCategory,
    val kind: TemplateKind,
    val createdAt: Long,
    val updatedAt: Long,
    // --- v3: senkronizasyon ---
    val uuid: String = java.util.UUID.randomUUID().toString(),
    @ColumnInfo(defaultValue = "0") val syncVersion: Long = 0,
    val syncedAt: Long? = null,
)

/** v2: Şablon maddesi: OPTION (seçenek) veya CRITERION (ölçüt, ağırlık ve grup ile). */
@Entity(
    tableName = "template_items",
    foreignKeys = [ForeignKey(TemplateEntity::class, ["id"], ["templateId"], onDelete = ForeignKey.CASCADE)],
    indices = [Index("templateId")],
)
data class TemplateItemEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val templateId: Long,
    val itemType: String,
    val text: String,
    @ColumnInfo(defaultValue = "3") val weight: Int = 3,
    val groupName: String? = null,
    val position: Int,
)

/** v3: Sunucuya bildirilecek silmeler (yalnızca daha önce senkronize edilmiş kayıtlar için). */
@Entity(tableName = "sync_tombstones", primaryKeys = ["collection", "uuid"])
data class SyncTombstoneEntity(
    val collection: String,
    val uuid: String,
    val version: Long,
)
