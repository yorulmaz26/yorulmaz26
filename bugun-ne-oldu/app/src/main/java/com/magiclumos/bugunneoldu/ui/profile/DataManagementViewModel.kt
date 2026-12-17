package com.magiclumos.bugunneoldu.ui.profile

import android.net.Uri
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.data.backup.BackupFormatException
import com.magiclumos.bugunneoldu.data.backup.BackupManager
import com.magiclumos.bugunneoldu.data.backup.ImportMode
import com.magiclumos.bugunneoldu.data.backup.ImportPreview
import com.magiclumos.bugunneoldu.data.media.InsufficientStorageException
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

sealed interface DataMessage {
    data class Res(val res: Int, val args: List<Any> = emptyList()) : DataMessage
}

data class DataUiState(
    val busy: Boolean = false,
    val progress: Float? = null,
    val entryCount: Int = 0,
    val preview: ImportPreview? = null,
    val message: DataMessage? = null,
)

@HiltViewModel
class DataManagementViewModel @Inject constructor(
    private val backup: BackupManager,
    private val repository: JournalRepository,
    private val cloud: com.magiclumos.bugunneoldu.data.cloud.CloudSyncManager,
    private val telemetry: com.magiclumos.bugunneoldu.data.telemetry.Telemetry,
    @ApplicationScope private val appScope: CoroutineScope,
) : ViewModel() {
    private val _state = MutableStateFlow(DataUiState())
    val state: StateFlow<DataUiState> = _state.asStateFlow()

    init {
        viewModelScope.launch { repository.observeEntryCount().collect { c -> _state.update { it.copy(entryCount = c) } } }
    }

    fun export(target: Uri) {
        _state.update { it.copy(busy = true, progress = 0f) }
        viewModelScope.launch {
            try {
                val n = backup.export(target) { p -> _state.update { it.copy(progress = p) } }
                telemetry.event(com.magiclumos.bugunneoldu.data.telemetry.TelemetryEvent.BackupExported)
                show(DataMessage.Res(R.string.data_export_done, listOf(n)))
            } catch (e: InsufficientStorageException) {
                show(DataMessage.Res(R.string.error_storage_full))
            } catch (e: Exception) {
                show(DataMessage.Res(R.string.data_export_failed))
            } finally {
                _state.update { it.copy(busy = false, progress = null) }
            }
        }
    }

    fun pickedImport(source: Uri) {
        _state.update { it.copy(busy = true) }
        viewModelScope.launch {
            try {
                val preview = backup.prepareImport(source)
                _state.update { it.copy(preview = preview) }
            } catch (e: BackupFormatException) {
                show(
                    DataMessage.Res(
                        when (e.reason) {
                            BackupFormatException.Reason.NOT_A_BACKUP -> R.string.backup_err_not_backup
                            BackupFormatException.Reason.NEWER_VERSION -> R.string.backup_err_newer
                            BackupFormatException.Reason.NO_SPACE -> R.string.backup_err_no_space
                            BackupFormatException.Reason.CORRUPT -> R.string.backup_err_corrupt
                        },
                    ),
                )
            } catch (e: Exception) {
                show(DataMessage.Res(R.string.data_import_failed))
            } finally {
                _state.update { it.copy(busy = false) }
            }
        }
    }

    fun confirmImport(mode: ImportMode) {
        val preview = _state.value.preview ?: return
        _state.update { it.copy(preview = null, busy = true) }
        // Ekran kapansa bile içe aktarma yarıda kesilmesin.
        appScope.launch {
            try {
                val r = backup.import(preview, mode)
                show(DataMessage.Res(R.string.data_import_done, listOf(r.imported, r.skipped)))
            } catch (e: InsufficientStorageException) {
                show(DataMessage.Res(R.string.error_storage_full))
            } catch (e: Exception) {
                show(DataMessage.Res(R.string.data_import_failed))
            } finally {
                _state.update { it.copy(busy = false) }
            }
        }
    }

    fun cancelImport() {
        _state.value.preview?.let(backup::discard)
        _state.update { it.copy(preview = null) }
    }

    fun deleteAll() {
        _state.update { it.copy(busy = true) }
        appScope.launch {
            try {
                repository.deleteAll()
                // Bulut açıksa kapatılır: buluttaki yedek silinmez ama silinen veriler geri de inmez.
                cloud.disableAfterLocalWipe()
                show(DataMessage.Res(R.string.data_delete_done))
            } finally {
                _state.update { it.copy(busy = false) }
            }
        }
    }

    fun messageShown() = _state.update { it.copy(message = null) }

    private fun show(m: DataMessage) = _state.update { it.copy(message = m) }

    override fun onCleared() {
        _state.value.preview?.let(backup::discard)
    }
}
