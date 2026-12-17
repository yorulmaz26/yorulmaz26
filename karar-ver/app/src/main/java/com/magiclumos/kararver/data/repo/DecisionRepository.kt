package com.magiclumos.kararver.data.repo

import androidx.room.withTransaction
import com.magiclumos.kararver.data.db.CriterionEntity
import com.magiclumos.kararver.data.db.DecisionEntity
import com.magiclumos.kararver.data.db.DecisionOptionEntity
import com.magiclumos.kararver.data.db.DecisionResultEntity
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.data.db.ResultMethod
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine

/** Karar detayı: karar + alt kayıtları. */
data class DecisionDetail(
    val decision: DecisionEntity,
    val options: List<DecisionOptionEntity>,
    val criteria: List<CriterionEntity>,
    val results: List<DecisionResultEntity>,
)

/** Karşılaştırma editörünün kaydettiği/yüklediği taslak (sıra indeksleriyle). */
data class CompareDraft(
    val title: String,
    val options: List<String>,
    val criteria: List<Pair<String, Int>>,
    /** (seçenek indeksi, ölçüt indeksi) → puan; eksik puanlar yer almaz. */
    val scores: Map<Pair<Int, Int>, Int>,
    val note: String?,
    val finalChoice: String?,
)

data class ComputedSnapshot(val resultText: String, val isTie: Boolean)

class DecisionRepository(
    private val db: KararVerDatabase,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private val dao = db.decisionDao()

    fun observeSummaries(): Flow<List<DecisionSummaryRow>> = dao.observeSummaries()

    fun observeDetail(id: Long): Flow<DecisionDetail?> = combine(
        dao.observeDecision(id),
        dao.observeOptions(id),
        dao.observeCriteria(id),
        dao.observeResults(id),
    ) { d, o, c, r -> d?.let { DecisionDetail(it, o, c, r) } }

    /** Hızlı seçim kararını (seçenekler + sonuç) kaydeder; [existingId] varsa günceller. */
    suspend fun saveQuickPick(
        existingId: Long?,
        title: String,
        options: List<String>,
        result: String?,
        method: ResultMethod,
    ): Long = db.withTransaction {
        val now = clock()
        val id = upsertDecision(existingId, title, DecisionType.QUICK_PICK, now)
        dao.replaceChildren(id, options, emptyList(), emptyMap())
        if (result != null) {
            dao.insertResult(DecisionResultEntity(decisionId = id, method = method, resultText = result, createdAt = now))
        }
        id
    }

    suspend fun saveYesNo(question: String, answer: String): Long = db.withTransaction {
        val now = clock()
        val id = dao.insertDecision(DecisionEntity(title = question, type = DecisionType.YES_NO, createdAt = now, updatedAt = now))
        dao.insertResult(DecisionResultEntity(decisionId = id, method = ResultMethod.YES_NO, resultText = answer, createdAt = now))
        id
    }

    suspend fun saveCompare(existingId: Long?, draft: CompareDraft, snapshot: ComputedSnapshot?): Long = db.withTransaction {
        val now = clock()
        val id = upsertDecision(existingId, draft.title, DecisionType.COMPARE, now)
        val d = dao.getDecision(id)!!
        dao.updateDecision(d.copy(note = draft.note?.ifBlank { null }, finalChoice = draft.finalChoice?.ifBlank { null }))
        dao.replaceChildren(id, draft.options, draft.criteria, draft.scores)
        if (snapshot != null) {
            dao.insertResult(
                DecisionResultEntity(
                    decisionId = id, method = ResultMethod.WEIGHTED,
                    resultText = snapshot.resultText, isTie = snapshot.isTie, createdAt = now,
                ),
            )
        }
        id
    }

    suspend fun loadCompareDraft(id: Long): CompareDraft? {
        val d = dao.getDecision(id) ?: return null
        val options = dao.getOptions(id)
        val criteria = dao.getCriteria(id)
        val scores = dao.getScores(id)
        val oIndex = options.withIndex().associate { it.value.id to it.index }
        val cIndex = criteria.withIndex().associate { it.value.id to it.index }
        return CompareDraft(
            title = d.title,
            options = options.map { it.label },
            criteria = criteria.map { it.name to it.weight },
            scores = scores.mapNotNull { s ->
                val o = oIndex[s.optionId] ?: return@mapNotNull null
                val c = cIndex[s.criterionId] ?: return@mapNotNull null
                (o to c) to s.score
            }.toMap(),
            note = d.note,
            finalChoice = d.finalChoice,
        )
    }

    suspend fun loadQuickPick(id: Long): Pair<String, List<String>>? {
        val d = dao.getDecision(id) ?: return null
        return d.title to dao.getOptions(id).map { it.label }
    }

    suspend fun updateMeta(id: Long, title: String, note: String?) {
        val d = dao.getDecision(id) ?: return
        dao.updateDecision(d.copy(title = title, note = note?.ifBlank { null }, updatedAt = clock()))
    }

    suspend fun delete(id: Long) = dao.deleteDecision(id)

    suspend fun deleteAll() = dao.deleteAllDecisions()

    suspend fun count(): Int = dao.countDecisions()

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
