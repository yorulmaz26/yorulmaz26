package com.magiclumos.kararver.ui.cloud

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.foundation.selection.toggleable
import androidx.compose.ui.unit.dp
import com.magiclumos.kararver.R
import com.magiclumos.kararver.ai.AiBlock
import com.magiclumos.kararver.ai.AiTask
import com.magiclumos.kararver.cloud.AiRequest
import com.magiclumos.kararver.cloud.AiResponse
import com.magiclumos.kararver.cloud.AiSuggestion
import com.magiclumos.kararver.cloud.ApiException
import com.magiclumos.kararver.cloud.CloudContainer
import com.magiclumos.kararver.ui.components.InfoNote
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import java.util.Locale

/** Bulut kapsayıcısı ve hesap/premium ekranına geçiş (bulut kapalıyken null). */
data class CloudNav(val container: CloudContainer, val openAccount: () -> Unit, val openPremium: () -> Unit)
val LocalCloudNav = staticCompositionLocalOf<CloudNav?> { null }

/** AI'a gönderilebilecek, ekrandaki mevcut karar içeriği. */
data class AiContext(val title: String, val options: List<String>, val criteria: List<String> = emptyList(), val notes: String? = null)

sealed interface AiPhase {
    data class Blocked(val reason: AiBlock) : AiPhase
    data object Preview : AiPhase
    data object Loading : AiPhase
    data class Result(val response: AiResponse) : AiPhase
    data class Failed(val code: String) : AiPhase
}

/**
 * AI etkileşiminin durum makinesi. Ağ isteği YALNIZCA [send] ile, engel yokken yapılır; engel varsa hiçbir şey
 * gönderilmez (testlerde doğrulanır). Notlar varsayılan olarak gönderilmez.
 */
class AiAssistController(private val cloud: CloudContainer, val task: AiTask, private val ctx: AiContext, private val now: () -> Long = System::currentTimeMillis) {
    private val _phase = MutableStateFlow<AiPhase>(AiPhase.Preview)
    val phase: StateFlow<AiPhase> = _phase.asStateFlow()
    var includeNotes = false
    fun hasNotes() = !ctx.notes.isNullOrBlank()

    suspend fun start() {
        val block = cloud.ai.blockReason(cloud.prefs.current(), now())
        _phase.value = if (block != null) AiPhase.Blocked(block) else AiPhase.Preview
    }

    fun request(locale: String = Locale.getDefault().language): AiRequest =
        cloud.ai.buildRequest(task, locale, ctx.title, ctx.options, ctx.criteria, if (includeNotes) ctx.notes else null)

    suspend fun send() {
        // Son anda yeniden kontrol: onay/premium bu sırada değişmiş olabilir.
        val block = cloud.ai.blockReason(cloud.prefs.current(), now())
        if (block != null) { _phase.value = AiPhase.Blocked(block); return }
        _phase.value = AiPhase.Loading
        cloud.telemetry.track("ai_requested", mapOf("task" to task.wire))
        cloud.ai.send(request()).fold(
            { _phase.value = AiPhase.Result(it) },
            { _phase.value = AiPhase.Failed((it as? ApiException)?.code ?: "error") },
        )
    }
}

/** Ekranlara eklenen “AI ile fikir al” düğmesi; bulut yapılandırılmamışsa hiç görünmez. */
@Composable
fun AiAssistButton(task: AiTask, context: () -> AiContext, onAdd: (List<AiSuggestion>) -> Unit, modifier: Modifier = Modifier) {
    val nav = LocalCloudNav.current ?: return
    var open by rememberSaveable { mutableStateOf(false) }
    OutlinedButton(onClick = { open = true }, modifier = modifier.heightIn(min = 48.dp).testTag("ai_${task.wire}")) {
        Icon(Icons.Filled.AutoAwesome, contentDescription = null)
        Text(stringResource(if (task == AiTask.SUMMARY) R.string.ai_summary_button else R.string.ai_button), modifier = Modifier.padding(start = 8.dp))
    }
    if (open) {
        val controller = remember { AiAssistController(nav.container, task, context()) }
        AiAssistDialog(controller, nav, onAdd = { onAdd(it); open = false }, onDismiss = { open = false })
    }
}

