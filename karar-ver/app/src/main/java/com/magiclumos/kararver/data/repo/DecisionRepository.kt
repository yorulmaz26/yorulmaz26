package com.magiclumos.kararver.data.repo

import androidx.room.withTransaction
import com.magiclumos.kararver.data.db.CriterionEntity
import com.magiclumos.kararver.data.db.CriterionRow
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionEntity
import com.magiclumos.kararver.data.db.DecisionOptionEntity
import com.magiclumos.kararver.data.db.DecisionResultEntity
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.data.db.OptionRow
import com.magiclumos.kararver.data.db.ProConEntity
import com.magiclumos.kararver.data.db.ProConRow
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.domain.ProConItem
import com.magiclumos.kararver.domain.ProConKind
import com.magiclumos.kararver.data.db.SyncCollections
import com.magiclumos.kararver.data.db.SyncTombstoneEntity
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine

/** Karar detayı: karar + alt kayıtları. */
data class DecisionDetail(
    val decision: DecisionEntity,
    val options: List<DecisionOptionEntity>,
    val criteria: List<CriterionEntity>,
    val results: List<DecisionResultEntity>,
    val prosCons: List<ProConEntity> = emptyList(),
)

data class OptionDraft(val label: String, val emoji: String? = null, val items: List<ProConItem> = emptyList())

data class CriterionDraft(val name: String, val weight: Int, val group: String? = null, val rationale: String? = null)

/** Karşılaştırma editörünün kaydettiği/yüklediği taslak (sıra indeksleriyle). */
data class CompareDraft(
    val title: String,
    val options: List<OptionDraft>,
    val criteria: List<CriterionDraft>,
    /** (seçenek indeksi, ölçüt indeksi) → puan; eksik puanlar yer almaz. */
    val scores: Map<Pair<Int, Int>, Int>,
    val note: String?,
    val finalChoice: String?,
    val category: DecisionCategory = DecisionCategory.OTHER,
)

/** Artı/eksi analizi taslağı: maddeler seçeneklerin [OptionDraft.items] alanındadır. */
data class ProsConsDraft(
    val title: String,
    val options: List<OptionDraft>,
    val note: String?,
    val finalChoice: String?,
    val category: DecisionCategory = DecisionCategory.OTHER,
)

data class ComputedSnapshot(val resultText: String, val isTie: Boolean)

/** Karar günlüğü alanları. */
data class JournalUpdate(
    val category: DecisionCategory,
    val status: DecisionStatus,
    val outcomeNote: String?,
    val reviewAt: Long?,
)

