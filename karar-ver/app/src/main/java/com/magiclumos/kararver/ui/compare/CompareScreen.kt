package com.magiclumos.kararver.ui.compare

import com.magiclumos.kararver.ai.AiTask
import com.magiclumos.kararver.ui.cloud.AiAssistButton
import com.magiclumos.kararver.ui.cloud.AiContext
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.EmojiEvents
import androidx.compose.material.icons.outlined.ErrorOutline
import androidx.compose.material.icons.outlined.KeyboardArrowDown
import androidx.compose.material.icons.outlined.KeyboardArrowUp
import androidx.compose.material.icons.outlined.Balance
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Slider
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.domain.OptionBreakdown
import com.magiclumos.kararver.domain.ScoringError
import com.magiclumos.kararver.domain.ScoringOutcome
import com.magiclumos.kararver.domain.WeightedScoring
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.CategoryChips
import com.magiclumos.kararver.ui.components.EmojiButton
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.SectionHeader

@Composable
fun CompareScreen(
    viewModel: CompareViewModel,
    template: Pair<String, List<String>>?,
    onBack: () -> Unit,
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    var confirmExit by rememberSaveable { mutableStateOf(false) }

    LaunchedEffect(template) { template?.let { viewModel.prefill(it.first, it.second) } }
    val message = state.message
    LaunchedEffect(message) {
        if (message != null) {
            snackbar.showSnackbar(message.resolve(context))
            viewModel.messageShown()
        }
    }

    val handleBack = {
        when {
            state.showResult -> viewModel.backToEdit()
            state.dirty -> confirmExit = true
            else -> onBack()
        }
    }
    BackHandler(onBack = handleBack)

    Scaffold(
        topBar = { AppTopBar(stringResource(if (state.showResult) R.string.cmp_result_title else R.string.cmp_title), onBack = handleBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        val outcome = state.outcome
        if (state.showResult && outcome != null) {
            ResultContent(state, outcome, viewModel, Modifier.padding(padding))
        } else {
            EditContent(state, viewModel, Modifier.padding(padding))
        }
    }

    if (confirmExit) {
        ConfirmDialog(
            title = stringResource(R.string.cmp_unsaved_title),
            body = stringResource(R.string.cmp_unsaved_body),
            confirmLabel = stringResource(R.string.cmp_discard),
            destructive = true,
            onConfirm = { confirmExit = false; onBack() },
            onDismiss = { confirmExit = false },
        )
    }
}

@Composable
private fun EditContent(state: CompareState, vm: CompareViewModel, modifier: Modifier) {
    LazyColumn(
        modifier = modifier
            .fillMaxSize()
            .imePadding()
            .testTag("cmp_edit"),
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        item {
            OutlinedTextField(
                value = state.title,
                onValueChange = vm::onTitleChange,
                label = { Text(stringResource(R.string.cmp_decision_title)) },
                isError = state.titleError,
                supportingText = if (state.titleError) ({ Text(stringResource(R.string.cmp_title_required)) }) else null,
                singleLine = true,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("cmp_title"),
            )
        }
        item { SectionHeader(stringResource(R.string.journal_category)) }
        item { CategoryChips(state.category, vm::onCategory) }
        item { SectionHeader(stringResource(R.string.cmp_step_options)) }
        items(state.options, key = { "o${it.key}" }) { o ->
            val index = state.options.indexOf(o)
            Row(verticalAlignment = Alignment.CenterVertically) {
                OutlinedTextField(
                    value = o.label,
                    onValueChange = { vm.renameOption(o.key, it) },
                    label = { Text(stringResource(R.string.cmp_option_hint)) },
                    singleLine = true,
                    modifier = Modifier
                        .weight(1f)
                        .testTag("cmp_option_$index"),
                )
                EmojiButton(o.emoji, o.label) { vm.setEmoji(o.key, it) }
                IconButton(onClick = { vm.moveOption(o.key, -1) }, enabled = index > 0) {
                    Icon(Icons.Outlined.KeyboardArrowUp, stringResource(R.string.action_move_up, o.label))
                }
                IconButton(onClick = { vm.moveOption(o.key, 1) }, enabled = index < state.options.lastIndex) {
                    Icon(Icons.Outlined.KeyboardArrowDown, stringResource(R.string.action_move_down, o.label))
                }
                IconButton(onClick = { vm.removeOption(o.key) }) {
                    Icon(Icons.Outlined.Close, stringResource(R.string.action_remove_item, o.label))
                }
            }
        }
        item {
            TextButton(onClick = vm::addOption, modifier = Modifier.testTag("cmp_add_option")) {
                Icon(Icons.Filled.Add, null); Spacer(Modifier.width(4.dp)); Text(stringResource(R.string.cmp_add_option))
            }
            AiAssistButton(AiTask.OPTIONS, { AiContext(state.title, state.options.map { it.label }, state.criteria.map { it.name }, state.note) }, { list -> vm.addSuggestedOptions(list.map { it.text }) })
        }
        item { SectionHeader(stringResource(R.string.cmp_step_criteria)) }
        items(state.criteria, key = { "c${it.key}" }) { c ->
            val index = state.criteria.indexOf(c)
            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest)) {
                Column(Modifier.padding(12.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        OutlinedTextField(
                            value = c.name,
                            onValueChange = { vm.renameCriterion(c.key, it) },
                            label = { Text(stringResource(R.string.cmp_criterion_hint)) },
                            singleLine = true,
                            modifier = Modifier
                                .weight(1f)
                                .testTag("cmp_criterion_$index"),
                        )
                        IconButton(onClick = { vm.moveCriterion(c.key, -1) }, enabled = index > 0) {
                            Icon(Icons.Outlined.KeyboardArrowUp, stringResource(R.string.action_move_up, c.name))
                        }
                        IconButton(onClick = { vm.moveCriterion(c.key, 1) }, enabled = index < state.criteria.lastIndex) {
                            Icon(Icons.Outlined.KeyboardArrowDown, stringResource(R.string.action_move_down, c.name))
                        }
                        IconButton(onClick = { vm.removeCriterion(c.key) }) {
                            Icon(Icons.Outlined.Close, stringResource(R.string.action_remove_item, c.name))
                        }
                    }
                    OutlinedTextField(
                        value = c.group,
                        onValueChange = { vm.setGroup(c.key, it) },
                        label = { Text(stringResource(R.string.cmp_group_hint)) },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth().padding(top = 4.dp).testTag("cmp_group_$index"),
                    )
                    OutlinedTextField(
                        value = c.rationale,
                        onValueChange = { vm.setRationale(c.key, it) },
                        label = { Text(stringResource(R.string.cmp_rationale_hint)) },
                        modifier = Modifier.fillMaxWidth().padding(top = 4.dp),
                    )
                    Text(stringResource(R.string.cmp_weight_label, c.weight), style = MaterialTheme.typography.labelLarge, modifier = Modifier.padding(top = 8.dp))
                    val weightCd = stringResource(R.string.cmp_weight_cd, c.name)
                    Slider(
                        value = c.weight.toFloat(),
                        onValueChange = { vm.setWeight(c.key, Math.round(it)) },
                        valueRange = WeightedScoring.MIN_WEIGHT.toFloat()..WeightedScoring.MAX_WEIGHT.toFloat(),
                        steps = WeightedScoring.MAX_WEIGHT - WeightedScoring.MIN_WEIGHT - 1,
                        modifier = Modifier.semantics { contentDescription = weightCd },
                    )
                }
            }
        }
        item {
            TextButton(onClick = vm::addCriterion, modifier = Modifier.testTag("cmp_add_criterion")) {
                Icon(Icons.Filled.Add, null); Spacer(Modifier.width(4.dp)); Text(stringResource(R.string.cmp_add_criterion))
            }
            AiAssistButton(AiTask.CRITERIA, { AiContext(state.title, state.options.map { it.label }, state.criteria.map { it.name }, state.note) }, { list -> vm.addSuggestedCriteria(list.map { it.text }) })
        }
        item { SectionHeader(stringResource(R.string.cmp_step_scores)) }
        item { Text(stringResource(R.string.cmp_score_help), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant) }
        items(state.options, key = { "s${it.key}" }) { o ->
            val oIndex = state.options.indexOf(o)
            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest)) {
                Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(o.label.ifBlank { "—" }, style = MaterialTheme.typography.titleMedium)
                    state.criteria.forEachIndexed { cIndex, c ->
                        Text(c.name.ifBlank { "—" }, style = MaterialTheme.typography.bodyMedium)
                        ScorePicker(
                            optionLabel = o.label,
                            criterionName = c.name,
                            score = state.scores[o.key to c.key],
                            onScore = { vm.setScore(o.key, c.key, it) },
                            tagPrefix = "score_${oIndex}_$cIndex",
                        )
                    }
                }
            }
        }
        if (state.errors.isNotEmpty()) {
            item { ErrorsCard(state) }
        }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.padding(top = 8.dp)) {
                Button(
                    onClick = vm::calculate,
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(min = 52.dp)
                        .testTag("cmp_calculate"),
                ) { Text(stringResource(R.string.cmp_calculate)) }
                OutlinedButton(onClick = { vm.save() }, modifier = Modifier.fillMaxWidth().testTag("cmp_save_draft")) {
                    Text(stringResource(R.string.action_save))
                }
            }
        }
        item { Spacer(Modifier.height(32.dp)) }
    }
}

