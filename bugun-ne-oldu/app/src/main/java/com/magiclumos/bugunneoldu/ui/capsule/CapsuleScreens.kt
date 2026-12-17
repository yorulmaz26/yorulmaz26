package com.magiclumos.bugunneoldu.ui.capsule

import android.Manifest
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AddPhotoAlternate
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.HourglassTop
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material.icons.outlined.LockOpen
import androidx.compose.material.icons.outlined.MarkEmailUnread
import androidx.compose.material.icons.outlined.SearchOff
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import coil3.compose.AsyncImage
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.Pill
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.TimeCapsule
import com.magiclumos.bugunneoldu.reminder.ReminderNotifications
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import com.magiclumos.bugunneoldu.ui.components.DateDialog
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.temporal.ChronoUnit

// ---------------------------------------------------------------- Liste

@Composable
fun CapsuleListScreen(
    onBack: () -> Unit,
    onNew: () -> Unit,
    onOpen: (String) -> Unit,
    viewModel: CapsuleListViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    Scaffold(
        topBar = { BackTopBar(stringResource(R.string.capsules_title), onBack) },
        floatingActionButton = {
            val fabLabel = stringResource(R.string.capsule_new)
            ExtendedFloatingActionButton(
                onClick = onNew,
                // M3 ExtendedFAB metni clearAndSetSemantics altında tutuyor; TalkBack etiketi okusun diye açıkça verilir.
                modifier = Modifier.semantics { contentDescription = fabLabel },
                icon = { Icon(Icons.Outlined.HourglassTop, contentDescription = null) },
                text = { Text(stringResource(R.string.capsule_new)) },
            )
        },
    ) { padding ->
        when {
            state.loading -> LoadingBox(Modifier.padding(padding))
            state.sealed.isEmpty() && state.opened.isEmpty() -> EmptyState(
                icon = Icons.Outlined.HourglassTop,
                title = stringResource(R.string.capsules_empty_title),
                message = stringResource(R.string.capsules_empty_message),
                modifier = Modifier.padding(padding),
            )
            else -> LazyColumn(
                modifier = Modifier.fillMaxSize().padding(padding),
                contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = 96.dp),
                verticalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                if (state.opened.isNotEmpty()) {
                    item { SectionTitle(stringResource(R.string.capsules_opened)) }
                    items(state.opened, key = { it.id }) { c -> OpenedCapsuleCard(c) { onOpen(c.id) } }
                    item { VSpace(Spacing.sm) }
                }
                if (state.sealed.isNotEmpty()) {
                    item { SectionTitle(stringResource(R.string.capsules_sealed)) }
                    items(state.sealed, key = { it.id }) { c -> SealedCapsuleCard(c, state.today) { onOpen(c.id) } }
                }
            }
        }
    }
}

@Composable
private fun SealedCapsuleCard(c: TimeCapsule, today: LocalDate, onClick: () -> Unit) {
    val days = ChronoUnit.DAYS.between(today, c.openDate).toInt()
    AppCard(onClick = onClick, modifier = Modifier.fillMaxWidth(), contentPadding = Spacing.md) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                Modifier.size(48.dp).background(MaterialTheme.colorScheme.secondaryContainer, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Icon(Icons.Outlined.Lock, contentDescription = stringResource(R.string.cd_capsule_sealed), tint = MaterialTheme.colorScheme.primary)
            }
            Column(Modifier.weight(1f).padding(start = Spacing.md)) {
                Text(c.title, style = MaterialTheme.typography.titleSmall, maxLines = 2, overflow = TextOverflow.Ellipsis)
                Text(
                    stringResource(R.string.capsule_opens_on, DateFormats.dayMonthYear(c.openDate)),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Text(
                    pluralStringResource(R.plurals.capsule_days_left, days, days),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.primary,
                )
            }
        }
    }
}

