package com.magiclumos.bugunneoldu.ui.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import com.magiclumos.bugunneoldu.data.settings.UserSettings
import com.magiclumos.bugunneoldu.reminder.ReminderScheduler
import com.magiclumos.bugunneoldu.security.AppLockManager
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

@HiltViewModel
class ProfileViewModel @Inject constructor(
    private val settings: SettingsRepository,
    private val scheduler: ReminderScheduler,
    private val lock: AppLockManager,
) : ViewModel() {

    val state: StateFlow<UserSettings?> = settings.settings
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)

    fun setReminderEnabled(enabled: Boolean) {
        val s = state.value ?: return
        viewModelScope.launch {
            settings.setReminder(enabled, s.reminderHour, s.reminderMinute)
            if (enabled) scheduler.schedule(s.reminderHour, s.reminderMinute) else scheduler.cancel()
        }
    }

    fun setReminderTime(hour: Int, minute: Int) {
        val s = state.value ?: return
        viewModelScope.launch {
            settings.setReminder(s.reminderEnabled, hour, minute)
            if (s.reminderEnabled) scheduler.schedule(hour, minute)
        }
    }

    fun setBiometric(enabled: Boolean) {
        viewModelScope.launch { settings.setBiometricEnabled(enabled) }
    }

    /** Kilidi kapatmak için mevcut PIN doğrulanır. */
    suspend fun disableLock(pin: String): Boolean {
        if (!lock.verifyPin(pin)) return false
        lock.disable()
        return true
    }
}
