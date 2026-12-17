package com.magiclumos.bugunneoldu.security

import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import com.magiclumos.bugunneoldu.core.di.ApplicationScope
import com.magiclumos.bugunneoldu.core.di.IoDispatcher
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

sealed interface UnlockResult {
    data object Success : UnlockResult
    data class Wrong(val remainingBeforeLockout: Int) : UnlockResult
    data class LockedOut(val untilMillis: Long) : UnlockResult
}

/**
 * Uygulama kilidinin durumu. Kilitliyken MainActivity günlük içeriğini hiç oluşturmaz (yalnızca kilit ekranı çizilir);
 * bu nedenle kilit görsel bir örtü değil, gerçek erişim kontrolüdür.
 *
 * Uygulama arka plana geçtiğinde ([onStop]) kilitlenir. Fotoğraf seçici, dosya seçici gibi uygulamanın kendi başlattığı
 * sistem ekranlarından dönüşte kullanıcıyı yeniden kilitlememek için [suppressNextLock] kullanılır (en fazla 5 dk).
 */
@Singleton
class AppLockManager @Inject constructor(
    private val settings: SettingsRepository,
    private val hasher: PinHasher,
    private val clock: AppClock,
    @ApplicationScope private val scope: CoroutineScope,
    @IoDispatcher private val io: CoroutineDispatcher,
) : DefaultLifecycleObserver {

    private val _locked = MutableStateFlow(true)
    val locked: StateFlow<Boolean> = _locked.asStateFlow()

    private val _ready = MutableStateFlow(false)
    /** Ayarlar okunana kadar false: içerik kilit durumu bilinmeden gösterilmez. */
    val ready: StateFlow<Boolean> = _ready.asStateFlow()

    @Volatile private var suppressUntil = 0L
    @Volatile private var lockEnabled = false

    private val started = java.util.concurrent.atomic.AtomicBoolean(false)

    /** Uygulama ve aktivite açılışında çağrılır; yalnızca ilk çağrı etkilidir. Ana iş parçacığında çağrılmalı. */
    fun start() {
        if (!started.compareAndSet(false, true)) return
        androidx.lifecycle.ProcessLifecycleOwner.get().lifecycle.addObserver(this)
        scope.launch {
            settings.settings.collect { s ->
                val wasEnabled = lockEnabled
                lockEnabled = s.appLockEnabled
                if (!_ready.value) {
                    _locked.value = s.appLockEnabled
                    _ready.value = true
                } else if (!s.appLockEnabled) {
                    _locked.value = false
                } else if (!wasEnabled) {
                    // Kilit yeni açıldı: kullanıcı zaten içeride, hemen kilitleme.
                    _locked.value = false
                }
            }
        }
    }

    /** Sistem seçicileri gibi uygulamanın kendi başlattığı geçişlerden önce çağrılır. */
    fun suppressNextLock() {
        suppressUntil = clock.nowMillis() + 5 * 60 * 1000L
    }

    override fun onStop(owner: LifecycleOwner) {
        if (!lockEnabled) return
        if (clock.nowMillis() < suppressUntil) return
        _locked.value = true
    }

    override fun onStart(owner: LifecycleOwner) {
        suppressUntil = 0L
    }

    suspend fun unlockWithPin(pin: String): UnlockResult = withContext(io) {
        val (failed, lockoutUntil) = settings.failedAttempts()
        val now = clock.nowMillis()
        if (lockoutUntil > now) return@withContext UnlockResult.LockedOut(lockoutUntil)
        val stored = settings.storedPin()
        if (stored == null) {
            // PIN kaydı yoksa kilit tutarsızdır; kilidi kapat (veri zaten cihazda ve kullanıcının).
            settings.disableLock()
            _locked.value = false
            return@withContext UnlockResult.Success
        }
        val ok = hasher.verify(pin.toCharArray(), stored)
        if (ok) {
            settings.setFailedAttempts(0, 0L)
            _locked.value = false
            UnlockResult.Success
        } else {
            val count = failed + 1
            if (count % MAX_ATTEMPTS == 0) {
                // Her 5 hatalı denemede bekleme süresi katlanır: 30 sn, 60 sn, 120 sn ... en fazla 30 dk.
                val step = count / MAX_ATTEMPTS
                val wait = (30_000L shl (step - 1).coerceAtMost(6)).coerceAtMost(30 * 60_000L)
                settings.setFailedAttempts(count, now + wait)
                UnlockResult.LockedOut(now + wait)
            } else {
                settings.setFailedAttempts(count, 0L)
                UnlockResult.Wrong(MAX_ATTEMPTS - count % MAX_ATTEMPTS)
            }
        }
    }

    /** BiometricPrompt başarıyla sonuçlandığında çağrılır. */
    fun unlockWithBiometric() {
        scope.launch { settings.setFailedAttempts(0, 0L) }
        _locked.value = false
    }

    suspend fun currentLockout(): Long = settings.failedAttempts().second

    suspend fun enable(pin: String) = withContext(io) {
        require(PinHasher.isValidPin(pin))
        settings.enableLock(hasher.hash(pin.toCharArray()))
        lockEnabled = true
        _locked.value = false
    }

    suspend fun verifyPin(pin: String): Boolean = withContext(io) {
        val stored = settings.storedPin() ?: return@withContext false
        hasher.verify(pin.toCharArray(), stored)
    }

    suspend fun disable() {
        settings.disableLock()
        lockEnabled = false
        _locked.value = false
    }

    /** "PIN'imi unuttum" → tüm veriler silindikten sonra kilit kaldırılır. */
    suspend fun resetAfterDataWipe() {
        settings.disableLock()
        _locked.value = false
    }

    companion object {
        const val MAX_ATTEMPTS = 5
    }
}
