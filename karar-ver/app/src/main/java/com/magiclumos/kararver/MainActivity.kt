package com.magiclumos.kararver

import android.os.Bundle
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
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        setContent { KararVerRoot(appContainer) }
    }
}

@Composable
fun KararVerRoot(container: AppContainer) {
    val settings: AppSettings? by container.settings.settings.collectAsStateWithLifecycle(initialValue = null)
    val scope = rememberCoroutineScope()
    val s = settings
    KararVerTheme(themeMode = s?.themeMode ?: com.magiclumos.kararver.data.settings.ThemeMode.SYSTEM) {
        if (s == null) {
            // Ayarlar DataStore'dan okunana kadar (ms düzeyinde) boş arka plan.
            Box(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background))
        } else {
            CompositionLocalProvider(LocalAppSettings provides s) {
                AppNavigation(
                    container = container,
                    startOnboarding = !s.onboardingDone,
                    onOnboardingDone = { scope.launch { container.settings.setOnboardingDone(true) } },
                )
            }
        }
    }
}
