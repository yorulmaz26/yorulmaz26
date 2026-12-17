package com.magiclumos.bugunneoldu.ui.events

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.AddPhotoAlternate
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.Celebration
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.Link
import androidx.compose.material.icons.outlined.LinkOff
import androidx.compose.material.icons.outlined.Repeat
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material.icons.outlined.SearchOff
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Switch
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
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.foundation.selection.toggleable
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.paging.compose.collectAsLazyPagingItems
import androidx.paging.compose.itemKey
import coil3.compose.AsyncImage
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.BrandColors
import com.magiclumos.bugunneoldu.core.designsystem.EmptyState
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.domain.EventCategory
import com.magiclumos.bugunneoldu.domain.EventOccurrence
import com.magiclumos.bugunneoldu.domain.LifeEvent
import com.magiclumos.bugunneoldu.domain.Recurrence
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import com.magiclumos.bugunneoldu.ui.components.DateDialog
import com.magiclumos.bugunneoldu.ui.components.EntryCard
import com.magiclumos.bugunneoldu.ui.components.entryHeadline
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor

@Composable
fun LifeEvent.categoryLabel(): String = customCategory?.name ?: stringResource(category.labelRes)

/**
 * Olay kartı: günlük kayıtlarından ayırt edilsin diye sıcak vurgu renginde (accent) kenarlık ve kategori simgesi taşır.
 * [occurrence] yıl dönümüyse "N. yıl dönümü" yazar.
 */
