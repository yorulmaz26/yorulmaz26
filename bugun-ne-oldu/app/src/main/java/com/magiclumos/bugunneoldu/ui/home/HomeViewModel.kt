package com.magiclumos.bugunneoldu.ui.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.repo.CapsuleRepository
import com.magiclumos.bugunneoldu.data.repo.EventRepository
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.EventOccurrence
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.domain.Mood
import dagger.hilt.android.lifecycle.HiltViewModel
import java.time.LocalDate
import java.time.LocalTime
import javax.inject.Inject
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

enum class DayPart { MORNING, AFTERNOON, EVENING, NIGHT }

data class HomeUiState(
    val loading: Boolean = true,
    val today: LocalDate,
    val dayPart: DayPart,
    val todayEntries: List<JournalEntry> = emptyList(),
    val recent: List<JournalEntry> = emptyList(),
    val totalCount: Int = 0,
    /** Geçmişte Bugün: önceki yıllarda aynı ay-günde yazılmış kayıtlar (yoksa bölüm gizlenir). */
    val onThisDay: List<JournalEntry> = emptyList(),
    /** Açılış günü gelmiş, henüz okunmamış zaman kapsülü sayısı (uygulama içi bildirim). */
    val readyCapsules: Int = 0,
    /** Bugüne denk gelen önemli olaylar ve yıl dönümleri. */
    val todayEvents: List<EventOccurrence> = emptyList(),
) {
    /** Bugünün en son seçilen ruh hâli; yoksa null (uydurulmaz). */
    val todayMood: Mood? get() = todayEntries.firstOrNull { it.mood != null }?.mood

    /** Kullanıcının bugün yazdığı "günün en güzel anı" alanı; yoksa bugünkü kaydın ilk cümlesi. */
    val todayHighlight: Pair<String, JournalEntry>?
        get() {
            todayEntries.firstOrNull { it.highlight.isNotBlank() }?.let { return it.highlight to it }
            todayEntries.firstOrNull { it.content.isNotBlank() }?.let { e ->
                val first = e.content.trim().split(Regex("(?<=[.!?])\\s+|\\n")).first().take(160)
                return first to e
            }
            return null
        }

    val latestDraft: JournalEntry? get() = recent.firstOrNull { it.isDraft }
}

@HiltViewModel
class HomeViewModel @Inject constructor(
    private val repository: JournalRepository,
    private val capsules: CapsuleRepository,
    private val events: EventRepository,
    private val clock: AppClock,
) : ViewModel() {

    /** Gece yarısını geçince "bugün" kendiliğinden yenilenir. */
    private val todayFlow = flow {
        while (true) {
            emit(clock.today())
            delay(60_000)
        }
    }.distinctUntilChanged()

    val state: StateFlow<HomeUiState> = todayFlow.flatMapLatest { today ->
        combine(
            repository.observeEntriesForDay(today),
            repository.observeRecent(6),
            repository.observeEntryCount(),
            repository.observeOnThisDay(today),
            capsules.observeReadyUnread(today),
        ) { todays, recent, count, past, ready ->
            HomeUiState(
                loading = false,
                today = today,
                dayPart = dayPart(clock.now().toLocalTime()),
                todayEntries = todays,
                recent = recent,
                totalCount = count,
                onThisDay = past,
                readyCapsules = ready.size,
            )
        }.combine(events.observeOccurrences(today, today)) { s, ev -> s.copy(todayEvents = ev) }
    }.stateIn(
        viewModelScope,
        SharingStarted.WhileSubscribed(5_000),
        HomeUiState(today = clock.today(), dayPart = dayPart(clock.now().toLocalTime())),
    )

    fun toggleFavorite(entry: JournalEntry) {
        viewModelScope.launch { repository.setFavorite(entry.id, !entry.isFavorite) }
    }

    companion object {
        fun dayPart(time: LocalTime): DayPart = when (time.hour) {
            in 5..11 -> DayPart.MORNING
            in 12..17 -> DayPart.AFTERNOON
            in 18..22 -> DayPart.EVENING
            else -> DayPart.NIGHT
        }
    }
}
