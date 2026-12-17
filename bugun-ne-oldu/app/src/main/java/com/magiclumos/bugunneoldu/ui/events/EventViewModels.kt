package com.magiclumos.bugunneoldu.ui.events

import android.net.Uri
import androidx.annotation.StringRes
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.navigation.toRoute
import androidx.paging.PagingData
import androidx.paging.cachedIn
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.media.InsufficientStorageException
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.data.repo.EventDraft
import com.magiclumos.bugunneoldu.data.repo.EventRepository
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.CustomCategory
import com.magiclumos.bugunneoldu.domain.EntryFilter
import com.magiclumos.bugunneoldu.domain.EventCategory
import com.magiclumos.bugunneoldu.domain.EventOccurrence
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.domain.LifeEvent
import com.magiclumos.bugunneoldu.domain.Recurrence
import com.magiclumos.bugunneoldu.ui.navigation.EventDetailRoute
import com.magiclumos.bugunneoldu.ui.navigation.EventEditorRoute
import com.magiclumos.bugunneoldu.ui.navigation.LinkEntriesRoute
import dagger.hilt.android.lifecycle.HiltViewModel
import java.io.File
import java.time.LocalDate
import javax.inject.Inject
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.FlowPreview
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.debounce
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class EventListState(
    val loading: Boolean = true,
    val today: LocalDate,
    /** Önümüzdeki 60 gündeki görünmeler (yıl dönümleri dahil). */
    val upcoming: List<EventOccurrence> = emptyList(),
    /** Bütün olaylar, yıla göre (yeniden eskiye). */
    val byYear: List<Pair<Int, List<LifeEvent>>> = emptyList(),
)

@HiltViewModel
class EventListViewModel @Inject constructor(repository: EventRepository, clock: AppClock) : ViewModel() {
    private val today = clock.today()
    val state: StateFlow<EventListState> = repository.observeAll().map { events ->
        EventListState(
            loading = false,
            today = today,
            upcoming = EventRepository.occurrences(events, today, today.plusDays(60)),
            byYear = events.sortedByDescending { it.date }.groupBy { it.date.year }.toList(),
        )
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), EventListState(today = today))
}

data class EventEditorState(
    val loading: Boolean = true,
    val isNew: Boolean = true,
    val notFound: Boolean = false,
    val title: String = "",
    val description: String = "",
    val date: LocalDate,
    val category: EventCategory = EventCategory.OTHER,
    val customCategoryId: String? = null,
    val recurrence: Recurrence = Recurrence.NONE,
    val coverName: String? = null,
    val cover: File? = null,
    val addingCover: Boolean = false,
    val saving: Boolean = false,
    @StringRes val error: Int? = null,
    val savedId: String? = null,
) {
    val canSave get() = title.isNotBlank() && !saving && !addingCover
}

