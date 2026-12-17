package com.magiclumos.bugunneoldu.ui.editor

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.compose.material3.AlertDialog
import androidx.core.content.ContextCompat
import com.magiclumos.bugunneoldu.domain.AudioClip
import com.magiclumos.bugunneoldu.domain.VideoClip
import com.magiclumos.bugunneoldu.core.text.MediaFormats
import com.magiclumos.bugunneoldu.ui.media.VideoThumb
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.VideoLibrary
import androidx.compose.ui.text.style.TextAlign
import com.magiclumos.bugunneoldu.ui.media.rememberAudioPlayback
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBack
import androidx.compose.material.icons.automirrored.outlined.ArrowForward
import androidx.compose.material.icons.outlined.AddPhotoAlternate
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.Check
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DatePicker
import androidx.compose.material3.DatePickerDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SelectableDates
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.material3.rememberDatePickerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import coil3.compose.AsyncImage
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.core.time.LocalDates
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.domain.Photo
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EditorScreen(
    onClose: () -> Unit,
    onSaved: (String) -> Unit,
    onOpenVideo: (String) -> Unit,
    viewModel: EditorViewModel = hiltViewModel(),
    aiViewModel: com.magiclumos.bugunneoldu.ui.ai.EditorAiViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val aiAvailable by aiViewModel.available.collectAsStateWithLifecycle()
    val aiState by aiViewModel.state.collectAsStateWithLifecycle()
    var aiMenu by remember { mutableStateOf(false) }
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current
    var showDatePicker by rememberSaveable { mutableStateOf(false) }

    LifecycleEventEffect(Lifecycle.Event.ON_STOP) { viewModel.onBackgrounded() }

    val playback = rememberAudioPlayback()
    var pendingReplace by remember { mutableStateOf<AudioClip?>(null) }
    var showMicDenied by rememberSaveable { mutableStateOf(false) }
    val micLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) viewModel.startRecording(pendingReplace) else showMicDenied = true
        pendingReplace = null
    }
    fun requestRecording(replacing: AudioClip?) {
        playback.pause()
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            viewModel.startRecording(replacing)
        } else {
            // İzin yalnızca kullanıcı kayıt düğmesine bastığında istenir.
            pendingReplace = replacing
            suppressLock()
            micLauncher.launch(Manifest.permission.RECORD_AUDIO)
        }
    }

    LaunchedEffect(state.message) {
        state.message?.let {
            snackbar.showSnackbar(context.getString(it))
            viewModel.messageShown()
        }
    }
    LaunchedEffect(state.savedEntryId) {
        state.savedEntryId?.let(onSaved)
    }

    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickMultipleVisualMedia(MAX_PICK)) { uris ->
        viewModel.addPhotos(uris)
    }
    // Android Photo Picker: galeri izni gerektirmez; kullanıcı yalnızca seçtiği videoya erişim verir.
    val videoPicker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        viewModel.addVideo(uri)
    }

    if (aiState.task != null) {
        EditorAiDialog(
            state = aiState,
            onApply = { suggestion ->
                when (aiState.task) {
                    com.magiclumos.bugunneoldu.data.ai.AiTask.TITLES ->
                        com.magiclumos.bugunneoldu.ui.ai.EditorAiViewModel.titleOf(suggestion)?.let(viewModel::onTitleChange)
                    else ->
                        com.magiclumos.bugunneoldu.ui.ai.EditorAiViewModel.applySpelling(state.content, suggestion)?.let(viewModel::onContentChange)
                }
                aiViewModel.consumed(suggestion)
            },
            onDismiss = aiViewModel::dismiss,
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(stringResource(if (state.isNew) R.string.editor_title_new else R.string.editor_title_edit))
                },
                navigationIcon = {
                    IconButton(onClick = onClose) {
                        Icon(Icons.Outlined.Close, contentDescription = stringResource(R.string.action_close))
                    }
                },
                actions = {
                    if (aiAvailable && !state.loading && !state.notFound) {
                        androidx.compose.foundation.layout.Box {
                            IconButton(onClick = { aiMenu = true }) {
                                Icon(Icons.Outlined.AutoAwesome, contentDescription = stringResource(R.string.ai_title))
                            }
                            androidx.compose.material3.DropdownMenu(expanded = aiMenu, onDismissRequest = { aiMenu = false }) {
                                listOf(
                                    com.magiclumos.bugunneoldu.data.ai.AiTask.TITLES to R.string.ai_editor_titles,
                                    com.magiclumos.bugunneoldu.data.ai.AiTask.SPELLING to R.string.ai_editor_spelling,
                                ).forEach { (task, label) ->
                                    androidx.compose.material3.DropdownMenuItem(
                                        text = { Text(stringResource(label)) },
                                        onClick = {
                                            aiMenu = false
                                            aiViewModel.suggest(task, state.entryId, state.date, state.title, state.content, state.mood)
                                        },
                                    )
                                }
                            }
                        }
                    }
                    TextButton(onClick = viewModel::save, enabled = !state.loading && !state.notFound) {
                        Text(stringResource(R.string.action_save))
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        when {
            state.loading -> LoadingBox(Modifier.padding(padding))
            state.notFound -> EmptyState(
                icon = Icons.Outlined.Close,
                title = stringResource(R.string.entry_not_found_title),
                message = stringResource(R.string.entry_not_found_message),
                modifier = Modifier.padding(padding),
            )
            else -> Column(
                Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .imePadding()
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = Spacing.screen),
            ) {
                SaveStatusLine(state.saveStatus)
                VSpace(Spacing.sm)
                AssistChip(
                    onClick = { showDatePicker = true },
                    label = { Text(DateFormats.fullDate(state.date)) },
                    leadingIcon = { Icon(Icons.Outlined.CalendarMonth, contentDescription = null) },
                    modifier = Modifier.semantics {
                        contentDescription = context.getString(R.string.cd_change_date, DateFormats.fullDate(state.date))
                    },
                )
                VSpace(Spacing.md)
                OutlinedTextField(
                    value = state.title,
                    onValueChange = viewModel::onTitleChange,
                    label = { Text(stringResource(R.string.editor_field_title)) },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                    modifier = Modifier.fillMaxWidth(),
                    shape = MaterialTheme.shapes.medium,
                )
                VSpace(Spacing.md)
                OutlinedTextField(
                    value = state.content,
                    onValueChange = viewModel::onContentChange,
                    label = { Text(stringResource(R.string.editor_field_content)) },
                    placeholder = { Text(stringResource(R.string.editor_content_placeholder)) },
                    minLines = 6,
                    keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                    modifier = Modifier.fillMaxWidth().heightIn(min = 160.dp),
                    shape = MaterialTheme.shapes.medium,
                )
                VSpace(Spacing.md)
                OutlinedTextField(
                    value = state.highlight,
                    onValueChange = viewModel::onHighlightChange,
                    label = { Text(stringResource(R.string.editor_field_highlight)) },
                    supportingText = { Text(stringResource(R.string.editor_field_highlight_hint)) },
                    maxLines = 3,
                    keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                    modifier = Modifier.fillMaxWidth(),
                    shape = MaterialTheme.shapes.medium,
                )
                VSpace(Spacing.lg)
                SectionTitle(stringResource(R.string.editor_mood_title))
                VSpace(Spacing.sm)
                MoodPicker(selected = state.mood, onSelect = viewModel::onMoodSelected)
                VSpace(Spacing.lg)
                SectionTitle(stringResource(R.string.editor_photos_title))
                VSpace(Spacing.sm)
                PhotoStrip(
                    photos = state.photos,
                    adding = state.addingPhotos,
                    onAdd = {
                        suppressLock()
                        picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                    },
                    onRemove = viewModel::removePhoto,
                    onMove = viewModel::movePhoto,
                )
                VSpace(Spacing.lg)
                SectionTitle(stringResource(R.string.editor_videos_title))
                VSpace(Spacing.sm)
                VideoStrip(
                    videos = state.videos,
                    progress = state.videoProgress,
                    onAdd = {
                        suppressLock()
                        videoPicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.VideoOnly))
                    },
                    onOpen = { onOpenVideo(it.id) },
                    onRemove = viewModel::removeVideo,
                )
                VSpace(Spacing.lg)
                SectionTitle(stringResource(R.string.editor_voice_title))
                VSpace(Spacing.sm)
                VoiceSection(
                    audios = state.audios,
                    recorder = state.recorder,
                    playback = playback,
                    onRecord = ::requestRecording,
                    onStop = viewModel::stopRecording,
                    onDelete = viewModel::removeAudio,
                )
                VSpace(Spacing.xl)
                Button(
                    onClick = viewModel::save,
                    modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp),
                    enabled = state.saveStatus != SaveStatus.Saving || state.savedEntryId == null,
                ) {
                    Icon(Icons.Outlined.Check, contentDescription = null)
                    Text(stringResource(R.string.editor_save_button), modifier = Modifier.padding(start = Spacing.sm))
                }
                VSpace(Spacing.xxl)
            }
        }
    }

    state.pendingLargeVideo?.let { pending ->
        AlertDialog(
            onDismissRequest = viewModel::dismissLargeVideo,
            title = { Text(stringResource(R.string.video_large_title)) },
            text = { Text(stringResource(R.string.video_large_message, MediaFormats.size(pending.sizeBytes))) },
            confirmButton = { TextButton(onClick = viewModel::confirmLargeVideo) { Text(stringResource(R.string.video_large_confirm)) } },
            dismissButton = { TextButton(onClick = viewModel::dismissLargeVideo) { Text(stringResource(R.string.action_cancel)) } },
        )
    }

    if (showMicDenied) {
        AlertDialog(
            onDismissRequest = { showMicDenied = false },
            title = { Text(stringResource(R.string.audio_permission_title)) },
            text = { Text(stringResource(R.string.audio_permission_message)) },
            confirmButton = {
                TextButton(onClick = {
                    showMicDenied = false
                    suppressLock()
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null))
                    runCatching { context.startActivity(intent) }
                }) { Text(stringResource(R.string.action_open_settings)) }
            },
            dismissButton = { TextButton(onClick = { showMicDenied = false }) { Text(stringResource(R.string.action_ok)) } },
        )
    }

    if (showDatePicker) {
        val today = remember { LocalDate.now() }
        val pickerState = rememberDatePickerState(
            initialSelectedDateMillis = LocalDates.toPickerMillis(state.date),
            selectableDates = object : SelectableDates {
                override fun isSelectableDate(utcTimeMillis: Long): Boolean =
                    !LocalDates.fromPickerMillis(utcTimeMillis).isAfter(today)
                override fun isSelectableYear(year: Int): Boolean = year <= today.year
            },
        )
        DatePickerDialog(
            onDismissRequest = { showDatePicker = false },
            confirmButton = {
                TextButton(onClick = {
                    pickerState.selectedDateMillis?.let { viewModel.onDateChange(LocalDates.fromPickerMillis(it)) }
                    showDatePicker = false
                }) { Text(stringResource(R.string.action_ok)) }
            },
            dismissButton = { TextButton(onClick = { showDatePicker = false }) { Text(stringResource(R.string.action_cancel)) } },
        ) {
            DatePicker(state = pickerState)
        }
    }
}

