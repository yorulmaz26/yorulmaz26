package com.magiclumos.bugunneoldu.ui.memories

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.paging.PagingData
import androidx.paging.cachedIn
import androidx.paging.insertSeparators
import androidx.paging.map
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.EntryFilter
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.domain.Mood
import dagger.hilt.android.lifecycle.HiltViewModel
import java.time.LocalDate
import java.time.YearMonth
import javax.inject.Inject
import kotlinx.coroutines.FlowPreview
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.debounce
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

/** Liste öğesi: ay başlığı veya kayıt. */
sealed interface MemoryItem {
    data class MonthHeader(val month: YearMonth) : MemoryItem
    data class Entry(val entry: JournalEntry) : MemoryItem
}

@OptIn(FlowPreview::class)
@HiltViewModel
class MemoriesViewModel @Inject constructor(
    private val repository: JournalRepository,
) : ViewModel() {

    private val _filter = MutableStateFlow(EntryFilter())
    val filter: StateFlow<EntryFilter> = _filter.asStateFlow()

    /** Arama yazarken her tuşta sorgu atılmaz (300 ms); filtre çipleri anında uygulanır. */
    val items: Flow<PagingData<MemoryItem>> = _filter
        .debounce { if (it.query.isNotEmpty()) 300L else 0L }
        .distinctUntilChanged()
        .flatMapLatest { f ->
            repository.pagedEntries(f).map { page ->
                page.map<JournalEntry, MemoryItem> { MemoryItem.Entry(it) }
                    .insertSeparators { before, after ->
                        val a = (after as? MemoryItem.Entry)?.entry ?: return@insertSeparators null
                        val b = (before as? MemoryItem.Entry)?.entry
                        val monthAfter = YearMonth.from(a.entryDate)
                        if (b == null || YearMonth.from(b.entryDate) != monthAfter) MemoryItem.MonthHeader(monthAfter) else null
                    }
            }
        }
        .cachedIn(viewModelScope)

    fun setQuery(q: String) = _filter.update { it.copy(query = q.take(100)) }
    fun toggleFavorites() = _filter.update { it.copy(favoritesOnly = !it.favoritesOnly) }
    fun togglePhotos() = _filter.update { it.copy(photosOnly = !it.photosOnly) }
    fun setMood(mood: Mood?) = _filter.update { it.copy(mood = mood) }
    fun setRange(from: LocalDate?, to: LocalDate?) = _filter.update { it.copy(from = from, to = to) }
    fun clearAll() = _filter.update { EntryFilter(query = it.query) }

    fun toggleFavorite(entry: JournalEntry) {
        viewModelScope.launch { repository.setFavorite(entry.id, !entry.isFavorite) }
    }
}
