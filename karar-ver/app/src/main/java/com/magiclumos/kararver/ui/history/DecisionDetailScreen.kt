package com.magiclumos.kararver.ui.history

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.SearchOff
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.EmptyState
import com.magiclumos.kararver.ui.components.SectionHeader
import com.magiclumos.kararver.ui.components.TypeLabel
import com.magiclumos.kararver.ui.components.formatDateTime

@Composable
fun DecisionDetailScreen(
    viewModel: DecisionDetailViewModel,
    onBack: () -> Unit,
    onEditQuickPick: (Long) -> Unit,
    onEditCompare: (Long) -> Unit,
) {
    val ui by viewModel.state.collectAsStateWithLifecycle()
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    var editMeta by rememberSaveable { mutableStateOf(false) }

    Scaffold(
        topBar = {
            AppTopBar(
                title = (ui as? DetailUi.Loaded)?.detail?.decision?.title.orEmpty(),
                onBack = onBack,
                actions = {
                    if (ui is DetailUi.Loaded) {
                        IconButton(onClick = { editMeta = true }) { Icon(Icons.Outlined.Edit, stringResource(R.string.hist_rename)) }
                        IconButton(onClick = { confirmDelete = true }, modifier = Modifier.testTag("detail_delete")) {
                            Icon(Icons.Outlined.Delete, stringResource(R.string.action_delete))
                        }
                    }
                },
            )
        },
    ) { padding ->
        Box(Modifier.fillMaxSize().padding(padding)) {
            when (val s = ui) {
                DetailUi.Loading -> CircularProgressIndicator(Modifier.align(Alignment.Center))
                DetailUi.NotFound -> EmptyState(Icons.Outlined.SearchOff, stringResource(R.string.not_found), "", Modifier.align(Alignment.Center))
                is DetailUi.Loaded -> {
                    val d = s.detail
                    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.testTag("detail_list")) {
                        item { TypeLabel(d.decision.type) }
                        item {
                            Text(d.decision.title, style = MaterialTheme.typography.headlineSmall)
                            Text(stringResource(R.string.hist_created, formatDateTime(d.decision.createdAt)), style = MaterialTheme.typography.bodySmall)
                            Text(stringResource(R.string.hist_updated, formatDateTime(d.decision.updatedAt)), style = MaterialTheme.typography.bodySmall)
                        }
                        d.decision.finalChoice?.let { item { Text(stringResource(R.string.hist_final_choice, it), style = MaterialTheme.typography.titleMedium) } }
                        d.decision.note?.let {
                            item {
                                Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerHigh)) {
                                    Column(Modifier.padding(12.dp)) {
                                        Text(stringResource(R.string.hist_note), style = MaterialTheme.typography.labelLarge)
                                        Text(it)
                                    }
                                }
                            }
                        }
                        if (d.options.isNotEmpty()) {
                            item { SectionHeader(stringResource(R.string.hist_options_header)) }
                            items(d.options, key = { "o${it.id}" }) { Text("• ${it.label}") }
                        }
                        if (d.criteria.isNotEmpty()) {
                            item { SectionHeader(stringResource(R.string.hist_criteria_header)) }
                            items(d.criteria, key = { "c${it.id}" }) { Text("• " + stringResource(R.string.hist_criterion_line, it.name, it.weight)) }
                        }
                        when (d.decision.type) {
                            DecisionType.QUICK_PICK -> item {
                                FilledTonalButton(onClick = { onEditQuickPick(d.decision.id) }, modifier = Modifier.fillMaxWidth().padding(top = 8.dp)) {
                                    Text(stringResource(R.string.hist_open_editor))
                                }
                            }
                            DecisionType.COMPARE -> item {
                                FilledTonalButton(onClick = { onEditCompare(d.decision.id) }, modifier = Modifier.fillMaxWidth().padding(top = 8.dp).testTag("detail_edit_compare")) {
                                    Text(stringResource(R.string.cmp_edit_inputs))
                                }
                            }
                            DecisionType.YES_NO -> Unit
                        }
                        item { SectionHeader(stringResource(R.string.hist_results_header)) }
                        if (d.results.isEmpty()) item { Text(stringResource(R.string.hist_no_result)) }
                        items(d.results, key = { "r${it.id}" }) { r ->
                            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth()) {
                                Column(Modifier.padding(12.dp)) {
                                    Text(
                                        (if (r.isTie) stringResource(R.string.hist_tie) + ": " else "") + r.resultText,
                                        style = MaterialTheme.typography.titleMedium,
                                    )
                                    Text(
                                        stringResource(methodName(r.method)) + " · " + formatDateTime(r.createdAt),
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    if (confirmDelete) {
        val title = (ui as? DetailUi.Loaded)?.detail?.decision?.title.orEmpty()
        ConfirmDialog(
            title = stringResource(R.string.hist_delete_title),
            body = stringResource(R.string.hist_delete_body, title),
            confirmLabel = stringResource(R.string.action_delete),
            destructive = true,
            onConfirm = { confirmDelete = false; viewModel.delete(onBack) },
            onDismiss = { confirmDelete = false },
        )
    }

    val loaded = ui as? DetailUi.Loaded
    if (editMeta && loaded != null) {
        var title by rememberSaveable { mutableStateOf(loaded.detail.decision.title) }
        var note by rememberSaveable { mutableStateOf(loaded.detail.decision.note.orEmpty()) }
        AlertDialog(
            onDismissRequest = { editMeta = false },
            title = { Text(stringResource(R.string.hist_rename)) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(title, { title = it.take(100) }, label = { Text(stringResource(R.string.cmp_decision_title)) }, singleLine = true, isError = title.isBlank())
                    OutlinedTextField(note, { note = it.take(2000) }, label = { Text(stringResource(R.string.hist_note)) }, minLines = 3)
                }
            },
            confirmButton = {
                TextButton(enabled = title.isNotBlank(), onClick = { viewModel.updateMeta(title, note); editMeta = false }) { Text(stringResource(R.string.action_save)) }
            },
            dismissButton = { TextButton(onClick = { editMeta = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

fun methodName(m: ResultMethod): Int = when (m) {
    ResultMethod.WHEEL -> R.string.method_wheel
    ResultMethod.INSTANT -> R.string.method_instant
    ResultMethod.YES_NO -> R.string.method_yes_no
    ResultMethod.WEIGHTED -> R.string.method_weighted
}
