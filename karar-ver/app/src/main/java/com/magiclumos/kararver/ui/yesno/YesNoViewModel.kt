package com.magiclumos.kararver.ui.yesno

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.domain.RandomPicker
import com.magiclumos.kararver.ui.components.UiText
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class YesNoState(
    val question: String = "",
    /** null: henüz sorulmadı; true: Evet; false: Hayır */
    val answer: Boolean? = null,
    /** Aynı soru için kaç kez soruldu (yeniden sormanın bilinçli eylem olduğunu göstermek için). */
    val askCount: Int = 0,
    val saved: Boolean = false,
    val message: UiText? = null,
)

class YesNoViewModel(
    private val repository: DecisionRepository,
    private val picker: RandomPicker,
    private val savedState: SavedStateHandle,
) : ViewModel() {

    private val _state = MutableStateFlow(
        YesNoState(
            question = savedState.get<String>(KEY_Q).orEmpty(),
            answer = savedState.get<Int>(KEY_A)?.let { if (it < 0) null else it == 1 },
            askCount = savedState.get<Int>(KEY_COUNT) ?: 0,
        ),
    )
    val state: StateFlow<YesNoState> = _state.asStateFlow()

    fun onQuestionChange(q: String) {
        _state.update { it.copy(question = q.take(MAX_QUESTION)) }
        savedState[KEY_Q] = _state.value.question
    }

    fun ask() {
        val yes = picker.yesNo()
        _state.update { it.copy(answer = yes, askCount = it.askCount + 1, saved = false) }
        savedState[KEY_A] = if (yes) 1 else 0
        savedState[KEY_COUNT] = _state.value.askCount
    }

    fun save(defaultTitle: String, yesLabel: String, noLabel: String) {
        val s = _state.value
        val answer = s.answer ?: return
        if (s.saved) return
        viewModelScope.launch {
            repository.saveYesNo(s.question.trim().ifEmpty { defaultTitle }, if (answer) yesLabel else noLabel)
            _state.update { it.copy(saved = true, message = UiText(R.string.saved_message)) }
        }
    }

    fun messageShown() = _state.update { it.copy(message = null) }

    companion object {
        const val MAX_QUESTION = 140
        private const val KEY_Q = "yn_q"
        private const val KEY_A = "yn_a"
        private const val KEY_COUNT = "yn_count"
    }
}
