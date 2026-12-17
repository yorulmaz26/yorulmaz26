package com.magiclumos.kararver.ui.templates

import com.magiclumos.kararver.cloud.Features
import com.magiclumos.kararver.ui.cloud.LocalCloudNav
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Slider
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.TemplateEntity
import com.magiclumos.kararver.data.db.TemplateKind
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.CategoryChips
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.SectionHeader
import com.magiclumos.kararver.ui.components.categoryName
import com.magiclumos.kararver.ui.home.QuickTemplate

fun kindName(k: TemplateKind): Int = when (k) {
    TemplateKind.QUICK_PICK -> R.string.type_quick_pick
    TemplateKind.COMPARE -> R.string.type_compare
    TemplateKind.PROS_CONS -> R.string.type_pros_cons
}

@Composable
fun TemplatesScreen(
    viewModel: TemplatesViewModel,
    onBack: () -> Unit,
    onUseBuiltIn: (QuickTemplate) -> Unit,
    onUseUser: (TemplateEntity) -> Unit,
    onEdit: (Long?) -> Unit,
) {
    val user by viewModel.userTemplates.collectAsStateWithLifecycle()
    var pendingDelete by remember { mutableStateOf<TemplateEntity?>(null) }
    val resources = LocalResources.current
    val copySuffix = stringResource(R.string.tpl_copy_suffix)
    Scaffold(
        topBar = { AppTopBar(stringResource(R.string.tpl_title), onBack = onBack) },
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = { onEdit(null) },
                icon = { Icon(Icons.Filled.Add, null) },
                text = { Text(stringResource(R.string.tpl_new)) },
                modifier = Modifier.testTag("tpl_new"),
            )
        },
    ) { padding ->
        LazyColumn(Modifier.fillMaxSize().padding(padding).testTag("tpl_list"), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item { SectionHeader(stringResource(R.string.tpl_mine)) }
            val list = user.orEmpty()
            if (list.isEmpty()) item { Text(stringResource(R.string.tpl_mine_empty), color = MaterialTheme.colorScheme.onSurfaceVariant) }
            items(list, key = { "u${it.id}" }) { t ->
                TemplateCard(
                    title = t.name,
                    subtitle = stringResource(categoryName(t.category)) + " · " + stringResource(kindName(t.kind)),
                ) {
                    TextButton(onClick = { onUseUser(t) }, modifier = Modifier.testTag("tpl_useu_${t.id}")) { Text(stringResource(R.string.tpl_use)) }
                    TextButton(onClick = { onEdit(t.id) }) { Text(stringResource(R.string.action_edit)) }
                    TextButton(onClick = { viewModel.duplicate(t.id, copySuffix) }, modifier = Modifier.testTag("tpl_dup_${t.id}")) { Text(stringResource(R.string.tpl_duplicate)) }
                    TextButton(onClick = { pendingDelete = t }) { Text(stringResource(R.string.action_delete), color = MaterialTheme.colorScheme.error) }
                }
            }
            item { SectionHeader(stringResource(R.string.tpl_builtin)) }
            items(QuickTemplate.entries, key = { "b${it.name}" }) { t ->
                TemplateCard(
                    title = stringResource(t.title),
                    subtitle = stringResource(categoryName(t.category)) + " · " + stringResource(kindName(t.kind)),
                ) {
                    TextButton(onClick = { onUseBuiltIn(t) }, modifier = Modifier.testTag("tpl_use_${t.name}")) { Text(stringResource(R.string.tpl_use)) }
                    TextButton(onClick = { viewModel.copyBuiltIn(t.toDraft(resources).let { d -> d.copy(name = d.name + " " + copySuffix) }) }) {
                        Text(stringResource(R.string.tpl_duplicate))
                    }
                }
            }
            item { InfoNote(stringResource(R.string.tpl_neutral_note)) }
        }
    }
    pendingDelete?.let { t ->
        ConfirmDialog(
            title = stringResource(R.string.tpl_delete_title),
            body = stringResource(R.string.tpl_delete_body, t.name),
            confirmLabel = stringResource(R.string.action_delete),
            destructive = true,
            onConfirm = { viewModel.delete(t.id); pendingDelete = null },
            onDismiss = { pendingDelete = null },
        )
    }
    val limit by viewModel.limitReached.collectAsStateWithLifecycle()
    if (limit) TemplateLimitDialog(viewModel::limitShown)
}

