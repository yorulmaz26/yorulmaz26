package com.magiclumos.bugunneoldu.ui.detail

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.navigation.toRoute
import com.magiclumos.bugunneoldu.data.repo.EventRepository
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.LifeEvent
import kotlinx.coroutines.flow.combine
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.ui.navigation.EntryDetailRoute
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

sealed interface DetailState {
    data object Loading : DetailState
    data object NotFound : DetailState
    data class Loaded(val entry: JournalEntry, val events: List<LifeEvent> = emptyList()) : DetailState
}

@HiltViewModel
class EntryDetailViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val repository: JournalRepository,
    events: EventRepository,
) : ViewModel() {
    val entryId = savedStateHandle.toRoute<EntryDetailRoute>().entryId

    val state: StateFlow<DetailState> = combine(repository.observeEntry(entryId), events.observeEventsForEntry(entryId)) { e, ev ->
        if (e == null) DetailState.NotFound else DetailState.Loaded(e, ev)
    }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), DetailState.Loading)

    private val _deleted = MutableStateFlow(false)
    val deleted: StateFlow<Boolean> = _deleted.asStateFlow()

    fun toggleFavorite() {
        val e = (state.value as? DetailState.Loaded)?.entry ?: return
        viewModelScope.launch { repository.setFavorite(e.id, !e.isFavorite) }
    }

    fun delete() {
        viewModelScope.launch {
            repository.deleteEntry(entryId)
            _deleted.value = true
        }
    }
}
