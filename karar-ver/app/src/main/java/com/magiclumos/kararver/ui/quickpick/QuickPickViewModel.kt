package com.magiclumos.kararver.ui.quickpick

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.domain.OptionText
import com.magiclumos.kararver.domain.PickResult
import com.magiclumos.kararver.domain.RandomPicker
import com.magiclumos.kararver.ui.components.UiText
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class OptionItem(val key: Long, val label: String, val emoji: String? = null) {
    /** Çarkta ve sonuçta gösterilen metin. */
    val display: String get() = if (emoji != null) "$emoji $label" else label
}

/** Çarkın dönmesi için istek; [token] her istekte artar, böylece aynı indeks tekrar seçilse de animasyon tetiklenir. */
data class SpinRequest(val index: Int, val token: Long)

data class DuplicatePrompt(val labels: List<String>, val duplicates: List<String>)

data class QuickPickState(
    val title: String = "",
    val options: List<OptionItem> = emptyList(),
    val input: String = "",
    val inputError: UiText? = null,
    val duplicatePrompt: DuplicatePrompt? = null,
    val spin: SpinRequest? = null,
    val isSpinning: Boolean = false,
    /** Gösterilen sonuç (animasyon bittikten sonra). */
    val result: String? = null,
    val lastMethod: ResultMethod = ResultMethod.WHEEL,
    val savedId: Long? = null,
    val savedResult: Boolean = false,
    val message: UiText? = null,
    val loading: Boolean = false,
) {
    val canPick: Boolean get() = options.size >= RandomPicker.MIN_OPTIONS && !isSpinning
}

