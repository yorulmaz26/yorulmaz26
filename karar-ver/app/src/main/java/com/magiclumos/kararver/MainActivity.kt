package com.magiclumos.kararver

import com.magiclumos.kararver.cloud.Features
import com.magiclumos.kararver.data.settings.WheelPalette
import com.magiclumos.kararver.ui.cloud.CloudUiState
import com.magiclumos.kararver.ui.cloud.LocalCloud
import android.content.Intent
import android.os.Bundle
import androidx.compose.runtime.mutableStateOf
import com.magiclumos.kararver.reminders.ReviewNotifications
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.data.settings.AppSettings
import com.magiclumos.kararver.ui.components.LocalAppSettings
import com.magiclumos.kararver.ui.navigation.AppNavigation
import com.magiclumos.kararver.ui.theme.KararVerTheme
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    /** Bildirimden açılan karar (hatırlatma). */
    private val openDecision = mutableStateOf<Long?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) openDecision.value = intent.decisionId()
        setContent {
            KararVerRoot(appContainer, openDecision.value) { openDecision.value = null }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.decisionId()?.let { openDecision.value = it }
    }

    private fun Intent.decisionId(): Long? =
        getLongExtra(ReviewNotifications.EXTRA_DECISION_ID, -1L).takeIf { it > 0 }
}

@Composable
fun KararVerRoot(container: AppContainer, openDecisionId: Long? = null, onOpenHandled: () -> Unit = {}) {
    val settings: AppSettings? by container.settings.settings.collectAsStateWithLifecycle(initialValue = null)
    val scope = rememberCoroutineScope()
    val cloudState by container.cloud.prefs.state.collectAsStateWithLifecycle(initialValue = com.magiclumos.kararver.cloud.CloudState())
    val cloudUi = CloudUiState(container.cloud.enabled, cloudState)
    val s = settings
    KararVerTheme(themeMode = s?.themeMode ?: com.magiclumos.kararver.data.settings.ThemeMode.SYSTEM) {
        if (s == null) {
            // Ayarlar DataStore'dan okunana kadar (ms düzeyinde) boş arka plan.
            Box(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background))
        } else {
            // Premium palet yetkisi bittiyse (ör. abonelik sona erdi) klasik palete dönülür; tercih silinmez.
            val effective = if (s.wheelPalette.premium && !cloudUi.has(Features.EXTRA_THEMES)) s.copy(wheelPalette = WheelPalette.CLASSIC) else s
            CompositionLocalProvider(LocalAppSettings provides effective, LocalCloud provides cloudUi) {
                AppNavigation(
                    container = container,
                    startOnboarding = !s.onboardingDone,
                    onOnboardingDone = { scope.launch { container.settings.setOnboardingDone(true) } },
                    openDecisionId = openDecisionId.takeIf { s.onboardingDone },
                    onOpenDecisionHandled = onOpenHandled,
                )
            }
        }
    }
}
