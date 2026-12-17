package com.magiclumos.bugunneoldu.ui.calendar

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.repo.EventRepository
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.EventOccurrence
import com.magiclumos.bugunneoldu.domain.DaySummary
import com.magiclumos.bugunneoldu.domain.JournalEntry
import dagger.hilt.android.lifecycle.HiltViewModel
import java.time.LocalDate
import java.time.YearMonth
import javax.inject.Inject
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class CalendarUiState(
    val month: YearMonth,
    val today: LocalDate,
    val selected: LocalDate,
    val days: Map<LocalDate, DaySummary> = emptyMap(),
    val selectedEntries: List<JournalEntry> = emptyList(),
    /** Ayda önemli olay (veya yıl dönümü) olan günler. */
    val eventDays: Set<LocalDate> = emptySet(),
    val selectedEvents: List<EventOccurrence> = emptyList(),
    val loading: Boolean = true,
)

@HiltViewModel
class CalendarViewModel @Inject constructor(
    private val savedState: SavedStateHandle,
    private val repository: JournalRepository,
    private val events: EventRepository,
    private val clock: AppClock,
) : ViewModel() {

    private val monthFlow = savedState.getStateFlow(KEY_MONTH, YearMonth.from(clock.today()).toString())
    private val selectedFlow = savedState.getStateFlow(KEY_SELECTED, clock.today().toEpochDay())

    val state: StateFlow<CalendarUiState> = combine(monthFlow, selectedFlow) { m, s -> YearMonth.parse(m) to LocalDate.ofEpochDay(s) }
        .flatMapLatest { (month, selected) ->
            combine(
                repository.observeMonth(month),
                repository.observeEntriesForDay(selected),
                events.observeOccurrences(minOf(month.atDay(1), selected), maxOf(month.atEndOfMonth(), selected)),
            ) { days, entries, occ ->
                CalendarUiState(
                    month = month,
                    today = clock.today(),
                    selected = selected,
                    days = days,
                    selectedEntries = entries,
                    eventDays = occ.map { it.date }.toSet(),
                    selectedEvents = occ.filter { it.date == selected },
                    loading = false,
                )
            }
        }
        .stateIn(
            viewModelScope,
            SharingStarted.WhileSubscribed(5_000),
            CalendarUiState(YearMonth.from(clock.today()), clock.today(), clock.today()),
        )

    fun previousMonth() = setMonth(YearMonth.parse(monthFlow.value).minusMonths(1))
    fun nextMonth() = setMonth(YearMonth.parse(monthFlow.value).plusMonths(1))
    fun goToToday() {
        setMonth(YearMonth.from(clock.today()))
        select(clock.today())
    }

    fun select(date: LocalDate) {
        savedState[KEY_SELECTED] = date.toEpochDay()
        if (YearMonth.from(date) != YearMonth.parse(monthFlow.value)) setMonth(YearMonth.from(date))
    }

    fun toggleFavorite(entry: JournalEntry) {
        viewModelScope.launch { repository.setFavorite(entry.id, !entry.isFavorite) }
    }

    private fun setMonth(month: YearMonth) {
        savedState[KEY_MONTH] = month.toString()
    }

    private companion object {
        const val KEY_MONTH = "month"
        const val KEY_SELECTED = "selected"
    }
}
