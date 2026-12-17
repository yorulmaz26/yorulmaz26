package com.magiclumos.bugunneoldu.ui.editor

import android.net.Uri
import androidx.annotation.StringRes
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.navigation.toRoute
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.media.InsufficientStorageException
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.domain.Photo
import com.magiclumos.bugunneoldu.ui.navigation.EditorRoute
import dagger.hilt.android.lifecycle.HiltViewModel
import java.time.LocalDate
import javax.inject.Inject
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.FlowPreview
import kotlinx.coroutines.channels.BufferOverflow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.debounce
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

sealed interface SaveStatus {
    data object Idle : SaveStatus
    data object Pending : SaveStatus
    data object Saving : SaveStatus
    data class Saved(val atMillis: Long) : SaveStatus
    data object Failed : SaveStatus
}

data class EditorUiState(
    val loading: Boolean = true,
    val notFound: Boolean = false,
    val entryId: String? = null,
    /** Ekran yeni kayıt için mi açıldı (taslak dahil)? Başlık ve "Kaydet" davranışı buna göre. */
    val isNew: Boolean = true,
    val isDraft: Boolean = true,
    val date: LocalDate,
    val title: String = "",
    val content: String = "",
    val highlight: String = "",
    val mood: Mood? = null,
    val photos: List<Photo> = emptyList(),
    val addingPhotos: Boolean = false,
    val saveStatus: SaveStatus = SaveStatus.Idle,
    @StringRes val message: Int? = null,
    /** Kaydet'e basıldı ve kayıt tamamlandı: ekran bu kimlikle kapanır. */
    val savedEntryId: String? = null,
) {
    val hasMeaningfulContent: Boolean
        get() = title.isNotBlank() || content.isNotBlank() || highlight.isNotBlank() || photos.isNotEmpty()

    fun toDraft() = EntryDraft(title = title, content = content, highlight = highlight, entryDate = date, mood = mood)
}

/**
 * Editör: yazarken ~0,8 sn duraksamada otomatik kaydeder (taslak). Bütün yazma işlemleri tek bir [Mutex]
 * ile sıraya alınır; böylece hızlı yazma, fotoğraf ekleme ve "Kaydet" aynı anda çalışıp çift kayıt oluşturamaz.
 * Ekran kapanırken bekleyen değişiklik uygulama kapsamında (ekrandan bağımsız) yazılır.
 */
