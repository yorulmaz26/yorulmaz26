package com.magiclumos.bugunneoldu.ui.memories

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.paging.PagingData
import androidx.paging.cachedIn
import androidx.paging.insertSeparators
import androidx.paging.map
import com.magiclumos.bugunneoldu.data.repo.EventRepository
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.LifeEvent
import kotlinx.coroutines.flow.combine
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
    data class Event(val event: LifeEvent) : MemoryItem

    /**
     * İki kayıt arasına giren ay başlıkları ve önemli olaylar. Paging her boşluğa en fazla bir ayırıcı
     * eklediği için birden çok parça tek ayırıcıda taşınır.
     */
    data class Separator(val key: String, val parts: List<MemoryItem>) : MemoryItem
}

@OptIn(FlowPreview::class)
@HiltViewModel
class MemoriesViewModel @Inject constructor(
    private val repository: JournalRepository,
    events: EventRepository,
) : ViewModel() {

    private val _filter = MutableStateFlow(EntryFilter())
    val filter: StateFlow<EntryFilter> = _filter.asStateFlow()

    /** Arama yazarken her tuşta sorgu atılmaz (300 ms); filtre çipleri anında uygulanır. */
    /**
     * Zaman çizelgesi: kayıtlar (sayfalı) + önemli olaylar (asıl tarihlerinde, ayırt edici kartla).
     * Filtre/arama etkinken yalnızca kayıtlar gösterilir.
     */
    val items: Flow<PagingData<MemoryItem>> = combine(
        _filter.debounce { if (it.query.isNotEmpty()) 300L else 0L }.distinctUntilChanged(),
        events.observeAll(),
    ) { f, ev -> f to (if (f.isActive) emptyList() else ev.sortedByDescending { it.date }) }
        .distinctUntilChanged()
        .flatMapLatest { (f, evs) ->
            repository.pagedEntries(f).map { page ->
                page.map<JournalEntry, MemoryItem> { MemoryItem.Entry(it) }
                    .insertSeparators { before, after ->
                        timelineSeparator((before as? MemoryItem.Entry)?.entry, (after as? MemoryItem.Entry)?.entry, evs)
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

    companion object {
        /**
         * [before] (daha yeni) ile [after] (daha eski) kayıtları arasındaki parçalar. Bir olay, tarihi kendisinden
         * küçük-eşit ilk kaydın hemen önüne yerleşir (aynı günün kayıtlarının üstünde). Listede kayıt yoksa
         * bütün olaylar gösterilir.
         */
        fun timelineSeparator(before: JournalEntry?, after: JournalEntry?, events: List<LifeEvent>): MemoryItem? {
            val inGap = events.filter { e ->
                (before == null || before.entryDate.isAfter(e.date)) && (after == null || !e.date.isBefore(after.entryDate))
            }
            if (before == null && after == null && inGap.isEmpty()) return null
            val parts = ArrayList<MemoryItem>()
            var current: YearMonth? = before?.let { YearMonth.from(it.entryDate) }
            for (e in inGap) {
                val m = YearMonth.from(e.date)
                if (m != current) {
                    parts += MemoryItem.MonthHeader(m)
                    current = m
                }
                parts += MemoryItem.Event(e)
            }
            if (after != null && YearMonth.from(after.entryDate) != current) parts += MemoryItem.MonthHeader(YearMonth.from(after.entryDate))
            if (parts.isEmpty()) return null
            return MemoryItem.Separator("sep-${before?.id}-${after?.id}", parts)
        }
    }
}
