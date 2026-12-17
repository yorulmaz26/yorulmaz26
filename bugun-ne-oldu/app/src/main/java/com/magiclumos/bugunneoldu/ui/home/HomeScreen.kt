package com.magiclumos.bugunneoldu.ui.home

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.MenuBook
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.EditNote
import androidx.compose.material.icons.outlined.MarkEmailUnread
import androidx.compose.material3.Button
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.BrandColors
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.ui.components.EntryCard
import com.magiclumos.bugunneoldu.ui.events.EventCard

@Composable
fun HomeScreen(
    onNewEntry: () -> Unit,
    onOpenEntry: (String) -> Unit,
    onEditEntry: (String) -> Unit,
    onSeeAll: () -> Unit,
    onOpenCapsules: () -> Unit,
    onOpenEvent: (String) -> Unit,
    viewModel: HomeViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(bottom = Spacing.xxl),
        verticalArrangement = Arrangement.spacedBy(Spacing.lg),
    ) {
        item { Header(state) }
        if (state.loading) {
            item { LoadingBox() }
            return@LazyColumn
        }
        if (state.readyCapsules > 0) {
            item {
                AppCard(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = Spacing.screen),
                    onClick = onOpenCapsules,
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Outlined.MarkEmailUnread, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                        Text(
                            stringResource(R.string.home_capsule_ready),
                            style = MaterialTheme.typography.titleSmall,
                            modifier = Modifier.weight(1f).padding(start = Spacing.md),
                        )
                        TextButton(onClick = onOpenCapsules) { Text(stringResource(R.string.home_capsule_ready_action)) }
                    }
                }
            }
        }
        items(state.todayEvents, key = { "ev-" + it.event.id }) { o ->
            EventCard(o.event, { onOpenEvent(o.event.id) }, Modifier.padding(horizontal = Spacing.screen), occurrence = o, showDate = false)
        }
        item { TodayCard(state, onNewEntry, onOpenEntry, Modifier.padding(horizontal = Spacing.screen)) }
        if (state.onThisDay.isNotEmpty()) {
            item { OnThisDaySection(state.today, state.onThisDay, onOpenEntry) }
        }
        state.latestDraft?.let { draft ->
            item {
                AppCard(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = Spacing.screen),
                    onClick = { onEditEntry(draft.id) },
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Outlined.EditNote, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                        Column(Modifier.weight(1f).padding(start = Spacing.md)) {
                            Text(stringResource(R.string.home_continue_draft), style = MaterialTheme.typography.titleSmall)
                            Text(
                                DateFormats.dayMonthYear(draft.entryDate),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                        }
                    }
                }
            }
        }
        if (state.totalCount == 0) {
            item {
                EmptyState(
                    icon = Icons.AutoMirrored.Outlined.MenuBook,
                    title = stringResource(R.string.home_empty_title),
                    message = stringResource(R.string.home_empty_message),
                    action = {
                        Button(onClick = onNewEntry) {
                            Icon(Icons.Outlined.Add, contentDescription = null)
                            Text(stringResource(R.string.home_write_first), modifier = Modifier.padding(start = Spacing.sm))
                        }
                    },
                )
            }
        } else {
            item {
                SectionTitle(
                    stringResource(R.string.home_recent),
                    modifier = Modifier.padding(horizontal = Spacing.screen),
                    trailing = { TextButton(onClick = onSeeAll) { Text(stringResource(R.string.action_see_all)) } },
                )
            }
            items(state.recent, key = { it.id }) { entry ->
                EntryCard(
                    entry = entry,
                    onClick = { onOpenEntry(entry.id) },
                    onToggleFavorite = { viewModel.toggleFavorite(entry) },
                    modifier = Modifier.padding(horizontal = Spacing.screen).animateItem(),
                )
            }
        }
    }
}

@Composable
private fun Header(state: HomeUiState) {
    val greeting = when (state.dayPart) {
        DayPart.MORNING -> R.string.greeting_morning
        DayPart.AFTERNOON -> R.string.greeting_afternoon
        DayPart.EVENING -> R.string.greeting_evening
        DayPart.NIGHT -> R.string.greeting_night
    }
    Box(
        Modifier
            .fillMaxWidth()
            .background(
                Brush.verticalGradient(listOf(MaterialTheme.colorScheme.primaryContainer, MaterialTheme.colorScheme.background)),
            )
            .statusBarsPadding()
            .padding(horizontal = Spacing.screen, vertical = Spacing.lg),
    ) {
        Column {
            Text(
                DateFormats.fullDate(state.today),
                style = MaterialTheme.typography.labelLarge,
                color = MaterialTheme.colorScheme.primary,
            )
            VSpace(Spacing.xs)
            Text(stringResource(greeting), style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(
                stringResource(R.string.home_how_was_today),
                style = MaterialTheme.typography.headlineMedium,
                modifier = Modifier.semantics { heading() },
            )
        }
    }
}

@Composable
private fun TodayCard(
    state: HomeUiState,
    onNewEntry: () -> Unit,
    onOpenEntry: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    AppCard(modifier = modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                Modifier.size(56.dp).background(MaterialTheme.colorScheme.tertiaryContainer, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                val mood = state.todayMood
                if (mood != null) {
                    Text(mood.emoji, fontSize = 28.sp)
                } else {
                    Icon(Icons.Outlined.AutoAwesome, contentDescription = null, tint = MaterialTheme.colorScheme.onTertiaryContainer)
                }
            }
            Column(Modifier.weight(1f).padding(start = Spacing.md)) {
                Text(stringResource(R.string.home_today_mood), style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text(
                    state.todayMood?.let { stringResource(it.labelRes) } ?: stringResource(R.string.home_mood_not_set),
                    style = MaterialTheme.typography.titleMedium,
                )
                Text(
                    if (state.todayEntries.isEmpty()) {
                        stringResource(R.string.home_no_entry_today)
                    } else {
                        pluralStringResource(R.plurals.home_today_count, state.todayEntries.size, state.todayEntries.size)
                    },
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
        state.todayHighlight?.let { (text, entry) ->
            VSpace(Spacing.md)
            AppCard(onClick = { onOpenEntry(entry.id) }, contentPadding = Spacing.md, modifier = Modifier.fillMaxWidth()) {
                Text(stringResource(R.string.home_best_moment), style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.primary)
                Text("“$text”", style = MaterialTheme.typography.bodyMedium, maxLines = 3, overflow = TextOverflow.Ellipsis)
            }
        }
        VSpace(Spacing.md)
        if (state.todayEntries.isEmpty()) {
            Button(onClick = onNewEntry, modifier = Modifier.fillMaxWidth()) {
                Icon(Icons.Outlined.Add, contentDescription = null)
                Text(stringResource(R.string.home_quick_add), modifier = Modifier.padding(start = Spacing.sm))
            }
        } else {
            OutlinedButton(onClick = onNewEntry, modifier = Modifier.fillMaxWidth()) {
                Icon(Icons.Outlined.Add, contentDescription = null)
                Text(stringResource(R.string.home_add_another), modifier = Modifier.padding(start = Spacing.sm))
            }
        }
    }
}
