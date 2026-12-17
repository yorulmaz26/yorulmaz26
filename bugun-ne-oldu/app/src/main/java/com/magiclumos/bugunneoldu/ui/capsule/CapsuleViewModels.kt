package com.magiclumos.bugunneoldu.ui.capsule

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
import com.magiclumos.bugunneoldu.data.repo.CapsuleRepository
import com.magiclumos.bugunneoldu.data.repo.CapsuleValidationException
import com.magiclumos.bugunneoldu.domain.TimeCapsule
import com.magiclumos.bugunneoldu.ui.navigation.CapsuleDetailRoute
import dagger.hilt.android.lifecycle.HiltViewModel
import java.io.File
import java.time.LocalDate
import javax.inject.Inject
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class CapsuleListState(
    val loading: Boolean = true,
    val today: LocalDate,
    val sealed: List<TimeCapsule> = emptyList(),
    val opened: List<TimeCapsule> = emptyList(),
)

@HiltViewModel
class CapsuleListViewModel @Inject constructor(
    repository: CapsuleRepository,
    clock: AppClock,
) : ViewModel() {
    private val today = clock.today()
    val state: StateFlow<CapsuleListState> = repository.observeAll(today).map { all ->
        CapsuleListState(
            loading = false,
            today = today,
            sealed = all.filter { !it.isOpen }.sortedBy { it.openDate },
            opened = all.filter { it.isOpen }.sortedByDescending { it.openDate },
        )
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), CapsuleListState(today = today))
}

data class NewCapsuleState(
    val title: String = "",
    val message: String = "",
    val photo: File? = null,
    val photoName: String? = null,
    val addingPhoto: Boolean = false,
    val openDate: LocalDate,
    val today: LocalDate,
    val saving: Boolean = false,
    @StringRes val error: Int? = null,
    val savedId: String? = null,
) {
    val canSave: Boolean get() = title.isNotBlank() && message.isNotBlank() && openDate.isAfter(today) && !saving && !addingPhoto
}

@HiltViewModel
class NewCapsuleViewModel @Inject constructor(
    private val repository: CapsuleRepository,
    private val mediaStore: com.magiclumos.bugunneoldu.data.media.MediaFileStore,
    clock: AppClock,
    @ApplicationScope private val appScope: CoroutineScope,
) : ViewModel() {
    private val _state = MutableStateFlow(
        NewCapsuleState(openDate = clock.today().plusYears(1), today = clock.today()),
    )
    val state: StateFlow<NewCapsuleState> = _state.asStateFlow()

    fun onTitle(v: String) = _state.update { it.copy(title = v.take(120), error = null) }
    fun onMessage(v: String) = _state.update { it.copy(message = v.take(20_000), error = null) }
    fun onOpenDate(d: LocalDate) = _state.update {
        it.copy(openDate = d, error = if (TimeCapsule.isValidOpenDate(d, it.today)) null else R.string.capsule_error_date)
    }
    fun errorShown() = _state.update { it.copy(error = null) }

    fun pickPhoto(uri: Uri?) {
        if (uri == null) return
        viewModelScope.launch {
            _state.update { it.copy(addingPhoto = true) }
            try {
                val name = repository.importPhoto(uri)
                val old = _state.value.photoName
                _state.update { it.copy(photoName = name, photo = mediaStore.fileFor(name)) }
                old?.let { repository.discardPhoto(it) }
            } catch (e: Exception) {
                _state.update { it.copy(error = if (e is InsufficientStorageException) R.string.error_storage_full else R.string.editor_photo_failed) }
            } finally {
                _state.update { it.copy(addingPhoto = false) }
            }
        }
    }

    fun removePhoto() {
        val name = _state.value.photoName ?: return
        _state.update { it.copy(photoName = null, photo = null) }
        viewModelScope.launch { repository.discardPhoto(name) }
    }

    fun seal() {
        val s = _state.value
        if (!s.canSave) {
            _state.update { it.copy(error = if (!s.openDate.isAfter(s.today)) R.string.capsule_error_date else R.string.capsule_error_empty) }
            return
        }
        viewModelScope.launch {
            _state.update { it.copy(saving = true) }
            try {
                val id = repository.create(s.title, s.message, s.photoName, s.openDate)
                _state.update { it.copy(savedId = id, saving = false) }
            } catch (e: CapsuleValidationException) {
                _state.update {
                    it.copy(
                        saving = false,
                        error = if (e.reason == CapsuleValidationException.Reason.DATE_NOT_IN_FUTURE) R.string.capsule_error_date
                        else R.string.capsule_error_empty,
                    )
                }
            } catch (e: Exception) {
                _state.update { it.copy(saving = false, error = R.string.capsule_error_save) }
            }
        }
    }

    override fun onCleared() {
        // Vazgeçildiyse önceden kopyalanan fotoğraf silinir.
        val s = _state.value
        if (s.savedId == null) s.photoName?.let { name -> appScope.launch { repository.discardPhoto(name) } }
    }
}

sealed interface CapsuleDetailState {
    data object Loading : CapsuleDetailState
    data object NotFound : CapsuleDetailState
    data class Loaded(val capsule: TimeCapsule, val today: LocalDate) : CapsuleDetailState
}

@HiltViewModel
class CapsuleDetailViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val repository: CapsuleRepository,
    clock: AppClock,
) : ViewModel() {
    private val id = savedStateHandle.toRoute<CapsuleDetailRoute>().capsuleId
    private val today = clock.today()
    private val _message = MutableStateFlow<Int?>(null)
    val message: StateFlow<Int?> = _message.asStateFlow()
    private val _deleted = MutableStateFlow(false)
    val deleted: StateFlow<Boolean> = _deleted.asStateFlow()

    val state: StateFlow<CapsuleDetailState> = repository.observe(id, today).map { c ->
        if (c == null) CapsuleDetailState.NotFound else CapsuleDetailState.Loaded(c, today)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), CapsuleDetailState.Loading)

    init {
        viewModelScope.launch { repository.markOpened(id) }
    }

    fun changeOpenDate(date: LocalDate) {
        viewModelScope.launch {
            try {
                repository.changeOpenDate(id, date)
                _message.value = R.string.capsule_date_changed
            } catch (e: CapsuleValidationException) {
                _message.value = R.string.capsule_error_date
            }
        }
    }

    fun delete() {
        viewModelScope.launch {
            repository.delete(id)
            _deleted.value = true
        }
    }

    fun messageShown() {
        _message.value = null
    }
}
