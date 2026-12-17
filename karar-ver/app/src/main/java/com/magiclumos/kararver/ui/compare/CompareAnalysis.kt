package com.magiclumos.kararver.ui.compare

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.magiclumos.kararver.R
import com.magiclumos.kararver.domain.ScoringOutcome
import com.magiclumos.kararver.domain.SensitivityReport
import com.magiclumos.kararver.ui.theme.WheelColors

/** Ölçüt rengi: grafik ve açıklamada aynı sırayla kullanılır (renk yanında metin/sayı da gösterilir). */
private fun criterionColor(i: Int): Color = WheelColors[i % WheelColors.size].first

/** Yığılmış yatay çubuk grafik: her seçenek için ölçüt katkıları. */
@Composable
fun ScoreChart(state: CompareState, outcome: ScoringOutcome.Computed) {
    val summary = stringResource(R.string.chart_cd, outcome.ranking.joinToString { "${it.label} ${it.total}" })
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth().testTag("cmp_chart")) {
        Column(Modifier.padding(16.dp).semantics { contentDescription = summary }, verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(stringResource(R.string.chart_title), style = MaterialTheme.typography.titleSmall)
            val track = MaterialTheme.colorScheme.surfaceVariant
            outcome.ranking.forEach { b ->
                Text("${b.label} — ${b.total}", style = MaterialTheme.typography.bodyMedium)
                Canvas(Modifier.fillMaxWidth().height(18.dp)) {
                    drawRect(track, size = size)
                    var x = 0f
                    b.lines.forEachIndexed { i, l ->
                        val w = if (outcome.maxPossible == 0) 0f else size.width * l.contribution / outcome.maxPossible
                        drawRect(criterionColor(i), topLeft = Offset(x, 0f), size = Size(w, size.height))
                        x += w
                    }
                }
            }
            FlowRow(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                state.criteria.forEachIndexed { i, c ->
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Box(Modifier.size(12.dp).background(criterionColor(i), RoundedCornerShape(2.dp)))
                        Spacer(Modifier.width(4.dp))
                        Text(c.name, style = MaterialTheme.typography.labelSmall)
                    }
                }
            }
        }
    }
}

/** Tablo: satırlar ölçütler (grupla), sütunlar seçenekler; hücre “puan×ağırlık=katkı”. */
@Composable
fun ScoreTable(state: CompareState, outcome: ScoringOutcome.Computed) {
    val options = state.options
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth().testTag("cmp_table")) {
        Column(Modifier.padding(16.dp)) {
            Text(stringResource(R.string.table_title), style = MaterialTheme.typography.titleSmall)
            Column(Modifier.horizontalScroll(rememberScrollState()).padding(top = 8.dp)) {
                Row {
                    Cell(stringResource(R.string.table_criterion), header = true, wide = true)
                    options.forEach { Cell(it.label, header = true) }
                }
                val grouped = state.criteria.groupBy { it.group.trim() }
                grouped.forEach { (group, crits) ->
                    if (group.isNotEmpty()) {
                        Text(group, style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.secondary, modifier = Modifier.padding(top = 6.dp))
                    }
                    crits.forEach { c ->
                        Row {
                            Cell(stringResource(R.string.table_criterion_weight, c.name, c.weight), wide = true)
                            options.forEach { o ->
                                val score = state.scores[o.key to c.key] ?: 0
                                Cell("$score×${c.weight}=${score * c.weight}")
                            }
                        }
                    }
                    if (group.isNotEmpty() && grouped.size > 1) {
                        Row {
                            Cell(stringResource(R.string.table_group_total, group), wide = true, header = true)
                            options.forEach { o -> Cell(crits.sumOf { c -> (state.scores[o.key to c.key] ?: 0) * c.weight }.toString(), header = true) }
                        }
                    }
                }
                Row {
                    Cell(stringResource(R.string.table_total), header = true, wide = true)
                    options.forEach { o -> Cell(outcome.ranking.first { it.optionKey == o.key.toString() }.total.toString(), header = true) }
                }
            }
        }
    }
}

@Composable
private fun Cell(text: String, header: Boolean = false, wide: Boolean = false) {
    Text(
        text,
        style = if (header) MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.SemiBold) else MaterialTheme.typography.bodySmall,
        maxLines = 2,
        overflow = TextOverflow.Ellipsis,
        modifier = Modifier.widthIn(min = if (wide) 130.dp else 84.dp, max = if (wide) 160.dp else 110.dp).padding(4.dp),
    )
}

/** Hassasiyet analizi: her ölçütün ağırlığı 1–5 arasında değişseydi kim önde olurdu? */
@Composable
fun SensitivitySection(state: CompareState, report: SensitivityReport) {
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth().testTag("cmp_sensitivity")) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(stringResource(R.string.sens_title), style = MaterialTheme.typography.titleSmall)
            Text(stringResource(R.string.sens_assumption), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            report.criteria.forEach { cs ->
                val name = state.criterionName(cs.criterionKey)
                Text(name, style = MaterialTheme.typography.titleSmall, modifier = Modifier.padding(top = 4.dp))
                Text(
                    if (cs.isRobust) stringResource(R.string.sens_robust)
                    else stringResource(R.string.sens_changes, cs.stableWeights.joinToString(", ")),
                    style = MaterialTheme.typography.bodySmall,
                )
                cs.scenarios.forEach { sc ->
                    val leaders = sc.leaderKeys.joinToString(" · ") { state.optionLabel(it) }
                    val marker = if (sc.weight == cs.currentWeight) " " + stringResource(R.string.sens_current) else ""
                    Text(
                        stringResource(if (sc.isTie) R.string.sens_line_tie else R.string.sens_line, sc.weight, leaders) + marker,
                        style = MaterialTheme.typography.bodySmall,
                        fontWeight = if (sc.weight == cs.currentWeight) FontWeight.SemiBold else FontWeight.Normal,
                    )
                }
            }
            Text(stringResource(R.string.sens_subjective), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