@Composable
private fun SaveStatusLine(status: SaveStatus) {
    val text = when (status) {
        SaveStatus.Idle -> stringResource(R.string.editor_status_idle)
        SaveStatus.Pending, SaveStatus.Saving -> stringResource(R.string.editor_status_saving)
        is SaveStatus.Saved -> stringResource(
            R.string.editor_status_saved,
            DateFormats.time(Instant.ofEpochMilli(status.atMillis).atZone(ZoneId.systemDefault()).toLocalTime()),
        )
        SaveStatus.Failed -> stringResource(R.string.editor_status_failed)
    }
    Text(
        text,
        style = MaterialTheme.typography.bodySmall,
        color = if (status == SaveStatus.Failed) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurfaceVariant,
        modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite },
    )
}

@Composable
fun MoodPicker(selected: Mood?, onSelect: (Mood) -> Unit) {
    FlowRow(horizontalArrangement = Arrangement.spacedBy(Spacing.sm), verticalArrangement = Arrangement.spacedBy(0.dp)) {
        Mood.entries.forEach { mood ->
            FilterChip(
                selected = selected == mood,
                onClick = { onSelect(mood) },
                label = { Text(stringResource(mood.labelRes)) },
                leadingIcon = { Text(mood.emoji, fontSize = 18.sp) },
                shape = MaterialTheme.shapes.small,
                colors = FilterChipDefaults.filterChipColors(
                    selectedContainerColor = MaterialTheme.colorScheme.primaryContainer,
                    selectedLabelColor = MaterialTheme.colorScheme.onPrimaryContainer,
                ),
                modifier = Modifier.heightIn(min = 40.dp),
            )
        }
    }
}

