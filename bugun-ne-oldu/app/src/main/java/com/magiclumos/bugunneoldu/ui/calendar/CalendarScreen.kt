package com.magiclumos.bugunneoldu.ui.calendar

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowLeft
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.EventNote
import androidx.compose.material.icons.outlined.Today
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.DaySummary
import com.magiclumos.bugunneoldu.ui.components.EntryCard
import com.magiclumos.bugunneoldu.ui.events.EventCard
import com.magiclumos.bugunneoldu.core.designsystem.BrandColors
import androidx.compose.material.icons.outlined.Celebration
import androidx.compose.material3.TextButton
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.YearMonth
import java.time.format.TextStyle
import java.time.temporal.WeekFields
import java.util.Locale

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CalendarScreen(
    onOpenEntry: (String) -> Unit,
    onNewEntryForDay: (LocalDate) -> Unit,
    onOpenEvents: () -> Unit,
    onOpenEvent: (String) -> Unit,
    onNewEventForDay: (LocalDate) -> Unit,
    viewModel: CalendarViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    Scaffold(
        contentWindowInsets = WindowInsets(0),
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.nav_calendar)) },
                actions = {
                    IconButton(onClick = onOpenEvents) {
                        Icon(Icons.Outlined.Celebration, contentDescription = stringResource(R.string.cd_open_events))
                    }
                    IconButton(onClick = viewModel::goToToday) {
                        Icon(Icons.Outlined.Today, contentDescription = stringResource(R.string.calendar_go_today))
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
    ) { padding ->
        LazyColumn(
            Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item {
                AppCard(contentPadding = Spacing.md) {
                    MonthHeader(state.month, viewModel::previousMonth, viewModel::nextMonth)
                    MonthGrid(
                        month = state.month,
                        today = state.today,
                        selected = state.selected,
                        days = state.days,
                        eventDays = state.eventDays,
                        onSelect = viewModel::select,
                    )
                }
            }
            item {
                SectionTitle(
                    DateFormats.fullDate(state.selected),
                    trailing = {
                        if (!state.selected.isAfter(state.today)) {
                            OutlinedButton(onClick = { onNewEntryForDay(state.selected) }) {
                                Icon(Icons.Outlined.Add, contentDescription = null, modifier = Modifier.size(18.dp))
                                Text(stringResource(R.string.calendar_add_for_day), modifier = Modifier.padding(start = 4.dp))
                            }
                        }
                    },
                )
            }
            items(state.selectedEvents, key = { "ev-" + it.event.id }) { o ->
                EventCard(o.event, { onOpenEvent(o.event.id) }, occurrence = o, showDate = false)
            }
            item {
                TextButton(onClick = { onNewEventForDay(state.selected) }) {
                    Icon(Icons.Outlined.Celebration, contentDescription = null, modifier = Modifier.size(18.dp))
                    Text(stringResource(R.string.calendar_add_event), modifier = Modifier.padding(start = 4.dp))
                }
            }
            if (!state.loading && state.selectedEntries.isEmpty()) {
                item {
                    EmptyState(
                        icon = Icons.Outlined.EventNote,
                        title = stringResource(R.string.calendar_day_empty_title),
                        message = stringResource(R.string.calendar_day_empty_message),
                    )
                }
            }
            items(state.selectedEntries, key = { it.id }) { entry ->
                EntryCard(
                    entry = entry,
                    onClick = { onOpenEntry(entry.id) },
                    onToggleFavorite = { viewModel.toggleFavorite(entry) },
                    showDate = false,
                )
            }
        }
    }
}

@Composable
private fun MonthHeader(month: YearMonth, onPrev: () -> Unit, onNext: () -> Unit) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        IconButton(onClick = onPrev) {
            Icon(Icons.AutoMirrored.Outlined.KeyboardArrowLeft, contentDescription = stringResource(R.string.calendar_prev_month))
        }
        Text(
            DateFormats.monthYear(month),
            style = MaterialTheme.typography.titleMedium,
            textAlign = TextAlign.Center,
            modifier = Modifier.weight(1f),
        )
        IconButton(onClick = onNext) {
            Icon(Icons.AutoMirrored.Outlined.KeyboardArrowRight, contentDescription = stringResource(R.string.calendar_next_month))
        }
    }
}

