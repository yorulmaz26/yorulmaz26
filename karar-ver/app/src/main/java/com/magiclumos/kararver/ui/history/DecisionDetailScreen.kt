package com.magiclumos.kararver.ui.history

import com.magiclumos.kararver.ai.AiTask
import com.magiclumos.kararver.ui.cloud.AiAssistButton
import com.magiclumos.kararver.ui.cloud.AiContext
import android.Manifest
import androidx.compose.ui.platform.LocalResources
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.SearchOff
import androidx.compose.material.icons.outlined.Share
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Switch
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
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.data.repo.DecisionDetail
import com.magiclumos.kararver.domain.ProConKind
import com.magiclumos.kararver.reminders.ReviewNotifications
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.CategoryChips
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.EmptyState
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.SectionHeader
import com.magiclumos.kararver.ui.components.TypeLabel
import com.magiclumos.kararver.ui.components.formatDateTime
import com.magiclumos.kararver.ui.components.statusName
import com.magiclumos.kararver.ui.share.buildShareText
import com.magiclumos.kararver.ui.share.renderShareImage
import com.magiclumos.kararver.ui.share.shareImage
import com.magiclumos.kararver.ui.share.shareText

@Composable
fun DecisionDetailScreen(
    viewModel: DecisionDetailViewModel,
    onBack: () -> Unit,
    onEditQuickPick: (Long) -> Unit,
    onEditCompare: (Long) -> Unit,
    onEditProsCons: (Long) -> Unit = {},
) {
    val ui by viewModel.state.collectAsStateWithLifecycle()
    val journal by viewModel.journal.collectAsStateWithLifecycle()
    val savedCount by viewModel.journalSaved.collectAsStateWithLifecycle()
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    var editMeta by rememberSaveable { mutableStateOf(false) }
    var showShare by rememberSaveable { mutableStateOf(false) }
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    LaunchedEffect(savedCount) { if (savedCount > 0) snackbar.showSnackbar(context.getString(R.string.journal_saved)) }

    Scaffold(
        topBar = {
            AppTopBar(
                title = (ui as? DetailUi.Loaded)?.detail?.decision?.title.orEmpty(),
                onBack = onBack,
                actions = {
                    if (ui is DetailUi.Loaded) {
                        IconButton(onClick = { showShare = true }, modifier = Modifier.testTag("detail_share")) { Icon(Icons.Outlined.Share, stringResource(R.string.share_title)) }
                        IconButton(onClick = { editMeta = true }) { Icon(Icons.Outlined.Edit, stringResource(R.string.hist_rename)) }
                        IconButton(onClick = { confirmDelete = true }, modifier = Modifier.testTag("detail_delete")) {
                            Icon(Icons.Outlined.Delete, stringResource(R.string.action_delete))
                        }
                    }
                },
            )
        },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        Box(Modifier.fillMaxSize().padding(padding).imePadding()) {
            when (val s = ui) {
                DetailUi.Loading -> CircularProgressIndicator(Modifier.align(Alignment.Center))
                DetailUi.NotFound -> EmptyState(Icons.Outlined.SearchOff, stringResource(R.string.not_found), "", Modifier.align(Alignment.Center))
                is DetailUi.Loaded -> DetailList(s.detail, journal, viewModel, onEditQuickPick, onEditCompare, onEditProsCons)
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
    if (showShare && loaded != null) ShareDialog(loaded.detail) { showShare = false }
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

@Composable
private fun DetailList(
    d: DecisionDetail,
    journal: JournalDraft?,
    vm: DecisionDetailViewModel,
    onEditQuickPick: (Long) -> Unit,
    onEditCompare: (Long) -> Unit,
    onEditProsCons: (Long) -> Unit,
) {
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
            val pc = d.prosCons.groupBy { it.optionId }
            items(d.options, key = { "o${it.id}" }) { o ->
                Column {
                    Text("• " + listOfNotNull(o.emoji, o.label).joinToString(" "))
                    pc[o.id].orEmpty().forEach { item ->
                        val pro = item.kind == ProConKind.PRO.name
                        Text(
                            stringResource(if (pro) R.string.pc_item_line_pro else R.string.pc_item_line_con, item.text, item.importance),
                            style = MaterialTheme.typography.bodySmall,
                            modifier = Modifier.padding(start = 16.dp),
                        )
                    }
                }
            }
        }
        if (d.criteria.isNotEmpty()) {
            item { SectionHeader(stringResource(R.string.hist_criteria_header)) }
            items(d.criteria, key = { "c${it.id}" }) { c ->
                Column {
                    Text("• " + (c.groupName?.let { "$it › " } ?: "") + stringResource(R.string.hist_criterion_line, c.name, c.weight))
                    c.rationale?.let { Text(it, style = MaterialTheme.typography.bodySmall, modifier = Modifier.padding(start = 16.dp)) }
                }
            }
        }
        // AI özeti yalnızca görüntülenir; kayda otomatik yazılmaz.
        item {
            AiAssistButton(
                AiTask.SUMMARY,
                { AiContext(d.decision.title, d.options.map { it.label }, d.criteria.map { it.name }, d.decision.note) },
                {},
                Modifier.fillMaxWidth().padding(top = 8.dp),
            )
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
            DecisionType.PROS_CONS -> item {
                FilledTonalButton(onClick = { onEditProsCons(d.decision.id) }, modifier = Modifier.fillMaxWidth().padding(top = 8.dp)) {
                    Text(stringResource(R.string.cmp_edit_inputs))
                }
            }
            DecisionType.YES_NO -> Unit
        }
        if (journal != null) item { JournalCard(d, journal, vm) }
        item { SectionHeader(stringResource(R.string.hist_results_header)) }
        if (d.results.isEmpty()) item { Text(stringResource(R.string.hist_no_result)) }
        items(d.results, key = { "r${it.id}" }) { r ->
            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth()) {
                Column(Modifier.padding(12.dp)) {
                    Text((if (r.isTie) stringResource(R.string.hist_tie) + ": " else "") + r.resultText, style = MaterialTheme.typography.titleMedium)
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

@Composable
private fun JournalCard(d: DecisionDetail, j: JournalDraft, vm: DecisionDetailViewModel) {
    val context = LocalContext.current
    var permissionDenied by rememberSaveable { mutableStateOf(false) }
    var pendingDays by rememberSaveable { mutableStateOf<Int?>(null) }
    val launcher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        permissionDenied = !granted
        // İzin reddedilse de hatırlatma kaydedilir; uygulama içinde gösterilir.
        vm.setReminderInDays(pendingDays)
    }
    fun chooseReminder(days: Int?) {
        if (days != null && Build.VERSION.SDK_INT >= 33 && !ReviewNotifications.canNotify(context)) {
            pendingDays = days
            launcher.launch(Manifest.permission.POST_NOTIFICATIONS)
        } else {
            permissionDenied = days != null && !ReviewNotifications.canNotify(context)
            vm.setReminderInDays(days)
        }
    }
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth().testTag("journal")) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(stringResource(R.string.journal_title), style = MaterialTheme.typography.titleMedium)
            Text(stringResource(R.string.journal_category), style = MaterialTheme.typography.labelLarge)
            CategoryChips(j.category, { c: DecisionCategory -> vm.editJournal { copy(category = c) } })
            Text(stringResource(R.string.journal_status), style = MaterialTheme.typography.labelLarge)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                DecisionStatus.entries.forEach { st ->
                    FilterChip(
                        selected = j.status == st,
                        onClick = { vm.editJournal { copy(status = st) } },
                        label = { Text(stringResource(statusName(st))) },
                        modifier = Modifier.testTag("status_${st.name}"),
                    )
                }
            }
            d.decision.decidedAt?.let { Text(stringResource(R.string.journal_decided_at, formatDateTime(it)), style = MaterialTheme.typography.bodySmall) }
            OutlinedTextField(
                value = j.outcomeNote,
                onValueChange = { v -> vm.editJournal { copy(outcomeNote = v.take(2000)) } },
                label = { Text(stringResource(R.string.journal_outcome)) },
                minLines = 2,
                modifier = Modifier.fillMaxWidth().testTag("journal_outcome"),
            )
            Text(stringResource(R.string.journal_reminder), style = MaterialTheme.typography.labelLarge)
            Text(
                j.reviewAt?.let { stringResource(R.string.journal_reminder_at, formatDateTime(it)) } ?: stringResource(R.string.journal_reminder_none),
                style = MaterialTheme.typography.bodySmall,
                modifier = Modifier.testTag("journal_reminder_text"),
            )
            FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                listOf(7 to R.string.journal_in_week, 30 to R.string.journal_in_month, 90 to R.string.journal_in_3months).forEach { (days, label) ->
                    OutlinedButton(onClick = { chooseReminder(days) }, modifier = Modifier.testTag("reminder_$days")) { Text(stringResource(label)) }
                }
                if (j.reviewAt != null) TextButton(onClick = { chooseReminder(null) }) { Text(stringResource(R.string.journal_reminder_clear)) }
            }
            if (permissionDenied) InfoNote(stringResource(R.string.journal_permission_denied))
            Button(onClick = { vm.saveJournal() }, enabled = j.dirty, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("journal_save")) {
                Text(stringResource(R.string.journal_save))
            }
        }
    }
}

