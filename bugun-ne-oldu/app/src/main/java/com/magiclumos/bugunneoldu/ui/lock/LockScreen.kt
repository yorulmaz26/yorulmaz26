package com.magiclumos.bugunneoldu.ui.lock

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace
import com.magiclumos.bugunneoldu.security.UnlockResult
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Kilit ekranı. Bu ekran gösterilirken günlük içeriği bileşim ağacında hiç yoktur.
 * [onUnlockPin] PIN'i doğrular; [onBiometric] varsa parmak izi/yüz ile açar.
 */
@Composable
fun LockScreen(
    onUnlockPin: suspend (String) -> UnlockResult,
    onBiometric: (() -> Unit)?,
    onForgotPinWipe: suspend () -> Unit,
    initialLockout: suspend () -> Long,
    autoStartBiometric: Boolean,
) {
    var pin by remember { mutableStateOf("") }
    var message by remember { mutableStateOf<String?>(null) }
    var busy by remember { mutableStateOf(false) }
    var lockedUntil by remember { mutableLongStateOf(0L) }
    var now by remember { mutableLongStateOf(System.currentTimeMillis()) }
    var forgotStep by remember { mutableIntStateOf(0) }
    val scope = rememberCoroutineScope()
    val res = LocalContext.current.resources
    val lockedTemplate = stringResource(R.string.lock_locked_out)

    LaunchedEffect(Unit) {
        lockedUntil = initialLockout()
        if (autoStartBiometric && onBiometric != null) onBiometric()
    }
    LaunchedEffect(lockedUntil) {
        while (lockedUntil > System.currentTimeMillis()) {
            now = System.currentTimeMillis()
            delay(1_000)
        }
        now = System.currentTimeMillis()
    }
    val lockedOut = lockedUntil > now

    fun submit() {
        if (busy || pin.length < 4) return
        busy = true
        val attempt = pin
        scope.launch {
            when (val r = onUnlockPin(attempt)) {
                UnlockResult.Success -> message = null
                is UnlockResult.Wrong -> message = res.getQuantityString(R.plurals.lock_wrong_pin, r.remainingBeforeLockout, r.remainingBeforeLockout)
                is UnlockResult.LockedOut -> lockedUntil = r.untilMillis
            }
            pin = ""
            busy = false
        }
    }

    Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
        Column(
            Modifier
                .fillMaxSize()
                .statusBarsPadding()
                .navigationBarsPadding()
                .verticalScroll(rememberScrollState())
                .padding(Spacing.screen),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center,
        ) {
            Icon(Icons.Outlined.Lock, contentDescription = null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(40.dp))
            VSpace(Spacing.md)
            Text(stringResource(R.string.app_name), style = MaterialTheme.typography.headlineSmall)
            Text(stringResource(R.string.lock_enter_pin), style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            VSpace(Spacing.xl)
            PinDots(pin.length)
            VSpace(Spacing.md)
            val info = if (lockedOut) String.format(lockedTemplate, ((lockedUntil - now) / 1000 + 1).toInt()) else message
            Text(
                info ?: " ",
                color = MaterialTheme.colorScheme.error,
                style = MaterialTheme.typography.bodySmall,
                textAlign = TextAlign.Center,
                modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite },
            )
            VSpace(Spacing.md)
            PinPad(
                onDigit = { d ->
                    if (pin.length < 6) pin += d
                    message = null
                },
                onDelete = { pin = pin.dropLast(1) },
                enabled = !busy && !lockedOut,
                onBiometric = onBiometric,
            )
            VSpace(Spacing.md)
            TextButton(onClick = ::submit, enabled = pin.length >= 4 && !busy && !lockedOut) {
                Text(stringResource(R.string.lock_unlock))
            }
            TextButton(onClick = { forgotStep = 1 }) { Text(stringResource(R.string.lock_forgot)) }
        }
    }

    when (forgotStep) {
        1 -> AlertDialog(
            onDismissRequest = { forgotStep = 0 },
            title = { Text(stringResource(R.string.lock_forgot_title)) },
            text = { Text(stringResource(R.string.lock_forgot_message)) },
            confirmButton = { TextButton(onClick = { forgotStep = 2 }) { Text(stringResource(R.string.action_continue)) } },
            dismissButton = { TextButton(onClick = { forgotStep = 0 }) { Text(stringResource(R.string.action_cancel)) } },
        )
        2 -> AlertDialog(
            onDismissRequest = { forgotStep = 0 },
            title = { Text(stringResource(R.string.lock_forgot_confirm_title)) },
            text = { Text(stringResource(R.string.lock_forgot_confirm_message)) },
            confirmButton = {
                TextButton(onClick = {
                    forgotStep = 0
                    scope.launch { onForgotPinWipe() }
                }) { Text(stringResource(R.string.data_delete_all_confirm), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { forgotStep = 0 }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}
