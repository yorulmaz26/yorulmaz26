package com.magiclumos.bugunneoldu.ui.cloud

import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import android.text.format.Formatter
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.selection.toggleable
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.CloudDone
import androidx.compose.material.icons.outlined.CloudOff
import androidx.compose.material.icons.outlined.ErrorOutline
import androidx.compose.material.icons.outlined.MergeType
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.data.cloud.CloudStatus
import com.magiclumos.bugunneoldu.data.sync.SyncEngine
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor
import com.magiclumos.bugunneoldu.ui.profile.NavRow
import java.time.Instant
import java.time.ZoneId

fun Context.findActivity(): Activity? {
    var c: Context? = this
    while (c is ContextWrapper) {
        if (c is Activity) return c
        c = c.baseContext
    }
    return null
}

@Composable
fun CloudScreen(onBack: () -> Unit, onOpenConflicts: () -> Unit, viewModel: CloudViewModel = hiltViewModel()) {
    val status by viewModel.status.collectAsStateWithLifecycle()
    val busy by viewModel.busy.collectAsStateWithLifecycle()
    val message by viewModel.message.collectAsStateWithLifecycle()
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current
    val text = message?.let { stringResource(it) }
    LaunchedEffect(text) {
        if (text != null) { snackbar.showSnackbar(text); viewModel.messageShown() }
    }
    var confirmSignOut by rememberSaveable { mutableStateOf(false) }
    var confirmDelete by rememberSaveable { mutableStateOf(false) }

    Scaffold(
        topBar = { BackTopBar(stringResource(R.string.cloud_title), onBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        val s = status
        if (s == null) { LoadingBox(Modifier.padding(padding)); return@Scaffold }
        LazyColumn(
            Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            when {
                !s.configured -> item { NotConfiguredCard() }
                !s.enabled -> item {
                    ConsentCard(busy = busy) {
                        val activity = context.findActivity() ?: return@ConsentCard
                        suppressLock()
                        viewModel.enable(activity)
                    }
                }
                else -> {
                    item { StatusCard(s, busy, viewModel::syncNow) }
                    if (s.conflicts > 0) item {
                        AppCard(contentPadding = 0.dp) {
                            NavRow(
                                Icons.Outlined.MergeType,
                                stringResource(R.string.cloud_conflicts_title),
                                androidx.compose.ui.res.pluralStringResource(R.plurals.cloud_conflicts_count, s.conflicts, s.conflicts),
                                onOpenConflicts,
                            )
                        }
                    }
                    item { SectionTitle(stringResource(R.string.cloud_section_account)) }
                    item {
                        AppCard {
                            Text(s.user?.email ?: s.user?.displayName.orEmpty(), style = MaterialTheme.typography.titleSmall)
                            Text(
                                stringResource(if (s.entitlement.premium) R.string.cloud_plan_premium else R.string.cloud_plan_free),
                                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                            s.usage?.let { u ->
                                Text(
                                    stringResource(
                                        R.string.cloud_usage,
                                        Formatter.formatShortFileSize(context, u.storageBytes),
                                        Formatter.formatShortFileSize(context, s.entitlement.quotaBytes),
                                    ),
                                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                                )
                            }
                            Row(Modifier.padding(top = Spacing.md), horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                                OutlinedButton(onClick = { confirmSignOut = true }, enabled = !busy) { Text(stringResource(R.string.cloud_sign_out)) }
                                TextButton(onClick = { confirmDelete = true }, enabled = !busy) {
                                    Text(stringResource(R.string.cloud_delete_account), color = MaterialTheme.colorScheme.error)
                                }
                            }
                        }
                    }
                    item {
                        Text(
                            stringResource(if (s.entitlement.premium) R.string.cloud_auto_note_premium else R.string.cloud_auto_note_free),
                            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }
                }
            }
        }
    }

    if (confirmSignOut) {
        AlertDialog(
            onDismissRequest = { confirmSignOut = false },
            title = { Text(stringResource(R.string.cloud_sign_out)) },
            text = { Text(stringResource(R.string.cloud_sign_out_message)) },
            confirmButton = { TextButton(onClick = { confirmSignOut = false; viewModel.signOut() }) { Text(stringResource(R.string.cloud_sign_out)) } },
            dismissButton = { TextButton(onClick = { confirmSignOut = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            title = { Text(stringResource(R.string.cloud_delete_account)) },
            text = { Text(stringResource(R.string.cloud_delete_message)) },
            confirmButton = {
                TextButton(onClick = {
                    confirmDelete = false
                    context.findActivity()?.let { suppressLock(); viewModel.deleteAccount(it) }
                }) { Text(stringResource(R.string.cloud_delete_confirm), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun NotConfiguredCard() {
    AppCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(Icons.Outlined.CloudOff, contentDescription = null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(stringResource(R.string.cloud_not_configured_title), style = MaterialTheme.typography.titleSmall, modifier = Modifier.padding(start = Spacing.md))
        }
        Text(stringResource(R.string.cloud_not_configured_desc), style = MaterialTheme.typography.bodyMedium, modifier = Modifier.padding(top = Spacing.sm))
    }
}

@Composable
private fun ConsentCard(busy: Boolean, onEnable: () -> Unit) {
    var agreed by rememberSaveable { mutableStateOf(false) }
    AppCard {
        Text(stringResource(R.string.cloud_intro_title), style = MaterialTheme.typography.titleMedium)
        Text(stringResource(R.string.cloud_intro_body), style = MaterialTheme.typography.bodyMedium, modifier = Modifier.padding(top = Spacing.sm))
        Row(
            Modifier.fillMaxWidth().heightIn(min = 48.dp).padding(top = Spacing.md)
                .toggleable(value = agreed, role = Role.Checkbox, onValueChange = { agreed = it }),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Checkbox(checked = agreed, onCheckedChange = null)
            Text(stringResource(R.string.cloud_consent), style = MaterialTheme.typography.bodyMedium, modifier = Modifier.padding(start = Spacing.sm))
        }
        Button(onClick = onEnable, enabled = agreed && !busy, modifier = Modifier.fillMaxWidth().padding(top = Spacing.md)) {
            if (busy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
            else Text(stringResource(R.string.cloud_enable))
        }
    }
}

@Composable
private fun StatusCard(s: CloudStatus, busy: Boolean, onSync: () -> Unit) {
    val last = s.lastSuccessAt?.let {
        val dt = Instant.ofEpochMilli(it).atZone(ZoneId.systemDefault())
        "${DateFormats.fullDate(dt.toLocalDate())} ${DateFormats.time(dt.toLocalTime())}"
    }
    val lastText = last?.let { stringResource(R.string.cloud_last_backup, it) } ?: stringResource(R.string.cloud_last_backup_never)
    val pendingText = if (s.pendingChanges == 0) stringResource(R.string.cloud_pending_none)
    else androidx.compose.ui.res.pluralStringResource(R.plurals.cloud_pending, s.pendingChanges, s.pendingChanges)
    AppCard {
        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.semantics(mergeDescendants = true) {}) {
            Icon(
                if (s.lastError != null) Icons.Outlined.ErrorOutline else Icons.Outlined.CloudDone, contentDescription = null,
                tint = if (s.lastError != null) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary,
            )
            Column(Modifier.padding(start = Spacing.md)) {
                Text(lastText, style = MaterialTheme.typography.titleSmall)
                Text(pendingText, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                s.lastError?.let {
                    Text(
                        stringResource(if (it == SyncEngine.ERROR_QUOTA) R.string.cloud_error_quota else R.string.cloud_error_network),
                        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error,
                    )
                }
            }
        }
        HorizontalDivider(Modifier.padding(vertical = Spacing.md), color = MaterialTheme.colorScheme.outlineVariant)
        Button(
            onClick = onSync, enabled = !busy && !s.syncing,
            modifier = Modifier.fillMaxWidth(),
        ) {
            if (s.syncing || busy) {
                CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                Text(stringResource(R.string.cloud_syncing), modifier = Modifier.padding(start = Spacing.sm))
            } else {
                Text(stringResource(R.string.cloud_sync_now))
            }
        }
    }
}
