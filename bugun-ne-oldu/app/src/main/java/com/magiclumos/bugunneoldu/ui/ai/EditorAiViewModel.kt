package com.magiclumos.bugunneoldu.ui.ai

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.data.ai.AiAssistant
import com.magiclumos.bugunneoldu.data.ai.AiEntryInput
import com.magiclumos.bugunneoldu.data.ai.AiException
import com.magiclumos.bugunneoldu.data.ai.AiTask
import com.magiclumos.bugunneoldu.data.cloud.CloudServices
import com.magiclumos.bugunneoldu.domain.Mood
import dagger.hilt.android.lifecycle.HiltViewModel
import java.time.LocalDate
import javax.inject.Inject
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

/** Editördeki AI önerileri: kullanıcı her öneriyi tek tek uygular; hiçbiri kendiliğinden yazılmaz. */
data class EditorAiState(
    val task: AiTask? = null,
    val loading: Boolean = false,
    val suggestions: List<String> = emptyList(),
    val error: AiException.Kind? = null,
)

@HiltViewModel
class EditorAiViewModel @Inject constructor(
    private val assistant: AiAssistant,
    services: CloudServices,
) : ViewModel() {
    /** Menüde yalnızca bulut yapılandırılmış, giriş yapılmış ve onay verilmişse görünür. */
    val available: StateFlow<Boolean> = combine(assistant.consent, services.auth.user) { c, u ->
        services.configured && u != null && c.granted
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), false)

    private val _state = MutableStateFlow(EditorAiState())
    val state: StateFlow<EditorAiState> = _state.asStateFlow()
    private var job: Job? = null

    fun suggest(task: AiTask, entryId: String?, date: LocalDate, title: String, content: String, mood: Mood?) {
        job?.cancel()
        _state.value = EditorAiState(task = task, loading = true)
        val input = AiEntryInput(entryId ?: "current", date, title, content, mood?.key)
        job = viewModelScope.launch {
            _state.value = try {
                val r = if (task == AiTask.TITLES) assistant.suggestTitles(input) else assistant.spelling(input)
                EditorAiState(task = task, suggestions = r.items.map { it.text })
            } catch (e: AiException) {
                EditorAiState(task = task, error = e.kind)
            } catch (e: kotlinx.coroutines.CancellationException) {
                throw e
            } catch (e: Exception) {
                EditorAiState(task = task, error = AiException.Kind.UNAVAILABLE)
            }
        }
    }

    fun dismiss() {
        job?.cancel()
        _state.value = EditorAiState()
    }

    /** Uygulanan öneriyi listeden çıkarır. */
    fun consumed(suggestion: String) {
        _state.value = _state.value.copy(suggestions = _state.value.suggestions - suggestion)
    }

    companion object {
        /** "yanlış → doğru" önerisini metne uygular (ilk geçişi değiştirir). Uygulanamıyorsa null. */
        fun applySpelling(content: String, suggestion: String): String? {
            val parts = suggestion.split("→", "->", limit = 2).map { it.trim().trim('"', '“', '”', '\'') }
            if (parts.size != 2 || parts[0].isEmpty()) return null
            val idx = content.indexOf(parts[0])
            if (idx < 0) return null
            return content.replaceRange(idx, idx + parts[0].length, parts[1])
        }

        /** Başlık önerisinden etiketleri ayırır ("Deniz günü #yaz" → "Deniz günü"). Yalnızca etiketse null. */
        fun titleOf(suggestion: String): String? =
            suggestion.split(Regex("\\s+")).filterNot { it.startsWith("#") }.joinToString(" ").trim().take(120).ifEmpty { null }
    }
}