@OptIn(FlowPreview::class)
@HiltViewModel
class EditorViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val repository: JournalRepository,
    private val clock: AppClock,
    @ApplicationScope private val appScope: CoroutineScope,
) : ViewModel() {

    private val route = savedStateHandle.toRoute<EditorRoute>()
    private val mutex = Mutex()
    private var dirty = false
    private val autosave = MutableSharedFlow<Unit>(extraBufferCapacity = 1, onBufferOverflow = BufferOverflow.DROP_OLDEST)

    private val handle = savedStateHandle

    // Süreç sonlanıp geri gelindiğinde aynı taslak üzerinden devam edilir.
    private var persistedId: String? = savedStateHandle.get<String>(KEY_ID) ?: route.entryId
        set(value) {
            field = value
            handle[KEY_ID] = value
        }

    private val _state = MutableStateFlow(
        EditorUiState(
            date = route.dateEpochDay?.let(LocalDate::ofEpochDay) ?: clock.today(),
            isNew = route.entryId == null,
        ),
    )
    val state: StateFlow<EditorUiState> = _state.asStateFlow()

    init {
        viewModelScope.launch {
            val id = persistedId
            if (id != null) {
                val e = repository.getEntry(id)
                if (e == null) {
                    _state.update { it.copy(loading = false, notFound = route.entryId != null, entryId = null) }
                    persistedId = null
                } else {
                    _state.update {
                        it.copy(
                            loading = false,
                            entryId = e.id,
                            isNew = route.entryId == null || e.isDraft,
                            isDraft = e.isDraft,
                            date = e.entryDate,
                            title = e.title,
                            content = e.content,
                            highlight = e.highlight,
                            mood = e.mood,
                            photos = e.photos,
                            saveStatus = SaveStatus.Saved(e.updatedAt),
                        )
                    }
                }
            } else {
                _state.update { it.copy(loading = false) }
            }
        }
        viewModelScope.launch {
            autosave.debounce(800).collect { persist() }
        }
    }

    fun onTitleChange(v: String) = edit { it.copy(title = v.take(MAX_TITLE)) }
    fun onContentChange(v: String) = edit { it.copy(content = v.take(MAX_CONTENT)) }
    fun onHighlightChange(v: String) = edit { it.copy(highlight = v.take(MAX_HIGHLIGHT)) }
    fun onMoodSelected(m: Mood) = edit { it.copy(mood = if (it.mood == m) null else m) }
    fun onDateChange(d: LocalDate) = edit { it.copy(date = if (d.isAfter(clock.today())) clock.today() else d) }
    fun messageShown() = _state.update { it.copy(message = null) }

    private fun edit(block: (EditorUiState) -> EditorUiState) {
        _state.update { block(it).copy(saveStatus = SaveStatus.Pending) }
        dirty = true
        autosave.tryEmit(Unit)
    }

    fun addPhotos(uris: List<Uri>) {
        if (uris.isEmpty()) return
        viewModelScope.launch {
            _state.update { it.copy(addingPhotos = true) }
            try {
                val id = mutex.withLock { ensureEntry() }
                val result = repository.addPhotos(id, uris)
                refreshPhotos(id)
                if (result.failed > 0) {
                    _state.update {
                        it.copy(
                            message = if (result.error is InsufficientStorageException) R.string.error_storage_full
                            else R.string.editor_photo_failed,
                        )
                    }
                }
            } catch (e: Exception) {
                _state.update { it.copy(message = R.string.editor_photo_failed) }
            } finally {
                _state.update { it.copy(addingPhotos = false) }
            }
        }
    }

    fun removePhoto(photo: Photo) {
        viewModelScope.launch {
            mutex.withLock { repository.removePhoto(photo.id) }
            persistedId?.let { refreshPhotos(it) }
        }
    }

    fun movePhoto(photo: Photo, delta: Int) {
        val list = _state.value.photos.toMutableList()
        val from = list.indexOfFirst { it.id == photo.id }
        val to = from + delta
        if (from < 0 || to !in list.indices) return
        list.add(to, list.removeAt(from))
        _state.update { it.copy(photos = list) }
        val id = persistedId ?: return
        viewModelScope.launch { mutex.withLock { repository.reorderPhotos(id, list.map { it.id }) } }
    }

    /** "Kaydet": içerik yoksa uyarır; varsa kaydı taslaktan çıkarır ve ekranı kapatır. */
    fun save() {
        viewModelScope.launch {
            val s = _state.value
            if (!s.hasMeaningfulContent) {
                _state.update { it.copy(message = R.string.editor_empty_error) }
                return@launch
            }
            _state.update { it.copy(saveStatus = SaveStatus.Saving) }
            try {
                val id = mutex.withLock {
                    val current = _state.value
                    val existing = persistedId
                    if (existing == null) {
                        repository.createEntry(current.toDraft(), isDraft = false).also { persistedId = it }
                    } else {
                        repository.updateEntry(existing, current.toDraft(), isDraft = false)
                        existing
                    }.also { dirty = false }
                }
                _state.update { it.copy(saveStatus = SaveStatus.Saved(clock.nowMillis()), savedEntryId = id, isDraft = false) }
            } catch (e: Exception) {
                _state.update { it.copy(saveStatus = SaveStatus.Failed, message = R.string.editor_save_failed) }
            }
        }
    }

    /** Uygulama arka plana geçerken çağrılır: bekleyen değişikliği hemen yazar. */
    fun flushNow() {
        viewModelScope.launch { persist() }
    }

    override fun onCleared() {
        // Ekran kapandı: son değişiklikleri yaz; içi tamamen boşaltılmış taslağı sil.
        appScope.launch {
            persist()
            mutex.withLock {
                val s = _state.value
                val id = persistedId
                if (id != null && s.isDraft && !s.hasMeaningfulContent && s.savedEntryId == null) {
                    repository.deleteEntry(id)
                }
            }
        }
    }

    private suspend fun persist() {
        mutex.withLock {
            if (!dirty) return
            val s = _state.value
            // Boş içerik kaydedilmez: yeni kayıtta satır oluşturulmaz; mevcut kayıtta son anlamlı hâli korunur.
            if (!s.hasMeaningfulContent) {
                dirty = false
                _state.update { it.copy(saveStatus = SaveStatus.Idle) }
                return
            }
            _state.update { it.copy(saveStatus = SaveStatus.Saving) }
            try {
                val id = persistedId
                if (id == null) {
                    persistedId = repository.createEntry(s.toDraft(), isDraft = true)
                    _state.update { it.copy(entryId = persistedId, isDraft = true) }
                } else {
                    repository.updateEntry(id, s.toDraft())
                }
                // Yazma sürerken kullanıcı yazmaya devam ettiyse bir tur daha kaydedilir.
                dirty = _state.value.toDraft() != s.toDraft()
                _state.update { it.copy(saveStatus = if (dirty) SaveStatus.Pending else SaveStatus.Saved(clock.nowMillis())) }
                if (dirty) autosave.tryEmit(Unit)
            } catch (e: Exception) {
                _state.update { it.copy(saveStatus = SaveStatus.Failed) }
            }
        }
    }

    /** Fotoğraf eklemek için kayıt satırı gerekir; yoksa taslak olarak oluşturulur. Mutex içinde çağrılır. */
    private suspend fun ensureEntry(): String {
        persistedId?.let { return it }
        val id = repository.createEntry(_state.value.toDraft(), isDraft = true)
        persistedId = id
        dirty = false
        _state.update { it.copy(entryId = id, isDraft = true) }
        return id
    }

    private suspend fun refreshPhotos(id: String) {
        val e = repository.getEntry(id) ?: return
        _state.update { it.copy(photos = e.photos) }
    }

    companion object {
        private const val KEY_ID = "editor_entry_id"
        const val MAX_TITLE = 120
        const val MAX_HIGHLIGHT = 280
        const val MAX_CONTENT = 50_000
    }
}
