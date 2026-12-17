package com.magiclumos.bugunneoldu.ui.detail

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBack
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.SearchOff
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import coil3.compose.AsyncImage
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.MoodChipLabel
import com.magiclumos.bugunneoldu.core.designsystem.Pill
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.domain.LifeEvent
import com.magiclumos.bugunneoldu.ui.events.EventCard
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.ui.media.AudioClipRow
import com.magiclumos.bugunneoldu.ui.media.VideoThumb
import com.magiclumos.bugunneoldu.ui.media.rememberAudioPlayback

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EntryDetailScreen(
    onBack: () -> Unit,
    onEdit: (String) -> Unit,
    onOpenPhoto: (String, Int) -> Unit,
    onOpenVideo: (String) -> Unit,
    onOpenEvent: (String) -> Unit,
    viewModel: EntryDetailViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val deleted by viewModel.deleted.collectAsStateWithLifecycle()
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    LaunchedEffect(deleted) { if (deleted) onBack() }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {},
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = stringResource(R.string.action_back))
                    }
                },
                actions = {
                    val entry = (state as? DetailState.Loaded)?.entry
                    if (entry != null) {
                        IconButton(onClick = viewModel::toggleFavorite) {
                            Icon(
                                if (entry.isFavorite) Icons.Filled.Favorite else Icons.Outlined.FavoriteBorder,
                                contentDescription = stringResource(if (entry.isFavorite) R.string.cd_remove_favorite else R.string.cd_add_favorite),
                                tint = if (entry.isFavorite) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                        }
                        IconButton(onClick = { onEdit(entry.id) }) {
                            Icon(Icons.Outlined.Edit, contentDescription = stringResource(R.string.action_edit))
                        }
                        IconButton(onClick = { confirmDelete = true }) {
                            Icon(Icons.Outlined.Delete, contentDescription = stringResource(R.string.action_delete))
                        }
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
    ) { padding ->
        when (val s = state) {
            DetailState.Loading -> LoadingBox(Modifier.padding(padding))
            DetailState.NotFound -> if (!deleted) {
                EmptyState(
                    icon = Icons.Outlined.SearchOff,
                    title = stringResource(R.string.entry_not_found_title),
                    message = stringResource(R.string.entry_not_found_message),
                    modifier = Modifier.padding(padding),
                )
            }
            is DetailState.Loaded -> DetailContent(s.entry, s.events, onOpenPhoto, onOpenVideo, onOpenEvent, Modifier.padding(padding))
        }
    }

    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            title = { Text(stringResource(R.string.detail_delete_title)) },
            text = { Text(stringResource(R.string.detail_delete_message)) },
            confirmButton = {
                TextButton(onClick = { confirmDelete = false; viewModel.delete() }) {
                    Text(stringResource(R.string.action_delete), color = MaterialTheme.colorScheme.error)
                }
            },
            dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun DetailContent(
    entry: JournalEntry,
    events: List<LifeEvent>,
    onOpenPhoto: (String, Int) -> Unit,
    onOpenVideo: (String) -> Unit,
    onOpenEvent: (String) -> Unit,
    modifier: Modifier,
) {
    val playback = rememberAudioPlayback()
    Column(
        modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(bottom = Spacing.xxl),
    ) {
        Column(Modifier.padding(horizontal = Spacing.screen)) {
            Text(DateFormats.fullDate(entry.entryDate), style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.primary)
            if (entry.title.isNotBlank()) {
                VSpace(Spacing.xs)
                Text(entry.title, style = MaterialTheme.typography.headlineSmall, modifier = Modifier.semantics { heading() })
            }
            Row(Modifier.padding(top = Spacing.sm), horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                entry.mood?.let { MoodChipLabel(it) }
                if (entry.isDraft) Pill(stringResource(R.string.label_draft))
            }
        }
        if (entry.photos.isNotEmpty()) {
            VSpace(Spacing.lg)
            LazyRow(
                contentPadding = PaddingValues(horizontal = Spacing.screen),
                horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                itemsIndexed(entry.photos, key = { _, p -> p.id }) { index, photo ->
                    AsyncImage(
                        model = photo.file,
                        contentDescription = stringResource(R.string.cd_open_photo, index + 1, entry.photos.size),
                        contentScale = ContentScale.Crop,
                        modifier = Modifier
                            .fillParentMaxWidth(if (entry.photos.size == 1) 1f else 0.82f)
                            .aspectRatio(4f / 3f)
                            .clip(RoundedCornerShape(22.dp))
                            .clickable(role = Role.Image) { onOpenPhoto(entry.id, index) },
                    )
                }
            }
        }
        if (entry.videos.isNotEmpty()) {
            VSpace(Spacing.lg)
            LazyRow(
                contentPadding = PaddingValues(horizontal = Spacing.screen),
                horizontalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                itemsIndexed(entry.videos, key = { _, v -> v.id }) { index, clip ->
                    VideoThumb(
                        clip = clip,
                        index = index,
                        onClick = { onOpenVideo(clip.id) },
                        modifier = Modifier
                            .fillParentMaxWidth(if (entry.videos.size == 1) 1f else 0.82f)
                            .aspectRatio(16f / 9f),
                    )
                }
            }
        }
        Column(Modifier.padding(horizontal = Spacing.screen)) {
            if (entry.audios.isNotEmpty()) {
                VSpace(Spacing.lg)
                Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                    entry.audios.forEachIndexed { index, clip -> AudioClipRow(clip, index, playback) }
                }
            }
            if (entry.highlight.isNotBlank()) {
                VSpace(Spacing.lg)
                AppCard(contentPadding = Spacing.md, modifier = Modifier.fillMaxWidth()) {
                    Text(stringResource(R.string.home_best_moment), style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.primary)
                    Text("“${entry.highlight}”", style = MaterialTheme.typography.bodyLarge)
                }
            }
            if (entry.content.isNotBlank()) {
                VSpace(Spacing.lg)
                SelectionContainer {
                    Text(entry.content, style = MaterialTheme.typography.bodyLarge)
                }
            }
            if (events.isNotEmpty()) {
                VSpace(Spacing.lg)
                SectionTitle(stringResource(R.string.entry_linked_events))
                VSpace(Spacing.sm)
                Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                    events.forEach { ev -> EventCard(ev, { onOpenEvent(ev.id) }) }
                }
            }
        }
    }
}
