package com.magiclumos.kararver.ui.quickpick

import com.magiclumos.kararver.ai.AiTask
import com.magiclumos.kararver.ui.cloud.AiAssistButton
import com.magiclumos.kararver.ui.cloud.AiContext
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.KeyboardArrowDown
import androidx.compose.material.icons.outlined.KeyboardArrowUp
import androidx.compose.material.icons.outlined.Lightbulb
import androidx.compose.material.icons.outlined.PlaylistAdd
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilledTonalButton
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
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.domain.WheelMath
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.DecisionWheel
import com.magiclumos.kararver.ui.components.EmojiButton
import com.magiclumos.kararver.ui.theme.wheelColors
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.LocalAppSettings
import com.magiclumos.kararver.ui.components.UiText
import com.magiclumos.kararver.ui.components.rememberResultFeedback
import com.magiclumos.kararver.ui.theme.ResultTextStyle
import kotlinx.coroutines.launch

@Composable
fun QuickPickScreen(
    viewModel: QuickPickViewModel,
    template: Pair<String, List<String>>?,
    onBack: () -> Unit,
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val settings = LocalAppSettings.current
    val feedback = rememberResultFeedback(settings)
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    val defaultTitle = stringResource(R.string.qp_default_title)
    var showBulk by rememberSaveable { mutableStateOf(false) }
    var editing by remember { mutableStateOf<OptionItem?>(null) }

    LaunchedEffect(template) { template?.let { viewModel.prefill(it.first, it.second) } }

    val message = state.message
    LaunchedEffect(message) {
        if (message != null) {
            snackbar.showSnackbar(message.resolve(context))
            viewModel.messageShown()
        }
    }

    // Çark animasyonu: hedef indeks önceden belirlenmiştir, animasyon yalnızca onu gösterir.
    val rotation = remember { Animatable(0f) }
    val scope = rememberCoroutineScope()
    val spin = state.spin
    var handledToken by rememberSaveable { mutableLongStateOf(-1L) }
    LaunchedEffect(spin?.token) {
        if (spin == null) return@LaunchedEffect
        val count = state.options.size
        if (spin.index !in 0 until count) return@LaunchedEffect
        if (state.isSpinning && !settings.reduceMotion) {
            val target = WheelMath.targetRotation(rotation.value, spin.index, count, fullSpins = 5)
            rotation.animateTo(target, tween(durationMillis = 3200, easing = CubicBezierEasing(0.1f, 0.8f, 0.2f, 1f)))
        } else {
            rotation.snapTo(WheelMath.targetRotation(rotation.value, spin.index, count, fullSpins = 0))
        }
        if (state.isSpinning) viewModel.onSpinFinished()
        // Ekran döndürmede aynı sonuç için tekrar titreşim/ses verilmez.
        if (handledToken != spin.token) feedback()
        handledToken = spin.token
    }
    // Seçenekler değişince çarkın açısı geçersizleşir; sıfırla.
    LaunchedEffect(state.options.size) { if (!state.isSpinning) scope.launch { rotation.snapTo(0f) } }

    Scaffold(
        topBar = { AppTopBar(stringResource(R.string.qp_title), onBack = onBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .imePadding()
                .testTag("qp_list"),
            contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            item {
                OutlinedTextField(
                    value = state.title,
                    onValueChange = viewModel::onTitleChange,
                    label = { Text(stringResource(R.string.qp_decision_title)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Next),
                )
            }
            item {
                Row(verticalAlignment = Alignment.Top) {
                    OutlinedTextField(
                        value = state.input,
                        onValueChange = viewModel::onInputChange,
                        label = { Text(stringResource(R.string.qp_option_hint)) },
                        singleLine = true,
                        isError = state.inputError != null,
                        supportingText = state.inputError?.let { e -> { Text(e.resolve()) } },
                        keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                        keyboardActions = KeyboardActions(onDone = { viewModel.addFromInput() }),
                        modifier = Modifier
                            .weight(1f)
                            .testTag("qp_input"),
                    )
                    IconButton(onClick = { viewModel.addFromInput() }, modifier = Modifier.padding(top = 8.dp)) {
                        Icon(Icons.Filled.Add, contentDescription = stringResource(R.string.qp_add_option))
                    }
                }
            }
            item {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(
                        pluralStringResource(R.plurals.qp_options_header, state.options.size, state.options.size),
                        style = MaterialTheme.typography.titleMedium,
                        modifier = Modifier.weight(1f),
                    )
                    TextButton(onClick = { showBulk = true }) {
                        Icon(Icons.Outlined.PlaylistAdd, contentDescription = null)
                        Spacer(Modifier.padding(2.dp))
                        Text(stringResource(R.string.qp_bulk_add))
                    }
                }
                AiAssistButton(
                    AiTask.OPTIONS,
                    { AiContext(state.title, state.options.map { it.label }) },
                    { list -> viewModel.addBulk(list.joinToString("\n") { it.text }) },
                )
            }
            if (state.options.isEmpty()) {
                item {
                    Text(
                        stringResource(R.string.qp_empty_state),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
            itemsIndexed(state.options, key = { _, o -> o.key }) { index, option ->
                OptionRow(
                    option = option,
                    canMoveUp = index > 0,
                    canMoveDown = index < state.options.lastIndex,
                    enabled = !state.isSpinning,
                    onEdit = { editing = option },
                    onEmoji = { viewModel.setEmoji(option.key, it) },
                    onRemove = { viewModel.removeOption(option.key) },
                    onMove = { viewModel.moveOption(option.key, it) },
                )
            }
            if (state.options.size in 1 until 2) {
                item { Text(stringResource(R.string.qp_min_options), color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall) }
            }
            if (state.options.size >= 2) {
                item {
                    val wheelDesc = pluralStringResource(R.plurals.qp_wheel_desc, state.options.size, state.options.size)
                    DecisionWheel(
                        labels = state.options.map { it.display },
                        palette = wheelColors(settings.wheelPalette),
                        rotation = rotation.value,
                        modifier = Modifier
                            .padding(vertical = 8.dp)
                            .widthIn(max = 420.dp)
                            .semantics { contentDescription = wheelDesc },
                    )
                }
            }
            item {
                ResultCard(state)
            }
            item {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button(
                        onClick = { viewModel.pick(animated = !settings.reduceMotion) },
                        enabled = state.canPick,
                        modifier = Modifier
                            .fillMaxWidth()
                            .heightIn(min = 52.dp)
                            .testTag("qp_spin"),
                    ) { Text(stringResource(if (state.result != null) R.string.qp_pick_again else R.string.qp_spin)) }
                    OutlinedButton(
                        onClick = { viewModel.pick(animated = false) },
                        enabled = state.canPick,
                        modifier = Modifier
                            .fillMaxWidth()
                            .testTag("qp_instant"),
                    ) { Text(stringResource(R.string.qp_pick_instant)) }
                    FilledTonalButton(
                        onClick = { viewModel.save(defaultTitle) },
                        enabled = state.options.size >= 2 && !state.isSpinning,
                        modifier = Modifier
                            .fillMaxWidth()
                            .testTag("qp_save"),
                    ) { Text(stringResource(R.string.qp_save)) }
                }
            }
            item { InfoNote(stringResource(R.string.qp_fairness_note)) }
            item { Spacer(Modifier.height(24.dp)) }
        }
    }

    if (showBulk) {
        BulkAddDialog(
            onDismiss = { showBulk = false },
            onAdd = { text ->
                viewModel.addBulk(text)
                showBulk = false
            },
        )
    }

    state.duplicatePrompt?.let { prompt ->
        AlertDialog(
            onDismissRequest = viewModel::dismissDuplicate,
            title = { Text(stringResource(R.string.qp_duplicate_title)) },
            text = {
                Text(
                    if (prompt.labels.size == 1) stringResource(R.string.qp_duplicate_body, prompt.labels.first())
                    else stringResource(R.string.qp_duplicate_bulk_body, prompt.duplicates.joinToString(", ")),
                )
            },
            confirmButton = { TextButton(onClick = viewModel::confirmDuplicate) { Text(stringResource(R.string.action_continue_anyway)) } },
            dismissButton = { TextButton(onClick = viewModel::dismissDuplicate) { Text(stringResource(R.string.action_cancel)) } },
        )
    }

    editing?.let { option ->
        EditOptionDialog(
            initial = option.label,
            onDismiss = { editing = null },
            onSave = { label -> viewModel.editOption(option.key, label).also { if (it == null) editing = null } },
        )
    }
}

@Composable
private fun ResultCard(state: QuickPickState) {
    val result = state.result
    Card(
        modifier = Modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.secondaryContainer),
    ) {
        Column(
            Modifier
                .fillMaxWidth()
                .padding(16.dp)
                .semantics { liveRegion = LiveRegionMode.Polite }
                .testTag("qp_result"),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Text(stringResource(R.string.qp_result_label), style = MaterialTheme.typography.labelLarge)
            when {
                state.isSpinning -> Text(stringResource(R.string.qp_spinning), style = MaterialTheme.typography.titleLarge)
                result != null -> {
                    Icon(Icons.Outlined.Lightbulb, contentDescription = null)
                    val announce = stringResource(R.string.qp_result_announce, result)
                    Text(
                        result,
                        style = ResultTextStyle,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.semantics { contentDescription = announce },
                    )
                }
                else -> Text("—", style = MaterialTheme.typography.titleLarge)
            }
        }
    }
}

@Composable
private fun OptionRow(
    option: OptionItem,
    canMoveUp: Boolean,
    canMoveDown: Boolean,
    enabled: Boolean,
    onEdit: () -> Unit,
    onRemove: () -> Unit,
    onMove: (Int) -> Unit,
    onEmoji: (String?) -> Unit,
) {
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest)) {
        Row(Modifier.padding(start = 12.dp), verticalAlignment = Alignment.CenterVertically) {
            Text(option.label, modifier = Modifier.weight(1f), style = MaterialTheme.typography.bodyLarge)
            if (enabled) EmojiButton(option.emoji, option.label, onEmoji) else option.emoji?.let { Text(it) }
            IconButton(onClick = { onMove(-1) }, enabled = enabled && canMoveUp) {
                Icon(Icons.Outlined.KeyboardArrowUp, contentDescription = stringResource(R.string.action_move_up, option.label))
            }
            IconButton(onClick = { onMove(1) }, enabled = enabled && canMoveDown) {
                Icon(Icons.Outlined.KeyboardArrowDown, contentDescription = stringResource(R.string.action_move_down, option.label))
            }
            IconButton(onClick = onEdit, enabled = enabled) {
                Icon(Icons.Outlined.Edit, contentDescription = stringResource(R.string.action_edit) + ": " + option.label)
            }
            IconButton(onClick = onRemove, enabled = enabled) {
                Icon(Icons.Outlined.Close, contentDescription = stringResource(R.string.action_remove_item, option.label))
            }
        }
    }
}

@Composable
private fun BulkAddDialog(onDismiss: () -> Unit, onAdd: (String) -> Unit) {
    var text by rememberSaveable { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.qp_bulk_title)) },
        text = {
            OutlinedTextField(
                value = text,
                onValueChange = { text = it },
                label = { Text(stringResource(R.string.qp_bulk_hint)) },
                minLines = 4,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("qp_bulk_input"),
            )
        },
        confirmButton = { TextButton(onClick = { onAdd(text) }, enabled = text.isNotBlank()) { Text(stringResource(R.string.action_add)) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun EditOptionDialog(initial: String, onDismiss: () -> Unit, onSave: (String) -> UiText?) {
    var text by rememberSaveable { mutableStateOf(initial) }
    var error by remember { mutableStateOf<UiText?>(null) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.qp_edit_option)) },
        text = {
            OutlinedTextField(
                value = text,
                onValueChange = { text = it; error = null },
                singleLine = true,
                isError = error != null,
                supportingText = error?.let { e -> { Text(e.resolve()) } },
                modifier = Modifier.fillMaxWidth(),
            )
        },
        confirmButton = { TextButton(onClick = { error = onSave(text) }) { Text(stringResource(R.string.action_save)) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}
