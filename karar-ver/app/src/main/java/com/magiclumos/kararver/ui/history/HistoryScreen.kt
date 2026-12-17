package com.magiclumos.kararver.ui.history

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.material.icons.outlined.FileDownload
import com.magiclumos.kararver.cloud.Features
import com.magiclumos.kararver.ui.cloud.LocalCloud
import com.magiclumos.kararver.ui.cloud.LocalCloudNav
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Inbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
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
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.EmptyState
import com.magiclumos.kararver.ui.components.formatDateTime
import com.magiclumos.kararver.ui.components.typeName
import com.magiclumos.kararver.ui.components.categoryName
import com.magiclumos.kararver.ui.components.statusName
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material3.TextButton
import com.magiclumos.kararver.ui.home.RecentRow
import kotlinx.coroutines.launch

@Composable
fun HistoryScreen(
    viewModel: HistoryViewModel,
    onBack: () -> Unit,
    onOpen: (Long) -> Unit,
    onStats: () -> Unit = {},
    /** Premium CSV dışa aktarımı; bulut/premium yapılandırılmamışsa null (düğme gösterilmez). */
    exportCsv: (suspend (includeNotes: Boolean) -> String)? = null,
) {
    val cloud = LocalCloud.current
    val cloudNav = LocalCloudNav.current
    val state by viewModel.state.collectAsStateWithLifecycle()
    var pendingDelete by remember { mutableStateOf<DecisionSummaryRow?>(null) }
    val snackbar = remember { SnackbarHostState() }
    val scope = rememberCoroutineScope()
    val context = LocalContext.current

    Scaffold(
        topBar = {
            AppTopBar(stringResource(R.string.hist_title), onBack = onBack, actions = {
                IconButton(onClick = onStats, modifier = Modifier.testTag("hist_stats")) {
                    Icon(Icons.Outlined.BarChart, stringResource(R.string.stats_title))
                }
                if (exportCsv != null && cloud.enabled) {
                    val doneMsg = stringResource(R.string.export_done)
                    val failMsg = stringResource(R.string.export_failed)
                    val launcher = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("text/csv")) { uri ->
                        if (uri != null) scope.launch {
                            val ok = runCatching {
                                val csv = exportCsv(false)
                                withContext(Dispatchers.IO) {
                                    context.contentResolver.openOutputStream(uri)?.use { it.write(csv.toByteArray(Charsets.UTF_8)) } ?: error("no stream")
                                }
                            }.isSuccess
                            snackbar.showSnackbar(if (ok) doneMsg else failMsg)
                        }
                    }
                    IconButton(
                        onClick = {
                            if (cloud.has(Features.ADVANCED_EXPORT)) launcher.launch("karar-ver-gecmis.csv") else cloudNav?.openPremium?.invoke()
                        },
                        modifier = Modifier.testTag("hist_export"),
                    ) { Icon(Icons.Outlined.FileDownload, stringResource(R.string.export_csv)) }
                }
            })
        },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        Box(Modifier.fillMaxSize().padding(padding)) {
            when {
                state.loading -> CircularProgressIndicator(Modifier.align(Alignment.Center))
                state.all.isEmpty() -> EmptyState(
                    Icons.Outlined.Inbox,
                    stringResource(R.string.hist_empty_title),
                    stringResource(R.string.hist_empty_body),
                    Modifier.align(Alignment.Center).testTag("hist_empty"),
                )
                else -> LazyColumn(
                    contentPadding = PaddingValues(16.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                    modifier = Modifier.testTag("hist_list"),
                ) {
                    item {
                        LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            item {
                                FilterChip(selected = state.filter.type == null, onClick = { viewModel.setFilter(null) }, label = { Text(stringResource(R.string.hist_filter_all)) })
                            }
                            items(DecisionType.entries) { t ->
                                FilterChip(selected = state.filter.type == t, onClick = { viewModel.setFilter(if (state.filter.type == t) null else t) }, label = { Text(stringResource(typeName(t))) })
                            }
                        }
                    }
                    item {
                        LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            items(DecisionCategory.entries) { c ->
                                FilterChip(selected = state.filter.category == c, onClick = { viewModel.setCategory(if (state.filter.category == c) null else c) }, label = { Text(stringResource(categoryName(c))) })
                            }
                        }
                    }
                    item {
                        LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            items(DateRange.entries) { r ->
                                FilterChip(selected = state.filter.range == r, onClick = { viewModel.setRange(r) }, label = { Text(stringResource(rangeName(r))) }, modifier = Modifier.testTag("range_${r.name}"))
                            }
                            items(DecisionStatus.entries) { st ->
                                FilterChip(selected = state.filter.status == st, onClick = { viewModel.setStatus(if (state.filter.status == st) null else st) }, label = { Text(stringResource(statusName(st))) })
                            }
                        }
                    }
                    if (state.filter.isActive) {
                        item { TextButton(onClick = viewModel::clearFilters) { Text(stringResource(R.string.hist_clear_filters)) } }
                    }
                    if (state.visible.isEmpty()) {
                        item { Text(stringResource(R.string.hist_empty_filtered), modifier = Modifier.padding(16.dp)) }
                    }
                    items(state.visible, key = { it.id }) { row ->
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(Modifier.weight(1f)) { RecentRow(row) { onOpen(row.id) } }
                            IconButton(onClick = { pendingDelete = row }) {
                                Icon(Icons.Outlined.Delete, stringResource(R.string.action_delete) + ": " + row.title)
                            }
                        }
                        Text(
                            stringResource(R.string.hist_updated, formatDateTime(row.updatedAt)),
                            style = androidx.compose.material3.MaterialTheme.typography.labelSmall,
                            modifier = Modifier.padding(start = 4.dp),
                        )
                    }
                }
            }
        }
    }

    pendingDelete?.let { row ->
        ConfirmDialog(
            title = stringResource(R.string.hist_delete_title),
            body = stringResource(R.string.hist_delete_body, row.title),
            confirmLabel = stringResource(R.string.action_delete),
            destructive = true,
            onConfirm = {
                viewModel.delete(row.id)
                pendingDelete = null
                scope.launch { snackbar.showSnackbar(context.getString(R.string.hist_deleted)) }
            },
            onDismiss = { pendingDelete = null },
        )
    }
}

fun rangeName(r: DateRange): Int = when (r) {
    DateRange.ALL -> R.string.range_all
    DateRange.WEEK -> R.string.range_week
    DateRange.MONTH -> R.string.range_month
    DateRange.YEAR -> R.string.range_year
}
