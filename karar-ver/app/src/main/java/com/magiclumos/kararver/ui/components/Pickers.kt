package com.magiclumos.kararver.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.material.icons.outlined.AddReaction
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.DecisionStatus

fun categoryName(c: DecisionCategory): Int = when (c) {
    DecisionCategory.DAILY -> R.string.cat_daily
    DecisionCategory.SHOPPING -> R.string.cat_shopping
    DecisionCategory.EDUCATION_WORK -> R.string.cat_education_work
    DecisionCategory.TRAVEL -> R.string.cat_travel
    DecisionCategory.HOBBY -> R.string.cat_hobby
    DecisionCategory.OTHER -> R.string.cat_other
}

fun statusName(s: DecisionStatus): Int = when (s) {
    DecisionStatus.OPEN -> R.string.status_open
    DecisionStatus.DECIDED -> R.string.status_decided
    DecisionStatus.POSTPONED -> R.string.status_postponed
    DecisionStatus.ABANDONED -> R.string.status_abandoned
}

@Composable
fun CategoryChips(selected: DecisionCategory, onSelect: (DecisionCategory) -> Unit, modifier: Modifier = Modifier) {
    FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp), modifier = modifier) {
        DecisionCategory.entries.forEach { c ->
            FilterChip(selected = selected == c, onClick = { onSelect(c) }, label = { Text(stringResource(categoryName(c))) })
        }
    }
}

/** İsteğe bağlı emoji seçimi: sabit, genel amaçlı bir küme. */
val OptionEmojis = listOf(
    "⭐", "❤️", "👍", "👎", "✅", "❌", "💡", "🎯", "🏠", "🚗", "✈️", "🚲",
    "🍕", "🍜", "🥗", "☕", "🎬", "📚", "🎮", "🎵", "⚽", "🏖️", "🛒", "💼",
    "🎓", "💰", "⏰", "🌙", "☀️", "🌧️", "🐶", "🐱",
)

@Composable
fun EmojiPickerDialog(current: String?, onPick: (String?) -> Unit, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.emoji_pick_title)) },
        text = {
            LazyVerticalGrid(columns = GridCells.Adaptive(48.dp), modifier = Modifier.heightIn(max = 320.dp)) {
                items(OptionEmojis) { e ->
                    TextButton(onClick = { onPick(e) }, modifier = Modifier.size(48.dp)) {
                        Text(e, style = MaterialTheme.typography.titleLarge)
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
        dismissButton = if (current != null) ({ TextButton(onClick = { onPick(null) }) { Text(stringResource(R.string.emoji_remove)) } }) else null,
    )
}

/** Seçeneğin emojisini gösteren/seçtiren düğme. */
@Composable
fun EmojiButton(emoji: String?, label: String, onChange: (String?) -> Unit) {
    var open by androidx.compose.runtime.saveable.rememberSaveable { androidx.compose.runtime.mutableStateOf(false) }
    val cd = stringResource(R.string.emoji_button_cd, label)
    androidx.compose.material3.IconButton(
        onClick = { open = true },
        modifier = Modifier.semantics { contentDescription = cd },
    ) {
        if (emoji != null) Text(emoji, style = MaterialTheme.typography.titleMedium)
        else androidx.compose.material3.Icon(androidx.compose.material.icons.Icons.Outlined.AddReaction, null)
    }
    if (open) EmojiPickerDialog(emoji, onPick = { onChange(it); open = false }, onDismiss = { open = false })
}
