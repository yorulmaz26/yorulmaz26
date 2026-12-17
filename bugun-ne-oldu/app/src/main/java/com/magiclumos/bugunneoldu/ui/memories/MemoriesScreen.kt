package com.magiclumos.bugunneoldu.ui.memories

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Clear
import androidx.compose.material.icons.outlined.DateRange
import androidx.compose.material.icons.outlined.Favorite
import androidx.compose.material.icons.outlined.FilterAltOff
import androidx.compose.material.icons.outlined.Mood
import androidx.compose.material.icons.outlined.Photo
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material.icons.outlined.SearchOff
import androidx.compose.material.icons.outlined.AutoStories
import androidx.compose.material3.Button
import androidx.compose.material3.DateRangePicker
import androidx.compose.material3.DatePickerDialog
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material.icons.outlined.HourglassTop
import androidx.compose.material.icons.outlined.PictureAsPdf
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.rememberDateRangePickerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.paging.LoadState
import androidx.paging.compose.collectAsLazyPagingItems
import androidx.paging.compose.itemKey
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.core.time.LocalDates
import com.magiclumos.bugunneoldu.domain.EntryFilter
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.ui.components.EntryCard

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MemoriesScreen(
    onOpenEntry: (String) -> Unit,
    onNewEntry: () -> Unit,
    onOpenCapsules: () -> Unit,
    onOpenBook: () -> Unit,
    onOpenEvent: (String) -> Unit,
    viewModel: MemoriesViewModel = hiltViewModel(),
) {
    val filter by viewModel.filter.collectAsStateWithLifecycle()
    val items = viewModel.items.collectAsLazyPagingItems()
    var showRange by rememberSaveable { mutableStateOf(false) }
    val focus = LocalFocusManager.current

    Scaffold(
        contentWindowInsets = WindowInsets(0),
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.nav_memories)) },
                actions = {
                    IconButton(onClick = onOpenBook) {
                        Icon(Icons.Outlined.PictureAsPdf, contentDescription = stringResource(R.string.cd_open_book))
                    }
                    IconButton(onClick = onOpenCapsules) {
                        Icon(Icons.Outlined.HourglassTop, contentDescription = stringResource(R.string.cd_open_capsules))
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(padding)) {
            OutlinedTextField(
                value = filter.query,
                onValueChange = viewModel::setQuery,
                leadingIcon = { Icon(Icons.Outlined.Search, contentDescription = null) },
                trailingIcon = {
                    if (filter.query.isNotEmpty()) {
                        IconButton(onClick = { viewModel.setQuery("") }) {
                            Icon(Icons.Outlined.Clear, contentDescription = stringResource(R.string.memories_clear_search))
                        }
                    }
                },
                placeholder = { Text(stringResource(R.string.memories_search_hint)) },
                singleLine = true,
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
                keyboardActions = KeyboardActions(onSearch = { focus.clearFocus() }),
                shape = MaterialTheme.shapes.large,
                modifier = Modifier.fillMaxWidth().padding(horizontal = Spacing.screen),
            )
            FilterRow(filter, viewModel, onPickRange = { showRange = true })
            val refresh = items.loadState.refresh
            when {
                refresh is LoadState.Loading && items.itemCount == 0 -> LoadingBox()
                refresh is LoadState.Error -> EmptyState(
                    icon = Icons.Outlined.SearchOff,
                    title = stringResource(R.string.error_generic_title),
                    message = stringResource(R.string.error_load_failed),
                    action = { Button(onClick = { items.retry() }) { Text(stringResource(R.string.action_retry)) } },
                )
                items.itemCount == 0 && refresh is LoadState.NotLoading -> {
                    if (filter.isActive) {
                        EmptyState(
                            icon = Icons.Outlined.SearchOff,
                            title = stringResource(R.string.memories_no_results_title),
                            message = stringResource(R.string.memories_no_results_message),
                            action = {
                                TextButton(onClick = { viewModel.setQuery(""); viewModel.clearAll() }) {
                                    Text(stringResource(R.string.memories_clear_filters))
                                }
                            },
                        )
                    } else {
                        EmptyState(
                            icon = Icons.Outlined.AutoStories,
                            title = stringResource(R.string.memories_empty_title),
                            message = stringResource(R.string.memories_empty_message),
                            action = { Button(onClick = onNewEntry) { Text(stringResource(R.string.home_write_first)) } },
                        )
                    }
                }
                else -> LazyColumn(
                    contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
                    verticalArrangement = Arrangement.spacedBy(Spacing.md),
                    modifier = Modifier.fillMaxSize(),
                ) {
                    items(
                        count = items.itemCount,
                        key = items.itemKey {
                            when (it) {
                                is MemoryItem.MonthHeader -> "h-${it.month}"
                                is MemoryItem.Entry -> it.entry.id
                                is MemoryItem.Event -> "e-${it.event.id}"
                                is MemoryItem.Separator -> it.key
                            }
                        },
                        contentType = { i -> if (items.peek(i) is MemoryItem.Entry) 1 else 0 },
                    ) { index ->
                        when (val item = items[index]) {
                            null -> Box(Modifier.fillMaxWidth().padding(40.dp))
                            is MemoryItem.Separator -> Column(verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
                                item.parts.forEach { TimelineItem(it, onOpenEntry, onOpenEvent, viewModel::toggleFavorite) }
                            }
                            else -> TimelineItem(item, onOpenEntry, onOpenEvent, viewModel::toggleFavorite)
                        }
                    }
                }
            }
        }
    }

    if (showRange) {
        val state = rememberDateRangePickerState(
            initialSelectedStartDateMillis = filter.from?.let(LocalDates::toPickerMillis),
            initialSelectedEndDateMillis = filter.to?.let(LocalDates::toPickerMillis),
        )
        DatePickerDialog(
            onDismissRequest = { showRange = false },
            confirmButton = {
                TextButton(
                    onClick = {
                        val from = state.selectedStartDateMillis?.let(LocalDates::fromPickerMillis)
                        val to = state.selectedEndDateMillis?.let(LocalDates::fromPickerMillis) ?: from
                        viewModel.setRange(from, to)
                        showRange = false
                    },
                    enabled = state.selectedStartDateMillis != null,
                ) { Text(stringResource(R.string.action_apply)) }
            },
            dismissButton = {
                TextButton(onClick = { viewModel.setRange(null, null); showRange = false }) {
                    Text(stringResource(R.string.action_clear))
                }
            },
        ) {
            DateRangePicker(state = state, modifier = Modifier.weight(1f))
        }
    }
}

