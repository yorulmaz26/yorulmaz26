package com.magiclumos.bugunneoldu.ui.profile

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.selection.toggleable
import androidx.compose.runtime.getValue
import androidx.compose.ui.semantics.Role
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import androidx.lifecycle.viewModelScope
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBack
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.magiclumos.bugunneoldu.BuildConfig
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun InfoScaffold(title: String, onBack: () -> Unit, content: @Composable () -> Unit) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(title) },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = stringResource(R.string.action_back))
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
    ) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(horizontal = Spacing.screen, vertical = Spacing.md),
        ) { content() }
    }
}

@Composable
private fun Section(title: String, body: String) {
    Text(title, style = MaterialTheme.typography.titleMedium, modifier = Modifier.semantics { heading() })
    VSpace(Spacing.xs)
    Text(body, style = MaterialTheme.typography.bodyMedium)
    VSpace(Spacing.lg)
}

@dagger.hilt.android.lifecycle.HiltViewModel
class PrivacyViewModel @javax.inject.Inject constructor(
    private val telemetry: com.magiclumos.bugunneoldu.data.telemetry.Telemetry,
    prefs: com.magiclumos.bugunneoldu.data.cloud.CloudPrefs,
    services: com.magiclumos.bugunneoldu.data.cloud.CloudServices,
) : androidx.lifecycle.ViewModel() {
    val available = services.configured
    val prefs = prefs.state.stateIn(
        viewModelScope, kotlinx.coroutines.flow.SharingStarted.WhileSubscribed(5_000),
        com.magiclumos.bugunneoldu.data.cloud.CloudPrefsState(),
    )

    fun set(analytics: Boolean, crash: Boolean) {
        viewModelScope.launch { telemetry.setPreferences(analytics, crash) }
    }
}

@Composable
fun PrivacyScreen(onBack: () -> Unit, viewModel: PrivacyViewModel = androidx.hilt.navigation.compose.hiltViewModel()) {
    val prefs by viewModel.prefs.collectAsStateWithLifecycle()
    InfoScaffold(stringResource(R.string.privacy_title), onBack) {
        Section(stringResource(R.string.privacy_h1), stringResource(R.string.privacy_p1))
        Section(stringResource(R.string.privacy_h2), stringResource(R.string.privacy_p2))
        Section(stringResource(R.string.privacy_h3), stringResource(R.string.privacy_p3))
        Section(stringResource(R.string.privacy_h4), stringResource(R.string.privacy_p4))
        Section(stringResource(R.string.privacy_h5), stringResource(R.string.privacy_p5))
        Section(stringResource(R.string.privacy_h7), stringResource(R.string.privacy_p7))
        Section(stringResource(R.string.privacy_h8), stringResource(R.string.privacy_p8))
        Section(stringResource(R.string.privacy_h9), stringResource(R.string.privacy_p9))
        Section(stringResource(R.string.privacy_h6), stringResource(R.string.privacy_p6))

        Text(stringResource(R.string.privacy_telemetry_title), style = MaterialTheme.typography.titleMedium, modifier = Modifier.semantics { heading() })
        VSpace(Spacing.xs)
        if (!viewModel.available) {
            Text(stringResource(R.string.privacy_telemetry_unavailable), style = MaterialTheme.typography.bodyMedium)
        } else {
            ToggleRow(R.string.privacy_analytics, R.string.privacy_analytics_desc, prefs.analyticsEnabled) {
                viewModel.set(it, prefs.crashReportsEnabled)
            }
            ToggleRow(R.string.privacy_crash, R.string.privacy_crash_desc, prefs.crashReportsEnabled) {
                viewModel.set(prefs.analyticsEnabled, it)
            }
        }
        VSpace(Spacing.lg)
        Text(
            stringResource(R.string.privacy_legal_note),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
}

@Composable
private fun ToggleRow(title: Int, desc: Int, checked: Boolean, onChange: (Boolean) -> Unit) {
    androidx.compose.foundation.layout.Row(
        Modifier.fillMaxWidth()
            .toggleable(value = checked, role = Role.Switch, onValueChange = onChange)
            .padding(vertical = Spacing.sm),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            Text(stringResource(title), style = MaterialTheme.typography.bodyLarge)
            Text(stringResource(desc), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        androidx.compose.material3.Switch(checked = checked, onCheckedChange = null)
    }
}

@Composable
fun AboutScreen(onBack: () -> Unit) {
    InfoScaffold(stringResource(R.string.about_title), onBack) {
        Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
            Image(painterResource(R.drawable.ic_app_logo), contentDescription = null, modifier = Modifier.size(96.dp))
            VSpace(Spacing.md)
            Text(stringResource(R.string.app_name), style = MaterialTheme.typography.headlineSmall)
            Text(
                stringResource(R.string.app_slogan),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
            VSpace(Spacing.sm)
            Text(
                stringResource(R.string.about_version, BuildConfig.VERSION_NAME, BuildConfig.VERSION_CODE),
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            VSpace(Spacing.xl)
        }
        Section(stringResource(R.string.about_h1), stringResource(R.string.about_p1))
        Section(stringResource(R.string.about_h2), stringResource(R.string.about_p2))
        Section(stringResource(R.string.about_h3), stringResource(R.string.about_p3))
    }
}