@Composable
private fun PhotoStrip(
    photos: List<Photo>,
    adding: Boolean,
    onAdd: () -> Unit,
    onRemove: (Photo) -> Unit,
    onMove: (Photo, Int) -> Unit,
) {
    LazyRow(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        itemsIndexed(photos, key = { _, p -> p.id }) { index, photo ->
            Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.animateItem()) {
                Box {
                    AsyncImage(
                        model = photo.file,
                        contentDescription = stringResource(R.string.cd_photo_n, index + 1, photos.size),
                        contentScale = ContentScale.Crop,
                        modifier = Modifier.size(112.dp).clip(RoundedCornerShape(18.dp)),
                    )
                    FilledTonalIconButton(
                        onClick = { onRemove(photo) },
                        modifier = Modifier.align(Alignment.TopEnd).padding(4.dp).size(36.dp),
                    ) {
                        Icon(Icons.Outlined.Close, contentDescription = stringResource(R.string.cd_remove_photo, index + 1))
                    }
                }
                if (photos.size > 1) {
                    Row {
                        IconButton(onClick = { onMove(photo, -1) }, enabled = index > 0) {
                            Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = stringResource(R.string.cd_move_photo_left, index + 1))
                        }
                        IconButton(onClick = { onMove(photo, 1) }, enabled = index < photos.lastIndex) {
                            Icon(Icons.AutoMirrored.Outlined.ArrowForward, contentDescription = stringResource(R.string.cd_move_photo_right, index + 1))
                        }
                    }
                }
            }
        }
        item {
            Surface(
                shape = RoundedCornerShape(18.dp),
                color = MaterialTheme.colorScheme.primaryContainer,
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.secondary),
                modifier = Modifier
                    .size(112.dp)
                    .clip(RoundedCornerShape(18.dp))
                    .clickable(enabled = !adding, role = Role.Button, onClick = onAdd),
            ) {
                Column(
                    verticalArrangement = Arrangement.Center,
                    horizontalAlignment = Alignment.CenterHorizontally,
                    modifier = Modifier.padding(Spacing.sm),
                ) {
                    if (adding) {
                        CircularProgressIndicator(Modifier.size(28.dp))
                    } else {
                        Icon(Icons.Outlined.AddPhotoAlternate, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                    }
                    Text(
                        stringResource(if (adding) R.string.editor_adding_photos else R.string.editor_add_photo),
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.onPrimaryContainer,
                    )
                }
            }
        }
    }
}

