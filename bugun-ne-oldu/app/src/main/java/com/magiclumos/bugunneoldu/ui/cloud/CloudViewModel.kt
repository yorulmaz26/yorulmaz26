package com.magiclumos.bugunneoldu.ui.cloud

import android.app.Activity
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.data.cloud.CloudException
import com.magiclumos.bugunneoldu.data.cloud.CloudStatus
import com.magiclumos.bugunneoldu.data.cloud.CloudSyncManager
import com.magiclumos.bugunneoldu.data.db.SyncConflictEntity
import com.magiclumos.bugunneoldu.data.sync.ConflictChoice
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

@HiltViewModel
class CloudViewModel @Inject constructor(
    private val manager: CloudSyncManager,
    private val telemetry: com.magiclumos.bugunneoldu.data.telemetry.Telemetry,
) : ViewModel() {
    val status: StateFlow<CloudStatus?> = manager.status.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)
    val conflicts: StateFlow<List<SyncConflictEntity>> =
        manager.conflicts.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())

    private val _busy = MutableStateFlow(false)
    val busy: StateFlow<Boolean> = _busy.asStateFlow()

    /** Gösterilecek tek seferlik mesaj (string kaynak kimliği). */
    private val _message = MutableStateFlow<Int?>(null)
    val message: StateFlow<Int?> = _message.asStateFlow()
    fun messageShown() { _message.value = null }

    init {
        viewModelScope.launch { runCatching { manager.refreshAccount() } }
    }

    private fun run(success: Int?, block: suspend () -> Unit) {
        if (_busy.value) return
        _busy.value = true
        viewModelScope.launch {
            try {
                block()
                success?.let { _message.value = it }
            } catch (e: CloudException) {
                _message.value = messageFor(e.kind)
            } catch (e: Exception) {
                _message.value = R.string.cloud_error_unknown
            } finally {
                _busy.value = false
            }
        }
    }

    fun enable(activity: Activity) = run(R.string.cloud_enabled_message) { manager.enable(activity); telemetry.event(com.magiclumos.bugunneoldu.data.telemetry.TelemetryEvent.CloudEnabled); manager.syncNow() }
    fun syncNow() = run(null) { manager.syncNow() }
    fun signOut() = run(R.string.cloud_signed_out_message) { manager.signOut() }
    fun deleteAccount(activity: Activity) = run(R.string.cloud_deleted_message) { manager.deleteAccount(activity) }
    fun resolve(c: SyncConflictEntity, choice: ConflictChoice) = run(null) { manager.resolve(c.entityType, c.entityId, choice) }

    companion object {
        fun messageFor(kind: CloudException.Kind): Int? = when (kind) {
            CloudException.Kind.CANCELLED -> null
            CloudException.Kind.NOT_CONFIGURED -> R.string.cloud_not_configured_title
            CloudException.Kind.NETWORK, CloudException.Kind.UNAVAILABLE, CloudException.Kind.TIMEOUT -> R.string.cloud_error_network
            CloudException.Kind.RECENT_LOGIN -> R.string.cloud_error_recent_login
            CloudException.Kind.QUOTA -> R.string.cloud_error_quota
            else -> R.string.cloud_error_unknown
        }
    }
}