@Composable
private fun FilterRow(filter: EntryFilter, viewModel: MemoriesViewModel, onPickRange: () -> Unit) {
    var moodMenu by rememberSaveable { mutableStateOf(false) }
    LazyRow(
        contentPadding = PaddingValues(horizontal = Spacing.screen, vertical = Spacing.sm),
        horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
    ) {
        item {
            FilterChip(
                selected = !filter.favoritesOnly && !filter.photosOnly && filter.mood == null && filter.from == null,
                onClick = viewModel::clearAll,
                label = { Text(stringResource(R.string.filter_all)) },
            )
        }
        item {
            FilterChip(
                selected = filter.favoritesOnly,
                onClick = viewModel::toggleFavorites,
                label = { Text(stringResource(R.string.filter_favorites)) },
                leadingIcon = { Icon(Icons.Outlined.Favorite, contentDescription = null) },
            )
        }
        item {
            FilterChip(
                selected = filter.photosOnly,
                onClick = viewModel::togglePhotos,
                label = { Text(stringResource(R.string.filter_photos)) },
                leadingIcon = { Icon(Icons.Outlined.Photo, contentDescription = null) },
            )
        }
        item {
            Box {
                FilterChip(
                    selected = filter.mood != null,
                    onClick = { moodMenu = true },
                    label = {
                        Text(filter.mood?.let { "${it.emoji} ${stringResource(it.labelRes)}" } ?: stringResource(R.string.filter_mood))
                    },
                    leadingIcon = if (filter.mood == null) {
                        { Icon(Icons.Outlined.Mood, contentDescription = null) }
                    } else null,
                )
                DropdownMenu(expanded = moodMenu, onDismissRequest = { moodMenu = false }) {
                    DropdownMenuItem(
                        text = { Text(stringResource(R.string.filter_any_mood)) },
                        onClick = { viewModel.setMood(null); moodMenu = false },
                        leadingIcon = { Icon(Icons.Outlined.FilterAltOff, contentDescription = null) },
                    )
                    Mood.entries.forEach { m ->
                        DropdownMenuItem(
                            text = { Text("${m.emoji}  ${stringResource(m.labelRes)}") },
                            onClick = { viewModel.setMood(m); moodMenu = false },
                        )
                    }
                }
            }
        }
        item {
            FilterChip(
                selected = filter.from != null,
                onClick = onPickRange,
                label = {
                    val from = filter.from
                    val to = filter.to
                    Text(
                        if (from == null) stringResource(R.string.filter_date_range)
                        else if (to == null || to == from) DateFormats.shortDate(from)
                        else "${DateFormats.shortDate(from)} – ${DateFormats.shortDate(to)}",
                    )
                },
                leadingIcon = { Icon(Icons.Outlined.DateRange, contentDescription = null) },
            )
        }
    }
}

@Composable
private fun TimelineItem(
    item: MemoryItem,
    onOpenEntry: (String) -> Unit,
    onOpenEvent: (String) -> Unit,
    onToggleFavorite: (com.magiclumos.bugunneoldu.domain.JournalEntry) -> Unit,
) {
    when (item) {
        is MemoryItem.MonthHeader -> Text(
            DateFormats.monthYear(item.month),
            style = MaterialTheme.typography.titleMedium,
            color = MaterialTheme.colorScheme.primary,
            modifier = Modifier.padding(top = Spacing.sm).semantics { heading() },
        )
        is MemoryItem.Entry -> EntryCard(
            entry = item.entry,
            onClick = { onOpenEntry(item.entry.id) },
            onToggleFavorite = { onToggleFavorite(item.entry) },
        )
        is MemoryItem.Event -> com.magiclumos.bugunneoldu.ui.events.EventCard(item.event, { onOpenEvent(item.event.id) })
        is MemoryItem.Separator -> Unit
    }
}
