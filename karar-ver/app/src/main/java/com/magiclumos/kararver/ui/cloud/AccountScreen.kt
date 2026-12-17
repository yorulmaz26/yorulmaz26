package com.magiclumos.kararver.ui.cloud

import android.content.Intent
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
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
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.BuildConfig
import com.magiclumos.kararver.R
import com.magiclumos.kararver.cloud.AccountRepository
import com.magiclumos.kararver.cloud.Features
import com.magiclumos.kararver.cloud.GoogleSignIn
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.ConfirmDialog
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.SectionHeader
import com.magiclumos.kararver.ui.components.formatDateTime
import kotlinx.coroutines.launch

const val PLAY_SUBSCRIPTIONS_URL = "https://play.google.com/store/account/subscriptions"

fun manageSubscriptionIntent(productId: String?): Intent = Intent(
    Intent.ACTION_VIEW,
    Uri.parse(
        if (productId == null) PLAY_SUBSCRIPTIONS_URL
        else "$PLAY_SUBSCRIPTIONS_URL?sku=$productId&package=${BuildConfig.APPLICATION_ID.removeSuffix(".debug")}",
    ),
)

@Composable
fun AccountScreen(vm: AccountViewModel, onBack: () -> Unit, onPremium: () -> Unit) {
    val st by vm.cloudState.collectAsStateWithLifecycle()
    val ui by vm.ui.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val snackbar = remember { SnackbarHostState() }
    var dialog by rememberSaveable { mutableStateOf<String?>(null) }
    val exportLauncher = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/json")) { uri ->
        if (uri != null) vm.export { json -> context.contentResolver.openOutputStream(uri)?.use { it.write(json.toByteArray()) } }
    }
    LaunchedEffect(ui.message) {
        ui.message?.let { snackbar.showSnackbar(it.resolve(context)); vm.messageShown() }
    }

    Scaffold(topBar = { AppTopBar(stringResource(R.string.account_title), onBack = onBack) }, snackbarHost = { SnackbarHost(snackbar) }) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(16.dp).testTag("account"),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            if (!vm.enabled) {
                InfoNote(stringResource(R.string.account_not_configured))
                return@Column
            }
            if (LocalCloud.current.upgradeRequired) InfoNote(stringResource(R.string.account_upgrade_required))
            if (ui.busy) CircularProgressIndicator(Modifier.align(Alignment.CenterHorizontally))

            if (!st.signedIn) {
                Text(stringResource(R.string.account_guest_intro), style = MaterialTheme.typography.bodyLarge)
                Button(
                    onClick = { scope.launch { vm.onSignInResult(GoogleSignIn.requestIdToken(context, vm.googleWebClientId)) } },
                    enabled = !ui.busy,
                    modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp).testTag("account_sign_in"),
                ) { Text(stringResource(R.string.account_sign_in_google)) }
                Text(stringResource(R.string.account_sign_in_note), style = MaterialTheme.typography.bodySmall)
                return@Column
            }

            Text(stringResource(R.string.account_signed_in_as, st.userId!!.take(8)), style = MaterialTheme.typography.bodyMedium)

            // Bulut yedekleme
            SectionHeader(stringResource(R.string.cloud_title))
            SwitchRow(stringResource(R.string.cloud_switch), st.cloudSyncConsent, "cloud_switch") { on ->
                dialog = if (on) "cloud_on" else "cloud_off"
            }
            if (st.cloudSyncConsent) {
                FilledTonalButton(onClick = vm::syncNow, enabled = !ui.syncing, modifier = Modifier.fillMaxWidth().testTag("cloud_sync_now")) {
                    Text(stringResource(if (ui.syncing) R.string.cloud_syncing else R.string.cloud_sync_now))
                }
                Text(
                    if (st.lastSyncAt > 0) stringResource(R.string.cloud_last_sync, formatDateTime(st.lastSyncAt)) else stringResource(R.string.cloud_never_synced),
                    style = MaterialTheme.typography.bodySmall,
                )
                if (st.lastSyncConflicts > 0) Text(pluralStringResource(R.plurals.cloud_conflicts, st.lastSyncConflicts, st.lastSyncConflicts), style = MaterialTheme.typography.bodySmall)
                st.lastSyncError?.let { Text(stringResource(R.string.cloud_sync_failed, it), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error) }
                val auto = AccountRepository.hasFeature(st, Features.ADVANCED_SYNC, System.currentTimeMillis())
                Text(stringResource(if (auto) R.string.cloud_auto_sync_on else R.string.cloud_auto_sync_premium), style = MaterialTheme.typography.bodySmall)
            }

            // AI
            SectionHeader(stringResource(R.string.ai_section))
            SwitchRow(stringResource(R.string.ai_switch), st.aiConsent, "ai_switch") { on -> if (on) dialog = "ai_on" else vm.setAi(false) }
            if (!AccountRepository.hasFeature(st, Features.AI_ASSIST, System.currentTimeMillis())) {
                TextButton(onClick = onPremium) { Text(stringResource(R.string.ai_block_premium) + " " + stringResource(R.string.premium_see)) }
            }

            // Veriler ve hesap
            SectionHeader(stringResource(R.string.account_data_section))
            OutlinedButton(onClick = { exportLauncher.launch("karar-ver-export.json") }, modifier = Modifier.fillMaxWidth().testTag("account_export")) {
                Text(stringResource(R.string.account_export))
            }
            OutlinedButton(onClick = vm::signOut, modifier = Modifier.fillMaxWidth().testTag("account_sign_out")) { Text(stringResource(R.string.account_sign_out)) }
            Text(stringResource(R.string.account_sign_out_note), style = MaterialTheme.typography.bodySmall)
            OutlinedButton(onClick = { dialog = "delete" }, modifier = Modifier.fillMaxWidth().testTag("account_delete")) {
                Text(stringResource(R.string.account_delete), color = MaterialTheme.colorScheme.error)
            }
            TextButton(onClick = { context.startActivity(manageSubscriptionIntent(st.entitlement.productId)) }) { Text(stringResource(R.string.manage_subscription)) }
        }
    }

    when (dialog) {
        "cloud_on" -> ConfirmDialog(
            title = stringResource(R.string.cloud_consent_title), body = stringResource(R.string.cloud_consent_body),
            confirmLabel = stringResource(R.string.cloud_consent_accept),
            onConfirm = { dialog = null; vm.setCloudSync(true) }, onDismiss = { dialog = null },
        )
        "cloud_off" -> ConfirmDialog(
            title = stringResource(R.string.cloud_off_title), body = stringResource(R.string.cloud_off_body),
            confirmLabel = stringResource(R.string.cloud_off_confirm), destructive = true,
            onConfirm = { dialog = null; vm.setCloudSync(false) }, onDismiss = { dialog = null },
        )
        "ai_on" -> ConfirmDialog(
            title = stringResource(R.string.ai_consent_title), body = stringResource(R.string.ai_consent_body),
            confirmLabel = stringResource(R.string.ai_consent_accept),
            onConfirm = { dialog = null; vm.setAi(true) }, onDismiss = { dialog = null },
        )
        "delete" -> ConfirmDialog(
            title = stringResource(R.string.account_delete_title), body = stringResource(R.string.account_delete_body),
            confirmLabel = stringResource(R.string.account_delete_confirm), destructive = true,
            onConfirm = { dialog = null; vm.deleteAccount() }, onDismiss = { dialog = null },
        )
    }
}

@Composable
fun SwitchRow(label: String, checked: Boolean, tag: String, onChange: (Boolean) -> Unit) {
    Row(
        Modifier.fillMaxWidth().heightIn(min = 56.dp).toggleable(value = checked, role = Role.Switch, onValueChange = onChange).testTag(tag),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(label, style = MaterialTheme.typography.bodyLarge, modifier = Modifier.weight(1f))
        Switch(checked = checked, onCheckedChange = null)
    }
}