/** 1–5 puan seçici. Seçili puana tekrar dokunmak puanı temizler. */
@Composable
private fun ScorePicker(optionLabel: String, criterionName: String, score: Int?, onScore: (Int?) -> Unit, tagPrefix: String) {
    val missing = stringResource(R.string.cmp_score_missing)
    val cd = stringResource(R.string.cmp_score_cd, optionLabel, criterionName, score?.toString() ?: missing)
    FlowRow(
        horizontalArrangement = Arrangement.spacedBy(6.dp),
        modifier = Modifier
            .selectableGroup()
            .semantics { stateDescription = cd },
    ) {
        for (n in WeightedScoring.MIN_SCORE..WeightedScoring.MAX_SCORE) {
            val selected = score == n
            FilterChip(
                selected = selected,
                onClick = { onScore(if (selected) null else n) },
                label = { Text(n.toString()) },
                modifier = Modifier.testTag("${tagPrefix}_$n"),
            )
        }
    }
}

@Composable
private fun ErrorsCard(state: CompareState) {
    Card(
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer),
        modifier = Modifier
            .fillMaxWidth()
            .semantics { liveRegion = LiveRegionMode.Assertive }
            .testTag("cmp_errors"),
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Outlined.ErrorOutline, null, tint = MaterialTheme.colorScheme.onErrorContainer)
                Spacer(Modifier.width(8.dp))
                Text(
                    stringResource(R.string.cmp_missing_scores_title),
                    style = MaterialTheme.typography.titleSmall,
                    color = MaterialTheme.colorScheme.onErrorContainer,
                )
            }
            val missing = state.errors.filterIsInstance<ScoringError.MissingScore>()
            state.errors.filterNot { it is ScoringError.MissingScore }.distinct().forEach { e ->
                val text = when (e) {
                    ScoringError.TooFewOptions -> stringResource(R.string.cmp_need_options)
                    ScoringError.NoCriteria -> stringResource(R.string.cmp_need_criteria)
                    is ScoringError.BlankOption -> stringResource(R.string.cmp_blank_option)
                    is ScoringError.BlankCriterion -> stringResource(R.string.cmp_blank_criterion)
                    is ScoringError.InvalidWeight -> stringResource(R.string.cmp_invalid_weight, state.criterionName(e.criterionKey))
                    is ScoringError.ScoreOutOfRange -> stringResource(R.string.cmp_score_help)
                    is ScoringError.MissingScore -> ""
                }
                Text("• $text", color = MaterialTheme.colorScheme.onErrorContainer)
            }
            missing.forEach { e ->
                Text(
                    "• " + stringResource(R.string.cmp_missing_score_line, state.optionLabel(e.optionKey), state.criterionName(e.criterionKey)),
                    color = MaterialTheme.colorScheme.onErrorContainer,
                )
            }
            if (missing.isNotEmpty()) {
                Text(stringResource(R.string.cmp_missing_explain), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onErrorContainer)
            }
        }
    }
}

