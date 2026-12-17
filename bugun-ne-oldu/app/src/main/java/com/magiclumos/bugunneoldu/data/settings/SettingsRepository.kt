package com.magiclumos.bugunneoldu.data.settings

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map

data class UserSettings(
    val reminderEnabled: Boolean = false,
    val reminderHour: Int = 21,
    val reminderMinute: Int = 0,
    val appLockEnabled: Boolean = false,
    val biometricEnabled: Boolean = false,
    /** Seçilen tema anahtarı (bkz. AppTheme). Premium tema seçimi Premium bitse de saklanır; yalnızca uygulanmaz. */
    val themeKey: String = "classic",
)

/** Kilit için saklanan PIN türevi. PIN'in kendisi hiçbir yerde saklanmaz. */
data class StoredPin(val salt: String, val hash: String, val iterations: Int)

private val Context.settingsStore: DataStore<Preferences> by preferencesDataStore(name = "settings")

@Singleton
class SettingsRepository @Inject constructor(@ApplicationContext context: Context) {
    private val store = context.settingsStore

    private object Keys {
        val reminderEnabled = booleanPreferencesKey("reminder_enabled")
        val reminderHour = intPreferencesKey("reminder_hour")
        val reminderMinute = intPreferencesKey("reminder_minute")
        val appLockEnabled = booleanPreferencesKey("app_lock_enabled")
        val biometricEnabled = booleanPreferencesKey("biometric_enabled")
        val pinSalt = stringPreferencesKey("pin_salt")
        val pinHash = stringPreferencesKey("pin_hash")
        val pinIterations = intPreferencesKey("pin_iterations")
        val failedAttempts = intPreferencesKey("lock_failed_attempts")
        val lockoutUntil = longPreferencesKey("lock_lockout_until")
        val theme = stringPreferencesKey("theme")
    }

    val settings: Flow<UserSettings> = store.data.map { p ->
        UserSettings(
            reminderEnabled = p[Keys.reminderEnabled] ?: false,
            reminderHour = p[Keys.reminderHour] ?: 21,
            reminderMinute = p[Keys.reminderMinute] ?: 0,
            appLockEnabled = p[Keys.appLockEnabled] ?: false,
            biometricEnabled = p[Keys.biometricEnabled] ?: false,
            themeKey = p[Keys.theme] ?: "classic",
        )
    }

    suspend fun current(): UserSettings = settings.first()

    suspend fun setTheme(key: String) {
        store.edit { it[Keys.theme] = key }
    }

    suspend fun setReminder(enabled: Boolean, hour: Int, minute: Int) {
        store.edit {
            it[Keys.reminderEnabled] = enabled
            it[Keys.reminderHour] = hour
            it[Keys.reminderMinute] = minute
        }
    }

    suspend fun setBiometricEnabled(enabled: Boolean) {
        store.edit { it[Keys.biometricEnabled] = enabled }
    }

    /** Kilidi PIN türeviyle birlikte tek işlemde açar (yarım kalmış "kilit açık ama PIN yok" durumu oluşmaz). */
    suspend fun enableLock(pin: StoredPin) {
        store.edit {
            it[Keys.pinSalt] = pin.salt
            it[Keys.pinHash] = pin.hash
            it[Keys.pinIterations] = pin.iterations
            it[Keys.appLockEnabled] = true
            it[Keys.failedAttempts] = 0
            it[Keys.lockoutUntil] = 0L
        }
    }

    suspend fun disableLock() {
        store.edit {
            it.remove(Keys.pinSalt)
            it.remove(Keys.pinHash)
            it.remove(Keys.pinIterations)
            it[Keys.appLockEnabled] = false
            it[Keys.biometricEnabled] = false
            it[Keys.failedAttempts] = 0
            it[Keys.lockoutUntil] = 0L
        }
    }

    suspend fun storedPin(): StoredPin? {
        val p = store.data.first()
        val salt = p[Keys.pinSalt] ?: return null
        val hash = p[Keys.pinHash] ?: return null
        return StoredPin(salt, hash, p[Keys.pinIterations] ?: return null)
    }

    suspend fun failedAttempts(): Pair<Int, Long> {
        val p = store.data.first()
        return (p[Keys.failedAttempts] ?: 0) to (p[Keys.lockoutUntil] ?: 0L)
    }

    suspend fun setFailedAttempts(count: Int, lockoutUntil: Long) {
        store.edit {
            it[Keys.failedAttempts] = count
            it[Keys.lockoutUntil] = lockoutUntil
        }
    }
}