class DecisionRepository(
    private val db: KararVerDatabase,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private val dao = db.decisionDao()

    /** Kayıt sonrası bildirim (yalnızca karar türü; içerik değil). Anonim istatistik onayı varsa kullanılır. */
    var onSaved: (DecisionType) -> Unit = {}

    private inline fun <T> saved(type: DecisionType, block: () -> T): T = block().also { runCatching { onSaved(type) } }

    fun observeSummaries(): Flow<List<DecisionSummaryRow>> = dao.observeSummaries()

    fun observeScheduledReviews(): Flow<List<DecisionEntity>> = dao.observeScheduledReviews()

    suspend fun getScheduledReviews(): List<DecisionEntity> = dao.getScheduledReviews()

    fun observeDetail(id: Long): Flow<DecisionDetail?> = combine(
        dao.observeDecision(id),
        dao.observeOptions(id),
        dao.observeCriteria(id),
        dao.observeResults(id),
        dao.observeProsCons(id),
    ) { d, o, c, r, p -> d?.let { DecisionDetail(it, o, c, r, p) } }

    suspend fun getDecision(id: Long): DecisionEntity? = dao.getDecision(id)

    /** Hızlı seçim kararını (seçenekler + sonuç) kaydeder; [existingId] varsa günceller. */
    suspend fun saveQuickPick(
        existingId: Long?,
        title: String,
        options: List<String>,
        result: String?,
        method: ResultMethod,
        emojis: List<String?> = emptyList(),
    ): Long = saved(DecisionType.QUICK_PICK) { db.withTransaction {
        val now = clock()
        val id = upsertDecision(existingId, title, DecisionType.QUICK_PICK, now)
        dao.replaceChildren(id, options.mapIndexed { i, l -> OptionRow(l, emojis.getOrNull(i)) }, emptyList(), emptyMap())
        if (result != null) {
            dao.insertResult(DecisionResultEntity(decisionId = id, method = method, resultText = result, createdAt = now))
            markDecidedIfOpen(id, now)
        }
        id
    } }

    suspend fun saveYesNo(question: String, answer: String): Long = saved(DecisionType.YES_NO) { db.withTransaction {
        val now = clock()
        val id = dao.insertDecision(
            DecisionEntity(
                title = question, type = DecisionType.YES_NO, createdAt = now, updatedAt = now,
                status = DecisionStatus.DECIDED, decidedAt = now,
            ),
        )
        dao.insertResult(DecisionResultEntity(decisionId = id, method = ResultMethod.YES_NO, resultText = answer, createdAt = now))
        id
    } }

    suspend fun saveCompare(existingId: Long?, draft: CompareDraft, snapshot: ComputedSnapshot?): Long = saved(DecisionType.COMPARE) { db.withTransaction {
        val now = clock()
        val id = upsertDecision(existingId, draft.title, DecisionType.COMPARE, now)
        updateCommon(id, draft.note, draft.finalChoice, draft.category, now)
        dao.replaceChildren(
            id,
            draft.options.map { OptionRow(it.label, it.emoji) },
            draft.criteria.map { CriterionRow(it.name, it.weight, it.group?.ifBlank { null }, it.rationale?.ifBlank { null }) },
            draft.scores,
        )
        if (snapshot != null) {
            dao.insertResult(
                DecisionResultEntity(
                    decisionId = id, method = ResultMethod.WEIGHTED,
                    resultText = snapshot.resultText, isTie = snapshot.isTie, createdAt = now,
                ),
            )
        }
        id
    } }

    suspend fun saveProsCons(existingId: Long?, draft: ProsConsDraft): Long = saved(DecisionType.PROS_CONS) { db.withTransaction {
        val now = clock()
        val id = upsertDecision(existingId, draft.title, DecisionType.PROS_CONS, now)
        updateCommon(id, draft.note, draft.finalChoice, draft.category, now)
        dao.replaceChildren(
            id,
            draft.options.map { o ->
                OptionRow(o.label, o.emoji, o.items.filter { it.text.isNotBlank() }.map { ProConRow(it.kind.name, it.text.trim(), it.importance) })
            },
            emptyList(),
            emptyMap(),
        )
        id
    } }

    suspend fun loadCompareDraft(id: Long): CompareDraft? {
        val d = dao.getDecision(id) ?: return null
        val options = dao.getOptions(id)
        val criteria = dao.getCriteria(id)
        val scores = dao.getScores(id)
        val oIndex = options.withIndex().associate { it.value.id to it.index }
        val cIndex = criteria.withIndex().associate { it.value.id to it.index }
        return CompareDraft(
            title = d.title,
            options = options.map { OptionDraft(it.label, it.emoji) },
            criteria = criteria.map { CriterionDraft(it.name, it.weight, it.groupName, it.rationale) },
            scores = scores.mapNotNull { s ->
                val o = oIndex[s.optionId] ?: return@mapNotNull null
                val c = cIndex[s.criterionId] ?: return@mapNotNull null
                (o to c) to s.score
            }.toMap(),
            note = d.note,
            finalChoice = d.finalChoice,
            category = d.category,
        )
    }

    suspend fun loadProsConsDraft(id: Long): ProsConsDraft? {
        val d = dao.getDecision(id) ?: return null
        val options = dao.getOptions(id)
        val items = dao.getProsCons(id).groupBy { it.optionId }
        return ProsConsDraft(
            title = d.title,
            options = options.map { o ->
                OptionDraft(
                    o.label, o.emoji,
                    items[o.id].orEmpty().map { ProConItem(runCatching { ProConKind.valueOf(it.kind) }.getOrDefault(ProConKind.PRO), it.text, it.importance) },
                )
            },
            note = d.note,
            finalChoice = d.finalChoice,
            category = d.category,
        )
    }

    suspend fun loadQuickPick(id: Long): Pair<String, List<String>>? {
        val d = dao.getDecision(id) ?: return null
        return d.title to dao.getOptions(id).map { it.label }
    }

    suspend fun loadQuickPickOptions(id: Long): List<DecisionOptionEntity> = dao.getOptions(id)

    suspend fun updateMeta(id: Long, title: String, note: String?) {
        val d = dao.getDecision(id) ?: return
        dao.updateDecision(d.copy(title = title, note = note?.ifBlank { null }, updatedAt = clock()))
    }

    /** Karar günlüğü: kategori, durum, sonradan değerlendirme ve hatırlatma zamanı. */
    suspend fun updateJournal(id: Long, update: JournalUpdate) {
        val d = dao.getDecision(id) ?: return
        val now = clock()
        dao.updateDecision(
            d.copy(
                category = update.category,
                status = update.status,
                decidedAt = when {
                    update.status == DecisionStatus.OPEN -> null
                    update.status != d.status || d.decidedAt == null -> now
                    else -> d.decidedAt
                },
                outcomeNote = update.outcomeNote?.ifBlank { null },
                reviewAt = update.reviewAt,
                updatedAt = now,
            ),
        )
    }

    suspend fun clearReview(id: Long) {
        val d = dao.getDecision(id) ?: return
        dao.updateDecision(d.copy(reviewAt = null))
    }

    /** Siler; daha önce senkronize edilmişse sunucuya iletilmek üzere silme kaydı bırakır. */
    suspend fun delete(id: Long) = db.withTransaction {
        val d = dao.getDecision(id) ?: return@withTransaction
        if (d.syncVersion > 0) db.syncDao().insertTombstone(SyncTombstoneEntity(SyncCollections.DECISIONS, d.uuid, d.syncVersion))
        dao.deleteDecision(id)
    }

    suspend fun deleteAll() = db.withTransaction {
        dao.getAllDecisions().filter { it.syncVersion > 0 }.forEach {
            db.syncDao().insertTombstone(SyncTombstoneEntity(SyncCollections.DECISIONS, it.uuid, it.syncVersion))
        }
        dao.deleteAllDecisions()
    }

    suspend fun allDecisions(): List<DecisionEntity> = dao.getAllDecisions()

    suspend fun count(): Int = dao.countDecisions()

    private suspend fun updateCommon(id: Long, note: String?, finalChoice: String?, category: DecisionCategory, now: Long) {
        val d = dao.getDecision(id)!!
        val fc = finalChoice?.ifBlank { null }
        dao.updateDecision(
            d.copy(
                note = note?.ifBlank { null },
                finalChoice = fc,
                category = category,
                // Kullanıcı nihai kararını seçtiyse ve kayıt hâlâ açıksa “karar verildi” olarak işaretlenir.
                status = if (fc != null && d.status == DecisionStatus.OPEN) DecisionStatus.DECIDED else d.status,
                decidedAt = if (fc != null && d.status == DecisionStatus.OPEN) now else d.decidedAt,
            ),
        )
    }

    private suspend fun markDecidedIfOpen(id: Long, now: Long) {
        val d = dao.getDecision(id) ?: return
        if (d.status == DecisionStatus.OPEN) dao.updateDecision(d.copy(status = DecisionStatus.DECIDED, decidedAt = now))
    }

    private suspend fun upsertDecision(existingId: Long?, title: String, type: DecisionType, now: Long): Long {
        val existing = existingId?.let { dao.getDecision(it) }
        return if (existing != null) {
            dao.updateDecision(existing.copy(title = title, updatedAt = now))
            existing.id
        } else {
            dao.insertDecision(DecisionEntity(title = title, type = type, createdAt = now, updatedAt = now))
        }
    }
}