@Composable
private fun ResultContent(state: CompareState, outcome: ScoringOutcome.Computed, vm: CompareViewModel, modifier: Modifier) {
    val leaders = outcome.leaderKeys.map { state.optionLabel(it) }
    LazyColumn(
        modifier = modifier
            .fillMaxSize()
            .imePadding()
            .testTag("cmp_result"),
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        item {
            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.secondaryContainer), modifier = Modifier.fillMaxWidth()) {
                Column(Modifier.padding(16.dp).semantics { liveRegion = LiveRegionMode.Polite }) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(if (outcome.isTie) Icons.Outlined.Balance else Icons.Outlined.EmojiEvents, null)
                        Spacer(Modifier.width(8.dp))
                        Text(
                            if (outcome.isTie) stringResource(R.string.cmp_result_tie, leaders.joinToString(" · "))
                            else stringResource(R.string.cmp_result_leader, leaders.first()),
                            style = MaterialTheme.typography.titleLarge,
                            modifier = Modifier.testTag("cmp_headline"),
                        )
                    }
                    if (outcome.isTie) {
                        Text(stringResource(R.string.cmp_result_tie_explain), style = MaterialTheme.typography.bodyMedium, modifier = Modifier.padding(top = 8.dp))
                    }
                }
            }
        }
        items(outcome.ranking, key = { it.optionKey }) { b ->
            BreakdownCard(
                rank = outcome.ranking.indexOfFirst { it.total == b.total } + 1,
                breakdown = b,
                isLeader = b.optionKey in outcome.leaderKeys,
                maxPossible = outcome.maxPossible,
            )
        }
        item { ScoreChart(state, outcome) }
        item { ScoreTable(state, outcome) }
        state.sensitivity?.let { report -> item { SensitivitySection(state, report) } }
        val rationales = state.criteria.filter { it.rationale.isNotBlank() }
        if (rationales.isNotEmpty()) {
            item {
                Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest)) {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(stringResource(R.string.cmp_rationale_title), style = MaterialTheme.typography.titleSmall)
                        rationales.forEach { Text("• ${it.name}: ${it.rationale}", style = MaterialTheme.typography.bodySmall) }
                    }
                }
            }
        }
        item {
            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerHigh)) {
                Column(Modifier.padding(16.dp)) {
                    Text(stringResource(R.string.cmp_how_title), style = MaterialTheme.typography.titleSmall)
                    Text(stringResource(R.string.cmp_how_body, outcome.maxPossible), style = MaterialTheme.typography.bodyMedium)
                }
            }
        }
        item { InfoNote(stringResource(R.string.cmp_subjective_note) + " " + stringResource(R.string.cmp_disclaimer)) }
        item { SectionHeader(stringResource(R.string.cmp_final_choice)) }
        item {
            Column(Modifier.selectableGroup()) {
                (listOf<String?>(null) + state.options.map { it.label }).forEach { choice ->
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .heightIn(min = 48.dp)
                            .selectable(selected = state.finalChoice == choice, role = Role.RadioButton, onClick = { vm.onFinalChoice(choice) }),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        RadioButton(selected = state.finalChoice == choice, onClick = null)
                        Spacer(Modifier.width(8.dp))
                        Text(choice ?: stringResource(R.string.cmp_final_choice_none))
                    }
                }
            }
        }
        item {
            OutlinedTextField(
                value = state.note,
                onValueChange = vm::onNoteChange,
                label = { Text(stringResource(R.string.cmp_note)) },
                placeholder = { Text(stringResource(R.string.cmp_note_hint)) },
                minLines = 3,
                modifier = Modifier.fillMaxWidth(),
            )
        }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(onClick = { vm.save() }, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp).testTag("cmp_save")) {
                    Text(stringResource(R.string.action_save))
                }
                FilledTonalButton(onClick = vm::backToEdit, modifier = Modifier.fillMaxWidth()) {
                    Text(stringResource(R.string.cmp_edit_inputs))
                }
            }
        }
        item { Spacer(Modifier.height(24.dp)) }
    }
}

