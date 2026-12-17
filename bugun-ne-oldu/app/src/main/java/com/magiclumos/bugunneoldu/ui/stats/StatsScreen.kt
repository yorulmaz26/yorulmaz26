package com.magiclumos.bugunneoldu.ui.stats

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowLeft
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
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
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.Stats
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import java.time.Month
import java.time.format.TextStyle
import java.util.Locale

@Composable
fun StatsScreen(onBack: () -> Unit, viewModel: StatsViewModel = hiltViewModel()) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    Scaffold(topBar = { BackTopBar(stringResource(R.string.stats_title), onBack) }) { padding ->
        val stats = state.stats
        when {
            state.loading || stats == null -> LoadingBox(Modifier.padding(padding))
            !stats.hasData -> EmptyState(
                icon = Icons.Outlined.BarChart,
                title = stringResource(R.string.stats_empty_title),
                message = stringResource(R.string.stats_empty_message),
                modifier = Modifier.padding(padding),
            )
            else -> LazyColumn(
                modifier = Modifier.fillMaxSize().padding(padding),
                contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
                verticalArrangement = Arrangement.spacedBy(Spacing.md),
            ) {
                item { SummaryTiles(stats) }
                item { StreakCard(stats) }
                item { MonthlyCard(stats, state.year, viewModel.currentYear, viewModel::previousYear, viewModel::nextYear) }
                if (stats.yearly.size > 1) item { YearlyCard(stats) }
                item { MoodCard(stats) }
                item { DefinitionsCard() }
            }
        }
    }
}

@Composable
private fun SummaryTiles(stats: Stats) {
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            StatTile(stats.total.toString(), stringResource(R.string.stats_total), Modifier.weight(1f))
            StatTile(stats.daysWritten.toString(), stringResource(R.string.stats_days), Modifier.weight(1f))
        }
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            StatTile(stats.photoEntries.toString(), stringResource(R.string.stats_photo_entries), Modifier.weight(1f))
            StatTile(stats.favorites.toString(), stringResource(R.string.stats_favorites), Modifier.weight(1f))
        }
        stats.firstDate?.let {
            Text(
                stringResource(R.string.stats_since, DateFormats.dayMonthYear(it)),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
    }
}

