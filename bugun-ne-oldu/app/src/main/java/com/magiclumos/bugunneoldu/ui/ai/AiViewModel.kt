package com.magiclumos.bugunneoldu.ui.ai

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.ai.AiAssistant
import com.magiclumos.bugunneoldu.data.ai.AiConsent
import com.magiclumos.bugunneoldu.data.ai.AiDataType
import com.magiclumos.bugunneoldu.data.ai.AiException
import com.magiclumos.bugunneoldu.data.ai.AiResult
import com.magiclumos.bugunneoldu.data.cloud.CloudServices
import com.magiclumos.bugunneoldu.data.cloud.CloudSyncManager
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

enum class AiPeriod { LAST_7_DAYS, THIS_MONTH, LAST_3_MONTHS }

data class AiUiState(
    val configured: Boolean = false,
    val premium: Boolean = false,
    val consent: AiConsent = AiConsent(0, emptySet()),
    val running: Boolean = false,
    val result: AiResult? = null,
    val error: AiException.Kind? = null,
    val savedMessage: Boolean = false,
)

@HiltViewModel
class AiViewModel @Inject constructor(
    private val assistant: AiAssistant,
    private val services: CloudServices,
    private val cloud: CloudSyncManager,
    private val repository: JournalRepository,
    private val clock: AppClock,
    private val telemetry: com.magiclumos.bugunneoldu.data.telemetry.Telemetry,
) : ViewModel() {
    private val local = MutableStateFlow(AiUiState())
    private var job: Job? = null

    val state: StateFlow<AiUiState> = combine(local, assistant.consent, cloud.entitlement) { l, c, e ->
        l.copy(configured = services.configured, consent = c, premium = e.premium)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), AiUiState(configured = services.configured))

    init {
        viewModelScope.launch { runCatching { cloud.refreshAccount() } }
    }

    fun grantConsent(types: Set<AiDataType>) = viewModelScope.launch { assistant.grantConsent(types) }

    fun revokeConsent() = viewModelScope.launch {
        cancel()
        assistant.revokeConsent()
        local.update { it.copy(result = null) }
    }

    fun summarize(period: AiPeriod) {
        val today = clock.today()
        val from = when (period) {
            AiPeriod.LAST_7_DAYS -> today.minusDays(6)
            AiPeriod.THIS_MONTH -> today.withDayOfMonth(1)
            AiPeriod.LAST_3_MONTHS -> today.minusMonths(3).plusDays(1)
        }
        launchTask { assistant.summarize(from, today) }
    }

    fun yearSummary(year: Int) = launchTask { assistant.yearSummary(year) }
    fun search(query: String) = launchTask { assistant.search(query) }

    fun currentYear(): Int = clock.today().year

    private fun launchTask(block: suspend () -> AiResult) {
        job?.cancel()
        local.update { it.copy(running = true, error = null, result = null) }
        job = viewModelScope.launch {
            try {
                val r = block()
                if (!r.fromCache) telemetry.event(com.magiclumos.bugunneoldu.data.telemetry.TelemetryEvent.AiUsed(r.task.name))
                local.update { it.copy(running = false, result = r) }
            } catch (e: AiException) {
                local.update { it.copy(running = false, error = e.kind) }
            } catch (e: CancellationException) {
                local.update { it.copy(running = false) }
                throw e
            } catch (e: Exception) {
                local.update { it.copy(running = false, error = AiException.Kind.UNAVAILABLE) }
            }
        }
    }

    /** İptal: yanıt beklenmez ve gösterilmez. (Sunucuda başlamış bir istek kotadan düşebilir.) */
    fun cancel() {
        job?.cancel()
        job = null
        local.update { it.copy(running = false) }
    }

    fun dismissResult() = local.update { it.copy(result = null, error = null) }

    /** Kullanıcının gözden geçirip düzenlediği metni yeni bir kayıt olarak saklar. Otomatik kayıt yoktur. */
    fun saveReviewed(title: String, content: String) = viewModelScope.launch {
        if (content.isBlank()) return@launch
        repository.createEntry(EntryDraft(title = title.trim(), content = content.trim(), entryDate = clock.today()), isDraft = false)
        local.update { it.copy(savedMessage = true) }
    }

    fun savedShown() = local.update { it.copy(savedMessage = false) }
}
