package com.magiclumos.bugunneoldu.ui.book

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.selection.toggleable
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowLeft
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material.icons.outlined.PictureAsPdf
import androidx.compose.material.icons.outlined.Save
import androidx.compose.material.icons.outlined.Share
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.DialogProperties
import androidx.core.content.FileProvider
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.text.MediaFormats
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import com.magiclumos.bugunneoldu.ui.components.entryHeadline
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor

const val EXPORTS_AUTHORITY_SUFFIX = ".exports"

@Composable
fun MemoryBookScreen(onBack: () -> Unit, viewModel: MemoryBookViewModel = hiltViewModel()) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current
    val snackbar = remember { SnackbarHostState() }
    val saveLauncher = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/pdf")) { uri ->
        uri?.let(viewModel::saveTo)
    }

    LaunchedEffect(state.message) {
        val m = state.message ?: return@LaunchedEffect
        snackbar.showSnackbar(context.getString(m))
        viewModel.messageShown()
    }

    Scaffold(
        topBar = { BackTopBar(stringResource(R.string.book_title), onBack) },
        snackbarHost = { SnackbarHost(snackbar) },
        bottomBar = {
            val ready = state.phase as? BookPhase.Ready
            Surface(tonalElevation = 2.dp, color = MaterialTheme.colorScheme.surface) {
                Column(Modifier.fillMaxWidth().navigationBarsPadding().padding(Spacing.lg)) {
                    if (ready != null) {
                        Text(
                            stringResource(R.string.book_ready, ready.file.name, MediaFormats.size(ready.file.length())),
                            style = MaterialTheme.typography.bodyMedium,
                        )
                        Text(
                            stringResource(R.string.book_privacy_note),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.padding(top = 4.dp, bottom = Spacing.sm),
                        )
                        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                            Button(
                                onClick = {
                                    suppressLock()
                                    saveLauncher.launch(ready.file.name)
                                },
                                modifier = Modifier.weight(1f).heightIn(min = 48.dp),
                            ) {
                                Icon(Icons.Outlined.Save, contentDescription = null)
                                Text(stringResource(R.string.book_save), Modifier.padding(start = Spacing.sm))
                            }
                            OutlinedButton(
                                onClick = {
                                    val uri = FileProvider.getUriForFile(context, context.packageName + EXPORTS_AUTHORITY_SUFFIX, ready.file)
                                    val send = Intent(Intent.ACTION_SEND).apply {
                                        type = "application/pdf"
                                        putExtra(Intent.EXTRA_STREAM, uri)
                                        clipData = ClipData.newRawUri(ready.file.name, uri)
                                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                    }
                                    suppressLock()
                                    try {
                                        context.startActivity(Intent.createChooser(send, context.getString(R.string.book_share)))
                                    } catch (e: ActivityNotFoundException) {
                                        // Paylaşım hedefi yoksa kullanıcı "Kaydet" ile devam edebilir.
                                    }
                                },
                                modifier = Modifier.weight(1f).heightIn(min = 48.dp),
                            ) {
                                Icon(Icons.Outlined.Share, contentDescription = null)
                                Text(stringResource(R.string.book_share), Modifier.padding(start = Spacing.sm))
                            }
                        }
                    } else {
                        Button(
                            onClick = viewModel::generate,
                            enabled = !state.loading && state.selected.isNotEmpty(),
                            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                        ) {
                            Icon(Icons.Outlined.PictureAsPdf, contentDescription = null)
                            Text(
                                pluralStringResource(R.plurals.book_create, state.selected.size, state.selected.size),
                                Modifier.padding(start = Spacing.sm),
                            )
                        }
                    }
                }
            }
        },
    ) { padding ->
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.lg),
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            item { OptionsCard(state, viewModel) }
            when {
                state.loading -> item { LoadingBox() }
                state.entries.isEmpty() -> item {
                    EmptyState(
                        icon = Icons.Outlined.PictureAsPdf,
                        title = stringResource(R.string.book_empty_title),
                        message = stringResource(if (state.favoritesOnly) R.string.book_empty_favorites else R.string.book_empty_message),
                    )
                }
                else -> {
                    item {
                        SectionTitle(
                            stringResource(R.string.book_selected_count, state.selected.size, state.entries.size),
                            modifier = Modifier.padding(top = Spacing.sm),
                        ) {
                            val all = state.excluded.isEmpty()
                            TextButton(onClick = { viewModel.selectAll(!all) }) {
                                Text(stringResource(if (all) R.string.book_select_none else R.string.book_select_all))
                            }
                        }
                    }
                    items(state.entries, key = { it.id }) { entry ->
                        EntrySelectRow(entry, selected = entry.id !in state.excluded) { viewModel.toggle(entry.id) }
                    }
                }
            }
        }
    }

    (state.phase as? BookPhase.Generating)?.let { g ->
        AlertDialog(
            onDismissRequest = {},
            properties = DialogProperties(dismissOnBackPress = false, dismissOnClickOutside = false),
            title = { Text(stringResource(R.string.book_generating)) },
            text = {
                Column {
                    LinearProgressIndicator(
                        progress = { if (g.total == 0) 0f else g.done.toFloat() / g.total },
                        modifier = Modifier.fillMaxWidth(),
                    )
                    Text(
                        stringResource(R.string.book_progress, g.done, g.total),
                        style = MaterialTheme.typography.bodyMedium,
                        modifier = Modifier.padding(top = Spacing.sm),
                    )
                }
            },
            confirmButton = {},
            dismissButton = { TextButton(onClick = viewModel::cancel) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun OptionsCard(state: MemoryBookState, viewModel: MemoryBookViewModel) {
    AppCard(Modifier.fillMaxWidth()) {
        SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth()) {
            BookPeriod.entries.forEachIndexed { i, p ->
                SegmentedButton(
                    selected = state.period == p,
                    onClick = { viewModel.setPeriod(p) },
                    shape = SegmentedButtonDefaults.itemShape(i, BookPeriod.entries.size),
                ) {
                    Text(stringResource(if (p == BookPeriod.MONTH) R.string.book_period_month else R.string.book_period_year))
                }
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth().padding(top = Spacing.sm)) {
            IconButton(onClick = viewModel::previous) {
                Icon(Icons.AutoMirrored.Outlined.KeyboardArrowLeft, stringResource(R.string.book_previous_period))
            }
            Text(
                viewModel.periodLabel(state),
                style = MaterialTheme.typography.titleMedium,
                textAlign = TextAlign.Center,
                modifier = Modifier.weight(1f),
            )
            val atEnd = if (state.period == BookPeriod.MONTH) state.month >= viewModel.maxMonth else state.year >= viewModel.maxMonth.year
            IconButton(onClick = viewModel::next, enabled = !atEnd) {
                Icon(Icons.AutoMirrored.Outlined.KeyboardArrowRight, stringResource(R.string.book_next_period))
            }
        }
        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
        SwitchLine(stringResource(R.string.book_favorites_only), state.favoritesOnly, viewModel::setFavoritesOnly)
        SwitchLine(stringResource(R.string.book_include_photos), state.includePhotos, viewModel::setIncludePhotos)
        if (state.includePhotos) {
            Text(
                stringResource(R.string.book_photos_note, MemoryBookState.MAX_PHOTOS_PER_ENTRY),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
    }
}

@Composable
private fun SwitchLine(label: String, checked: Boolean, onChange: (Boolean) -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
            .toggleable(value = checked, role = Role.Switch, onValueChange = onChange),
    ) {
        Text(label, style = MaterialTheme.typography.bodyLarge, modifier = Modifier.weight(1f))
        Switch(checked = checked, onCheckedChange = null)
    }
}

@Composable
private fun EntrySelectRow(entry: JournalEntry, selected: Boolean, onToggle: () -> Unit) {
    val stateText = stringResource(if (selected) R.string.book_state_included else R.string.book_state_excluded)
    AppCard(
        Modifier.fillMaxWidth()
            .toggleable(value = selected, role = Role.Checkbox, onValueChange = { onToggle() })
            .semantics { stateDescription = stateText },
        contentPadding = Spacing.md,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Checkbox(checked = selected, onCheckedChange = null)
            Column(Modifier.weight(1f).padding(start = Spacing.md)) {
                Text(DateFormats.fullDate(entry.entryDate), style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.primary)
                Text(entryHeadline(entry), style = MaterialTheme.typography.bodyLarge, maxLines = 2, overflow = TextOverflow.Ellipsis)
                if (entry.photos.isNotEmpty()) {
                    Text(
                        pluralStringResource(R.plurals.book_photo_count, entry.photos.size, entry.photos.size),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
        }
    }
}