@Composable
private fun MonthGrid(
    month: YearMonth,
    today: LocalDate,
    selected: LocalDate,
    days: Map<LocalDate, DaySummary>,
    eventDays: Set<LocalDate>,
    onSelect: (LocalDate) -> Unit,
) {
    val locale = Locale.getDefault()
    val firstDay = WeekFields.of(locale).firstDayOfWeek
    val weekDays = (0 until 7).map { firstDay.plus(it.toLong()) }
    val context = LocalContext.current
    Row(Modifier.fillMaxWidth().padding(vertical = 4.dp)) {
        weekDays.forEach { d ->
            Text(
                d.getDisplayName(TextStyle.SHORT, locale),
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
                modifier = Modifier.weight(1f),
            )
        }
    }
    val first = month.atDay(1)
    val leading = ((first.dayOfWeek.value - firstDay.value) + 7) % 7
    val totalCells = ((leading + month.lengthOfMonth() + 6) / 7) * 7
    (0 until totalCells).chunked(7).forEach { week ->
        Row(Modifier.fillMaxWidth()) {
            week.forEach { cell ->
                val dayNum = cell - leading + 1
                Box(Modifier.weight(1f).aspectRatio(1f).padding(2.dp), contentAlignment = Alignment.Center) {
                    if (dayNum in 1..month.lengthOfMonth()) {
                        val date = month.atDay(dayNum)
                        val summary = days[date]
                        val isSelected = date == selected
                        val isToday = date == today
                        val hasEvent = date in eventDays
                        val description = buildString {
                            append(DateFormats.fullDate(date))
                            if (isToday) append(", ").append(context.getString(R.string.calendar_today))
                            if (summary != null) {
                                append(", ").append(context.resources.getQuantityString(R.plurals.entry_count, summary.count, summary.count))
                                summary.mood?.let { append(", ").append(context.getString(it.labelRes)) }
                            }
                            if (hasEvent) append(", ").append(context.getString(R.string.cd_day_has_event))
                        }
                        Column(
                            Modifier
                                .fillMaxSize()
                                .clip(CircleShape)
                                .background(
                                    when {
                                        isSelected -> MaterialTheme.colorScheme.primary
                                        summary != null -> MaterialTheme.colorScheme.primaryContainer
                                        else -> MaterialTheme.colorScheme.surfaceContainerLowest
                                    },
                                )
                                .then(
                                    if (isToday && !isSelected) Modifier.border(2.dp, MaterialTheme.colorScheme.tertiary, CircleShape)
                                    else Modifier,
                                )
                                .clickable(role = Role.Button) { onSelect(date) }
                                .semantics {
                                    contentDescription = description
                                    this.selected = isSelected
                                },
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.Center,
                        ) {
                            Text(
                                dayNum.toString(),
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = if (isToday || summary != null) FontWeight.Bold else FontWeight.Normal,
                                color = when {
                                    isSelected -> MaterialTheme.colorScheme.onPrimary
                                    else -> MaterialTheme.colorScheme.onSurface
                                },
                                maxLines = 1,
                            )
                            if (summary != null) {
                                val mood = summary.mood
                                if (mood != null) {
                                    Text(mood.emoji, fontSize = 10.sp, lineHeight = 11.sp, maxLines = 1)
                                } else {
                                    Box(
                                        Modifier
                                            .size(5.dp)
                                            .background(
                                                if (isSelected) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.primary,
                                                CircleShape,
                                            ),
                                    )
                                }
                            }
                        }
                        if (hasEvent) {
                            // Önemli olay işareti: günlük kayıtlarından ayrı, sıcak vurgu renginde köşe rozeti.
                            Box(
                                Modifier
                                    .align(Alignment.TopEnd)
                                    .size(9.dp)
                                    .background(MaterialTheme.colorScheme.tertiary, CircleShape)
                                    .border(1.dp, MaterialTheme.colorScheme.surface, CircleShape),
                            )
                        }
                    }
                }
            }
        }
    }
}