@Composable
private fun OpenedCapsuleCard(c: TimeCapsule, onClick: () -> Unit) {
    AppCard(onClick = onClick, modifier = Modifier.fillMaxWidth(), contentPadding = Spacing.md) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                Modifier.size(48.dp).background(MaterialTheme.colorScheme.tertiaryContainer, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    if (c.openedAt == null) Icons.Outlined.MarkEmailUnread else Icons.Outlined.LockOpen,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.onTertiaryContainer,
                )
            }
            Column(Modifier.weight(1f).padding(start = Spacing.md)) {
                Text(c.title, style = MaterialTheme.typography.titleSmall, maxLines = 2, overflow = TextOverflow.Ellipsis)
                Text(
                    stringResource(R.string.capsule_opened_on, DateFormats.dayMonthYear(c.openDate)),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            if (c.openedAt == null) Pill(stringResource(R.string.capsule_new_badge))
        }
    }
}

// ---------------------------------------------------------------- Yeni kapsül

@Composable
fun NewCapsuleScreen(
    onClose: () -> Unit,
    onSealed: (String) -> Unit,
    viewModel: NewCapsuleViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current
    val snackbar = remember { SnackbarHostState() }
    var showDate by rememberSaveable { mutableStateOf(false) }
    var confirmSeal by rememberSaveable { mutableStateOf(false) }
    var notificationsOff by remember { mutableStateOf(!ReminderNotifications.canPost(context)) }

    val photoPicker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { viewModel.pickPhoto(it) }
    val notifPermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) {
        notificationsOff = !ReminderNotifications.canPost(context)
        viewModel.seal()
    }

    LaunchedEffect(state.error) {
        state.error?.let {
            snackbar.showSnackbar(context.getString(it))
            viewModel.errorShown()
        }
    }
    LaunchedEffect(state.savedId) { state.savedId?.let(onSealed) }

    Scaffold(
        topBar = { BackTopBar(stringResource(R.string.capsule_new), onClose) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .imePadding()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Spacing.screen),
        ) {
            Text(
                stringResource(R.string.capsule_intro),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            VSpace(Spacing.md)
            OutlinedTextField(
                value = state.title,
                onValueChange = viewModel::onTitle,
                label = { Text(stringResource(R.string.capsule_field_title)) },
                singleLine = true,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.medium,
            )
            VSpace(Spacing.md)
            OutlinedTextField(
                value = state.message,
                onValueChange = viewModel::onMessage,
                label = { Text(stringResource(R.string.capsule_field_message)) },
                placeholder = { Text(stringResource(R.string.capsule_message_placeholder)) },
                minLines = 6,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                modifier = Modifier.fillMaxWidth().heightIn(min = 160.dp),
                shape = MaterialTheme.shapes.medium,
            )
            VSpace(Spacing.lg)
            SectionTitle(stringResource(R.string.capsule_open_date))
            VSpace(Spacing.sm)
            AssistChip(
                onClick = { showDate = true },
                label = { Text(DateFormats.fullDate(state.openDate)) },
                leadingIcon = { Icon(Icons.Outlined.CalendarMonth, contentDescription = null) },
            )
            Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                listOf(1L to R.string.capsule_in_1_month, 6L to R.string.capsule_in_6_months, 12L to R.string.capsule_in_1_year, 60L to R.string.capsule_in_5_years)
                    .forEach { (months, label) ->
                        val d = state.today.plusMonths(months)
                        FilterChip(selected = state.openDate == d, onClick = { viewModel.onOpenDate(d) }, label = { Text(stringResource(label)) })
                    }
            }
            VSpace(Spacing.lg)
            SectionTitle(stringResource(R.string.capsule_photo_optional))
            VSpace(Spacing.sm)
            val photo = state.photo
            if (photo != null) {
                Box {
                    AsyncImage(
                        model = photo,
                        contentDescription = stringResource(R.string.cd_capsule_photo),
                        contentScale = ContentScale.Crop,
                        modifier = Modifier.fillMaxWidth().aspectRatio(4f / 3f).clip(RoundedCornerShape(22.dp)),
                    )
                    FilledTonalIconButton(onClick = viewModel::removePhoto, modifier = Modifier.align(Alignment.TopEnd).padding(8.dp)) {
                        Icon(Icons.Outlined.Close, contentDescription = stringResource(R.string.cd_remove_capsule_photo))
                    }
                }
            } else {
                OutlinedButton(
                    onClick = {
                        suppressLock()
                        photoPicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                    },
                    enabled = !state.addingPhoto,
                    modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                ) {
                    if (state.addingPhoto) CircularProgressIndicator(Modifier.size(20.dp)) else Icon(Icons.Outlined.AddPhotoAlternate, contentDescription = null)
                    Text(stringResource(R.string.capsule_add_photo), modifier = Modifier.padding(start = Spacing.sm))
                }
            }
            VSpace(Spacing.lg)
            AppCard(Modifier.fillMaxWidth(), contentPadding = Spacing.md) {
                Text(stringResource(R.string.capsule_rules_title), style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.primary)
                Text(stringResource(R.string.capsule_rules), style = MaterialTheme.typography.bodySmall)
                if (notificationsOff) {
                    VSpace(Spacing.xs)
                    Text(stringResource(R.string.capsule_notifications_off), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            }
            VSpace(Spacing.lg)
            Button(
                onClick = { confirmSeal = true },
                enabled = state.canSave,
                modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp),
            ) {
                Icon(Icons.Outlined.Lock, contentDescription = null)
                Text(stringResource(R.string.capsule_seal), modifier = Modifier.padding(start = Spacing.sm))
            }
            VSpace(Spacing.xxl)
        }
    }

    if (showDate) {
        DateDialog(
            initial = state.openDate,
            min = TimeCapsule.earliestOpenDate(state.today),
            max = state.today.plusYears(50),
            onDismiss = { showDate = false },
            onPicked = viewModel::onOpenDate,
        )
    }
    if (confirmSeal) {
        AlertDialog(
            onDismissRequest = { confirmSeal = false },
            title = { Text(stringResource(R.string.capsule_seal_confirm_title)) },
            text = { Text(stringResource(R.string.capsule_seal_confirm_message, DateFormats.dayMonthYear(state.openDate))) },
            confirmButton = {
                TextButton(onClick = {
                    confirmSeal = false
                    // Bildirim izni yalnızca kapsül mühürlenirken (gerekirse) istenir; verilmese de kapsül oluşturulur.
                    if (Build.VERSION.SDK_INT >= 33 && !ReminderNotifications.canPost(context)) {
                        suppressLock()
                        notifPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
                    } else {
                        viewModel.seal()
                    }
                }) { Text(stringResource(R.string.capsule_seal)) }
            },
            dismissButton = { TextButton(onClick = { confirmSeal = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

// ---------------------------------------------------------------- Detay

@Composable
fun CapsuleDetailScreen(onBack: () -> Unit, viewModel: CapsuleDetailViewModel = hiltViewModel()) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val message by viewModel.message.collectAsStateWithLifecycle()
    val deleted by viewModel.deleted.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val snackbar = remember { SnackbarHostState() }
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    var showDate by rememberSaveable { mutableStateOf(false) }
    LaunchedEffect(deleted) { if (deleted) onBack() }
    LaunchedEffect(message) {
        message?.let {
            snackbar.showSnackbar(context.getString(it))
            viewModel.messageShown()
        }
    }

    Scaffold(
        topBar = {
            BackTopBar(stringResource(R.string.capsule_title), onBack) {
                if (state is CapsuleDetailState.Loaded) {
                    IconButton(onClick = { confirmDelete = true }) {
                        Icon(Icons.Outlined.Delete, contentDescription = stringResource(R.string.action_delete))
                    }
                }
            }
        },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        when (val s = state) {
            CapsuleDetailState.Loading -> LoadingBox(Modifier.padding(padding))
            CapsuleDetailState.NotFound -> if (!deleted) {
                EmptyState(
                    icon = Icons.Outlined.SearchOff,
                    title = stringResource(R.string.capsule_not_found),
                    message = "",
                    modifier = Modifier.padding(padding),
                )
            }
            is CapsuleDetailState.Loaded -> {
                val c = s.capsule
                Column(
                    Modifier
                        .fillMaxSize()
                        .padding(padding)
                        .verticalScroll(rememberScrollState())
                        .padding(horizontal = Spacing.screen),
                ) {
                    if (!c.isOpen) {
                        SealedContent(c, s.today, onChangeDate = { showDate = true })
                    } else {
                        Text(
                            stringResource(R.string.capsule_written_on, DateFormats.dayMonthYear(createdDate(c.createdAt))),
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.primary,
                        )
                        VSpace(Spacing.xs)
                        Text(c.title, style = MaterialTheme.typography.headlineSmall, modifier = Modifier.semantics { heading() })
                        c.photo?.let { photo ->
                            VSpace(Spacing.lg)
                            AsyncImage(
                                model = photo,
                                contentDescription = stringResource(R.string.cd_capsule_photo),
                                contentScale = ContentScale.Crop,
                                modifier = Modifier.fillMaxWidth().aspectRatio(4f / 3f).clip(RoundedCornerShape(22.dp)),
                            )
                        }
                        VSpace(Spacing.lg)
                        SelectionContainer { Text(c.message, style = MaterialTheme.typography.bodyLarge) }
                        VSpace(Spacing.xxl)
                    }
                }
                if (showDate) {
                    DateDialog(
                        initial = c.openDate,
                        min = TimeCapsule.earliestOpenDate(s.today),
                        max = s.today.plusYears(50),
                        onDismiss = { showDate = false },
                        onPicked = viewModel::changeOpenDate,
                    )
                }
            }
        }
    }

    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            title = { Text(stringResource(R.string.capsule_delete_title)) },
            text = { Text(stringResource(R.string.capsule_delete_message)) },
            confirmButton = {
                TextButton(onClick = {
                    confirmDelete = false
                    viewModel.delete()
                }) { Text(stringResource(R.string.action_delete), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun SealedContent(c: TimeCapsule, today: LocalDate, onChangeDate: () -> Unit) {
    val days = ChronoUnit.DAYS.between(today, c.openDate).toInt()
    Column(Modifier.fillMaxWidth().padding(top = Spacing.xl), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(
            Modifier.size(112.dp).background(MaterialTheme.colorScheme.secondaryContainer, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Icon(Icons.Outlined.Lock, contentDescription = null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(48.dp))
        }
        VSpace(Spacing.lg)
        Text(c.title, style = MaterialTheme.typography.titleLarge, textAlign = TextAlign.Center, modifier = Modifier.semantics { heading() })
        VSpace(Spacing.sm)
        Text(
            stringResource(R.string.capsule_sealed_until, DateFormats.fullDate(c.openDate)),
            style = MaterialTheme.typography.bodyLarge,
            textAlign = TextAlign.Center,
        )
        Text(
            pluralStringResource(R.plurals.capsule_days_left, days, days),
            style = MaterialTheme.typography.titleMedium,
            color = MaterialTheme.colorScheme.primary,
        )
        VSpace(Spacing.md)
        Text(
            stringResource(R.string.capsule_sealed_explain),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            textAlign = TextAlign.Center,
        )
        VSpace(Spacing.lg)
        OutlinedButton(onClick = onChangeDate) {
            Icon(Icons.Outlined.CalendarMonth, contentDescription = null)
            Text(stringResource(R.string.capsule_change_date), modifier = Modifier.padding(start = Spacing.sm))
        }
    }
}

private fun createdDate(millis: Long): LocalDate = Instant.ofEpochMilli(millis).atZone(ZoneId.systemDefault()).toLocalDate()
