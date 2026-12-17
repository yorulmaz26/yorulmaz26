package com.magiclumos.kararver.ui.home

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Casino
import androidx.compose.material.icons.outlined.History
import androidx.compose.material.icons.outlined.HelpOutline
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material.icons.outlined.Tune
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.SectionHeader
import com.magiclumos.kararver.ui.components.TypeLabel
import com.magiclumos.kararver.ui.components.categoryName
import com.magiclumos.kararver.ui.components.statusName
import androidx.compose.material.icons.outlined.Balance
import androidx.compose.material.icons.outlined.NotificationsActive

@Composable
fun HomeScreen(
    viewModel: HomeViewModel,
    onQuickPick: () -> Unit,
    onYesNo: () -> Unit,
    onCompare: () -> Unit,
    onHistory: () -> Unit,
    onSettings: () -> Unit,
    onTemplate: (QuickTemplate) -> Unit,
    onOpenDecision: (Long) -> Unit,
    onProsCons: () -> Unit = {},
    onTemplates: () -> Unit = {},
) {
    val recent by viewModel.recent.collectAsStateWithLifecycle()
    val due by viewModel.dueReviews.collectAsStateWithLifecycle()
    Scaffold(
        topBar = {
            AppTopBar(stringResource(R.string.app_name), actions = {
                IconButton(onClick = onSettings, modifier = Modifier.testTag("home_settings")) {
                    Icon(Icons.Outlined.Settings, stringResource(R.string.action_settings))
                }
            })
        },
    ) { padding ->
        LazyColumn(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .testTag("home_list"),
            contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            item { Text(stringResource(R.string.home_greeting), style = MaterialTheme.typography.headlineSmall) }
            if (due.isNotEmpty()) {
                item {
                    Card(
                        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.primaryContainer),
                        modifier = Modifier.fillMaxWidth().testTag("home_due_reviews"),
                    ) {
                        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(Icons.Outlined.NotificationsActive, null)
                                Spacer(Modifier.width(8.dp))
                                Text(stringResource(R.string.home_due_reviews), style = MaterialTheme.typography.titleMedium)
                            }
                            due.forEach { d ->
                                TextButton(onClick = { onOpenDecision(d.id) }) { Text(stringResource(R.string.home_due_item, d.title)) }
                            }
                        }
                    }
                }
            }
            item { SectionHeader(stringResource(R.string.home_section_luck)) }
            item {
                EntryCard(Icons.Outlined.Casino, R.string.home_quick_pick, R.string.home_quick_pick_desc, "home_quick_pick", MaterialTheme.colorScheme.secondaryContainer, MaterialTheme.colorScheme.onSecondaryContainer, onQuickPick)
            }
            item {
                EntryCard(Icons.Outlined.HelpOutline, R.string.home_yes_no, R.string.home_yes_no_desc, "home_yes_no", MaterialTheme.colorScheme.secondaryContainer, MaterialTheme.colorScheme.onSecondaryContainer, onYesNo)
            }
            item { SectionHeader(stringResource(R.string.home_section_think)) }
            item {
                EntryCard(Icons.Outlined.Tune, R.string.home_compare, R.string.home_compare_desc, "home_compare", MaterialTheme.colorScheme.tertiaryContainer, MaterialTheme.colorScheme.onTertiaryContainer, onCompare)
            }
            item {
                EntryCard(Icons.Outlined.Balance, R.string.home_pros_cons, R.string.home_pros_cons_desc, "home_pros_cons", MaterialTheme.colorScheme.tertiaryContainer, MaterialTheme.colorScheme.onTertiaryContainer, onProsCons)
            }
            item {
                EntryCard(Icons.Outlined.History, R.string.home_history, R.string.home_history_desc, "home_history", MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.onSurface, onHistory)
            }
            item {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    SectionHeader(stringResource(R.string.home_templates), Modifier.weight(1f))
                    TextButton(onClick = onTemplates, modifier = Modifier.testTag("home_templates")) { Text(stringResource(R.string.tpl_manage)) }
                }
            }
            item {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(QuickTemplate.entries) { t ->
                        AssistChip(
                            onClick = { onTemplate(t) },
                            label = { Text(stringResource(t.title)) },
                            leadingIcon = {
                                Icon(
                                    when (t.kind) {
                                        com.magiclumos.kararver.data.db.TemplateKind.QUICK_PICK -> Icons.Outlined.Casino
                                        com.magiclumos.kararver.data.db.TemplateKind.COMPARE -> Icons.Outlined.Tune
                                        com.magiclumos.kararver.data.db.TemplateKind.PROS_CONS -> Icons.Outlined.Balance
                                    },
                                    null, Modifier.size(18.dp),
                                )
                            },
                        )
                    }
                }
            }
            val list = recent
            if (!list.isNullOrEmpty()) {
                item {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        SectionHeader(stringResource(R.string.home_recent), Modifier.weight(1f))
                        TextButton(onClick = onHistory) { Text(stringResource(R.string.home_see_all)) }
                    }
                }
                items(list, key = { it.id }) { row -> RecentRow(row) { onOpenDecision(row.id) } }
            }
            item { Spacer(Modifier.height(24.dp)) }
        }
    }
}

@Composable
private fun EntryCard(
    icon: ImageVector,
    title: Int,
    desc: Int,
    tag: String,
    container: Color,
    content: Color,
    onClick: () -> Unit,
) {
    Card(
        onClick = onClick,
        colors = CardDefaults.cardColors(containerColor = container, contentColor = content),
        modifier = Modifier
            .fillMaxWidth()
            .heightIn(min = 72.dp)
            .testTag(tag),
    ) {
        Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(icon, null, Modifier.size(32.dp))
            Spacer(Modifier.width(16.dp))
            Column {
                Text(stringResource(title), style = MaterialTheme.typography.titleMedium)
                Text(stringResource(desc), style = MaterialTheme.typography.bodyMedium)
            }
        }
    }
}

@Composable
fun RecentRow(row: DecisionSummaryRow, onClick: () -> Unit) {
    Card(
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest),
        modifier = Modifier
            .fillMaxWidth()
            .clickable(role = Role.Button, onClick = onClick),
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                TypeLabel(row.type)
                Spacer(Modifier.width(8.dp))
                Text(
                    stringResource(statusName(row.status)) + " · " + stringResource(categoryName(row.category)),
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            Text(row.title, style = MaterialTheme.typography.titleMedium)
            val result = row.finalChoice ?: row.lastResult
            if (result != null) {
                Text(
                    if (row.finalChoice != null) stringResource(R.string.hist_final_choice, result)
                    else if (row.lastResultTie == true) stringResource(R.string.hist_tie) + ": " + result
                    else stringResource(R.string.hist_result, result),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}
