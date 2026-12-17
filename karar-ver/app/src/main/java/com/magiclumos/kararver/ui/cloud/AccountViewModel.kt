package com.magiclumos.kararver.ui.cloud

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.cloud.AccountRepository
import com.magiclumos.kararver.cloud.CloudContainer
import com.magiclumos.kararver.cloud.CloudState
import com.magiclumos.kararver.cloud.Features
import com.magiclumos.kararver.cloud.GoogleSignInResult
import com.magiclumos.kararver.sync.SyncOutcome
import com.magiclumos.kararver.sync.SyncWorker
import com.magiclumos.kararver.ui.components.UiText
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class AccountUi(val busy: Boolean = false, val syncing: Boolean = false, val message: UiText? = null)

class AccountViewModel(
    private val cloud: CloudContainer,
    /** WorkManager planlaması (testlerde boş). */
    private val scheduleAutoSync: (Boolean) -> Unit = {},
) : ViewModel() {
    val cloudState: StateFlow<CloudState> = cloud.prefs.state.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), CloudState())
    private val _ui = MutableStateFlow(AccountUi())
    val ui: StateFlow<AccountUi> = _ui.asStateFlow()
    val enabled get() = cloud.enabled
    val googleWebClientId get() = cloud.googleWebClientId

    private val policyVersion get() = cloudState.value.config?.policyVersion ?: DEFAULT_POLICY

    fun onSignInResult(r: GoogleSignInResult) = when (r) {
        is GoogleSignInResult.Token -> run { signIn(r.idToken); Unit }
        GoogleSignInResult.Canceled -> message(UiText(R.string.account_sign_in_canceled))
        GoogleSignInResult.NoAccount -> message(UiText(R.string.account_sign_in_no_account))
        is GoogleSignInResult.Failed -> message(UiText(R.string.account_sign_in_failed))
    }

    fun signIn(idToken: String) = work { cloud.account.signInWithGoogle(idToken) }

    fun setCloudSync(enabled: Boolean) = work {
        cloud.account.setCloudSyncConsent(enabled, policyVersion)
        updateAutoSync()
        if (enabled) syncNow()
    }

    fun setAi(enabled: Boolean) = work { cloud.account.setAiConsent(enabled, policyVersion) }

    fun syncNow() {
        if (_ui.value.syncing) return
        _ui.update { it.copy(syncing = true) }
        viewModelScope.launch {
            val msg = when (val r = cloud.sync.syncNow()) {
                is SyncOutcome.Done -> {
                    cloud.telemetry.track("sync_completed", mapOf("result" to if (r.conflicts > 0) "conflict" else "success"))
                    if (r.conflicts > 0) UiText.plural(R.plurals.cloud_conflicts, r.conflicts, listOf(r.conflicts)) else UiText(R.string.cloud_sync_done)
                }
                is SyncOutcome.Failed -> {
                    cloud.telemetry.track("sync_completed", mapOf("result" to "error"))
                    UiText(R.string.cloud_sync_failed, listOf(r.code))
                }
                SyncOutcome.Skipped -> null
            }
            _ui.update { it.copy(syncing = false, message = msg ?: it.message) }
        }
    }

    fun signOut() = work {
        cloud.account.signOut()
        scheduleAutoSync(false)
    }

    fun deleteAccount() = work {
        cloud.account.deleteAccount()
        scheduleAutoSync(false)
        message(UiText(R.string.account_deleted))
    }

    /** Sunucu verisini JSON olarak verir; UI kullanıcının seçtiği dosyaya yazar (SAF). */
    fun export(write: (String) -> Unit) = work {
        write(cloud.account.exportServerData())
        message(UiText(R.string.account_export_done))
    }

    fun messageShown() = _ui.update { it.copy(message = null) }

    private fun updateAutoSync() {
        val s = cloudState.value
        scheduleAutoSync(s.cloudSyncConsent && AccountRepository.hasFeature(s, Features.ADVANCED_SYNC, cloud.clock()))
    }

    private fun message(t: UiText) = _ui.update { it.copy(message = t) }

    private fun work(block: suspend () -> Unit) {
        _ui.update { it.copy(busy = true) }
        viewModelScope.launch {
            try {
                block()
            } catch (e: Exception) {
                message(e.toUiText())
            } finally {
                _ui.update { it.copy(busy = false) }
            }
        }
    }

    companion object {
        const val DEFAULT_POLICY = "2026-12"
        fun scheduler(context: android.content.Context): (Boolean) -> Unit = { SyncWorker.schedule(context, it) }
    }
}