@HiltViewModel
class EventEditorViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val repository: EventRepository,
    private val mediaStore: MediaFileStore,
    clock: AppClock,
    @ApplicationScope private val appScope: CoroutineScope,
) : ViewModel() {
    private val route = savedStateHandle.toRoute<EventEditorRoute>()
    private var originalCover: String? = null
    private val _state = MutableStateFlow(
        EventEditorState(date = route.dateEpochDay?.let(LocalDate::ofEpochDay) ?: clock.today(), isNew = route.eventId == null),
    )
    val state: StateFlow<EventEditorState> = _state.asStateFlow()
    val categories: StateFlow<List<CustomCategory>> =
        repository.observeCategories().stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())

    init {
        viewModelScope.launch {
            val id = route.eventId
            if (id == null) {
                _state.update { it.copy(loading = false) }
                return@launch
            }
            val e = repository.get(id)
            if (e == null) {
                _state.update { it.copy(loading = false, notFound = true) }
                return@launch
            }
            originalCover = e.cover?.name
            _state.update {
                it.copy(
                    loading = false,
                    title = e.title,
                    description = e.description,
                    date = e.date,
                    category = e.category,
                    customCategoryId = e.customCategory?.id,
                    recurrence = e.recurrence,
                    coverName = e.cover?.name,
                    cover = e.cover,
                )
            }
        }
    }

    fun onTitle(v: String) = _state.update { it.copy(title = v.take(120)) }
    fun onDescription(v: String) = _state.update { it.copy(description = v.take(5_000)) }
    fun onDate(d: LocalDate) = _state.update { it.copy(date = d) }
    fun onCategory(c: EventCategory) = _state.update {
        // Doğum günü genellikle her yıl kutlanır: tekrar önerilir ama kullanıcı kapatabilir.
        it.copy(category = c, customCategoryId = null, recurrence = if (c == EventCategory.BIRTHDAY) Recurrence.YEARLY else it.recurrence)
    }
    fun onCustomCategory(id: String) = _state.update { it.copy(category = EventCategory.CUSTOM, customCategoryId = id) }
    fun onRecurrence(yearly: Boolean) = _state.update { it.copy(recurrence = if (yearly) Recurrence.YEARLY else Recurrence.NONE) }
    fun errorShown() = _state.update { it.copy(error = null) }

    fun addCategory(name: String) {
        if (name.isBlank()) return
        viewModelScope.launch {
            val c = repository.addCategory(name)
            onCustomCategory(c.id)
        }
    }

    fun deleteCategory(id: String) {
        viewModelScope.launch {
            repository.deleteCategory(id)
            if (_state.value.customCategoryId == id) _state.update { it.copy(category = EventCategory.OTHER, customCategoryId = null) }
        }
    }

    fun pickCover(uri: Uri?) {
        if (uri == null) return
        viewModelScope.launch {
            _state.update { it.copy(addingCover = true) }
            try {
                val name = repository.importCover(uri)
                val old = _state.value.coverName
                _state.update { it.copy(coverName = name, cover = mediaStore.fileFor(name)) }
                if (old != null && old != originalCover) repository.discardCover(old)
            } catch (e: Exception) {
                _state.update { it.copy(error = if (e is InsufficientStorageException) R.string.error_storage_full else R.string.editor_photo_failed) }
            } finally {
                _state.update { it.copy(addingCover = false) }
            }
        }
    }

    fun removeCover() {
        val old = _state.value.coverName ?: return
        _state.update { it.copy(coverName = null, cover = null) }
        if (old != originalCover) viewModelScope.launch { repository.discardCover(old) }
    }

    fun save() {
        val s = _state.value
        if (!s.canSave) {
            _state.update { it.copy(error = R.string.event_error_title) }
            return
        }
        viewModelScope.launch {
            _state.update { it.copy(saving = true) }
            try {
                val id = repository.save(
                    route.eventId,
                    EventDraft(s.title, s.description, s.date, s.category, s.customCategoryId, s.recurrence, s.coverName),
                )
                originalCover = s.coverName
                _state.update { it.copy(saving = false, savedId = id) }
            } catch (e: Exception) {
                _state.update { it.copy(saving = false, error = R.string.event_error_save) }
            }
        }
    }

    override fun onCleared() {
        // Kaydedilmeden çıkıldıysa yeni seçilen kapak dosyası silinir.
        val s = _state.value
        val cover = s.coverName
        if (s.savedId == null && cover != null && cover != originalCover) appScope.launch { repository.discardCover(cover) }
    }
}

sealed interface EventDetailState {
    data object Loading : EventDetailState
    data object NotFound : EventDetailState
    data class Loaded(val event: LifeEvent, val linked: List<JournalEntry>, val today: LocalDate) : EventDetailState {
        /** Bugün veya sonrasında bir sonraki yıl dönümü (yalnızca yıllık olaylarda). */
        val nextAnniversary: LocalDate?
            get() = if (event.recurrence != Recurrence.YEARLY) null
            else listOf(today.year, today.year + 1).mapNotNull(event::anniversaryIn).firstOrNull { !it.isBefore(today) }
    }
}

@HiltViewModel
class EventDetailViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val repository: EventRepository,
    journal: JournalRepository,
    clock: AppClock,
) : ViewModel() {
    private val id = savedStateHandle.toRoute<EventDetailRoute>().eventId
    private val _deleted = MutableStateFlow(false)
    val deleted: StateFlow<Boolean> = _deleted.asStateFlow()

    val state: StateFlow<EventDetailState> = combine(
        repository.observe(id),
        repository.observeLinkedEntryIds(id).flatMapLatest { ids -> journal.observeEntriesByIds(ids) },
    ) { e, linked ->
        if (e == null) EventDetailState.NotFound else EventDetailState.Loaded(e, linked, clock.today())
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), EventDetailState.Loading)

    fun unlink(entryId: String) {
        viewModelScope.launch { repository.unlink(id, entryId) }
    }

    fun delete() {
        viewModelScope.launch {
            repository.delete(id)
            _deleted.value = true
        }
    }
}

@OptIn(FlowPreview::class)
@HiltViewModel
class LinkEntriesViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val events: EventRepository,
    journal: JournalRepository,
) : ViewModel() {
    private val eventId = savedStateHandle.toRoute<LinkEntriesRoute>().eventId
    private val _query = MutableStateFlow("")
    val query: StateFlow<String> = _query.asStateFlow()

    val entries: Flow<PagingData<JournalEntry>> = _query.debounce(250)
        .flatMapLatest { q -> journal.pagedEntries(EntryFilter(query = q)) }
        .cachedIn(viewModelScope)

    val linkedIds: StateFlow<Set<String>> = events.observeLinkedEntryIds(eventId).map { it.toSet() }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptySet())

    fun onQuery(q: String) {
        _query.value = q.take(100)
    }

    fun toggle(entryId: String) {
        viewModelScope.launch {
            if (entryId in linkedIds.value) events.unlink(eventId, entryId) else events.link(eventId, entryId)
        }
    }
}