@Composable
private fun StatTile(value: String, label: String, modifier: Modifier = Modifier) {
    AppCard(modifier.clearAndSetSemantics { contentDescription = "$label: $value" }) {
        Text(value, style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.SemiBold)
        Text(label, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
private fun StreakCard(stats: Stats) {
    AppCard(Modifier.fillMaxWidth()) {
        SectionTitle(stringResource(R.string.stats_streak_title))
        Row(Modifier.fillMaxWidth().padding(top = Spacing.sm)) {
            Column(Modifier.weight(1f).semantics(mergeDescendants = true) {}) {
                Text(
                    pluralStringResource(R.plurals.stats_days_count, stats.currentStreak, stats.currentStreak),
                    style = MaterialTheme.typography.titleLarge,
                )
                Text(stringResource(R.string.stats_streak_current), style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            Column(Modifier.weight(1f).semantics(mergeDescendants = true) {}) {
                Text(
                    pluralStringResource(R.plurals.stats_days_count, stats.longestStreak, stats.longestStreak),
                    style = MaterialTheme.typography.titleLarge,
                )
                Text(stringResource(R.string.stats_streak_longest), style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
        Text(
            stringResource(if (stats.currentStreak == 0) R.string.stats_streak_zero else R.string.stats_streak_note),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.padding(top = Spacing.sm),
        )
    }
}

private fun monthShort(index: Int): String =
    Month.of(index + 1).getDisplayName(TextStyle.SHORT, Locale.getDefault())

private fun monthLong(index: Int): String =
    Month.of(index + 1).getDisplayName(TextStyle.FULL_STANDALONE, Locale.getDefault())

@Composable
private fun MonthlyCard(stats: Stats, year: Int, currentYear: Int, onPrev: () -> Unit, onNext: () -> Unit) {
    val counts = stats.monthlyByYear[year] ?: List(12) { 0 }
    var showTable by rememberSaveable { mutableStateOf(false) }
    val firstYear = stats.yearly.firstOrNull()?.first ?: currentYear
    AppCard(Modifier.fillMaxWidth()) {
        SectionTitle(stringResource(R.string.stats_monthly_title))
        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
            IconButton(onClick = onPrev, enabled = year > firstYear) {
                Icon(Icons.AutoMirrored.Outlined.KeyboardArrowLeft, stringResource(R.string.stats_prev_year))
            }
            Text(year.toString(), style = MaterialTheme.typography.titleMedium, textAlign = TextAlign.Center, modifier = Modifier.weight(1f))
            IconButton(onClick = onNext, enabled = year < currentYear) {
                Icon(Icons.AutoMirrored.Outlined.KeyboardArrowRight, stringResource(R.string.stats_next_year))
            }
        }
        val total = counts.sum()
        if (total == 0) {
            Text(
                stringResource(R.string.stats_monthly_none, year),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(vertical = Spacing.md),
            )
        } else {
            val peak = counts.indices.maxBy { counts[it] }
            val summary = stringResource(R.string.stats_monthly_summary, year, total, monthLong(peak), counts[peak])
            SingleSeriesBars(
                values = counts,
                labels = List(12) { monthShort(it).take(3) },
                description = summary,
                modifier = Modifier.fillMaxWidth().height(180.dp).padding(top = Spacing.sm),
            )
            Text(summary, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(top = Spacing.sm))
            TextButton(onClick = { showTable = !showTable }) {
                Text(stringResource(if (showTable) R.string.stats_hide_table else R.string.stats_show_table))
            }
            if (showTable) {
                ValueTable(counts.indices.map { monthLong(it) to counts[it] })
            }
        }
    }
}

@Composable
private fun YearlyCard(stats: Stats) {
    val values = stats.yearly.map { it.second }
    val summary = stats.yearly.joinToString { "${it.first}: ${it.second}" }
    AppCard(Modifier.fillMaxWidth()) {
        SectionTitle(stringResource(R.string.stats_yearly_title))
        SingleSeriesBars(
            values = values,
            labels = stats.yearly.map { it.first.toString() },
            description = stringResource(R.string.stats_yearly_desc, summary),
            modifier = Modifier.fillMaxWidth().height(160.dp).padding(top = Spacing.sm),
        )
    }
}

@Composable
private fun MoodCard(stats: Stats) {
    AppCard(Modifier.fillMaxWidth()) {
        SectionTitle(stringResource(R.string.stats_mood_title))
        if (!stats.hasEnoughMoodData) {
            Text(
                stringResource(R.string.stats_mood_insufficient, Stats.MIN_MOOD_ENTRIES),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(top = Spacing.sm),
            )
            return@AppCard
        }
        Text(
            stringResource(R.string.stats_mood_based_on, stats.moodTagged),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.padding(vertical = Spacing.sm),
        )
        val max = stats.moodCounts.maxOf { it.second }.coerceAtLeast(1)
        val barColor = MaterialTheme.colorScheme.primary
        val track = MaterialTheme.colorScheme.surfaceVariant
        stats.moodCounts.forEach { (mood, count) ->
            val label = stringResource(mood.labelRes)
            val pct = count * 100 / stats.moodTagged
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp)
                    .clearAndSetSemantics { contentDescription = "$label: $count (%$pct)" },
            ) {
                Text("${mood.emoji} $label", style = MaterialTheme.typography.bodyMedium, modifier = Modifier.width(130.dp))
                Canvas(Modifier.weight(1f).height(12.dp)) {
                    drawRoundRect(track, cornerRadius = CornerRadius(6.dp.toPx()))
                    drawRoundRect(barColor, size = Size(size.width * count / max, size.height), cornerRadius = CornerRadius(6.dp.toPx()))
                }
                Text("$count", style = MaterialTheme.typography.bodyMedium, textAlign = TextAlign.End, modifier = Modifier.width(40.dp))
            }
        }
        Text(
            stringResource(R.string.stats_mood_disclaimer),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.padding(top = Spacing.sm),
        )
    }
}

@Composable
private fun DefinitionsCard() {
    AppCard(Modifier.fillMaxWidth()) {
        SectionTitle(stringResource(R.string.stats_definitions_title))
        Text(
            stringResource(R.string.stats_definitions),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.padding(top = Spacing.sm),
        )
    }
}

@Composable
private fun ValueTable(rows: List<Pair<String, Int>>) {
    Column {
        rows.forEachIndexed { i, (label, value) ->
            if (i > 0) HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
            Row(Modifier.fillMaxWidth().padding(vertical = 6.dp).semantics(mergeDescendants = true) {}) {
                Text(label, style = MaterialTheme.typography.bodyMedium, modifier = Modifier.weight(1f))
                Text(value.toString(), style = MaterialTheme.typography.bodyMedium)
            }
        }
    }
}

/**
 * Tek seri çubuk grafik: tek renk (marka moru), 4dp yuvarlatılmış uçlar tabana oturur, çubuklar arası boşluk,
 * hafif taban çizgisi, yalnızca en yüksek değerin etiketi. Ekran okuyucu için özet açıklama; değerler tablodan okunabilir.
 */
@Composable
private fun SingleSeriesBars(values: List<Int>, labels: List<String>, description: String, modifier: Modifier = Modifier) {
    val barColor = MaterialTheme.colorScheme.primary
    val axis = MaterialTheme.colorScheme.outlineVariant
    val max = values.maxOrNull()?.coerceAtLeast(1) ?: 1
    val peak = values.indices.maxByOrNull { values[it] } ?: -1
    Column(modifier.clearAndSetSemantics { contentDescription = description }) {
        Box(Modifier.fillMaxWidth().weight(1f)) {
            Canvas(Modifier.fillMaxSize().padding(top = 20.dp)) {
                val n = values.size
                val slot = size.width / n
                val barW = (slot * 0.6f).coerceAtMost(28.dp.toPx())
                val r = 4.dp.toPx()
                values.forEachIndexed { i, v ->
                    if (v <= 0) return@forEachIndexed
                    val h = (size.height * v / max).coerceAtLeast(2.dp.toPx())
                    val left = slot * i + (slot - barW) / 2
                    val top = size.height - h
                    val rr = minOf(r, h / 2, barW / 2)
                    val path = Path().apply {
                        moveTo(left, size.height)
                        lineTo(left, top + rr)
                        quadraticTo(left, top, left + rr, top)
                        lineTo(left + barW - rr, top)
                        quadraticTo(left + barW, top, left + barW, top + rr)
                        lineTo(left + barW, size.height)
                        close()
                    }
                    drawPath(path, barColor)
                }
                drawLine(axis, Offset(0f, size.height), Offset(size.width, size.height), strokeWidth = 1.dp.toPx())
            }
            if (peak >= 0 && values[peak] > 0) {
                PeakLabel(values[peak].toString(), peak, values.size)
            }
        }
        Row(Modifier.fillMaxWidth().padding(top = 4.dp)) {
            labels.forEach {
                Text(
                    it,
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center,
                    maxLines = 1,
                    modifier = Modifier.weight(1f),
                )
            }
        }
    }
}

@Composable
private fun PeakLabel(text: String, index: Int, count: Int) {
    Row(Modifier.fillMaxWidth()) {
        if (index > 0) Box(Modifier.weight(index.toFloat()))
        Text(
            text,
            style = MaterialTheme.typography.labelMedium,
            textAlign = TextAlign.Center,
            modifier = Modifier.weight(1f),
        )
        if (index < count - 1) Box(Modifier.weight((count - 1 - index).toFloat()))
    }
}
