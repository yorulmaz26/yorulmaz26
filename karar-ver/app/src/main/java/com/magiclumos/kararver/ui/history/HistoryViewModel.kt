package com.magiclumos.kararver.ui.history

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.repo.DecisionDetail
import com.magiclumos.kararver.data.repo.DecisionRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class HistoryState(
    val loading: Boolean = true,
    val all: List<DecisionSummaryRow> = emptyList(),
    val filter: DecisionType? = null,
) {
    val visible: List<DecisionSummaryRow> get() = if (filter == null) all else all.filter { it.type == filter }
}

class HistoryViewModel(private val repository: DecisionRepository) : ViewModel() {
    private val filter = MutableStateFlow<DecisionType?>(null)

    val state: StateFlow<HistoryState> = combine(repository.observeSummaries(), filter) { rows, f ->
        HistoryState(loading = false, all = rows, filter = f)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), HistoryState())

    fun setFilter(type: DecisionType?) { filter.value = type }

    fun delete(id: Long) = viewModelScope.launch { repository.delete(id) }
}

sealed interface DetailUi {
    data object Loading : DetailUi
    data object NotFound : DetailUi
    data class Loaded(val detail: DecisionDetail) : DetailUi
}

class DecisionDetailViewModel(
    private val repository: DecisionRepository,
    savedState: SavedStateHandle,
) : ViewModel() {
    val id: Long = savedState.get<Long>(ARG_ID) ?: -1L

    val state: StateFlow<DetailUi> = repository.observeDetail(id)
        .map { if (it == null) DetailUi.NotFound else DetailUi.Loaded(it) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), DetailUi.Loading)

    fun updateMeta(title: String, note: String?) = viewModelScope.launch {
        if (title.isNotBlank()) repository.updateMeta(id, title.trim(), note)
    }

    fun delete(onDone: () -> Unit) = viewModelScope.launch {
        repository.delete(id)
        onDone()
    }

    companion object {
        const val ARG_ID = "id"
    }
}
