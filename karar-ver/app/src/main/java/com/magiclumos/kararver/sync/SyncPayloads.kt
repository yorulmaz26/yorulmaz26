package com.magiclumos.kararver.sync

import androidx.room.withTransaction
import com.magiclumos.kararver.data.db.CriterionRow
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionEntity
import com.magiclumos.kararver.data.db.DecisionResultEntity
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.data.db.OptionRow
import com.magiclumos.kararver.data.db.ProConRow
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.data.db.TemplateEntity
import com.magiclumos.kararver.data.db.TemplateItemEntity
import com.magiclumos.kararver.data.db.TemplateKind
import kotlinx.serialization.Serializable

/**
 * Sunucuya giden opak belge biçimleri. Sunucu bunları yalnızca şifreli saklar, yorumlamaz.
 * [schema] artırılırsa eski istemciler bilinmeyen alanları yok sayar (ignoreUnknownKeys).
 */
@Serializable
data class DecisionPayload(
    val schema: Int = 1,
    val title: String,
    val type: String,
    val note: String? = null,
    val finalChoice: String? = null,
    val createdAt: Long,
    val updatedAt: Long,
    val category: String = "OTHER",
    val status: String = "OPEN",
    val decidedAt: Long? = null,
    val outcomeNote: String? = null,
    val reviewAt: Long? = null,
    val options: List<OptionP> = emptyList(),
    val criteria: List<CriterionP> = emptyList(),
    /** (seçenek indeksi, ölçüt indeksi, puan) */
    val scores: List<ScoreP> = emptyList(),
    val results: List<ResultP> = emptyList(),
)

@Serializable data class OptionP(val label: String, val emoji: String? = null, val items: List<ProConP> = emptyList())
@Serializable data class ProConP(val kind: String, val text: String, val importance: Int)
@Serializable data class CriterionP(val name: String, val weight: Int, val group: String? = null, val rationale: String? = null)
@Serializable data class ScoreP(val o: Int, val c: Int, val s: Int)
@Serializable data class ResultP(val method: String, val text: String, val tie: Boolean, val at: Long)

@Serializable
data class TemplatePayload(
    val schema: Int = 1,
    val name: String,
    val category: String,
    val kind: String,
    val createdAt: Long,
    val updatedAt: Long,
    val items: List<TemplateItemP> = emptyList(),
)

@Serializable data class TemplateItemP(val type: String, val text: String, val weight: Int = 3, val group: String? = null)

/** Yerel Room kayıtları ↔ senkron belgeleri. */
class SyncMapper(private val db: KararVerDatabase) {
    private val dao = db.decisionDao()
    private val sync = db.syncDao()
    private val tdao = db.templateDao()

    suspend fun decisionPayload(d: DecisionEntity): DecisionPayload {
        val options = dao.getOptions(d.id)
        val criteria = dao.getCriteria(d.id)
        val oIndex = options.withIndex().associate { it.value.id to it.index }
        val cIndex = criteria.withIndex().associate { it.value.id to it.index }
        val items = dao.getProsCons(d.id).groupBy { it.optionId }
        return DecisionPayload(
            title = d.title, type = d.type.name, note = d.note, finalChoice = d.finalChoice,
            createdAt = d.createdAt, updatedAt = d.updatedAt, category = d.category.name, status = d.status.name,
            decidedAt = d.decidedAt, outcomeNote = d.outcomeNote, reviewAt = d.reviewAt,
            options = options.map { o -> OptionP(o.label, o.emoji, items[o.id].orEmpty().map { ProConP(it.kind, it.text, it.importance) }) },
            criteria = criteria.map { CriterionP(it.name, it.weight, it.groupName, it.rationale) },
            scores = dao.getScores(d.id).mapNotNull { s ->
                val o = oIndex[s.optionId] ?: return@mapNotNull null
                val c = cIndex[s.criterionId] ?: return@mapNotNull null
                ScoreP(o, c, s.score)
            },
            results = sync.results(d.id).map { ResultP(it.method.name, it.resultText, it.isTie, it.createdAt) },
        )
    }

    /**
     * Sunucu belgesini [uuid] kimlikli yerel kayda yazar (yoksa oluşturur). Kayıt yazıldıktan sonra
     * “temiz” işaretlenir (syncedAt = updatedAt). Bilinmeyen enum değerleri güvenli varsayılana düşer.
     */
    suspend fun applyDecision(uuid: String, version: Long, p: DecisionPayload): Long = db.withTransaction {
        val existing = sync.decisionByUuid(uuid)
        val entity = DecisionEntity(
            id = existing?.id ?: 0,
            title = p.title.take(200),
            type = enumOr(p.type, DecisionType.QUICK_PICK),
            note = p.note, finalChoice = p.finalChoice,
            createdAt = p.createdAt, updatedAt = p.updatedAt,
            category = enumOr(p.category, DecisionCategory.OTHER),
            status = enumOr(p.status, DecisionStatus.OPEN),
            decidedAt = p.decidedAt, outcomeNote = p.outcomeNote, reviewAt = p.reviewAt,
            uuid = uuid, syncVersion = version, syncedAt = p.updatedAt,
        )
        val id = if (existing != null) { dao.updateDecision(entity); existing.id } else dao.insertDecision(entity)
        val scores = p.scores.filter { it.o in p.options.indices && it.c in p.criteria.indices && it.s in 1..5 }
            .associate { (it.o to it.c) to it.s }
        dao.replaceChildren(
            id,
            p.options.map { o -> OptionRow(o.label, o.emoji, o.items.map { ProConRow(it.kind, it.text, it.importance.coerceIn(1, 5)) }) },
            p.criteria.map { CriterionRow(it.name, it.weight.coerceIn(1, 5), it.group, it.rationale) },
            scores,
        )
        sync.deleteResults(id)
        sync.insertResults(p.results.map {
            DecisionResultEntity(decisionId = id, method = enumOr(it.method, ResultMethod.INSTANT), resultText = it.text, isTie = it.tie, createdAt = it.at)
        })
        id
    }

    suspend fun templatePayload(t: TemplateEntity) = TemplatePayload(
        name = t.name, category = t.category.name, kind = t.kind.name, createdAt = t.createdAt, updatedAt = t.updatedAt,
        items = tdao.getItems(t.id).map { TemplateItemP(it.itemType, it.text, it.weight, it.groupName) },
    )

    suspend fun applyTemplate(uuid: String, version: Long, p: TemplatePayload): Long = db.withTransaction {
        val existing = sync.templateByUuid(uuid)
        val entity = TemplateEntity(
            id = existing?.id ?: 0, name = p.name.take(100),
            category = enumOr(p.category, DecisionCategory.OTHER), kind = enumOr(p.kind, TemplateKind.QUICK_PICK),
            createdAt = p.createdAt, updatedAt = p.updatedAt, uuid = uuid, syncVersion = version, syncedAt = p.updatedAt,
        )
        val id = if (existing != null) { tdao.updateTemplate(entity); existing.id } else tdao.insertTemplate(entity)
        tdao.replaceItems(id, p.items.map { TemplateItemEntity(templateId = id, itemType = it.type, text = it.text, weight = it.weight.coerceIn(1, 5), groupName = it.group, position = 0) })
        id
    }

    private inline fun <reified E : Enum<E>> enumOr(name: String, default: E): E =
        runCatching { enumValueOf<E>(name) }.getOrDefault(default)
}
