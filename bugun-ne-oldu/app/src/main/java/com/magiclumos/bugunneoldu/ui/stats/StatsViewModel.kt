package com.magiclumos.bugunneoldu.ui.stats

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.StatsDao
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.domain.StatInput
import com.magiclumos.bugunneoldu.domain.Stats
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn

data class StatsUiState(
    val loading: Boolean = true,
    val stats: Stats? = null,
    val year: Int,
)

@HiltViewModel
class StatsViewModel @Inject constructor(dao: StatsDao, clock: AppClock) : ViewModel() {
    private val today = clock.today()
    private val selectedYear = MutableStateFlow(today.year)

    val state: StateFlow<StatsUiState> = combine(dao.observeRows(), selectedYear) { rows, year ->
        val stats = Stats.compute(rows.map { StatInput(it.entryDate, Mood.fromKey(it.mood), it.isFavorite, it.hasPhoto) }, today)
        StatsUiState(loading = false, stats = stats, year = year)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), StatsUiState(year = today.year))

    fun previousYear() {
        selectedYear.value -= 1
    }

    fun nextYear() {
        if (selectedYear.value < today.year) selectedYear.value += 1
    }

    val currentYear: Int get() = today.year
}