@Composable
private fun ShareDialog(detail: DecisionDetail, onDismiss: () -> Unit) {
    val context = LocalContext.current
    var includeNotes by rememberSaveable { mutableStateOf(false) }
    val text = buildShareText(LocalResources.current, detail, includeNotes)
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.share_preview_title)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerHigh)) {
                    Text(
                        text,
                        style = MaterialTheme.typography.bodySmall,
                        modifier = Modifier.padding(12.dp).heightIn(max = 260.dp).verticalScroll(rememberScrollState()).testTag("share_preview"),
                    )
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(stringResource(R.string.share_include_notes), modifier = Modifier.weight(1f))
                    Switch(checked = includeNotes, onCheckedChange = { includeNotes = it }, modifier = Modifier.testTag("share_notes"))
                }
                Text(stringResource(R.string.share_privacy_note), style = MaterialTheme.typography.bodySmall)
                OutlinedButton(onClick = { shareImage(context, renderShareImage(context, text)); onDismiss() }, modifier = Modifier.fillMaxWidth()) {
                    Text(stringResource(R.string.share_as_image))
                }
            }
        },
        confirmButton = { TextButton(onClick = { shareText(context, text); onDismiss() }) { Text(stringResource(R.string.share_as_text)) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

fun methodName(m: ResultMethod): Int = when (m) {
    ResultMethod.WHEEL -> R.string.method_wheel
    ResultMethod.INSTANT -> R.string.method_instant
    ResultMethod.YES_NO -> R.string.method_yes_no
    ResultMethod.WEIGHTED -> R.string.method_weighted
}
