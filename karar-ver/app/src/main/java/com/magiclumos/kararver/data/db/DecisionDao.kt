package com.magiclumos.kararver.data.db

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.Query
import androidx.room.Transaction
import androidx.room.Update
import kotlinx.coroutines.flow.Flow

/** Listede gösterilen özet: kararın son sonucu ile birlikte. */
data class DecisionSummaryRow(
    val id: Long,
    val title: String,
    val type: DecisionType,
    val createdAt: Long,
    val updatedAt: Long,
    val category: DecisionCategory,
    val status: DecisionStatus,
    val reviewAt: Long?,
    val finalChoice: String?,
    val lastResult: String?,
    val lastResultTie: Boolean?,
)

/** replaceChildren girdileri (sıra = liste sırası). */
data class OptionRow(val label: String, val emoji: String? = null, val prosCons: List<ProConRow> = emptyList())
data class ProConRow(val kind: String, val text: String, val importance: Int)
data class CriterionRow(val name: String, val weight: Int, val group: String? = null, val rationale: String? = null)

@Dao
interface DecisionDao {

    @Query(
        """
        SELECT d.id, d.title, d.type, d.createdAt, d.updatedAt, d.category, d.status, d.reviewAt, d.finalChoice,
          (SELECT r.resultText FROM decision_results r WHERE r.decisionId = d.id ORDER BY r.createdAt DESC, r.id DESC LIMIT 1) AS lastResult,
          (SELECT r.isTie FROM decision_results r WHERE r.decisionId = d.id ORDER BY r.createdAt DESC, r.id DESC LIMIT 1) AS lastResultTie
        FROM decisions d
        ORDER BY d.updatedAt DESC, d.id DESC
        """,
    )
    fun observeSummaries(): Flow<List<DecisionSummaryRow>>

    @Query("SELECT * FROM decisions WHERE id = :id")
    fun observeDecision(id: Long): Flow<DecisionEntity?>

    @Query("SELECT * FROM decisions WHERE id = :id")
    suspend fun getDecision(id: Long): DecisionEntity?

    @Query("SELECT * FROM decision_options WHERE decisionId = :decisionId ORDER BY position, id")
    fun observeOptions(decisionId: Long): Flow<List<DecisionOptionEntity>>

    @Query("SELECT * FROM decision_options WHERE decisionId = :decisionId ORDER BY position, id")
    suspend fun getOptions(decisionId: Long): List<DecisionOptionEntity>

    @Query("SELECT * FROM criteria WHERE decisionId = :decisionId ORDER BY position, id")
    fun observeCriteria(decisionId: Long): Flow<List<CriterionEntity>>

    @Query("SELECT * FROM criteria WHERE decisionId = :decisionId ORDER BY position, id")
    suspend fun getCriteria(decisionId: Long): List<CriterionEntity>

    @Query(
        "SELECT s.* FROM option_scores s INNER JOIN decision_options o ON o.id = s.optionId WHERE o.decisionId = :decisionId",
    )
    suspend fun getScores(decisionId: Long): List<OptionScoreEntity>

    @Query("SELECT * FROM decision_results WHERE decisionId = :decisionId ORDER BY createdAt DESC, id DESC")
    fun observeResults(decisionId: Long): Flow<List<DecisionResultEntity>>

    @Insert
    suspend fun insertDecision(decision: DecisionEntity): Long

    @Update
    suspend fun updateDecision(decision: DecisionEntity)

    @Insert
    suspend fun insertOptions(options: List<DecisionOptionEntity>): List<Long>

    @Insert
    suspend fun insertCriteria(criteria: List<CriterionEntity>): List<Long>

    @Insert
    suspend fun insertScores(scores: List<OptionScoreEntity>)

    @Insert
    suspend fun insertResult(result: DecisionResultEntity): Long

    @Query("DELETE FROM decision_options WHERE decisionId = :decisionId")
    suspend fun deleteOptions(decisionId: Long)

    @Query("DELETE FROM criteria WHERE decisionId = :decisionId")
    suspend fun deleteCriteria(decisionId: Long)

    @Query("DELETE FROM decisions WHERE id = :id")
    suspend fun deleteDecision(id: Long)

    @Query("DELETE FROM decisions")
    suspend fun deleteAllDecisions()

    @Query("SELECT * FROM decisions ORDER BY id")
    suspend fun getAllDecisions(): List<DecisionEntity>

    @Query("SELECT COUNT(*) FROM decisions")
    suspend fun countDecisions(): Int

    @Insert
    suspend fun insertProsCons(items: List<ProConEntity>)

    @Query(
        "SELECT p.* FROM pros_cons p INNER JOIN decision_options o ON o.id = p.optionId WHERE o.decisionId = :decisionId ORDER BY p.position, p.id",
    )
    suspend fun getProsCons(decisionId: Long): List<ProConEntity>

    @Query(
        "SELECT p.* FROM pros_cons p INNER JOIN decision_options o ON o.id = p.optionId WHERE o.decisionId = :decisionId ORDER BY p.position, p.id",
    )
    fun observeProsCons(decisionId: Long): Flow<List<ProConEntity>>

    @Query("SELECT * FROM decisions WHERE reviewAt IS NOT NULL ORDER BY reviewAt")
    fun observeScheduledReviews(): Flow<List<DecisionEntity>>

    @Query("SELECT * FROM decisions WHERE reviewAt IS NOT NULL")
    suspend fun getScheduledReviews(): List<DecisionEntity>

    @Transaction
    suspend fun replaceChildren(
        decisionId: Long,
        options: List<OptionRow>,
        criteria: List<CriterionRow>,
        /** (seçenek sırası, ölçüt sırası) → puan */
        scores: Map<Pair<Int, Int>, Int>,
    ) {
        deleteOptions(decisionId)
        deleteCriteria(decisionId)
        val optionIds = insertOptions(
            options.mapIndexed { i, o -> DecisionOptionEntity(decisionId = decisionId, label = o.label, position = i, emoji = o.emoji) },
        )
        val criterionIds = insertCriteria(
            criteria.mapIndexed { i, c ->
                CriterionEntity(decisionId = decisionId, name = c.name, weight = c.weight, position = i, groupName = c.group, rationale = c.rationale)
            },
        )
        insertProsCons(
            options.flatMapIndexed { i, o ->
                o.prosCons.mapIndexed { j, p -> ProConEntity(optionId = optionIds[i], kind = p.kind, text = p.text, importance = p.importance, position = j) }
            },
        )
        insertScores(
            scores.mapNotNull { (key, score) ->
                val o = optionIds.getOrNull(key.first) ?: return@mapNotNull null
                val c = criterionIds.getOrNull(key.second) ?: return@mapNotNull null
                OptionScoreEntity(o, c, score)
            },
        )
    }
}