/** Ücretsiz sürüm şablon sınırı; Premium'a yönlendirir. Mevcut şablonlar etkilenmez. */
@Composable
fun TemplateLimitDialog(onDismiss: () -> Unit) {
    val nav = LocalCloudNav.current
    ConfirmDialog(
        title = stringResource(R.string.premium_required),
        body = stringResource(R.string.premium_template_limit, Features.FREE_TEMPLATE_LIMIT),
        confirmLabel = stringResource(R.string.premium_see),
        onConfirm = { onDismiss(); nav?.openPremium?.invoke() },
        onDismiss = onDismiss,
    )
}

@Composable
private fun TemplateCard(title: String, subtitle: String, actions: @Composable () -> Unit) {
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp)) {
            Text(title, style = MaterialTheme.typography.titleMedium)
            Text(subtitle, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            FlowRow { actions() }
        }
    }
}

@Composable
fun TemplateEditorScreen(viewModel: TemplateEditorViewModel, onDone: () -> Unit) {
    val s by viewModel.state.collectAsStateWithLifecycle()
    LaunchedEffect(s.done) { if (s.done) onDone() }
    Scaffold(topBar = { AppTopBar(stringResource(if (s.savedId == null) R.string.tpl_new else R.string.tpl_edit), onBack = onDone) }) { padding ->
        LazyColumn(Modifier.fillMaxSize().padding(padding).imePadding().testTag("tpl_editor"), contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item {
                OutlinedTextField(
                    s.name, viewModel::onName, label = { Text(stringResource(R.string.tpl_name)) }, singleLine = true,
                    isError = s.nameError, supportingText = if (s.nameError) ({ Text(stringResource(R.string.tpl_name_required)) }) else null,
                    modifier = Modifier.fillMaxWidth().testTag("tpl_name"),
                )
            }
            item { SectionHeader(stringResource(R.string.journal_category)) }
            item { CategoryChips(s.category, viewModel::onCategory) }
            item { SectionHeader(stringResource(R.string.tpl_kind)) }
            item {
                FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    TemplateKind.entries.forEach { k ->
                        FilterChip(selected = s.kind == k, onClick = { viewModel.onKind(k) }, label = { Text(stringResource(kindName(k))) }, modifier = Modifier.testTag("tpl_kind_${k.name}"))
                    }
                }
            }
            if (s.kind == TemplateKind.COMPARE) {
                item { SectionHeader(stringResource(R.string.hist_criteria_header)) }
                items(s.criteria, key = { it.key }) { c ->
                    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest)) {
                        Column(Modifier.padding(12.dp)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                OutlinedTextField(c.name, { viewModel.setCriterion(c.key, name = it) }, label = { Text(stringResource(R.string.cmp_criterion_hint)) }, singleLine = true, modifier = Modifier.weight(1f))
                                IconButton(onClick = { viewModel.removeCriterion(c.key) }) { Icon(Icons.Outlined.Close, stringResource(R.string.action_remove_item, c.name)) }
                            }
                            OutlinedTextField(c.group, { viewModel.setCriterion(c.key, group = it) }, label = { Text(stringResource(R.string.cmp_group_hint)) }, singleLine = true, modifier = Modifier.fillMaxWidth())
                            Text(stringResource(R.string.cmp_weight_label, c.weight), style = MaterialTheme.typography.labelLarge)
                            Slider(value = c.weight.toFloat(), onValueChange = { viewModel.setCriterion(c.key, weight = Math.round(it)) }, valueRange = 1f..5f, steps = 3)
                        }
                    }
                }
                item { TextButton(onClick = viewModel::addCriterion) { Text(stringResource(R.string.cmp_add_criterion)) } }
            } else {
                item { SectionHeader(stringResource(R.string.hist_options_header)) }
                items(s.options, key = { it.key }) { o ->
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        OutlinedTextField(o.text, { viewModel.setOption(o.key, it) }, label = { Text(stringResource(R.string.cmp_option_hint)) }, singleLine = true, modifier = Modifier.weight(1f).testTag("tpl_opt_${s.options.indexOf(o)}"))
                        IconButton(onClick = { viewModel.removeOption(o.key) }) { Icon(Icons.Outlined.Close, stringResource(R.string.action_remove_item, o.text)) }
                    }
                }
                item { TextButton(onClick = viewModel::addOption, modifier = Modifier.testTag("tpl_add_option")) { Text(stringResource(R.string.cmp_add_option)) } }
            }
            item { Button(onClick = viewModel::save, modifier = Modifier.fillMaxWidth().testTag("tpl_save")) { Text(stringResource(R.string.action_save)) } }
        }
    }
    if (s.limitReached) TemplateLimitDialog(viewModel::limitShown)
}