@Composable
private fun BreakdownCard(rank: Int, breakdown: OptionBreakdown, isLeader: Boolean, maxPossible: Int) {
    Card(
        colors = CardDefaults.cardColors(
            containerColor = if (isLeader) MaterialTheme.colorScheme.tertiaryContainer else MaterialTheme.colorScheme.surfaceContainerLowest,
        ),
        modifier = Modifier.fillMaxWidth(),
    ) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(stringResource(R.string.cmp_rank, rank), style = MaterialTheme.typography.titleMedium)
                Spacer(Modifier.width(8.dp))
                Text(breakdown.label, style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
                if (isLeader) {
                    Icon(Icons.Outlined.EmojiEvents, stringResource(R.string.cmp_leader_icon_cd), modifier = Modifier.size(20.dp))
                }
            }
            Text(pluralStringResource(R.plurals.cmp_points, maxPossible, breakdown.total, maxPossible), style = MaterialTheme.typography.bodyLarge)
            LinearProgressIndicator(
                progress = { if (maxPossible == 0) 0f else breakdown.total.toFloat() / maxPossible },
                modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp),
            )
            breakdown.lines.forEach { l ->
                Text(
                    stringResource(R.string.cmp_breakdown_line, l.criterionName, l.score, l.weight, l.contribution),
                    style = MaterialTheme.typography.bodySmall,
                )
            }
        }
    }
}