@Composable
fun AiAssistDialog(controller: AiAssistController, nav: CloudNav, onAdd: (List<AiSuggestion>) -> Unit, onDismiss: () -> Unit) {
    val scope = rememberCoroutineScope()
    androidx.compose.runtime.LaunchedEffect(controller) { controller.start() }
    val phase by controller.phase.collectAsState()
    var includeNotes by remember { mutableStateOf(false) }
    val selected = remember { mutableStateOf(setOf<Int>()) }
    val taskLabel = stringResource(
        when (controller.task) {
            AiTask.OPTIONS -> R.string.ai_task_options; AiTask.PROS_CONS -> R.string.ai_task_pros_cons
            AiTask.CRITERIA -> R.string.ai_task_criteria; AiTask.SUMMARY -> R.string.ai_task_summary
        },
    )
    AlertDialog(
        onDismissRequest = onDismiss,
        modifier = Modifier.testTag("ai_dialog"),
        title = { Text("${stringResource(R.string.ai_title)} · $taskLabel") },
        text = {
            Column(Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                when (val p = phase) {
                    is AiPhase.Blocked -> Text(stringResource(blockText(p.reason)), modifier = Modifier.testTag("ai_blocked"))
                    AiPhase.Preview -> {
                        controller.includeNotes = includeNotes
                        val req = controller.request()
                        Text(stringResource(R.string.ai_preview_header), style = MaterialTheme.typography.titleSmall)
                        Text(stringResource(R.string.ai_preview_title, req.input.title))
                        if (req.input.options.isNotEmpty()) Text(stringResource(R.string.ai_preview_options, req.input.options.joinToString(", ")))
                        if (req.input.criteria.isNotEmpty()) Text(stringResource(R.string.ai_preview_criteria, req.input.criteria.joinToString(", ")))
                        req.input.notes?.let { Text(stringResource(R.string.ai_preview_notes, it)) }
                        if (!controller.hasNotes()) Unit else Row(
                            Modifier.fillMaxWidth().toggleable(includeNotes, role = Role.Switch) { includeNotes = it }.testTag("ai_include_notes"),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Text(stringResource(R.string.ai_preview_include_notes), modifier = Modifier.weight(1f))
                            Switch(checked = includeNotes, onCheckedChange = null)
                        }
                        Text(stringResource(R.string.ai_preview_footer), style = MaterialTheme.typography.bodySmall)
                    }
                    AiPhase.Loading -> Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        CircularProgressIndicator(); Text(stringResource(R.string.ai_loading))
                    }
                    is AiPhase.Failed -> Text(
                        if (p.code == "rate_limited" || p.code == "ai_quota_exceeded") stringResource(R.string.ai_rate_limited)
                        else stringResource(R.string.ai_error, p.code),
                        modifier = Modifier.testTag("ai_failed"),
                    )
                    is AiPhase.Result -> {
                        val r = p.response
                        if (r.status == "high_risk") InfoNote(stringResource(R.string.ai_high_risk), Modifier.testTag("ai_high_risk"))
                        if (r.suggestions.isEmpty() && r.status != "high_risk") Text(stringResource(R.string.ai_empty))
                        r.suggestions.forEachIndexed { i, s ->
                            val checked = i in selected.value
                            Row(
                                Modifier.fillMaxWidth().toggleable(checked, role = Role.Checkbox) {
                                    selected.value = if (it) selected.value + i else selected.value - i
                                }.testTag("ai_sug_$i"),
                                verticalAlignment = Alignment.CenterVertically,
                            ) {
                                if (controller.task != AiTask.SUMMARY) Checkbox(checked = checked, onCheckedChange = null)
                                Column(Modifier.weight(1f)) {
                                    Text(suggestionLabel(s))
                                    s.reason?.takeIf { it.isNotBlank() }?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
                                }
                            }
                        }
                        if (r.uncertainty.isNotBlank()) Text(stringResource(R.string.ai_uncertainty, r.uncertainty), style = MaterialTheme.typography.bodySmall)
                        Text(r.disclaimer.ifBlank { stringResource(R.string.ai_disclaimer_default) }, style = MaterialTheme.typography.bodySmall)
                    }
                }
            }
        },
        confirmButton = {
            when (val p = phase) {
                is AiPhase.Blocked -> when (p.reason) {
                    AiBlock.SIGN_IN, AiBlock.CONSENT -> TextButton(onClick = { onDismiss(); nav.openAccount() }) { Text(stringResource(R.string.ai_go_account)) }
                    AiBlock.PREMIUM -> TextButton(onClick = { onDismiss(); nav.openPremium() }) { Text(stringResource(R.string.premium_see)) }
                    else -> Unit
                }
                AiPhase.Preview -> TextButton(onClick = { scope.launch { controller.send() } }, modifier = Modifier.testTag("ai_send")) { Text(stringResource(R.string.ai_send)) }
                is AiPhase.Result -> if (controller.task != AiTask.SUMMARY && p.response.suggestions.isNotEmpty()) {
                    TextButton(
                        onClick = { onAdd(p.response.suggestions.filterIndexed { i, _ -> i in selected.value }) },
                        enabled = selected.value.isNotEmpty(),
                        modifier = Modifier.testTag("ai_add"),
                    ) { Text(stringResource(R.string.ai_add_selected)) }
                }
                else -> Unit
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun suggestionLabel(s: AiSuggestion): String {
    val prefix = when (s.kind) { "pro" -> "＋ "; "con" -> "－ "; else -> "" }
    val target = s.forOption?.takeIf { it.isNotBlank() }?.let { " ($it)" } ?: ""
    return prefix + s.text + target
}

private fun blockText(b: AiBlock) = when (b) {
    AiBlock.SIGN_IN -> R.string.ai_block_sign_in
    AiBlock.PREMIUM -> R.string.ai_block_premium
    AiBlock.CONSENT -> R.string.ai_block_consent
    AiBlock.DISABLED_REMOTELY, AiBlock.NOT_CONFIGURED -> R.string.ai_block_disabled
}