@Composable
fun EventCard(event: LifeEvent, onClick: () -> Unit, modifier: Modifier = Modifier, occurrence: EventOccurrence? = null, showDate: Boolean = true) {
    AppCard(
        onClick = onClick,
        contentPadding = Spacing.md,
        modifier = modifier
            .fillMaxWidth()
            .border(1.5.dp, MaterialTheme.colorScheme.tertiary, MaterialTheme.shapes.large),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                Modifier.size(44.dp).background(MaterialTheme.colorScheme.tertiaryContainer, CircleShape),
                contentAlignment = Alignment.Center,
            ) { Text(event.category.emoji, fontSize = 22.sp) }
            Column(Modifier.weight(1f).padding(start = Spacing.md)) {
                Text(
                    stringResource(R.string.event_label) + " · " + event.categoryLabel(),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Text(event.title, style = MaterialTheme.typography.titleSmall, maxLines = 2, overflow = TextOverflow.Ellipsis)
                val sub = when {
                    occurrence != null && occurrence.isAnniversary ->
                        pluralStringResource(R.plurals.event_anniversary, occurrence.years, occurrence.years) +
                            if (showDate) " · " + DateFormats.dayMonthYear(occurrence.date) else ""
                    showDate -> DateFormats.dayMonthYear(event.date)
                    else -> null
                }
                if (sub != null) {
                    Text(sub, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.primary)
                }
            }
            if (event.recurrence == Recurrence.YEARLY) {
                Icon(Icons.Outlined.Repeat, contentDescription = stringResource(R.string.event_yearly), tint = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}

// ---------------------------------------------------------------- Liste

@Composable
fun EventListScreen(
    onBack: () -> Unit,
    onNew: () -> Unit,
    onOpen: (String) -> Unit,
    viewModel: EventListViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    Scaffold(
        topBar = { BackTopBar(stringResource(R.string.events_title), onBack) },
        floatingActionButton = {
            val fabLabel = stringResource(R.string.event_new)
            ExtendedFloatingActionButton(
                onClick = onNew,
                // M3 ExtendedFAB metni clearAndSetSemantics altında tutuyor; TalkBack etiketi okusun diye açıkça verilir.
                modifier = Modifier.semantics { contentDescription = fabLabel },
                icon = { Icon(Icons.Outlined.Add, contentDescription = null) },
                text = { Text(stringResource(R.string.event_new)) },
            )
        },
    ) { padding ->
        when {
            state.loading -> LoadingBox(Modifier.padding(padding))
            state.byYear.isEmpty() -> EmptyState(
                icon = Icons.Outlined.Celebration,
                title = stringResource(R.string.events_empty_title),
                message = stringResource(R.string.events_empty_message),
                modifier = Modifier.padding(padding),
            )
            else -> LazyColumn(
                Modifier.fillMaxSize().padding(padding),
                contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = 96.dp),
                verticalArrangement = Arrangement.spacedBy(Spacing.sm),
            ) {
                if (state.upcoming.isNotEmpty()) {
                    item { SectionTitle(stringResource(R.string.events_upcoming)) }
                    items(state.upcoming, key = { "u-" + it.event.id + it.date }) { o ->
                        EventCard(o.event, { onOpen(o.event.id) }, occurrence = o)
                    }
                    item { VSpace(Spacing.sm) }
                }
                state.byYear.forEach { (year, events) ->
                    item(key = "y$year") { SectionTitle(year.toString()) }
                    items(events, key = { it.id }) { e -> EventCard(e, { onOpen(e.id) }) }
                }
            }
        }
    }
}

// ---------------------------------------------------------------- Düzenleyici

@Composable
fun EventEditorScreen(
    onClose: () -> Unit,
    onSaved: (String) -> Unit,
    viewModel: EventEditorViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val categories by viewModel.categories.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current
    val snackbar = remember { SnackbarHostState() }
    var showDate by rememberSaveable { mutableStateOf(false) }
    var newCategory by rememberSaveable { mutableStateOf<String?>(null) }
    var deleteCategoryId by rememberSaveable { mutableStateOf<String?>(null) }
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { viewModel.pickCover(it) }

    LaunchedEffect(state.error) {
        state.error?.let {
            snackbar.showSnackbar(context.getString(it))
            viewModel.errorShown()
        }
    }
    LaunchedEffect(state.savedId) { state.savedId?.let(onSaved) }

    Scaffold(
        topBar = {
            BackTopBar(stringResource(if (state.isNew) R.string.event_new else R.string.event_edit), onClose) {
                TextButton(onClick = viewModel::save, enabled = state.canSave) { Text(stringResource(R.string.action_save)) }
            }
        },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        if (state.loading) {
            LoadingBox(Modifier.padding(padding))
            return@Scaffold
        }
        Column(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .imePadding()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Spacing.screen),
        ) {
            OutlinedTextField(
                value = state.title,
                onValueChange = viewModel::onTitle,
                label = { Text(stringResource(R.string.event_field_title)) },
                singleLine = true,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.medium,
            )
            VSpace(Spacing.md)
            AssistChip(
                onClick = { showDate = true },
                label = { Text(DateFormats.fullDate(state.date)) },
                leadingIcon = { Icon(Icons.Outlined.CalendarMonth, contentDescription = null) },
            )
            VSpace(Spacing.lg)
            SectionTitle(stringResource(R.string.event_category))
            VSpace(Spacing.sm)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                EventCategory.selectable.forEach { c ->
                    FilterChip(
                        selected = state.customCategoryId == null && state.category == c,
                        onClick = { viewModel.onCategory(c) },
                        label = { Text(stringResource(c.labelRes)) },
                        leadingIcon = { Text(c.emoji) },
                        colors = FilterChipDefaults.filterChipColors(selectedContainerColor = MaterialTheme.colorScheme.primaryContainer),
                    )
                }
                categories.forEach { c ->
                    FilterChip(
                        selected = state.customCategoryId == c.id,
                        onClick = { viewModel.onCustomCategory(c.id) },
                        label = { Text(c.name) },
                        leadingIcon = { Text(EventCategory.CUSTOM.emoji) },
                        trailingIcon = {
                            Icon(
                                Icons.Outlined.Close,
                                contentDescription = stringResource(R.string.cd_delete_category, c.name),
                                modifier = Modifier.size(24.dp).clip(CircleShape).clickable(role = Role.Button) { deleteCategoryId = c.id }.padding(3.dp),
                            )
                        },
                        colors = FilterChipDefaults.filterChipColors(selectedContainerColor = MaterialTheme.colorScheme.primaryContainer),
                    )
                }
                AssistChip(
                    onClick = { newCategory = "" },
                    label = { Text(stringResource(R.string.event_new_category)) },
                    leadingIcon = { Icon(Icons.Outlined.Add, contentDescription = null) },
                )
            }
            VSpace(Spacing.lg)
            Row(
                Modifier
                    .fillMaxWidth()
                    .toggleable(value = state.recurrence == Recurrence.YEARLY, role = Role.Switch, onValueChange = viewModel::onRecurrence)
                    .padding(vertical = Spacing.sm),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(Modifier.weight(1f)) {
                    Text(stringResource(R.string.event_yearly), style = MaterialTheme.typography.titleSmall)
                    Text(stringResource(R.string.event_yearly_hint), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                Switch(checked = state.recurrence == Recurrence.YEARLY, onCheckedChange = null)
            }
            VSpace(Spacing.md)
            OutlinedTextField(
                value = state.description,
                onValueChange = viewModel::onDescription,
                label = { Text(stringResource(R.string.event_field_description)) },
                minLines = 3,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                modifier = Modifier.fillMaxWidth(),
                shape = MaterialTheme.shapes.medium,
            )
            VSpace(Spacing.lg)
            SectionTitle(stringResource(R.string.event_cover_optional))
            VSpace(Spacing.sm)
            val cover = state.cover
            if (cover != null) {
                Box {
                    AsyncImage(
                        model = cover,
                        contentDescription = stringResource(R.string.cd_event_cover),
                        contentScale = ContentScale.Crop,
                        modifier = Modifier.fillMaxWidth().aspectRatio(16f / 9f).clip(RoundedCornerShape(22.dp)),
                    )
                    FilledTonalIconButton(onClick = viewModel::removeCover, modifier = Modifier.align(Alignment.TopEnd).padding(8.dp)) {
                        Icon(Icons.Outlined.Close, contentDescription = stringResource(R.string.cd_remove_cover))
                    }
                }
            } else {
                OutlinedButton(
                    onClick = {
                        suppressLock()
                        picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                    },
                    enabled = !state.addingCover,
                    modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                ) {
                    if (state.addingCover) CircularProgressIndicator(Modifier.size(20.dp)) else Icon(Icons.Outlined.AddPhotoAlternate, contentDescription = null)
                    Text(stringResource(R.string.event_add_cover), modifier = Modifier.padding(start = Spacing.sm))
                }
            }
            VSpace(Spacing.xl)
            Button(onClick = viewModel::save, enabled = state.canSave, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp)) {
                Text(stringResource(R.string.event_save))
            }
            VSpace(Spacing.xxl)
        }
    }

    if (showDate) {
        DateDialog(initial = state.date, onDismiss = { showDate = false }, onPicked = viewModel::onDate)
    }
    newCategory?.let { text ->
        AlertDialog(
            onDismissRequest = { newCategory = null },
            title = { Text(stringResource(R.string.event_new_category)) },
            text = {
                OutlinedTextField(
                    value = text,
                    onValueChange = { newCategory = it.take(40) },
                    singleLine = true,
                    label = { Text(stringResource(R.string.event_category_name)) },
                    keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                )
            },
            confirmButton = {
                TextButton(enabled = text.isNotBlank(), onClick = {
                    viewModel.addCategory(text)
                    newCategory = null
                }) { Text(stringResource(R.string.action_add)) }
            },
            dismissButton = { TextButton(onClick = { newCategory = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
    deleteCategoryId?.let { id ->
        AlertDialog(
            onDismissRequest = { deleteCategoryId = null },
            title = { Text(stringResource(R.string.event_delete_category_title)) },
            text = { Text(stringResource(R.string.event_delete_category_message)) },
            confirmButton = {
                TextButton(onClick = {
                    viewModel.deleteCategory(id)
                    deleteCategoryId = null
                }) { Text(stringResource(R.string.action_delete), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { deleteCategoryId = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

// ---------------------------------------------------------------- Detay

@Composable
fun EventDetailScreen(
    onBack: () -> Unit,
    onEdit: (String) -> Unit,
    onOpenEntry: (String) -> Unit,
    onLinkEntries: (String) -> Unit,
    viewModel: EventDetailViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val deleted by viewModel.deleted.collectAsStateWithLifecycle()
    var confirmDelete by rememberSaveable { mutableStateOf(false) }
    LaunchedEffect(deleted) { if (deleted) onBack() }

    Scaffold(
        topBar = {
            BackTopBar(stringResource(R.string.event_label), onBack) {
                val e = (state as? EventDetailState.Loaded)?.event
                if (e != null) {
                    IconButton(onClick = { onEdit(e.id) }) { Icon(Icons.Outlined.Edit, contentDescription = stringResource(R.string.action_edit)) }
                    IconButton(onClick = { confirmDelete = true }) { Icon(Icons.Outlined.Delete, contentDescription = stringResource(R.string.action_delete)) }
                }
            }
        },
    ) { padding ->
        when (val s = state) {
            EventDetailState.Loading -> LoadingBox(Modifier.padding(padding))
            EventDetailState.NotFound -> if (!deleted) {
                EmptyState(Icons.Outlined.SearchOff, stringResource(R.string.event_not_found), "", Modifier.padding(padding))
            }
            is EventDetailState.Loaded -> {
                val e = s.event
                LazyColumn(
                    Modifier.fillMaxSize().padding(padding),
                    contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
                    verticalArrangement = Arrangement.spacedBy(Spacing.sm),
                ) {
                    e.cover?.let { cover ->
                        item {
                            AsyncImage(
                                model = cover,
                                contentDescription = stringResource(R.string.cd_event_cover),
                                contentScale = ContentScale.Crop,
                                modifier = Modifier.fillMaxWidth().aspectRatio(16f / 9f).clip(RoundedCornerShape(22.dp)),
                            )
                        }
                    }
                    item {
                        Text("${e.category.emoji}  ${e.categoryLabel()}", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.primary)
                        Text(e.title, style = MaterialTheme.typography.headlineSmall, modifier = Modifier.semantics { heading() })
                        Text(DateFormats.fullDate(e.date), style = MaterialTheme.typography.bodyLarge)
                        if (e.recurrence == Recurrence.YEARLY) {
                            Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(top = Spacing.xs)) {
                                Icon(Icons.Outlined.Repeat, contentDescription = null, modifier = Modifier.size(18.dp), tint = MaterialTheme.colorScheme.primary)
                                val next = s.nextAnniversary
                                Text(
                                    if (next != null) stringResource(
                                        R.string.event_next_anniversary,
                                        DateFormats.dayMonthYear(next),
                                        pluralStringResource(R.plurals.event_anniversary, e.yearsSince(next), e.yearsSince(next)),
                                    ) else stringResource(R.string.event_yearly),
                                    style = MaterialTheme.typography.bodyMedium,
                                    modifier = Modifier.padding(start = Spacing.xs),
                                )
                            }
                        }
                        if (e.description.isNotBlank()) {
                            VSpace(Spacing.md)
                            Text(e.description, style = MaterialTheme.typography.bodyLarge)
                        }
                        VSpace(Spacing.lg)
                        SectionTitle(
                            stringResource(R.string.event_linked_entries),
                            trailing = {
                                TextButton(onClick = { onLinkEntries(e.id) }) {
                                    Icon(Icons.Outlined.Link, contentDescription = null)
                                    Text(stringResource(R.string.event_link_entries), modifier = Modifier.padding(start = 4.dp))
                                }
                            },
                        )
                        if (s.linked.isEmpty()) {
                            Text(
                                stringResource(R.string.event_no_linked),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                        }
                    }
                    items(s.linked, key = { it.id }) { entry ->
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            EntryCard(entry, onClick = { onOpenEntry(entry.id) }, onToggleFavorite = null, modifier = Modifier.weight(1f))
                            IconButton(onClick = { viewModel.unlink(entry.id) }) {
                                Icon(Icons.Outlined.LinkOff, contentDescription = stringResource(R.string.cd_unlink_entry, entryHeadline(entry)))
                            }
                        }
                    }
                }
            }
        }
    }
    if (confirmDelete) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            title = { Text(stringResource(R.string.event_delete_title)) },
            text = { Text(stringResource(R.string.event_delete_message)) },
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

// ---------------------------------------------------------------- Kayıt bağlama

@Composable
fun LinkEntriesScreen(onBack: () -> Unit, viewModel: LinkEntriesViewModel = hiltViewModel()) {
    val query by viewModel.query.collectAsStateWithLifecycle()
    val linked by viewModel.linkedIds.collectAsStateWithLifecycle()
    val items = viewModel.entries.collectAsLazyPagingItems()
    Scaffold(topBar = { BackTopBar(stringResource(R.string.event_link_entries), onBack) }) { padding ->
        Column(Modifier.fillMaxSize().padding(padding)) {
            OutlinedTextField(
                value = query,
                onValueChange = viewModel::onQuery,
                leadingIcon = { Icon(Icons.Outlined.Search, contentDescription = null) },
                placeholder = { Text(stringResource(R.string.memories_search_hint)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth().padding(horizontal = Spacing.screen),
                shape = MaterialTheme.shapes.large,
            )
            LazyColumn(
                contentPadding = PaddingValues(Spacing.screen),
                verticalArrangement = Arrangement.spacedBy(Spacing.xs),
            ) {
                items(items.itemCount, key = items.itemKey { it.id }) { i ->
                    val entry = items[i] ?: return@items
                    val checked = entry.id in linked
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .clip(MaterialTheme.shapes.medium)
                            .toggleable(value = checked, role = Role.Checkbox, onValueChange = { viewModel.toggle(entry.id) })
                            .padding(vertical = Spacing.xs),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Checkbox(checked = checked, onCheckedChange = null)
                        Column(Modifier.weight(1f).padding(start = Spacing.sm)) {
                            Text(DateFormats.dayMonthYear(entry.entryDate), style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.primary)
                            Text(entryHeadline(entry), style = MaterialTheme.typography.bodyLarge, maxLines = 2, overflow = TextOverflow.Ellipsis)
                        }
                    }
                }
            }
        }
    }
}
