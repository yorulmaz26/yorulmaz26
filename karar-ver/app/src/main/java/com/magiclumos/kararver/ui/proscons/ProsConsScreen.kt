package com.magiclumos.kararver.ui.proscons

import com.magiclumos.kararver.ai.AiTask
import com.magiclumos.kararver.ui.cloud.AiAssistButton
import com.magiclumos.kararver.ui.cloud.AiContext
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AddCircleOutline
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.RemoveCircleOutline
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.RadioButton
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
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.domain.ProConKind
import com.magiclumos.kararver.domain.ProsCons
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.CategoryChips
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.EmojiButton
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.SectionHeader

@Composable
fun ProsConsScreen(viewModel: ProsConsViewModel, onBack: () -> Unit) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    var confirmExit by rememberSaveable { mutableStateOf(false) }
    val message = state.message
    LaunchedEffect(message) {
        if (message != null) {
            snackbar.showSnackbar(message.resolve(context))
            viewModel.messageShown()
        }
    }
    val handleBack = {
        when {
            state.showResult -> viewModel.backToEdit()
            state.dirty -> confirmExit = true
            else -> onBack()
        }
    }
    BackHandler(onBack = handleBack)
    Scaffold(
        topBar = { AppTopBar(stringResource(if (state.showResult) R.string.pc_result_title else R.string.pc_title), onBack = handleBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        if (state.showResult) ResultContent(state, viewModel, Modifier.padding(padding)) else EditContent(state, viewModel, Modifier.padding(padding))
    }
    if (confirmExit) {
        ConfirmDialog(
            title = stringResource(R.string.cmp_unsaved_title), body = stringResource(R.string.cmp_unsaved_body),
            confirmLabel = stringResource(R.string.cmp_discard), destructive = true,
            onConfirm = { confirmExit = false; onBack() }, onDismiss = { confirmExit = false },
        )
    }
}

@Composable
private fun EditContent(state: ProsConsState, vm: ProsConsViewModel, modifier: Modifier) {
    LazyColumn(
        modifier.fillMaxSize().imePadding().testTag("pc_edit"),
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        item {
            OutlinedTextField(
                value = state.title, onValueChange = vm::onTitle,
                label = { Text(stringResource(R.string.cmp_decision_title)) },
                isError = state.titleError, singleLine = true,
                modifier = Modifier.fillMaxWidth().testTag("pc_title"),
            )
        }
        item { SectionHeader(stringResource(R.string.journal_category)) }
        item { CategoryChips(state.category, vm::onCategory) }
        items(state.options, key = { it.key }) { o ->
            val index = state.options.indexOf(o)
            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest)) {
                Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        OutlinedTextField(
                            value = o.label, onValueChange = { vm.renameOption(o.key, it) },
                            label = { Text(stringResource(R.string.cmp_option_hint)) }, singleLine = true,
                            modifier = Modifier.weight(1f).testTag("pc_option_$index"),
                        )
                        EmojiButton(o.emoji, o.label) { vm.setEmoji(o.key, it) }
                        IconButton(onClick = { vm.removeOption(o.key) }) { Icon(Icons.Outlined.Close, stringResource(R.string.action_remove_item, o.label)) }
                    }
                    o.items.forEach { item ->
                        ItemRow(item, onText = { vm.updateItem(o.key, item.key, text = it) }, onImportance = { vm.updateItem(o.key, item.key, importance = it) }, onRemove = { vm.removeItem(o.key, item.key) })
                    }
                    Row {
                        TextButton(onClick = { vm.addItem(o.key, ProConKind.PRO) }, modifier = Modifier.testTag("pc_add_pro_$index")) {
                            Icon(Icons.Outlined.AddCircleOutline, null); Spacer(Modifier.width(4.dp)); Text(stringResource(R.string.pc_add_pro))
                        }
                        TextButton(onClick = { vm.addItem(o.key, ProConKind.CON) }, modifier = Modifier.testTag("pc_add_con_$index")) {
                            Icon(Icons.Outlined.RemoveCircleOutline, null); Spacer(Modifier.width(4.dp)); Text(stringResource(R.string.pc_add_con))
                        }
                    }
                }
            }
        }
        item { TextButton(onClick = vm::addOption) { Text(stringResource(R.string.cmp_add_option)) } }
        item {
            AiAssistButton(
                AiTask.PROS_CONS,
                { AiContext(state.title, state.options.map { it.label }, emptyList(), state.note) },
                { list ->
                    vm.addSuggestedItems(
                        list.filter { it.kind == "pro" || it.kind == "con" }
                            .map { Triple(it.forOption, if (it.kind == "pro") ProConKind.PRO else ProConKind.CON, it.text) },
                    )
                },
            )
        }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(onClick = vm::showComparison, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp).testTag("pc_compare")) {
                    Text(stringResource(R.string.pc_show))
                }
                OutlinedButton(onClick = vm::save, modifier = Modifier.fillMaxWidth()) { Text(stringResource(R.string.action_save)) }
            }
        }
    }
}

