package com.magiclumos.kararver.ui.templates

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.TemplateEntity
import com.magiclumos.kararver.data.db.TemplateKind
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.TemplateDraft
import com.magiclumos.kararver.data.repo.TemplateRepository
import com.magiclumos.kararver.domain.WeightedScoring
import com.magiclumos.kararver.ui.components.UiText
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

/**
 * @param canCreate Yeni kendi şablonu oluşturulabilir mi (ücretsiz sürüm sınırı; bulut/premium yoksa her zaman true).
 * Mevcut şablonlar sınırdan bağımsız olarak her zaman kullanılabilir ve düzenlenebilir.
 */
class TemplatesViewModel(private val repo: TemplateRepository, private val canCreate: suspend () -> Boolean = { true }) : ViewModel() {
    val userTemplates: StateFlow<List<TemplateEntity>?> = repo.observe()
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)
    private val _limitReached = MutableStateFlow(false)
    val limitReached: StateFlow<Boolean> = _limitReached.asStateFlow()

    fun duplicate(id: Long, suffix: String) = viewModelScope.launch {
        if (canCreate()) repo.duplicate(id, suffix) else _limitReached.value = true
    }

    /** Hazır şablonu kullanıcının düzenleyebileceği bir kopyaya dönüştürür. */
    fun copyBuiltIn(draft: TemplateDraft) = viewModelScope.launch {
        if (canCreate()) repo.save(null, draft) else _limitReached.value = true
    }

    fun limitShown() { _limitReached.value = false }

    fun delete(id: Long) = viewModelScope.launch { repo.delete(id) }
}

data class EditorCriterion(val key: Long, val name: String, val weight: Int = 3, val group: String = "")
data class EditorOption(val key: Long, val text: String)

data class TemplateEditorState(
    val name: String = "",
    val nameError: Boolean = false,
    val category: DecisionCategory = DecisionCategory.OTHER,
    val kind: TemplateKind = TemplateKind.QUICK_PICK,
    val options: List<EditorOption> = emptyList(),
    val criteria: List<EditorCriterion> = emptyList(),
    val savedId: Long? = null,
    val done: Boolean = false,
    val message: UiText? = null,
    val limitReached: Boolean = false,
)

class TemplateEditorViewModel(
    private val repo: TemplateRepository,
    savedState: SavedStateHandle,
    private val canCreate: suspend () -> Boolean = { true },
) : ViewModel() {
    private var nextKey = 1L
    private val id: Long = savedState.get<Long>(ARG_ID) ?: -1L
    private val _state = MutableStateFlow(TemplateEditorState())
    val state: StateFlow<TemplateEditorState> = _state.asStateFlow()

    init {
        if (id > 0) viewModelScope.launch {
            val d = repo.load(id)
            if (d == null) _state.update { it.copy(message = UiText(R.string.not_found)) }
            else _state.value = TemplateEditorState(
                name = d.name, category = d.category, kind = d.kind, savedId = id,
                options = d.options.map { EditorOption(nextKey++, it) },
                criteria = d.criteria.map { EditorCriterion(nextKey++, it.name, it.weight, it.group.orEmpty()) },
            )
        } else {
            _state.value = TemplateEditorState(options = listOf(EditorOption(nextKey++, ""), EditorOption(nextKey++, "")))
        }
    }

    fun onName(v: String) = _state.update { it.copy(name = v.take(60), nameError = false) }
    fun onCategory(c: DecisionCategory) = _state.update { it.copy(category = c) }
    fun onKind(k: TemplateKind) = _state.update {
        it.copy(kind = k, criteria = if (k == TemplateKind.COMPARE && it.criteria.isEmpty()) listOf(EditorCriterion(nextKey++, "")) else it.criteria)
    }
    fun addOption() = _state.update { it.copy(options = it.options + EditorOption(nextKey++, "")) }
    fun setOption(key: Long, v: String) = _state.update { s -> s.copy(options = s.options.map { if (it.key == key) it.copy(text = v.take(80)) else it }) }
    fun removeOption(key: Long) = _state.update { s -> s.copy(options = s.options.filterNot { it.key == key }) }
    fun addCriterion() = _state.update { it.copy(criteria = it.criteria + EditorCriterion(nextKey++, "")) }
    fun setCriterion(key: Long, name: String? = null, weight: Int? = null, group: String? = null) = _state.update { s ->
        s.copy(
            criteria = s.criteria.map {
                if (it.key != key) it
                else it.copy(
                    name = name?.take(60) ?: it.name,
                    weight = (weight ?: it.weight).coerceIn(WeightedScoring.MIN_WEIGHT, WeightedScoring.MAX_WEIGHT),
                    group = group?.take(40) ?: it.group,
                )
            },
        )
    }
    fun removeCriterion(key: Long) = _state.update { s -> s.copy(criteria = s.criteria.filterNot { it.key == key }) }

    fun save() {
        val s = _state.value
        if (s.name.isBlank()) {
            _state.update { it.copy(nameError = true) }
            return
        }
        viewModelScope.launch {
            if (s.savedId == null && !canCreate()) {
                _state.update { it.copy(limitReached = true) }
                return@launch
            }
            val saved = repo.save(
                s.savedId,
                TemplateDraft(
                    name = s.name, category = s.category, kind = s.kind,
                    options = if (s.kind == TemplateKind.COMPARE) emptyList() else s.options.map { it.text },
                    criteria = if (s.kind == TemplateKind.COMPARE) s.criteria.map { CriterionDraft(it.name, it.weight, it.group) } else emptyList(),
                ),
            )
            _state.update { it.copy(savedId = saved, done = true) }
        }
    }

    fun limitShown() = _state.update { it.copy(limitReached = false) }

    companion object {
        const val ARG_ID = "id"
    }
}
