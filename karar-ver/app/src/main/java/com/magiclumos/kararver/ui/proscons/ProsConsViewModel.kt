package com.magiclumos.kararver.ui.proscons

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.data.repo.OptionDraft
import com.magiclumos.kararver.data.repo.ProsConsDraft
import com.magiclumos.kararver.domain.ProConItem
import com.magiclumos.kararver.domain.ProConKind
import com.magiclumos.kararver.domain.ProsCons
import com.magiclumos.kararver.domain.ProsConsSummary
import com.magiclumos.kararver.ui.components.UiText
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class PcItem(val key: Long, val kind: ProConKind, val text: String = "", val importance: Int = 3)
data class PcOption(val key: Long, val label: String = "", val emoji: String? = null, val items: List<PcItem> = emptyList())

data class ProsConsState(
    val title: String = "",
    val titleError: Boolean = false,
    val category: DecisionCategory = DecisionCategory.OTHER,
    val options: List<PcOption> = emptyList(),
    val note: String = "",
    val finalChoice: String? = null,
    val showResult: Boolean = false,
    val savedId: Long? = null,
    val dirty: Boolean = false,
    val message: UiText? = null,
) {
    val summaries: List<ProsConsSummary>
        get() = options.map { o -> ProsCons.summarize(o.key.toString(), o.items.map { ProConItem(it.kind, it.text, it.importance) }) }
    val leaders: List<String> get() = ProsCons.leaders(summaries)
    fun labelOf(key: String) = options.firstOrNull { it.key.toString() == key }?.label.orEmpty()
}

class ProsConsViewModel(
    private val repository: DecisionRepository,
    private val savedState: SavedStateHandle,
) : ViewModel() {
    private var nextKey = 1L
    private val _state = MutableStateFlow(ProsConsState())
    val state: StateFlow<ProsConsState> = _state.asStateFlow()

    init {
        val id = savedState.get<Long>(ARG_ID) ?: -1L
        if (id > 0) {
            viewModelScope.launch {
                val d = repository.loadProsConsDraft(id)
                if (d == null) {
                    _state.update { it.copy(message = UiText(R.string.not_found)) }
                } else {
                    _state.value = ProsConsState(
                        title = d.title, category = d.category, note = d.note.orEmpty(), finalChoice = d.finalChoice, savedId = id,
                        options = d.options.map { o -> PcOption(nextKey++, o.label, o.emoji, o.items.map { PcItem(nextKey++, it.kind, it.text, it.importance) }) },
                    )
                }
            }
        } else {
            _state.value = ProsConsState(options = listOf(PcOption(nextKey++), PcOption(nextKey++)))
        }
    }

    fun prefill(title: String, options: List<String>, category: DecisionCategory) {
        if (savedState.get<Boolean>(KEY_PREFILLED) == true || _state.value.savedId != null || _state.value.dirty) return
        savedState[KEY_PREFILLED] = true
        _state.update {
            it.copy(
                title = title, category = category,
                options = if (options.size >= 2) options.map { o -> PcOption(nextKey++, o) } else it.options,
            )
        }
    }

    fun onTitle(v: String) = edit { copy(title = v.take(100), titleError = false) }
    fun onCategory(c: DecisionCategory) = edit { copy(category = c) }
    fun addOption() = edit { copy(options = options + PcOption(nextKey++)) }
    fun removeOption(key: Long) = edit {
        val removed = options.firstOrNull { it.key == key }?.label
        copy(options = options.filterNot { it.key == key }, finalChoice = if (finalChoice == removed) null else finalChoice)
    }
    fun renameOption(key: Long, v: String) = updateOption(key) { copy(label = v.take(80)) }
    fun setEmoji(key: Long, e: String?) = updateOption(key) { copy(emoji = e) }
    fun addItem(optionKey: Long, kind: ProConKind) = updateOption(optionKey) { copy(items = items + PcItem(nextKey++, kind)) }
    fun updateItem(optionKey: Long, itemKey: Long, text: String? = null, importance: Int? = null) = updateOption(optionKey) {
        copy(
            items = items.map {
                if (it.key != itemKey) it
                else it.copy(text = text?.take(200) ?: it.text, importance = (importance ?: it.importance).coerceIn(ProsCons.MIN_IMPORTANCE, ProsCons.MAX_IMPORTANCE))
            },
        )
    }
    /**
     * AI önerilerini ekler. [forOption] eşleşen seçeneğe, yoksa ilk seçeneğe eklenir; aynı metin tekrar eklenmez.
     */
    fun addSuggestedItems(items: List<Triple<String?, ProConKind, String>>) = edit {
        var opts = options
        for ((forOption, kind, raw) in items) {
            val text = raw.trim().take(200)
            if (text.isEmpty() || opts.isEmpty()) continue
            val idx = opts.indexOfFirst { forOption != null && it.label.trim().equals(forOption.trim(), ignoreCase = true) }.takeIf { it >= 0 } ?: 0
            val o = opts[idx]
            if (o.items.any { it.text.equals(text, ignoreCase = true) }) continue
            val blank = o.items.indexOfFirst { it.kind == kind && it.text.isBlank() }
            val newItems = if (blank >= 0) o.items.toMutableList().apply { set(blank, get(blank).copy(text = text)) } else o.items + PcItem(nextKey++, kind, text)
            opts = opts.toMutableList().apply { set(idx, o.copy(items = newItems)) }
        }
        copy(options = opts)
    }

    fun removeItem(optionKey: Long, itemKey: Long) = updateOption(optionKey) { copy(items = items.filterNot { it.key == itemKey }) }
    fun onNote(v: String) = edit { copy(note = v.take(2000)) }
    fun onFinalChoice(v: String?) = edit { copy(finalChoice = v) }

    fun showComparison() {
        val s = _state.value
        when {
            s.options.count { it.label.isNotBlank() } < 2 -> _state.update { it.copy(message = UiText(R.string.cmp_need_options)) }
            s.options.any { it.label.isBlank() } -> _state.update { it.copy(message = UiText(R.string.cmp_blank_option)) }
            else -> _state.update { it.copy(showResult = true) }
        }
    }

    fun backToEdit() = _state.update { it.copy(showResult = false) }

    fun save() {
        val s = _state.value
        if (s.title.isBlank()) {
            _state.update { it.copy(titleError = true, showResult = false, message = UiText(R.string.cmp_title_required)) }
            return
        }
        viewModelScope.launch {
            val id = repository.saveProsCons(
                s.savedId,
                ProsConsDraft(
                    title = s.title.trim(),
                    options = s.options.map { o -> OptionDraft(o.label.trim(), o.emoji, o.items.map { ProConItem(it.kind, it.text, it.importance) }) },
                    note = s.note, finalChoice = s.finalChoice, category = s.category,
                ),
            )
            savedState[ARG_ID] = id
            _state.update { it.copy(savedId = id, dirty = false, message = UiText(R.string.saved_message)) }
        }
    }

    fun messageShown() = _state.update { it.copy(message = null) }

    private fun updateOption(key: Long, block: PcOption.() -> PcOption) = edit { copy(options = options.map { if (it.key == key) block(it) else it }) }
    private fun edit(block: ProsConsState.() -> ProsConsState) = _state.update { block(it).copy(dirty = true) }

    companion object {
        const val ARG_ID = "id"
        private const val KEY_PREFILLED = "pc_prefilled"
    }
}