class QuickPickViewModel(
    private val repository: DecisionRepository,
    private val picker: RandomPicker,
    private val savedState: SavedStateHandle,
) : ViewModel() {

    private var nextKey = 1L
    private var spinToken = 0L
    private var pendingResult: String? = null

    private val _state = MutableStateFlow(
        QuickPickState(
            title = savedState.get<String>(KEY_TITLE).orEmpty(),
            options = savedState.get<ArrayList<String>>(KEY_OPTIONS).orEmpty().mapIndexed { i, l ->
                OptionItem(nextKey++, l, savedState.get<ArrayList<String>>(KEY_EMOJIS)?.getOrNull(i)?.ifEmpty { null })
            },
            savedId = savedState.get<Long>(KEY_SAVED_ID)?.takeIf { it > 0 },
        ),
    )
    val state: StateFlow<QuickPickState> = _state.asStateFlow()

    init {
        val id = savedState.get<Long>(ARG_ID) ?: -1L
        if (id > 0 && savedState.get<ArrayList<String>>(KEY_OPTIONS) == null) load(id)
    }

    private fun load(id: Long) {
        _state.update { it.copy(loading = true) }
        viewModelScope.launch {
            val loaded = repository.loadQuickPick(id)
            if (loaded == null) {
                _state.update { it.copy(loading = false, message = UiText(R.string.not_found)) }
            } else {
                val rows = repository.loadQuickPickOptions(id)
                setState { copy(loading = false, title = loaded.first, options = rows.map { OptionItem(nextKey++, it.label, it.emoji) }, savedId = id) }
            }
        }
    }

    /** Şablonla önceden doldurur; yalnızca liste boşken ve bir kez uygulanır. */
    fun prefill(title: String, options: List<String>) {
        if (savedState.get<Boolean>(KEY_PREFILLED) == true || _state.value.options.isNotEmpty()) return
        savedState[KEY_PREFILLED] = true
        setState { copy(title = title, options = options.map { OptionItem(nextKey++, it) }) }
    }

    fun onTitleChange(v: String) = setState { copy(title = v.take(MAX_TITLE)) }

    fun onInputChange(v: String) = _state.update { it.copy(input = v, inputError = null) }

    fun addFromInput(force: Boolean = false) {
        val text = _state.value.input.trim()
        val error = validateLabel(text)
        if (error != null) {
            _state.update { it.copy(inputError = error) }
            return
        }
        if (!addLabels(listOf(text), force)) return
        _state.update { it.copy(input = "") }
    }

    /** Çok satırlı ekleme: satır başına bir seçenek. Yinelenenler için onay istenir. */
    fun addBulk(text: String, force: Boolean = false): Boolean {
        val labels = OptionText.parseLines(text).map { it.take(RandomPicker.MAX_LABEL_LENGTH) }
        if (labels.isEmpty()) return false
        return addLabels(labels, force)
    }

    private fun addLabels(labels: List<String>, force: Boolean): Boolean {
        val s = _state.value
        val room = RandomPicker.MAX_OPTIONS - s.options.size
        if (room <= 0) {
            _state.update { it.copy(message = UiText.plural(R.plurals.qp_max_options, RandomPicker.MAX_OPTIONS, listOf(RandomPicker.MAX_OPTIONS))) }
            return false
        }
        if (!force) {
            val existing = s.options.map { it.label }.toMutableList()
            val dups = mutableListOf<String>()
            for (l in labels) {
                if (OptionText.isDuplicate(existing, l)) dups += l
                existing += l
            }
            if (dups.isNotEmpty()) {
                _state.update { it.copy(duplicatePrompt = DuplicatePrompt(labels, dups)) }
                return false
            }
        }
        val accepted = labels.take(room)
        setState {
            copy(
                options = options + accepted.map { OptionItem(nextKey++, it) },
                duplicatePrompt = null,
                message = if (accepted.size < labels.size) UiText.plural(R.plurals.qp_max_options, RandomPicker.MAX_OPTIONS, listOf(RandomPicker.MAX_OPTIONS)) else message,
            )
        }
        return true
    }

    fun confirmDuplicate() {
        val prompt = _state.value.duplicatePrompt ?: return
        _state.update { it.copy(duplicatePrompt = null) }
        if (addLabels(prompt.labels, force = true) && prompt.labels.size == 1 && prompt.labels[0] == _state.value.input.trim()) {
            _state.update { it.copy(input = "") }
        }
    }

    fun dismissDuplicate() = _state.update { it.copy(duplicatePrompt = null) }

    fun editOption(key: Long, label: String): UiText? {
        val t = label.trim()
        validateLabel(t)?.let { return it }
        setState { copy(options = options.map { if (it.key == key) it.copy(label = t) else it }) }
        return null
    }

    fun setEmoji(key: Long, emoji: String?) = setState { copy(options = options.map { if (it.key == key) it.copy(emoji = emoji) else it }) }

    fun removeOption(key: Long) = setState { copy(options = options.filterNot { it.key == key }) }

    fun moveOption(key: Long, delta: Int) = setState {
        val i = options.indexOfFirst { it.key == key }
        val j = i + delta
        if (i < 0 || j !in options.indices) this
        else copy(options = options.toMutableList().apply { add(j, removeAt(i)) })
    }

    /** Sonucu algoritma belirler; [animated] true ise UI çarkı bu sonuca döndürür. */
    fun pick(animated: Boolean) {
        val s = _state.value
        if (s.isSpinning) return
        when (val r = picker.pick(s.options.map { it.label })) {
            is PickResult.Invalid -> _state.update { it.copy(message = UiText(R.string.qp_min_options)) }
            is PickResult.Picked -> if (animated) {
                pendingResult = s.options[r.index].display
                _state.update {
                    it.copy(spin = SpinRequest(r.index, ++spinToken), isSpinning = true, result = null, lastMethod = ResultMethod.WHEEL, savedResult = false)
                }
            } else {
                _state.update { it.copy(result = s.options[r.index].display, spin = SpinRequest(r.index, ++spinToken), isSpinning = false, lastMethod = ResultMethod.INSTANT, savedResult = false) }
            }
        }
    }

    fun onSpinFinished() {
        val result = pendingResult ?: return
        pendingResult = null
        _state.update { it.copy(isSpinning = false, result = result) }
    }

    fun save(defaultTitle: String) {
        val s = _state.value
        if (s.options.size < RandomPicker.MIN_OPTIONS) {
            _state.update { it.copy(message = UiText(R.string.qp_min_options)) }
            return
        }
        viewModelScope.launch {
            val id = repository.saveQuickPick(
                existingId = s.savedId,
                title = s.title.trim().ifEmpty { defaultTitle },
                options = s.options.map { it.label },
                result = s.result.takeUnless { s.savedResult },
                method = s.lastMethod,
                emojis = s.options.map { it.emoji },
            )
            savedState[KEY_SAVED_ID] = id
            _state.update { it.copy(savedId = id, savedResult = it.result != null, message = UiText(R.string.saved_message)) }
        }
    }

    fun messageShown() = _state.update { it.copy(message = null) }

    private fun validateLabel(t: String): UiText? = when {
        t.isEmpty() -> UiText(R.string.qp_option_empty)
        t.length > RandomPicker.MAX_LABEL_LENGTH -> UiText.plural(R.plurals.qp_option_too_long, RandomPicker.MAX_LABEL_LENGTH, listOf(RandomPicker.MAX_LABEL_LENGTH))
        else -> null
    }

    private fun setState(block: QuickPickState.() -> QuickPickState) {
        _state.update(block)
        val s = _state.value
        savedState[KEY_TITLE] = s.title
        savedState[KEY_OPTIONS] = ArrayList(s.options.map { it.label })
        savedState[KEY_EMOJIS] = ArrayList(s.options.map { it.emoji.orEmpty() })
    }

    companion object {
        const val ARG_ID = "id"
        const val MAX_TITLE = 100
        private const val KEY_TITLE = "qp_title"
        private const val KEY_OPTIONS = "qp_options"
        private const val KEY_EMOJIS = "qp_emojis"
        private const val KEY_SAVED_ID = "qp_saved_id"
        private const val KEY_PREFILLED = "qp_prefilled"
    }
}
