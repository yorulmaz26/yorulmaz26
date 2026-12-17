package com.magiclumos.bugunneoldu.ui.home

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.History
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.MoodChipLabel
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.ui.components.entryHeadline
import java.time.LocalDate

/** Ana sayfadaki "Geçmişte Bugün" şeridi. Kayıt yoksa hiç gösterilmez (veri uydurulmaz). */
@Composable
fun OnThisDaySection(today: LocalDate, entries: List<JournalEntry>, onOpen: (String) -> Unit) {
    Column {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.padding(horizontal = Spacing.screen),
        ) {
            Icon(Icons.Outlined.History, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
            Text(
                stringResource(R.string.on_this_day_title),
                style = MaterialTheme.typography.titleMedium,
                modifier = Modifier.padding(start = Spacing.sm).semantics { heading() },
            )
        }
        Text(
            stringResource(R.string.on_this_day_subtitle, DateFormats.dayMonth(today)),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.padding(horizontal = Spacing.screen, vertical = 2.dp),
        )
        LazyRow(
            contentPadding = PaddingValues(horizontal = Spacing.screen, vertical = Spacing.sm),
            horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
        ) {
            items(entries, key = { it.id }) { entry -> OnThisDayCard(today, entry, onOpen) }
        }
    }
}

@Composable
private fun OnThisDayCard(today: LocalDate, entry: JournalEntry, onOpen: (String) -> Unit) {
    val years = today.year - entry.entryDate.year
    AppCard(
        onClick = { onOpen(entry.id) },
        contentPadding = Spacing.md,
        modifier = Modifier.width(260.dp),
    ) {
        Text(
            pluralStringResource(R.plurals.years_ago, years, years, entry.entryDate.year),
            style = MaterialTheme.typography.labelLarge,
            color = MaterialTheme.colorScheme.primary,
        )
        entry.coverImage?.let { cover ->
            AsyncImage(
                model = cover,
                contentDescription = stringResource(R.string.cd_entry_photo),
                contentScale = ContentScale.Crop,
                modifier = Modifier
                    .padding(top = Spacing.sm)
                    .fillMaxWidth()
                    .height(120.dp)
                    .clip(RoundedCornerShape(16.dp)),
            )
        }
        Text(
            entryHeadline(entry),
            style = MaterialTheme.typography.titleSmall,
            maxLines = 2,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(top = Spacing.sm),
        )
        val snippet = entry.content.trim()
        if (snippet.isNotEmpty() && snippet != entryHeadline(entry)) {
            Text(
                snippet,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 3,
                overflow = TextOverflow.Ellipsis,
            )
        }
        entry.mood?.let {
            Row(Modifier.padding(top = Spacing.sm)) { MoodChipLabel(it) }
        }
    }
}
