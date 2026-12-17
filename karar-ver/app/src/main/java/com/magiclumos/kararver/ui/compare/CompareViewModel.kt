package com.magiclumos.kararver.ui.compare

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.repo.CompareDraft
import com.magiclumos.kararver.data.repo.ComputedSnapshot
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.domain.CriterionInput
import com.magiclumos.kararver.domain.OptionInput
import com.magiclumos.kararver.domain.ScoringError
import com.magiclumos.kararver.domain.ScoringOutcome
import com.magiclumos.kararver.domain.WeightedScoring
import com.magiclumos.kararver.ui.components.UiText
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class CmpOption(val key: Long, val label: String)
data class CmpCriterion(val key: Long, val name: String, val weight: Int = DEFAULT_WEIGHT)

const val DEFAULT_WEIGHT = 3

data class CompareState(
    val title: String = "",
    val titleError: Boolean = false,
    val options: List<CmpOption> = emptyList(),
    val criteria: List<CmpCriterion> = emptyList(),
    /** (seçenek anahtarı, ölçüt anahtarı) → puan */
    val scores: Map<Pair<Long, Long>, Int> = emptyMap(),
    val errors: List<ScoringError> = emptyList(),
    val outcome: ScoringOutcome.Computed? = null,
    val showResult: Boolean = false,
    val note: String = "",
    val finalChoice: String? = null,
    val savedId: Long? = null,
    val dirty: Boolean = false,
    val loading: Boolean = false,
    val message: UiText? = null,
) {
    fun optionLabel(key: String): String = options.firstOrNull { it.key.toString() == key }?.label.orEmpty()
    fun criterionName(key: String): String = criteria.firstOrNull { it.key.toString() == key }?.name.orEmpty()
}

