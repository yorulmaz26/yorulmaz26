package com.magiclumos.kararver.data.settings

import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

enum class ThemeMode { SYSTEM, LIGHT, DARK }

data class AppSettings(
    val themeMode: ThemeMode = ThemeMode.SYSTEM,
    val haptics: Boolean = true,
    val sound: Boolean = false,
    val reduceMotion: Boolean = false,
    val onboardingDone: Boolean = false,
)

class SettingsRepository(private val store: DataStore<Preferences>) {

    private object Keys {
        val theme = stringPreferencesKey("theme_mode")
        val haptics = booleanPreferencesKey("haptics")
        val sound = booleanPreferencesKey("sound")
        val reduceMotion = booleanPreferencesKey("reduce_motion")
        val onboardingDone = booleanPreferencesKey("onboarding_done")
    }

    val settings: Flow<AppSettings> = store.data.map { p ->
        AppSettings(
            themeMode = p[Keys.theme]?.let { runCatching { ThemeMode.valueOf(it) }.getOrNull() } ?: ThemeMode.SYSTEM,
            haptics = p[Keys.haptics] ?: true,
            sound = p[Keys.sound] ?: false,
            reduceMotion = p[Keys.reduceMotion] ?: false,
            onboardingDone = p[Keys.onboardingDone] ?: false,
        )
    }

    suspend fun setTheme(mode: ThemeMode) = store.edit { it[Keys.theme] = mode.name }
    suspend fun setHaptics(on: Boolean) = store.edit { it[Keys.haptics] = on }
    suspend fun setSound(on: Boolean) = store.edit { it[Keys.sound] = on }
    suspend fun setReduceMotion(on: Boolean) = store.edit { it[Keys.reduceMotion] = on }
    suspend fun setOnboardingDone(done: Boolean) = store.edit { it[Keys.onboardingDone] = done }

    /** Tüm ayarları varsayılana döndürür. Tanıtım tekrar gösterilmesin diye onboarding işareti korunur. */
    suspend fun reset() = store.edit { p ->
        val onb = p[Keys.onboardingDone]
        p.clear()
        if (onb != null) p[Keys.onboardingDone] = onb
    }
}
