package com.magiclumos.kararver.data.db

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey

/** Karar türü; veritabanında metin olarak saklanır (sıra değişse de güvenli). */
enum class DecisionType { QUICK_PICK, YES_NO, COMPARE }

/** Sonucun hangi yöntemle üretildiği. */
enum class ResultMethod { WHEEL, INSTANT, YES_NO, WEIGHTED }

/**
 * Bir karar kaydı. Alt kayıtlar (seçenekler, ölçütler, puanlar, sonuçlar) karar silindiğinde
 * CASCADE ile birlikte silinir. Tarihler epoch milisaniye.
 */
@Entity(tableName = "decisions", indices = [Index("updatedAt")])
data class DecisionEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val title: String,
    val type: DecisionType,
    val note: String? = null,
    /** Kullanıcının kendi verdiği nihai karar (karşılaştırmada); hesaplanan sonuçtan bağımsız. */
    val finalChoice: String? = null,
    val createdAt: Long,
    val updatedAt: Long,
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
