package com.magiclumos.bugunneoldu.ui.cloud

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.outlined.CloudDone
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.data.db.SyncConflictEntity
import com.magiclumos.bugunneoldu.data.db.SyncTriggers
import com.magiclumos.bugunneoldu.data.sync.ConflictChoice
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import java.time.Instant
import java.time.ZoneId
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.longOrNull

/** Bir çakışma tarafının kısa önizlemesi. */
data class ConflictSide(val title: String, val preview: String, val updatedAt: Long?)

fun conflictSide(json: String?): ConflictSide? {
    val o = json?.let { runCatching { Json.parseToJsonElement(it) as JsonObject }.getOrNull() } ?: return null
    fun s(k: String) = (o[k] as? JsonPrimitive)?.contentOrNull.orEmpty()
    val title = s("title").ifBlank { s("name") }
    val preview = listOf(s("text"), s("message"), s("description")).firstOrNull { it.isNotBlank() }.orEmpty()
    return ConflictSide(title, preview.take(160), (o["updatedAt"] as? JsonPrimitive)?.longOrNull)
}

@Composable
fun ConflictsScreen(onBack: () -> Unit, viewModel: CloudViewModel = hiltViewModel()) {
    val conflicts by viewModel.conflicts.collectAsStateWithLifecycle()
    val busy by viewModel.busy.collectAsStateWithLifecycle()
    Scaffold(topBar = { BackTopBar(stringResource(R.string.cloud_conflicts_title), onBack) }) { padding ->
        if (conflicts.isEmpty()) {
            EmptyState(
                icon = androidx.compose.material.icons.Icons.Outlined.CloudDone,
                title = stringResource(R.string.cloud_conflicts_empty_title),
                message = stringResource(R.string.cloud_conflicts_empty_desc),
                modifier = Modifier.padding(padding),
            )
            return@Scaffold
        }
        LazyColumn(
            Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item {
                Text(stringResource(R.string.cloud_conflicts_intro), style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            items(conflicts, key = { it.entityType + it.entityId }) { c -> ConflictCard(c, busy) { viewModel.resolve(c, it) } }
        }
    }
}

@Composable
private fun ConflictCard(c: SyncConflictEntity, busy: Boolean, onChoose: (ConflictChoice) -> Unit) {
    val typeLabel = stringResource(
        when (c.entityType) {
            SyncTriggers.ENTRY -> R.string.cloud_type_entry
            SyncTriggers.CAPSULE -> R.string.cloud_type_capsule
            SyncTriggers.EVENT -> R.string.cloud_type_event
            else -> R.string.cloud_type_other
        },
    )
    val mine = conflictSide(c.localJson)
    val theirs = conflictSide(c.remoteJson)
    AppCard {
        Text(typeLabel, style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.primary)
        Side(stringResource(R.string.cloud_conflict_this_device), mine)
        Side(stringResource(R.string.cloud_conflict_other_device), theirs)
        FlowRow(Modifier.fillMaxWidth().padding(top = Spacing.md), horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Button(onClick = { onChoose(ConflictChoice.KEEP_MINE) }, enabled = !busy) { Text(stringResource(R.string.cloud_keep_mine)) }
            OutlinedButton(onClick = { onChoose(ConflictChoice.KEEP_THEIRS) }, enabled = !busy) { Text(stringResource(R.string.cloud_keep_theirs)) }
            if (mine != null && theirs != null && c.entityType in setOf(SyncTriggers.ENTRY, SyncTriggers.CAPSULE, SyncTriggers.EVENT)) {
                TextButton(onClick = { onChoose(ConflictChoice.KEEP_BOTH) }, enabled = !busy) { Text(stringResource(R.string.cloud_keep_both)) }
            }
        }
    }
}

@Composable
private fun Side(label: String, side: ConflictSide?) {
    Column(Modifier.padding(top = Spacing.md)) {
        Text(label, style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
        if (side == null) {
            Text(stringResource(R.string.cloud_conflict_deleted), style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.error)
        } else {
            Text(side.title.ifBlank { stringResource(R.string.cloud_untitled) }, style = MaterialTheme.typography.titleSmall)
            if (side.preview.isNotBlank()) Text(side.preview, style = MaterialTheme.typography.bodySmall, maxLines = 3, overflow = TextOverflow.Ellipsis)
            side.updatedAt?.takeIf { it > 0 }?.let {
                val dt = Instant.ofEpochMilli(it).atZone(ZoneId.systemDefault())
                Text(
                    stringResource(R.string.cloud_conflict_edited, "${DateFormats.fullDate(dt.toLocalDate())} ${DateFormats.time(dt.toLocalTime())}"),
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}