@Composable
private fun ItemRow(item: PcItem, onText: (String) -> Unit, onImportance: (Int) -> Unit, onRemove: () -> Unit) {
    val pro = item.kind == ProConKind.PRO
    Column {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(if (pro) Icons.Outlined.AddCircleOutline else Icons.Outlined.RemoveCircleOutline, null,
                tint = if (pro) MaterialTheme.colorScheme.secondary else MaterialTheme.colorScheme.error)
            Spacer(Modifier.width(6.dp))
            OutlinedTextField(
                value = item.text, onValueChange = onText, singleLine = true,
                label = { Text(stringResource(if (pro) R.string.pc_pro else R.string.pc_con)) },
                modifier = Modifier.weight(1f).testTag("pc_item_${item.key}"),
            )
            IconButton(onClick = onRemove) { Icon(Icons.Outlined.Close, stringResource(R.string.action_remove_item, item.text)) }
        }
        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(start = 30.dp)) {
            Text(stringResource(R.string.pc_importance), style = MaterialTheme.typography.labelMedium)
            Spacer(Modifier.width(6.dp))
            FlowRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                for (n in ProsCons.MIN_IMPORTANCE..ProsCons.MAX_IMPORTANCE) {
                    FilterChip(selected = item.importance == n, onClick = { onImportance(n) }, label = { Text("$n") })
                }
            }
        }
    }
}

@Composable
private fun ResultContent(state: ProsConsState, vm: ProsConsViewModel, modifier: Modifier) {
    val summaries = state.summaries.associateBy { it.optionKey }
    val leaders = state.leaders
    LazyColumn(modifier.fillMaxSize().imePadding().testTag("pc_result"), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        item {
            Text(
                when {
                    leaders.isEmpty() -> stringResource(R.string.pc_no_items)
                    leaders.size > 1 -> stringResource(R.string.pc_leader_tie, leaders.joinToString(" · ") { state.labelOf(it) })
                    else -> stringResource(R.string.pc_leader, state.labelOf(leaders.first()))
                },
                style = MaterialTheme.typography.titleLarge,
                modifier = Modifier.testTag("pc_headline"),
            )
        }
        item {
            // Yan yana sütunlar; dar ekranda yatay kaydırılır.
            Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                state.options.forEach { o ->
                    val sm = summaries.getValue(o.key.toString())
                    Card(
                        colors = CardDefaults.cardColors(
                            containerColor = if (o.key.toString() in leaders) MaterialTheme.colorScheme.tertiaryContainer else MaterialTheme.colorScheme.surfaceContainerLowest,
                        ),
                        modifier = Modifier.width(240.dp),
                    ) {
                        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text(listOfNotNull(o.emoji, o.label).joinToString(" "), style = MaterialTheme.typography.titleMedium)
                            Text(stringResource(R.string.pc_pros_header, sm.proCount, sm.proWeight), style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.secondary)
                            o.items.filter { it.kind == ProConKind.PRO && it.text.isNotBlank() }.forEach {
                                Text(stringResource(R.string.pc_item_line_pro, it.text, it.importance), style = MaterialTheme.typography.bodySmall)
                            }
                            Text(stringResource(R.string.pc_cons_header, sm.conCount, sm.conWeight), style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.error)
                            o.items.filter { it.kind == ProConKind.CON && it.text.isNotBlank() }.forEach {
                                Text(stringResource(R.string.pc_item_line_con, it.text, it.importance), style = MaterialTheme.typography.bodySmall)
                            }
                            Text(stringResource(R.string.pc_balance, sm.balance), style = MaterialTheme.typography.titleSmall)
                        }
                    }
                }
            }
        }
        item { InfoNote(stringResource(R.string.pc_explain) + " " + stringResource(R.string.cmp_disclaimer)) }
        item { SectionHeader(stringResource(R.string.cmp_final_choice)) }
        item {
            Column(Modifier.selectableGroup()) {
                (listOf<String?>(null) + state.options.map { it.label }).forEach { choice ->
                    Row(
                        Modifier.fillMaxWidth().heightIn(min = 48.dp)
                            .selectable(selected = state.finalChoice == choice, role = Role.RadioButton, onClick = { vm.onFinalChoice(choice) }),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        RadioButton(selected = state.finalChoice == choice, onClick = null)
                        Spacer(Modifier.width(8.dp))
                        Text(choice ?: stringResource(R.string.cmp_final_choice_none))
                    }
                }
            }
        }
        item {
            OutlinedTextField(state.note, vm::onNote, label = { Text(stringResource(R.string.cmp_note)) }, minLines = 3, modifier = Modifier.fillMaxWidth())
        }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(onClick = vm::save, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp).testTag("pc_save")) { Text(stringResource(R.string.action_save)) }
                FilledTonalButton(onClick = vm::backToEdit, modifier = Modifier.fillMaxWidth()) { Text(stringResource(R.string.cmp_edit_inputs)) }
            }
        }
    }
}
