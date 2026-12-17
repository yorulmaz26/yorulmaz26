package com.magiclumos.kararver.ui.compare

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.repo.CompareDraft
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.OptionDraft
import com.magiclumos.kararver.domain.SensitivityAnalysis
import com.magiclumos.kararver.domain.SensitivityReport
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

data class CmpOption(val key: Long, val label: String, val emoji: String? = null)
data class CmpCriterion(
    val key: Long,
    val name: String,
    val weight: Int = DEFAULT_WEIGHT,
    val group: String = "",
    val rationale: String = "",
)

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
    val sensitivity: SensitivityReport? = null,
    val category: DecisionCategory = DecisionCategory.OTHER,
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
            val options = draft.options.map { CmpOption(nextKey++, it.label, it.emoji) }
            val criteria = draft.criteria.map { c -> CmpCriterion(nextKey++, c.name, c.weight, c.group.orEmpty(), c.rationale.orEmpty()) }
            val scores = draft.scores.mapNotNull { (k, v) ->
                val o = options.getOrNull(k.first)?.key ?: return@mapNotNull null
                val c = criteria.getOrNull(k.second)?.key ?: return@mapNotNull null
                (o to c) to v
            }.toMap()
            _state.value = CompareState(
                title = draft.title, options = options, criteria = criteria, scores = scores,
                note = draft.note.orEmpty(), finalChoice = draft.finalChoice, savedId = id, category = draft.category,
            )
        }
    }

    /** Şablonla doldurur (yalnızca yeni ve el değmemiş taslakta, bir kez). */
    fun prefill(title: String, criteria: List<String>) =
        prefillTemplate(title, emptyList(), criteria.map { CriterionDraft(it, DEFAULT_WEIGHT) }, DecisionCategory.OTHER)

    /** Şablondan doldurur (hazır veya kullanıcı şablonu). */
    fun prefillTemplate(title: String, options: List<String>, criteria: List<CriterionDraft>, category: DecisionCategory) {
        val s = _state.value
        if (savedState.get<Boolean>(KEY_PREFILLED) == true || s.savedId != null || s.dirty) return
        savedState[KEY_PREFILLED] = true
        _state.update {
            it.copy(
                title = title,
                category = category,
                options = if (options.size >= 2) options.map { o -> CmpOption(nextKey++, o) } else it.options,
                criteria = if (criteria.isNotEmpty()) criteria.map { c -> CmpCriterion(nextKey++, c.name, c.weight, c.group.orEmpty()) } else it.criteria,
            )
        }
    }

    fun onCategory(c: DecisionCategory) = _state.update { it.copy(category = c, dirty = true) }
    fun setEmoji(key: Long, emoji: String?) = edit { copy(options = options.map { if (it.key == key) it.copy(emoji = emoji) else it }) }
    fun setGroup(key: Long, group: String) = edit { copy(criteria = criteria.map { if (it.key == key) it.copy(group = group.take(40)) else it }) }
    fun setRationale(key: Long, text: String) = _state.update { st ->
        st.copy(criteria = st.criteria.map { if (it.key == key) it.copy(rationale = text.take(500)) else it }, dirty = true)
    }
    fun moveCriterion(key: Long, delta: Int) = edit {
        val i = criteria.indexOfFirst { it.key == key }
        val j = i + delta
        if (i < 0 || j !in criteria.indices) this else copy(criteria = criteria.toMutableList().apply { add(j, removeAt(i)) })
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

    /** AI'dan seçilen seçenekleri ekler: boş satırlar önce doldurulur, aynı adlılar atlanır. */
    fun addSuggestedOptions(labels: List<String>) = edit {
        var opts = options
        for (raw in labels) {
            val l = raw.trim().take(80)
            if (l.isEmpty() || opts.any { it.label.trim().equals(l, ignoreCase = true) }) continue
            val empty = opts.indexOfFirst { it.label.isBlank() }
            opts = if (empty >= 0) opts.toMutableList().apply { set(empty, get(empty).copy(label = l)) } else opts + CmpOption(nextKey++, l)
        }
        copy(options = opts)
    }

    /** AI'dan seçilen ölçütleri varsayılan ağırlıkla ekler. */
    fun addSuggestedCriteria(names: List<String>) = edit {
        var cs = criteria
        for (raw in names) {
            val n = raw.trim().take(60)
            if (n.isEmpty() || cs.any { it.name.trim().equals(n, ignoreCase = true) }) continue
            val empty = cs.indexOfFirst { it.name.isBlank() }
            cs = if (empty >= 0) cs.toMutableList().apply { set(empty, get(empty).copy(name = n)) } else cs + CmpCriterion(nextKey++, n)
        }
        copy(criteria = cs)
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
        val options = s.options.map { OptionInput(it.key.toString(), it.label) }
        val criteria = s.criteria.map { CriterionInput(it.key.toString(), it.name, it.weight) }
        val scores = s.options.flatMap { o -> s.criteria.map { c -> (o.key.toString() to c.key.toString()) to s.scores[o.key to c.key] } }.toMap()
        when (val outcome = WeightedScoring.compute(options, criteria, scores)) {
            is ScoringOutcome.Invalid -> _state.update { it.copy(errors = outcome.errors, outcome = null, sensitivity = null, showResult = false) }
            is ScoringOutcome.Computed -> _state.update {
                it.copy(
                    errors = emptyList(), outcome = outcome, showResult = true,
                    sensitivity = SensitivityAnalysis.analyze(options, criteria, scores),
                )
            }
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
            options = s.options.map { OptionDraft(it.label.trim(), it.emoji) },
            criteria = s.criteria.map { CriterionDraft(it.name.trim(), it.weight, it.group.trim(), it.rationale.trim()) },
            scores = s.scores.mapNotNull { (k, v) ->
                val o = optionIndex[k.first] ?: return@mapNotNull null
                val c = criterionIndex[k.second] ?: return@mapNotNull null
                (o to c) to v
            }.toMap(),
            note = s.note,
            finalChoice = s.finalChoice,
            category = s.category,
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
        _state.update { block(it).copy(dirty = true, outcome = null, sensitivity = null, showResult = false, errors = emptyList()) }

    companion object {
        const val ARG_ID = "id"
        private const val KEY_PREFILLED = "cmp_prefilled"
    }
}
