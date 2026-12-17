package com.magiclumos.bugunneoldu

import android.content.Intent
import android.os.Bundle
import android.view.WindowManager
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.ui.Modifier
import androidx.core.content.ContextCompat
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.lifecycleScope
import com.magiclumos.bugunneoldu.core.designsystem.BugunNeOlduTheme
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import com.magiclumos.bugunneoldu.reminder.ReminderNotifications
import com.magiclumos.bugunneoldu.security.AppLockManager
import com.magiclumos.bugunneoldu.ui.lock.LockScreen
import com.magiclumos.bugunneoldu.capsule.CapsuleNotifications
import com.magiclumos.bugunneoldu.ui.navigation.AppRoot
import com.magiclumos.bugunneoldu.ui.navigation.LaunchTarget
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor
import dagger.hilt.android.AndroidEntryPoint
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

/** BiometricPrompt FragmentActivity gerektirir; Compose içeriği yine setContent ile çizilir. */
@AndroidEntryPoint
class MainActivity : FragmentActivity() {

    @Inject lateinit var lockManager: AppLockManager
    @Inject lateinit var settings: SettingsRepository
    @Inject lateinit var journal: JournalRepository
    @Inject lateinit var premium: com.magiclumos.bugunneoldu.data.billing.PremiumManager

    /** Bildirimden açılışta gidilecek ekran. */
    private val launchTarget = MutableStateFlow<LaunchTarget?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        val splash = installSplashScreen()
        super.onCreate(savedInstanceState)
        lockManager.start()
        splash.setKeepOnScreenCondition { !lockManager.ready.value }
        enableEdgeToEdge()
        handleIntent(intent)
        // Giriş yapılmışsa sunucu yetkisini tazele, onaylanmamış satın almaları yeniden doğrulat (bulut yoksa hiçbir şey yapmaz).
        lifecycleScope.launch { runCatching { premium.syncOnStart() } }

        val biometricEnabled = settings.settings.map { it.appLockEnabled && it.biometricEnabled }
            .stateIn(lifecycleScope, SharingStarted.Eagerly, false)

        // Kilit açıkken son uygulamalar ekranında içerik önizlemesi ve ekran görüntüsü engellenir.
        lifecycleScope.launch {
            settings.settings.map { it.appLockEnabled }.collect { enabled ->
                if (enabled) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
        }

        val theme = kotlinx.coroutines.flow.combine(settings.settings, premium.premiumActive) { st, active ->
            com.magiclumos.bugunneoldu.core.designsystem.AppTheme.effective(st.themeKey, active)
        }.stateIn(lifecycleScope, SharingStarted.Eagerly, com.magiclumos.bugunneoldu.core.designsystem.AppTheme.CLASSIC)

        setContent {
            val appTheme by theme.collectAsStateWithLifecycle()
            BugunNeOlduTheme(appTheme) {
                val ready by lockManager.ready.collectAsStateWithLifecycle()
                val locked by lockManager.locked.collectAsStateWithLifecycle()
                val useBiometric by biometricEnabled.collectAsStateWithLifecycle()
                val target by launchTarget.collectAsStateWithLifecycle()
                val stateHolder = rememberSaveableStateHolder()
                Box(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background)) {
                    when {
                        !ready -> Unit
                        locked -> LockScreen(
                            onUnlockPin = lockManager::unlockWithPin,
                            onBiometric = if (useBiometric && biometricAvailable()) ::showBiometricPrompt else null,
                            onForgotPinWipe = {
                                journal.deleteAll()
                                lockManager.resetAfterDataWipe()
                            },
                            initialLockout = lockManager::currentLockout,
                            autoStartBiometric = useBiometric,
                        )
                        else -> CompositionLocalProvider(LocalLockSuppressor provides lockManager::suppressNextLock) {
                            // Kilitlenip açıldığında gezinme durumu (açık ekranlar) korunur.
                            stateHolder.SaveableStateProvider("app") {
                                AppRoot(launchTarget = target, onLaunchTargetHandled = { launchTarget.value = null })
                            }
                        }
                    }
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        if (intent?.getBooleanExtra(ReminderNotifications.EXTRA_OPEN_NEW_ENTRY, false) == true) {
            launchTarget.value = LaunchTarget.NEW_ENTRY
            intent.removeExtra(ReminderNotifications.EXTRA_OPEN_NEW_ENTRY)
        }
        if (intent?.getBooleanExtra(CapsuleNotifications.EXTRA_OPEN_CAPSULES, false) == true) {
            launchTarget.value = LaunchTarget.CAPSULES
            intent.removeExtra(CapsuleNotifications.EXTRA_OPEN_CAPSULES)
        }
    }

    private fun biometricAvailable(): Boolean =
        BiometricManager.from(this).canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) ==
            BiometricManager.BIOMETRIC_SUCCESS

    private fun showBiometricPrompt() {
        val prompt = BiometricPrompt(
            this,
            ContextCompat.getMainExecutor(this),
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                    lockManager.unlockWithBiometric()
                }
            },
        )
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle(getString(R.string.lock_biometric_title))
            .setSubtitle(getString(R.string.app_name))
            .setNegativeButtonText(getString(R.string.lock_use_pin))
            .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_WEAK)
            .build()
        prompt.authenticate(info)
    }
}
