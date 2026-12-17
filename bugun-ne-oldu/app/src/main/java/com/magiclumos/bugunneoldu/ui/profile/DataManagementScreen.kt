package com.magiclumos.bugunneoldu.ui.profile

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBack
import androidx.compose.material.icons.outlined.DeleteForever
import androidx.compose.material.icons.outlined.FileDownload
import androidx.compose.material.icons.outlined.FileUpload
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.data.backup.ImportMode
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor
import java.time.LocalDate

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DataManagementScreen(onBack: () -> Unit, viewModel: DataManagementViewModel = hiltViewModel()) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current
    val snackbar = remember { SnackbarHostState() }
    var deleteStep by rememberSaveable { mutableIntStateOf(0) }
    var confirmReplace by rememberSaveable { mutableStateOf(false) }

    val exportLauncher = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/zip")) { uri ->
        uri?.let(viewModel::export)
    }
    val importLauncher = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        uri?.let(viewModel::pickedImport)
    }

    LaunchedEffect(state.message) {
        val m = state.message ?: return@LaunchedEffect
        val text = when (m) {
            is DataMessage.Res -> context.getString(m.res, *m.args.toTypedArray())
            is DataMessage.Text -> m.text
        }
        snackbar.showSnackbar(text)
        viewModel.messageShown()
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.data_title)) },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = stringResource(R.string.action_back))
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(horizontal = Spacing.screen),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            if (state.busy) {
                val p = state.progress
                if (p != null) LinearProgressIndicator(progress = { p }, modifier = Modifier.fillMaxWidth())
                else LinearProgressIndicator(Modifier.fillMaxWidth())
            }
            Text(
                stringResource(R.string.data_intro),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            AppCard(contentPadding = 0.dp) {
                NavRow(Icons.Outlined.FileDownload, stringResource(R.string.data_export), stringResource(R.string.data_export_desc)) {
                    if (!state.busy) {
                        suppressLock()
                        exportLauncher.launch("bugun-ne-oldu-yedek-${LocalDate.now()}.zip")
                    }
                }
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                NavRow(Icons.Outlined.FileUpload, stringResource(R.string.data_import), stringResource(R.string.data_import_desc)) {
                    if (!state.busy) {
                        suppressLock()
                        importLauncher.launch(arrayOf("application/zip", "application/octet-stream", "application/x-zip-compressed"))
                    }
                }
            }
            Text(
                stringResource(R.string.data_backup_note),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            AppCard(contentPadding = 0.dp) {
                NavRow(
                    Icons.Outlined.DeleteForever,
                    stringResource(R.string.data_delete_all),
                    stringResource(R.string.data_delete_all_desc, state.entryCount),
                ) { if (!state.busy) deleteStep = 1 }
            }
        }
    }

    state.preview?.let { preview ->
        AlertDialog(
            onDismissRequest = viewModel::cancelImport,
            title = { Text(stringResource(R.string.data_import_preview_title)) },
            text = {
                Text(
                    stringResource(
                        R.string.data_import_preview_message,
                        preview.entries.size,
                        preview.mediaCount,
                        preview.newCount,
                        preview.duplicateCount,
                        preview.capsuleCount,
                        preview.eventCount,
                    ),
                )
            },
            confirmButton = {
                Column {
                    TextButton(onClick = { viewModel.confirmImport(ImportMode.MERGE) }) {
                        Text(stringResource(R.string.data_import_merge))
                    }
                    TextButton(onClick = { confirmReplace = true }) {
                        Text(stringResource(R.string.data_import_replace), color = MaterialTheme.colorScheme.error)
                    }
                    TextButton(onClick = viewModel::cancelImport) { Text(stringResource(R.string.action_cancel)) }
                }
            },
        )
    }

    if (confirmReplace) {
        AlertDialog(
            onDismissRequest = { confirmReplace = false },
            title = { Text(stringResource(R.string.data_import_replace_title)) },
            text = { Text(stringResource(R.string.data_import_replace_message, state.entryCount)) },
            confirmButton = {
                TextButton(onClick = { confirmReplace = false; viewModel.confirmImport(ImportMode.REPLACE) }) {
                    Text(stringResource(R.string.data_import_replace), color = MaterialTheme.colorScheme.error)
                }
            },
            dismissButton = { TextButton(onClick = { confirmReplace = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }

    // Kalıcı silme: iki aşamalı onay; ikinci aşamada "SİL" yazılması istenir.
    when (deleteStep) {
        1 -> AlertDialog(
            onDismissRequest = { deleteStep = 0 },
            title = { Text(stringResource(R.string.data_delete_all)) },
            text = { Text(stringResource(R.string.data_delete_step1, state.entryCount)) },
            confirmButton = { TextButton(onClick = { deleteStep = 2 }) { Text(stringResource(R.string.action_continue)) } },
            dismissButton = { TextButton(onClick = { deleteStep = 0 }) { Text(stringResource(R.string.action_cancel)) } },
        )
        2 -> {
            var typed by remember { mutableStateOf("") }
            val keyword = stringResource(R.string.data_delete_keyword)
            AlertDialog(
                onDismissRequest = { deleteStep = 0 },
                title = { Text(stringResource(R.string.data_delete_step2_title)) },
                text = {
                    Column {
                        Text(stringResource(R.string.data_delete_step2, keyword))
                        OutlinedTextField(
                            value = typed,
                            onValueChange = { typed = it },
                            singleLine = true,
                            modifier = Modifier.padding(top = Spacing.md),
                        )
                    }
                },
                confirmButton = {
                    TextButton(
                        onClick = { deleteStep = 0; viewModel.deleteAll() },
                        enabled = typed.trim().equals(keyword, ignoreCase = false),
                    ) { Text(stringResource(R.string.data_delete_all_confirm), color = MaterialTheme.colorScheme.error) }
                },
                dismissButton = { TextButton(onClick = { deleteStep = 0 }) { Text(stringResource(R.string.action_cancel)) } },
            )
        }
    }
}