@Composable
private fun VideoStrip(
    videos: List<VideoClip>,
    progress: Float?,
    onAdd: () -> Unit,
    onOpen: (VideoClip) -> Unit,
    onRemove: (VideoClip) -> Unit,
) {
    var confirmRemove by remember { mutableStateOf<VideoClip?>(null) }
    LazyRow(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        itemsIndexed(videos, key = { _, v -> v.id }) { index, clip ->
            VideoThumb(
                clip = clip,
                index = index,
                onClick = { onOpen(clip) },
                onRemove = { confirmRemove = clip },
                modifier = Modifier.size(width = 150.dp, height = 112.dp).animateItem(),
            )
        }
        if (videos.size < EditorViewModel.MAX_VIDEO || progress != null) {
            item {
                Surface(
                    shape = RoundedCornerShape(18.dp),
                    color = MaterialTheme.colorScheme.primaryContainer,
                    border = BorderStroke(1.dp, MaterialTheme.colorScheme.secondary),
                    modifier = Modifier
                        .size(112.dp)
                        .clip(RoundedCornerShape(18.dp))
                        .clickable(enabled = progress == null, role = Role.Button, onClick = onAdd),
                ) {
                    Column(
                        verticalArrangement = Arrangement.Center,
                        horizontalAlignment = Alignment.CenterHorizontally,
                        modifier = Modifier.padding(Spacing.sm),
                    ) {
                        when {
                            progress == null -> Icon(Icons.Outlined.VideoLibrary, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
                            progress < 0f -> CircularProgressIndicator(Modifier.size(28.dp))
                            else -> CircularProgressIndicator(progress = { progress }, modifier = Modifier.size(28.dp))
                        }
                        Text(
                            if (progress == null) stringResource(R.string.editor_add_video)
                            else if (progress < 0f) stringResource(R.string.editor_adding_video)
                            else stringResource(R.string.editor_adding_video_percent, (progress * 100).toInt()),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onPrimaryContainer,
                            textAlign = TextAlign.Center,
                        )
                    }
                }
            }
        }
    }
    confirmRemove?.let { clip ->
        AlertDialog(
            onDismissRequest = { confirmRemove = null },
            title = { Text(stringResource(R.string.video_remove_title)) },
            text = { Text(stringResource(R.string.video_remove_message)) },
            confirmButton = {
                TextButton(onClick = {
                    confirmRemove = null
                    onRemove(clip)
                }) { Text(stringResource(R.string.action_delete), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { confirmRemove = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

private const val MAX_PICK = 10

@Composable
private fun EditorAiDialog(
    state: com.magiclumos.bugunneoldu.ui.ai.EditorAiState,
    onApply: (String) -> Unit,
    onDismiss: () -> Unit,
) {
    androidx.compose.material3.AlertDialog(
        onDismissRequest = onDismiss,
        title = {
            Text(
                stringResource(
                    if (state.task == com.magiclumos.bugunneoldu.data.ai.AiTask.TITLES) R.string.ai_editor_titles_title
                    else R.string.ai_editor_spelling_title,
                ),
            )
        },
        text = {
            androidx.compose.foundation.layout.Column(verticalArrangement = androidx.compose.foundation.layout.Arrangement.spacedBy(8.dp)) {
                Text(
                    stringResource(R.string.ai_generated_label),
                    style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.primary,
                )
                when {
                    state.loading -> androidx.compose.material3.LinearProgressIndicator(Modifier.fillMaxWidth())
                    state.error != null -> Text(stringResource(com.magiclumos.bugunneoldu.ui.ai.errorText(state.error)))
                    state.suggestions.isEmpty() -> Text(stringResource(R.string.ai_editor_none))
                    else -> state.suggestions.forEach { s ->
                        androidx.compose.foundation.layout.Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(s, Modifier.weight(1f), style = MaterialTheme.typography.bodyMedium)
                            TextButton(onClick = { onApply(s) }) { Text(stringResource(R.string.ai_editor_apply)) }
                        }
                    }
                }
            }
        },
        confirmButton = {
            TextButton(onClick = onDismiss) {
                Text(stringResource(if (state.loading) R.string.ai_cancel else R.string.action_close))
            }
        },
    )
}