class CompareViewModel(
    private val repository: DecisionRepository,
    private val savedState: SavedStateHandle,
) : ViewModel() {

    private var nextKey = 1L
    private val _state = MutableStateFlow(CompareState())
    val state: StateFlow<CompareState> = _state.asStateFlow()

    init {
        val id = savedState.get<Long>(ARG_ID) ?: -1L
        if (id > 0) load(id) else {
            // Yeni karşılaştırma: iki boş seçenek ve bir boş ölçütle başla.
            _state.value = CompareState(
                options = listOf(CmpOption(nextKey++, ""), CmpOption(nextKey++, "")),
                criteria = listOf(CmpCriterion(nextKey++, "")),
            )
        }
    }

    private fun load(id: Long) {
        _state.update { it.copy(loading = true) }
        viewModelScope.launch {
            val draft = repository.loadCompareDraft(id)
            if (draft == null) {
                _state.update { it.copy(loading = false, message = UiText(R.string.not_found)) }
                return@launch
            }
            val options = draft.options.map { CmpOption(nextKey++, it) }
            val criteria = draft.criteria.map { (n, w) -> CmpCriterion(nextKey++, n, w) }
            val scores = draft.scores.mapNotNull { (k, v) ->
                val o = options.getOrNull(k.first)?.key ?: return@mapNotNull null
                val c = criteria.getOrNull(k.second)?.key ?: return@mapNotNull null
                (o to c) to v
            }.toMap()
            _state.value = CompareState(
                title = draft.title, options = options, criteria = criteria, scores = scores,
                note = draft.note.orEmpty(), finalChoice = draft.finalChoice, savedId = id,
            )
        }
    }

    /** Şablonla doldurur (yalnızca yeni ve el değmemiş taslakta, bir kez). */
    fun prefill(title: String, criteria: List<String>) {
        val s = _state.value
        if (savedState.get<Boolean>(KEY_PREFILLED) == true || s.savedId != null || s.dirty) return
        savedState[KEY_PREFILLED] = true
        _state.update { it.copy(title = title, criteria = criteria.map { n -> CmpCriterion(nextKey++, n) }) }
    }

    fun onTitleChange(v: String) = edit { copy(title = v.take(100), titleError = false) }

    fun addOption() = edit { copy(options = options + CmpOption(nextKey++, "")) }
    fun renameOption(key: Long, label: String) = edit {
        val old = options.firstOrNull { it.key == key }?.label
        copy(
            options = options.map { if (it.key == key) it.copy(label = label.take(80)) else it },
            finalChoice = if (finalChoice != null && finalChoice == old) label.take(80) else finalChoice,
        )
    }
    fun removeOption(key: Long) = edit {
        val removed = options.firstOrNull { it.key == key }?.label
        copy(
            options = options.filterNot { it.key == key },
            scores = scores.filterKeys { it.first != key },
            finalChoice = if (finalChoice == removed) null else finalChoice,
        )
    }
    fun moveOption(key: Long, delta: Int) = edit {
        val i = options.indexOfFirst { it.key == key }
        val j = i + delta
        if (i < 0 || j !in options.indices) this else copy(options = options.toMutableList().apply { add(j, removeAt(i)) })
    }

    fun addCriterion() = edit { copy(criteria = criteria + CmpCriterion(nextKey++, "")) }
    fun renameCriterion(key: Long, name: String) = edit { copy(criteria = criteria.map { if (it.key == key) it.copy(name = name.take(60)) else it }) }
    fun setWeight(key: Long, weight: Int) = edit {
        copy(criteria = criteria.map { if (it.key == key) it.copy(weight = weight.coerceIn(WeightedScoring.MIN_WEIGHT, WeightedScoring.MAX_WEIGHT)) else it })
    }
    fun removeCriterion(key: Long) = edit { copy(criteria = criteria.filterNot { it.key == key }, scores = scores.filterKeys { it.second != key }) }

    fun setScore(optionKey: Long, criterionKey: Long, score: Int?) = edit {
        copy(scores = if (score == null) scores - (optionKey to criterionKey) else scores + ((optionKey to criterionKey) to score))
    }

    fun onNoteChange(v: String) = _state.update { it.copy(note = v.take(2000), dirty = true) }
    fun onFinalChoice(v: String?) = _state.update { it.copy(finalChoice = v, dirty = true) }

    fun calculate() {
        val s = _state.value
        val outcome = WeightedScoring.compute(
            options = s.options.map { OptionInput(it.key.toString(), it.label) },
            criteria = s.criteria.map { CriterionInput(it.key.toString(), it.name, it.weight) },
            scores = s.options.flatMap { o -> s.criteria.map { c -> (o.key.toString() to c.key.toString()) to s.scores[o.key to c.key] } }.toMap(),
        )
        when (outcome) {
            is ScoringOutcome.Invalid -> _state.update { it.copy(errors = outcome.errors, outcome = null, showResult = false) }
            is ScoringOutcome.Computed -> _state.update { it.copy(errors = emptyList(), outcome = outcome, showResult = true) }
        }
    }

    fun backToEdit() = _state.update { it.copy(showResult = false) }

    /** Kaydeder. Hesaplanmış bir sonuç varsa anlık görüntüsü de sonuç geçmişine eklenir. */
    fun save(tieSeparator: String = " · ") {
        val s = _state.value
        if (s.title.isBlank()) {
            _state.update { it.copy(titleError = true, message = UiText(R.string.cmp_title_required), showResult = false) }
            return
        }
        val optionIndex = s.options.withIndex().associate { it.value.key to it.index }
        val criterionIndex = s.criteria.withIndex().associate { it.value.key to it.index }
        val draft = CompareDraft(
            title = s.title.trim(),
            options = s.options.map { it.label.trim() },
            criteria = s.criteria.map { it.name.trim() to it.weight },
            scores = s.scores.mapNotNull { (k, v) ->
                val o = optionIndex[k.first] ?: return@mapNotNull null
                val c = criterionIndex[k.second] ?: return@mapNotNull null
                (o to c) to v
            }.toMap(),
            note = s.note,
            finalChoice = s.finalChoice,
        )
        val snapshot = s.outcome?.let { o ->
            ComputedSnapshot(o.leaderKeys.joinToString(tieSeparator) { s.optionLabel(it) }, o.isTie)
        }
        viewModelScope.launch {
            val id = repository.saveCompare(s.savedId, draft, snapshot)
            savedState[ARG_ID] = id
            _state.update { it.copy(savedId = id, dirty = false, message = UiText(R.string.saved_message)) }
        }
    }

    fun messageShown() = _state.update { it.copy(message = null) }

    /** Girdi değişince önceki hesap geçersiz olur: eski sonucun yanlışlıkla kaydedilmesi engellenir. */
    private fun edit(block: CompareState.() -> CompareState) =
        _state.update { block(it).copy(dirty = true, outcome = null, showResult = false, errors = emptyList()) }

    companion object {
        const val ARG_ID = "id"
        private const val KEY_PREFILLED = "cmp_prefilled"
    }
}
