package com.magiclumos.bugunneoldu.ui.ai

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.SuggestionChip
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
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.data.ai.AiDataType
import com.magiclumos.bugunneoldu.data.ai.AiException
import com.magiclumos.bugunneoldu.data.ai.AiResult
import com.magiclumos.bugunneoldu.data.ai.AiTask
import com.magiclumos.bugunneoldu.ui.components.BackTopBar

@Composable
fun AiScreen(
    onBack: () -> Unit,
    onOpenEntry: (String) -> Unit,
    onOpenPremium: () -> Unit,
    viewModel: AiViewModel = hiltViewModel(),
) {
    val s by viewModel.state.collectAsStateWithLifecycle()
    val snackbar = remember { SnackbarHostState() }
    val savedText = stringResource(R.string.ai_saved)
    LaunchedEffect(s.savedMessage) {
        if (s.savedMessage) { snackbar.showSnackbar(savedText); viewModel.savedShown() }
    }
    var saving by remember { mutableStateOf<AiResult?>(null) }

    Scaffold(
        topBar = { BackTopBar(stringResource(R.string.ai_title), onBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        LazyColumn(
            Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item {
                AppCard {
                    Text(stringResource(R.string.ai_intro), style = MaterialTheme.typography.bodyMedium)
                    Text(
                        stringResource(R.string.ai_disclaimer),
                        Modifier.padding(top = Spacing.sm),
                        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
            when {
                !s.configured -> item { Info(R.string.ai_not_configured) }
                !s.consent.granted -> item { ConsentCard(onGrant = viewModel::grantConsent) }
                else -> {
                    item { ConsentSummary(s.consent.types, viewModel::revokeConsent) }
                    if (!s.premium) item {
                        AppCard {
                            Text(stringResource(R.string.ai_need_premium), style = MaterialTheme.typography.bodyMedium)
                            TextButton(onClick = onOpenPremium) { Text(stringResource(R.string.ai_open_premium)) }
                        }
                    }
                    item { Tasks(enabled = !s.running, year = viewModel.currentYear(), vm = viewModel) }
                    if (s.running) item {
                        AppCard {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
                                CircularProgressIndicator(Modifier.size(20.dp), strokeWidth = 2.dp)
                                Text(stringResource(R.string.ai_working), Modifier.weight(1f))
                                TextButton(onClick = viewModel::cancel) { Text(stringResource(R.string.ai_cancel)) }
                            }
                        }
                    }
                    s.error?.let { kind ->
                        item {
                            AppCard {
                                Text(stringResource(errorText(kind)), style = MaterialTheme.typography.bodyMedium)
                                if (kind == AiException.Kind.NEED_PREMIUM || kind == AiException.Kind.NEED_SIGN_IN) {
                                    TextButton(onClick = onOpenPremium) { Text(stringResource(R.string.ai_open_premium)) }
                                }
                            }
                        }
                    }
                    s.result?.let { r ->
                        item { ResultHeader(r) }
                        if (r.items.isEmpty()) item { Info(if (r.task == AiTask.SEARCH) R.string.ai_search_empty else R.string.ai_result_empty) }
                        items(r.items) { it ->
                            AppCard {
                                Text(it.text, style = MaterialTheme.typography.bodyMedium)
                                @OptIn(ExperimentalLayoutApi::class)
                                FlowRow(Modifier.padding(top = Spacing.sm), horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                                    it.sources.forEach { src ->
                                        val label = DateFormats.dayMonthYear(src.date) + if (src.title.isNotBlank()) " · ${src.title.take(24)}" else ""
                                        val desc = stringResource(R.string.ai_source_cd, label)
                                        SuggestionChip(
                                            onClick = { onOpenEntry(src.id) },
                                            label = { Text(label) },
                                            modifier = Modifier.semantics { contentDescription = desc },
                                        )
                                    }
                                }
                            }
                        }
                        if (r.items.isNotEmpty() && r.task != AiTask.SEARCH) item {
                            ResultActions(r, onSave = { saving = r }, onDismiss = viewModel::dismissResult)
                        }
                    }
                }
            }
        }
    }

    saving?.let { r ->
        SaveDialog(
            initialTitle = stringResource(if (r.task == AiTask.YEAR_SUMMARY) R.string.ai_save_title_year else R.string.ai_save_title_period),
            initialText = r.items.joinToString("\n") { "• " + it.text },
            onDismiss = { saving = null },
            onSave = { t, c -> viewModel.saveReviewed(t, c); saving = null },
        )
    }
}

@Composable
private fun Info(text: Int) {
    AppCard { Text(stringResource(text), style = MaterialTheme.typography.bodyMedium) }
}

@Composable
private fun ConsentCard(onGrant: (Set<AiDataType>) -> Unit) {
    var title by rememberSaveable { mutableStateOf(false) }
    var text by rememberSaveable { mutableStateOf(false) }
    var mood by rememberSaveable { mutableStateOf(false) }
    AppCard {
        Text(stringResource(R.string.ai_consent_title), style = MaterialTheme.typography.titleSmall)
        Text(
            stringResource(R.string.ai_consent_body),
            Modifier.padding(top = Spacing.sm),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        ConsentRow(R.string.ai_type_title, title) { title = it }
        ConsentRow(R.string.ai_type_text, text) { text = it }
        ConsentRow(R.string.ai_type_mood, mood) { mood = it }
        Button(
            onClick = {
                onGrant(buildSet {
                    if (title) add(AiDataType.TITLE)
                    if (text) add(AiDataType.TEXT)
                    if (mood) add(AiDataType.MOOD)
                })
            },
            enabled = title || text,
            modifier = Modifier.fillMaxWidth().padding(top = Spacing.md),
        ) { Text(stringResource(R.string.ai_consent_accept)) }
    }
}

@Composable
private fun ConsentRow(label: Int, checked: Boolean, onChange: (Boolean) -> Unit) {
    Row(
        Modifier.fillMaxWidth().heightIn(min = 48.dp).toggleable(checked, role = Role.Checkbox, onValueChange = onChange),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Checkbox(checked = checked, onCheckedChange = null)
        Text(stringResource(label), Modifier.padding(start = Spacing.sm), style = MaterialTheme.typography.bodyMedium)
    }
}

@Composable
private fun ConsentSummary(types: Set<AiDataType>, onRevoke: () -> Unit) {
    val names = types.sortedBy { it.ordinal }.map {
        stringResource(
            when (it) {
                AiDataType.TITLE -> R.string.ai_type_title_short
                AiDataType.TEXT -> R.string.ai_type_text_short
                AiDataType.MOOD -> R.string.ai_type_mood_short
            },
        )
    }
    AppCard {
        Text(stringResource(R.string.ai_consent_given, names.joinToString(", ")), style = MaterialTheme.typography.bodySmall)
        TextButton(onClick = onRevoke) { Text(stringResource(R.string.ai_consent_revoke)) }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun Tasks(enabled: Boolean, year: Int, vm: AiViewModel) {
    var query by rememberSaveable { mutableStateOf("") }
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
        SectionTitle(stringResource(R.string.ai_section_summary))
        FlowRow(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            AssistChip(onClick = { vm.summarize(AiPeriod.LAST_7_DAYS) }, enabled = enabled, label = { Text(stringResource(R.string.ai_period_week)) })
            AssistChip(onClick = { vm.summarize(AiPeriod.THIS_MONTH) }, enabled = enabled, label = { Text(stringResource(R.string.ai_period_month)) })
            AssistChip(onClick = { vm.summarize(AiPeriod.LAST_3_MONTHS) }, enabled = enabled, label = { Text(stringResource(R.string.ai_period_quarter)) })
            AssistChip(onClick = { vm.yearSummary(year) }, enabled = enabled, label = { Text(stringResource(R.string.ai_year, year)) })
            AssistChip(onClick = { vm.yearSummary(year - 1) }, enabled = enabled, label = { Text(stringResource(R.string.ai_year, year - 1)) })
        }
        SectionTitle(stringResource(R.string.ai_section_search))
        OutlinedTextField(
            value = query,
            onValueChange = { query = it.take(500) },
            label = { Text(stringResource(R.string.ai_search_hint)) },
            singleLine = true,
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
            keyboardActions = KeyboardActions(onSearch = { if (query.isNotBlank() && enabled) vm.search(query) }),
            modifier = Modifier.fillMaxWidth(),
        )
        OutlinedButton(onClick = { vm.search(query) }, enabled = enabled && query.isNotBlank(), modifier = Modifier.fillMaxWidth()) {
            Text(stringResource(R.string.ai_search_button))
        }
    }
}

@Composable
private fun ResultHeader(r: AiResult) {
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.xs)) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Icon(Icons.Outlined.AutoAwesome, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
            Text(stringResource(R.string.ai_generated_label), style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.primary)
        }
        Text(
            pluralStringResource(R.plurals.ai_used_entries, r.usedEntries, r.usedEntries) +
                (if (r.truncated) " " + stringResource(R.string.ai_truncated) else "") +
                (r.remaining?.let { " " + stringResource(R.string.ai_remaining, it) } ?: ""),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        Text(stringResource(R.string.ai_review_note), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
private fun ResultActions(r: AiResult, onSave: () -> Unit, onDismiss: () -> Unit) {
    val clipboard = LocalClipboardManager.current
    Row(horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        OutlinedButton(onClick = { clipboard.setText(AnnotatedString(r.items.joinToString("\n") { "• " + it.text })) }) {
            Text(stringResource(R.string.ai_copy))
        }
        Button(onClick = onSave) { Text(stringResource(R.string.ai_edit_save)) }
        TextButton(onClick = onDismiss) { Text(stringResource(R.string.ai_discard)) }
    }
}

@Composable
private fun SaveDialog(initialTitle: String, initialText: String, onDismiss: () -> Unit, onSave: (String, String) -> Unit) {
    var title by rememberSaveable { mutableStateOf(initialTitle) }
    var text by rememberSaveable { mutableStateOf(initialText) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.ai_edit_save)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
                Text(stringResource(R.string.ai_save_note), style = MaterialTheme.typography.bodySmall)
                OutlinedTextField(title, { title = it.take(200) }, label = { Text(stringResource(R.string.ai_save_field_title)) }, singleLine = true)
                OutlinedTextField(text, { text = it }, label = { Text(stringResource(R.string.ai_save_field_text)) }, minLines = 4, maxLines = 10)
            }
        },
        confirmButton = { TextButton(onClick = { onSave(title, text) }, enabled = text.isNotBlank()) { Text(stringResource(R.string.ai_save)) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.ai_cancel)) } },
    )
}

fun errorText(kind: AiException.Kind): Int = when (kind) {
    AiException.Kind.NOT_CONFIGURED -> R.string.ai_not_configured
    AiException.Kind.NEED_SIGN_IN, AiException.Kind.NEED_PREMIUM -> R.string.ai_need_premium
    AiException.Kind.NEED_CONSENT -> R.string.ai_consent_title
    AiException.Kind.NO_DATA -> R.string.ai_no_data
    AiException.Kind.QUOTA -> R.string.ai_quota
    AiException.Kind.TIMEOUT -> R.string.ai_timeout
    AiException.Kind.NETWORK -> R.string.ai_network
    AiException.Kind.REFUSED -> R.string.ai_refused
    AiException.Kind.UNAVAILABLE -> R.string.ai_unavailable
}
