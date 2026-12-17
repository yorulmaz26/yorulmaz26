package com.magiclumos.bugunneoldu.ui.profile

import android.Manifest
import android.content.Intent
import android.os.Build
import android.provider.Settings
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.biometric.BiometricManager
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.selection.toggleable
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material.icons.outlined.Cloud
import androidx.compose.material.icons.outlined.WorkspacePremium
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.Palette
import androidx.compose.material.icons.outlined.Fingerprint
import androidx.compose.material.icons.outlined.Info
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material.icons.outlined.PictureAsPdf
import androidx.compose.material.icons.outlined.Notifications
import androidx.compose.material.icons.outlined.Schedule
import androidx.compose.material.icons.outlined.Shield
import androidx.compose.material.icons.outlined.Storage
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TimePicker
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.rememberTimePickerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.clickable
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.BuildConfig
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.reminder.ReminderNotifications
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor
import java.time.LocalTime
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ProfileScreen(
    onOpenLockSetup: () -> Unit,
    onOpenData: () -> Unit,
    onOpenPrivacy: () -> Unit,
    onOpenAbout: () -> Unit,
    onOpenStats: () -> Unit,
    onOpenBook: () -> Unit,
    onOpenCloud: () -> Unit = {},
    onOpenPremium: () -> Unit = {},
    onOpenAi: () -> Unit = {},
    onOpenTheme: () -> Unit = {},
    viewModel: ProfileViewModel = hiltViewModel(),
) {
    val settings by viewModel.state.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current
    val scope = rememberCoroutineScope()
    var canNotify by remember { mutableStateOf(ReminderNotifications.canPost(context)) }
    var showTimePicker by rememberSaveable { mutableStateOf(false) }
    var showDisableLock by rememberSaveable { mutableStateOf(false) }
    var permissionDenied by rememberSaveable { mutableStateOf(false) }
    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) { canNotify = ReminderNotifications.canPost(context) }

    val biometricAvailable = remember {
        BiometricManager.from(context).canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) ==
            BiometricManager.BIOMETRIC_SUCCESS
    }

    val permissionLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        canNotify = ReminderNotifications.canPost(context)
        if (granted) viewModel.setReminderEnabled(true) else permissionDenied = true
    }

    fun openNotificationSettings() {
        suppressLock()
        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
        runCatching { context.startActivity(intent) }
    }

    Scaffold(
        contentWindowInsets = WindowInsets(0),
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.nav_profile)) },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
    ) { padding ->
        val s = settings
        if (s == null) {
            LoadingBox(Modifier.padding(padding))
            return@Scaffold
        }
        LazyColumn(
            Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item {
                Text(
                    stringResource(R.string.profile_local_note),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            item { SectionTitle(stringResource(R.string.profile_section_reminder)) }
            item {
                AppCard(contentPadding = 0.dp) {
                    SwitchRow(
                        icon = Icons.Outlined.Notifications,
                        title = stringResource(R.string.profile_reminder),
                        subtitle = stringResource(R.string.profile_reminder_desc),
                        checked = s.reminderEnabled,
                        onCheckedChange = { enabled ->
                            if (enabled && !ReminderNotifications.canPost(context)) {
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                    permissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
                                } else {
                                    permissionDenied = true
                                }
                            } else {
                                viewModel.setReminderEnabled(enabled)
                            }
                        },
                    )
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(
                        icon = Icons.Outlined.Schedule,
                        title = stringResource(R.string.profile_reminder_time),
                        subtitle = DateFormats.time(LocalTime.of(s.reminderHour, s.reminderMinute)),
                        onClick = { showTimePicker = true },
                    )
                    if (s.reminderEnabled && !canNotify) {
                        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                        NavRow(
                            icon = Icons.Outlined.Notifications,
                            title = stringResource(R.string.profile_notifications_off),
                            subtitle = stringResource(R.string.profile_notifications_off_desc),
                            onClick = ::openNotificationSettings,
                        )
                    }
                }
            }
            item {
                Text(
                    stringResource(R.string.profile_reminder_timing_note),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            item { SectionTitle(stringResource(R.string.profile_section_security)) }
            item {
                AppCard(contentPadding = 0.dp) {
                    SwitchRow(
                        icon = Icons.Outlined.Lock,
                        title = stringResource(R.string.profile_app_lock),
                        subtitle = stringResource(R.string.profile_app_lock_desc),
                        checked = s.appLockEnabled,
                        onCheckedChange = { enabled -> if (enabled) onOpenLockSetup() else showDisableLock = true },
                    )
                    if (s.appLockEnabled && biometricAvailable) {
                        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                        SwitchRow(
                            icon = Icons.Outlined.Fingerprint,
                            title = stringResource(R.string.profile_biometric),
                            subtitle = stringResource(R.string.profile_biometric_desc),
                            checked = s.biometricEnabled,
                            onCheckedChange = viewModel::setBiometric,
                        )
                    }
                }
            }
            item { SectionTitle(stringResource(R.string.profile_section_cloud)) }
            item {
                AppCard(contentPadding = 0.dp) {
                    NavRow(Icons.Outlined.Cloud, stringResource(R.string.cloud_title), stringResource(R.string.profile_cloud_desc), onOpenCloud)
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(Icons.Outlined.WorkspacePremium, stringResource(R.string.premium_title), stringResource(R.string.profile_premium_desc), onOpenPremium)
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(Icons.Outlined.AutoAwesome, stringResource(R.string.ai_title), stringResource(R.string.profile_ai_desc), onOpenAi)
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(Icons.Outlined.Palette, stringResource(R.string.theme_title), stringResource(R.string.profile_theme_desc), onOpenTheme)
                }
            }
            item { SectionTitle(stringResource(R.string.profile_section_data)) }
            item {
                AppCard(contentPadding = 0.dp) {
                    NavRow(Icons.Outlined.BarChart, stringResource(R.string.stats_title), stringResource(R.string.profile_stats_desc), onOpenStats)
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(Icons.Outlined.PictureAsPdf, stringResource(R.string.book_title), stringResource(R.string.profile_book_desc), onOpenBook)
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(Icons.Outlined.Storage, stringResource(R.string.data_title), stringResource(R.string.profile_data_desc), onOpenData)
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(Icons.Outlined.Shield, stringResource(R.string.privacy_title), stringResource(R.string.profile_privacy_desc), onOpenPrivacy)
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    NavRow(
                        Icons.Outlined.Info,
                        stringResource(R.string.about_title),
                        stringResource(R.string.profile_version, BuildConfig.VERSION_NAME),
                        onOpenAbout,
                    )
                }
            }
            item {
                Text(
                    stringResource(R.string.brand_footer),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.fillMaxWidth().padding(top = Spacing.lg),
                    textAlign = androidx.compose.ui.text.style.TextAlign.Center,
                )
            }
        }
    }

    if (showTimePicker) {
        val s = settings
        val timeState = rememberTimePickerState(s?.reminderHour ?: 21, s?.reminderMinute ?: 0, is24Hour = true)
        AlertDialog(
            onDismissRequest = { showTimePicker = false },
            title = { Text(stringResource(R.string.profile_reminder_time)) },
            text = { TimePicker(state = timeState) },
            confirmButton = {
                TextButton(onClick = {
                    viewModel.setReminderTime(timeState.hour, timeState.minute)
                    showTimePicker = false
                }) { Text(stringResource(R.string.action_ok)) }
            },
            dismissButton = { TextButton(onClick = { showTimePicker = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }

    if (permissionDenied) {
        AlertDialog(
            onDismissRequest = { permissionDenied = false },
            title = { Text(stringResource(R.string.profile_permission_denied_title)) },
            text = { Text(stringResource(R.string.profile_permission_denied_message)) },
            confirmButton = {
                TextButton(onClick = { permissionDenied = false; openNotificationSettings() }) {
                    Text(stringResource(R.string.action_open_settings))
                }
            },
            dismissButton = { TextButton(onClick = { permissionDenied = false }) { Text(stringResource(R.string.action_not_now)) } },
        )
    }

    if (showDisableLock) {
        var pin by remember { mutableStateOf("") }
        var error by remember { mutableStateOf(false) }
        AlertDialog(
            onDismissRequest = { showDisableLock = false },
            title = { Text(stringResource(R.string.lock_disable_title)) },
            text = {
                Column {
                    Text(stringResource(R.string.lock_disable_message))
                    OutlinedTextField(
                        value = pin,
                        onValueChange = { v -> pin = v.filter(Char::isDigit).take(6); error = false },
                        label = { Text(stringResource(R.string.lock_pin_label)) },
                        isError = error,
                        supportingText = if (error) {
                            { Text(stringResource(R.string.lock_wrong_pin_simple)) }
                        } else null,
                        visualTransformation = PasswordVisualTransformation(),
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.NumberPassword),
                        singleLine = true,
                        modifier = Modifier.padding(top = Spacing.md),
                    )
                }
            },
            confirmButton = {
                TextButton(onClick = {
                    scope.launch {
                        if (viewModel.disableLock(pin)) showDisableLock = false else error = true
                    }
                }) { Text(stringResource(R.string.lock_disable_confirm)) }
            },
            dismissButton = { TextButton(onClick = { showDisableLock = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
fun SwitchRow(
    icon: ImageVector,
    title: String,
    subtitle: String?,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
) {
    Row(
        Modifier
            .fillMaxWidth()
            .heightIn(min = 64.dp)
            .toggleable(value = checked, role = Role.Switch, onValueChange = onCheckedChange)
            .padding(horizontal = Spacing.lg, vertical = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
        Column(Modifier.weight(1f).padding(horizontal = Spacing.md)) {
            Text(title, style = MaterialTheme.typography.titleSmall)
            subtitle?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant) }
        }
        Switch(checked = checked, onCheckedChange = null)
    }
}

@Composable
fun NavRow(icon: ImageVector, title: String, subtitle: String?, onClick: () -> Unit) {
    Row(
        Modifier
            .fillMaxWidth()
            .heightIn(min = 64.dp)
            .clickable(role = Role.Button, onClick = onClick)
            .padding(horizontal = Spacing.lg, vertical = Spacing.md),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
        Column(Modifier.weight(1f).padding(horizontal = Spacing.md)) {
            Text(title, style = MaterialTheme.typography.titleSmall)
            subtitle?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant) }
        }
        Icon(Icons.AutoMirrored.Outlined.KeyboardArrowRight, contentDescription = null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
