package com.magiclumos.kararver.ui.settings

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.BuildConfig
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.settings.ThemeMode
import com.magiclumos.kararver.data.settings.WheelPalette
import com.magiclumos.kararver.ui.theme.wheelColors
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.SectionHeader
import kotlinx.coroutines.launch

@Composable
fun SettingsScreen(viewModel: SettingsViewModel, onBack: () -> Unit, onShowOnboarding: () -> Unit) {
    val s by viewModel.settings.collectAsStateWithLifecycle()
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    val snackbar = remember { SnackbarHostState() }
    val scope = rememberCoroutineScope()
    val context = LocalContext.current

    Scaffold(
        topBar = { AppTopBar(stringResource(R.string.set_title), onBack = onBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp)
                .testTag("settings_list"),
        ) {
            SectionHeader(stringResource(R.string.set_appearance))
            Text(stringResource(R.string.set_theme), style = MaterialTheme.typography.bodyLarge)
            Column(Modifier.selectableGroup()) {
                listOf(
                    ThemeMode.SYSTEM to R.string.set_theme_system,
                    ThemeMode.LIGHT to R.string.set_theme_light,
                    ThemeMode.DARK to R.string.set_theme_dark,
                ).forEach { (mode, label) ->
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .heightIn(min = 48.dp)
                            .selectable(selected = s.themeMode == mode, role = Role.RadioButton, onClick = { viewModel.setTheme(mode) }),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        RadioButton(selected = s.themeMode == mode, onClick = null)
                        Text(stringResource(label), modifier = Modifier.padding(start = 12.dp))
                    }
                }
            }
            Text(stringResource(R.string.set_wheel_palette), style = MaterialTheme.typography.bodyLarge, modifier = Modifier.padding(top = 8.dp))
            Column(Modifier.selectableGroup()) {
                WheelPalette.entries.forEach { p ->
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .heightIn(min = 48.dp)
                            .selectable(selected = s.wheelPalette == p, role = Role.RadioButton, onClick = { viewModel.setWheelPalette(p) })
                            .testTag("palette_${p.name}"),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        RadioButton(selected = s.wheelPalette == p, onClick = null)
                        Text(stringResource(paletteName(p)), modifier = Modifier.padding(start = 12.dp).weight(1f))
                        wheelColors(p).take(4).forEach { (bg, _) ->
                            Box(Modifier.padding(start = 2.dp).size(16.dp).background(bg, CircleShape))
                        }
                    }
                }
            }
            SectionHeader(stringResource(R.string.set_feedback))
            ToggleRow(R.string.set_haptics, R.string.set_haptics_desc, s.haptics, viewModel::setHaptics, "set_haptics")
            ToggleRow(R.string.set_sound, R.string.set_sound_desc, s.sound, viewModel::setSound, "set_sound")
            ToggleRow(R.string.set_reduce_motion, R.string.set_reduce_motion_desc, s.reduceMotion, viewModel::setReduceMotion, "set_reduce_motion")

            SectionHeader(stringResource(R.string.set_data))
            OutlinedButton(
                onClick = { confirmDelete = true },
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("set_delete_all"),
            ) { Text(stringResource(R.string.set_delete_all), color = MaterialTheme.colorScheme.error) }
            Text(stringResource(R.string.set_delete_all_desc), style = MaterialTheme.typography.bodySmall, modifier = Modifier.padding(top = 4.dp))

            SectionHeader(stringResource(R.string.set_privacy))
            Text(stringResource(R.string.set_privacy_body), style = MaterialTheme.typography.bodyMedium)
            SectionHeader(stringResource(R.string.set_about))
            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(stringResource(R.string.app_name) + " · " + stringResource(R.string.publisher), style = MaterialTheme.typography.bodyMedium)
                Text(stringResource(R.string.set_version, BuildConfig.VERSION_NAME), style = MaterialTheme.typography.bodySmall)
                Text(stringResource(R.string.set_disclaimer), style = MaterialTheme.typography.bodySmall)
                TextButton(onClick = onShowOnboarding) { Text(stringResource(R.string.set_show_onboarding)) }
            }
        }
    }

    if (confirmDelete) {
        ConfirmDialog(
            title = stringResource(R.string.set_delete_all_title),
            body = stringResource(R.string.set_delete_all_body),
            confirmLabel = stringResource(R.string.set_delete_all_confirm),
            destructive = true,
            onConfirm = {
                confirmDelete = false
                viewModel.deleteAll { scope.launch { snackbar.showSnackbar(context.getString(R.string.set_deleted_all)) } }
            },
            onDismiss = { confirmDelete = false },
        )
    }
}

@Composable
private fun ToggleRow(title: Int, desc: Int, checked: Boolean, onChange: (Boolean) -> Unit, tag: String) {
    Row(
        Modifier
            .fillMaxWidth()
            .heightIn(min = 56.dp)
            .toggleable(value = checked, role = Role.Switch, onValueChange = onChange)
            .testTag(tag),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            Text(stringResource(title), style = MaterialTheme.typography.bodyLarge)
            Text(stringResource(desc), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        Switch(checked = checked, onCheckedChange = null)
    }
}

fun paletteName(p: WheelPalette): Int = when (p) {
    WheelPalette.CLASSIC -> R.string.palette_classic
    WheelPalette.OCEAN -> R.string.palette_ocean
    WheelPalette.SUNSET -> R.string.palette_sunset
    WheelPalette.HIGH_CONTRAST -> R.string.palette_high_contrast
}
