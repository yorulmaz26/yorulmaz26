package com.magiclumos.kararver.ui.settings

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.data.settings.AppSettings
import com.magiclumos.kararver.data.settings.SettingsRepository
import com.magiclumos.kararver.data.settings.ThemeMode
import com.magiclumos.kararver.data.settings.WheelPalette
import com.magiclumos.kararver.data.repo.TemplateRepository
import com.magiclumos.kararver.reminders.ReviewReminders
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

class SettingsViewModel(
    private val settingsRepo: SettingsRepository,
    private val decisions: DecisionRepository,
    private val templates: TemplateRepository,
    private val reminders: ReviewReminders,
) : ViewModel() {
    val settings: StateFlow<AppSettings> = settingsRepo.settings
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), AppSettings(onboardingDone = true))

    fun setTheme(m: ThemeMode) = viewModelScope.launch { settingsRepo.setTheme(m) }
    fun setHaptics(v: Boolean) = viewModelScope.launch { settingsRepo.setHaptics(v) }
    fun setSound(v: Boolean) = viewModelScope.launch { settingsRepo.setSound(v) }
    fun setWheelPalette(p: WheelPalette) = viewModelScope.launch { settingsRepo.setWheelPalette(p) }
    fun setReduceMotion(v: Boolean) = viewModelScope.launch { settingsRepo.setReduceMotion(v) }

    /** Yerel veritabanındaki tüm kararları ve ayarları gerçekten siler. */
    fun deleteAll(onDone: () -> Unit) = viewModelScope.launch {
        reminders.cancelAll()
        decisions.deleteAll()
        templates.deleteAll()
        settingsRepo.reset()
        onDone()
    }
}
