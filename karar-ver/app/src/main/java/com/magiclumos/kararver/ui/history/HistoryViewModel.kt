package com.magiclumos.kararver.ui.history

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.repo.DecisionDetail
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.data.repo.JournalUpdate
import com.magiclumos.kararver.reminders.ReviewReminders
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

/** Tarih aralığı filtresi (oluşturulma tarihine göre). */
enum class DateRange(val days: Int?) { ALL(null), WEEK(7), MONTH(30), YEAR(365) }

data class HistoryFilter(
    val type: DecisionType? = null,
    val category: DecisionCategory? = null,
    val status: DecisionStatus? = null,
    val range: DateRange = DateRange.ALL,
) {
    fun matches(row: DecisionSummaryRow, now: Long): Boolean =
        (type == null || row.type == type) &&
            (category == null || row.category == category) &&
            (status == null || row.status == status) &&
            (range.days == null || row.createdAt >= now - range.days * DAY_MS)

    val isActive: Boolean get() = this != HistoryFilter()

    companion object {
        const val DAY_MS = 24L * 60 * 60 * 1000
    }
}

data class HistoryState(
    val loading: Boolean = true,
    val all: List<DecisionSummaryRow> = emptyList(),
    val filter: HistoryFilter = HistoryFilter(),
    val now: Long = 0,
) {
    val visible: List<DecisionSummaryRow> get() = all.filter { filter.matches(it, now) }
}

class HistoryViewModel(
    private val repository: DecisionRepository,
    private val reminders: ReviewReminders,
    private val clock: () -> Long = System::currentTimeMillis,
) : ViewModel() {
    private val filter = MutableStateFlow(HistoryFilter())

    val state: StateFlow<HistoryState> = combine(repository.observeSummaries(), filter) { rows, f ->
        HistoryState(loading = false, all = rows, filter = f, now = clock())
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), HistoryState())

    fun setFilter(type: DecisionType?) = filter.update { it.copy(type = type) }
    fun setCategory(c: DecisionCategory?) = filter.update { it.copy(category = c) }
    fun setStatus(s: DecisionStatus?) = filter.update { it.copy(status = s) }
    fun setRange(r: DateRange) = filter.update { it.copy(range = r) }
    fun clearFilters() { filter.value = HistoryFilter() }

    fun delete(id: Long) = viewModelScope.launch {
        reminders.cancel(id)
        repository.delete(id)
    }
}

sealed interface DetailUi {
    data object Loading : DetailUi
    data object NotFound : DetailUi
    data class Loaded(val detail: DecisionDetail) : DetailUi
}

/** Karar günlüğü düzenleme taslağı. */
data class JournalDraft(
    val category: DecisionCategory,
    val status: DecisionStatus,
    val outcomeNote: String,
    val reviewAt: Long?,
    val dirty: Boolean = false,
)

class DecisionDetailViewModel(
    private val repository: DecisionRepository,
    private val reminders: ReviewReminders,
    savedState: SavedStateHandle,
    private val clock: () -> Long = System::currentTimeMillis,
) : ViewModel() {
    val id: Long = savedState.get<Long>(ARG_ID) ?: -1L

    val state: StateFlow<DetailUi> = repository.observeDetail(id)
        .map { if (it == null) DetailUi.NotFound else DetailUi.Loaded(it) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), DetailUi.Loading)

    private val _journal = MutableStateFlow<JournalDraft?>(null)
    val journal: StateFlow<JournalDraft?> = _journal.asStateFlow()

    private val _saved = MutableStateFlow(0)
    /** Günlük her kaydedildiğinde artar (UI bilgi mesajı için). */
    val journalSaved: StateFlow<Int> = _saved.asStateFlow()

    init {
        viewModelScope.launch {
            repository.getDecision(id)?.let { d ->
                _journal.value = JournalDraft(d.category, d.status, d.outcomeNote.orEmpty(), d.reviewAt)
            }
        }
    }

    fun editJournal(block: JournalDraft.() -> JournalDraft) = _journal.update { it?.let { j -> block(j).copy(dirty = true) } }

    /** Şu andan [days] gün sonrası için hatırlatma (taslakta; kaydedilince planlanır). */
    fun setReminderInDays(days: Int?) = editJournal { copy(reviewAt = days?.let { clock() + it * HistoryFilter.DAY_MS }) }

    fun saveJournal() = viewModelScope.launch {
        val j = _journal.value ?: return@launch
        repository.updateJournal(id, JournalUpdate(j.category, j.status, j.outcomeNote, j.reviewAt))
        if (j.reviewAt != null) reminders.schedule(id, j.reviewAt) else reminders.cancel(id)
        _journal.update { it?.copy(dirty = false) }
        _saved.update { it + 1 }
    }

    fun updateMeta(title: String, note: String?) = viewModelScope.launch {
        if (title.isNotBlank()) repository.updateMeta(id, title.trim(), note)
    }

    fun delete(onDone: () -> Unit) = viewModelScope.launch {
        reminders.cancel(id)
        repository.delete(id)
        onDone()
    }

    companion object {
        const val ARG_ID = "id"
    }
}
