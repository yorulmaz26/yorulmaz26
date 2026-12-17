package com.magiclumos.kararver.ui.history

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.db.DecisionType
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.SectionHeader
import com.magiclumos.kararver.ui.components.categoryName
import com.magiclumos.kararver.ui.components.statusName
import com.magiclumos.kararver.ui.components.typeName
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn

/** Basit, yorumsuz sayımlar. Başarı/başarısızlık veya kişilik çıkarımı yapılmaz. */
data class DecisionStats(
    val total: Int,
    val byType: Map<DecisionType, Int>,
    val byStatus: Map<DecisionStatus, Int>,
    val byCategory: Map<DecisionCategory, Int>,
    /** En çok kullanılan yöntem(ler); eşitlikte birden fazla. */
    val mostUsedTypes: List<DecisionType>,
) {
    val completed: Int get() = byStatus[DecisionStatus.DECIDED] ?: 0

    companion object {
        fun from(rows: List<DecisionSummaryRow>): DecisionStats {
            val byType = rows.groupingBy { it.type }.eachCount()
            val max = byType.values.maxOrNull() ?: 0
            return DecisionStats(
                total = rows.size,
                byType = byType,
                byStatus = rows.groupingBy { it.status }.eachCount(),
                byCategory = rows.groupingBy { it.category }.eachCount(),
                mostUsedTypes = if (max == 0) emptyList() else DecisionType.entries.filter { byType[it] == max },
            )
        }
    }
}

class StatsViewModel(repository: DecisionRepository) : ViewModel() {
    val stats: StateFlow<DecisionStats?> = repository.observeSummaries().map { DecisionStats.from(it) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)
}

@Composable
fun StatsScreen(viewModel: StatsViewModel, onBack: () -> Unit) {
    val s by viewModel.stats.collectAsStateWithLifecycle()
    Scaffold(topBar = { AppTopBar(stringResource(R.string.stats_title), onBack = onBack) }) { padding ->
        val stats = s ?: return@Scaffold
        Column(
            Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(16.dp).testTag("stats"),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            StatRow(stringResource(R.string.stats_total), stats.total)
            StatRow(stringResource(R.string.stats_completed), stats.completed)
            if (stats.mostUsedTypes.isNotEmpty()) {
                Text(
                    stringResource(R.string.stats_most_used, stats.mostUsedTypes.map { stringResource(typeName(it)) }.joinToString(", ")),
                    style = MaterialTheme.typography.bodyLarge,
                )
            }
            SectionHeader(stringResource(R.string.stats_by_type))
            DecisionType.entries.forEach { StatRow(stringResource(typeName(it)), stats.byType[it] ?: 0) }
            SectionHeader(stringResource(R.string.stats_by_status))
            DecisionStatus.entries.forEach { StatRow(stringResource(statusName(it)), stats.byStatus[it] ?: 0) }
            SectionHeader(stringResource(R.string.stats_by_category))
            DecisionCategory.entries.forEach { StatRow(stringResource(categoryName(it)), stats.byCategory[it] ?: 0) }
            InfoNote(stringResource(R.string.stats_note))
        }
    }
}

@Composable
private fun StatRow(label: String, value: Int) {
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest), modifier = Modifier.fillMaxWidth()) {
        Row(Modifier.padding(12.dp)) {
            Text(label, modifier = Modifier.weight(1f))
            Text(value.toString(), style = MaterialTheme.typography.titleMedium)
        }
    }
}
