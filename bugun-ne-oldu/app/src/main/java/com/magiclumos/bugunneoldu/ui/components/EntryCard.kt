package com.magiclumos.bugunneoldu.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.Mic
import androidx.compose.material.icons.outlined.Photo
import androidx.compose.material.icons.outlined.Videocam
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.foundation.background
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.MoodChipLabel
import com.magiclumos.bugunneoldu.core.designsystem.Pill
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.JournalEntry

/** Listelerde kullanılan kayıt kartı. Fotoğraf küçük önizleme boyutunda çözülür (Coil, kart boyutuna göre). */
@Composable
fun EntryCard(
    entry: JournalEntry,
    onClick: () -> Unit,
    onToggleFavorite: (() -> Unit)?,
    modifier: Modifier = Modifier,
    showDate: Boolean = true,
) {
    AppCard(modifier = modifier.fillMaxWidth(), onClick = onClick, contentPadding = Spacing.md) {
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
            entry.coverImage?.let { cover ->
                Box {
                    AsyncImage(
                        model = cover,
                        contentDescription = stringResource(R.string.cd_entry_photo),
                        contentScale = ContentScale.Crop,
                        modifier = Modifier.size(84.dp).clip(RoundedCornerShape(16.dp)),
                    )
                    val extra = entry.photos.size + entry.videos.size - 1
                    if (extra > 0) {
                        Text(
                            "+$extra",
                            style = MaterialTheme.typography.labelSmall,
                            color = Color.White,
                            modifier = Modifier
                                .align(Alignment.BottomEnd)
                                .padding(6.dp)
                                .background(Color.Black.copy(alpha = 0.6f), RoundedCornerShape(8.dp))
                                .padding(horizontal = 6.dp, vertical = 2.dp),
                        )
                    }
                }
            }
            Column(Modifier.weight(1f)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        if (showDate) {
                            Text(
                                DateFormats.dayMonthYear(entry.entryDate),
                                style = MaterialTheme.typography.labelMedium,
                                color = MaterialTheme.colorScheme.primary,
                            )
                        }
                        Text(
                            entryHeadline(entry),
                            style = MaterialTheme.typography.titleSmall,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis,
                        )
                    }
                    if (onToggleFavorite != null) {
                        IconButton(onClick = onToggleFavorite) {
                            Icon(
                                if (entry.isFavorite) Icons.Filled.Favorite else Icons.Outlined.FavoriteBorder,
                                contentDescription = stringResource(
                                    if (entry.isFavorite) R.string.cd_remove_favorite else R.string.cd_add_favorite,
                                ),
                                tint = if (entry.isFavorite) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                        }
                    }
                }
                val snippet = entry.content.trim().ifEmpty { entry.highlight }
                if (snippet.isNotBlank() && snippet != entryHeadline(entry)) {
                    Text(
                        snippet,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
                Row(
                    Modifier.padding(top = Spacing.sm),
                    horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    entry.mood?.let { MoodChipLabel(it) }
                    if (entry.photos.isNotEmpty() && entry.mood == null) {
                        Icon(
                            Icons.Outlined.Photo,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(16.dp),
                        )
                    }
                    if (entry.videos.isNotEmpty()) {
                        Icon(
                            Icons.Outlined.Videocam,
                            contentDescription = stringResource(R.string.cd_has_video),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(16.dp),
                        )
                    }
                    if (entry.audios.isNotEmpty()) {
                        Icon(
                            Icons.Outlined.Mic,
                            contentDescription = stringResource(R.string.cd_has_audio),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(16.dp),
                        )
                    }
                    if (entry.isDraft) Pill(stringResource(R.string.label_draft))
                }
            }
        }
    }
}

/** Başlık yoksa metnin ilk satırı, o da yoksa "Fotoğraflı anı". */
@Composable
fun entryHeadline(entry: JournalEntry): String = when {
    entry.title.isNotBlank() -> entry.title
    entry.highlight.isNotBlank() -> entry.highlight
    entry.content.isNotBlank() -> entry.content.trim().lineSequence().first().take(80)
    entry.photos.isEmpty() && entry.videos.isNotEmpty() -> stringResource(R.string.entry_untitled_video)
    entry.photos.isEmpty() && entry.audios.isNotEmpty() -> stringResource(R.string.entry_untitled_audio)
    else -> stringResource(R.string.entry_untitled_photo)
}
