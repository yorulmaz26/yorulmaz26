package com.magiclumos.bugunneoldu.ui.lock

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBack
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.ViewModel
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.designsystem.VSpace
import com.magiclumos.bugunneoldu.security.AppLockManager
import com.magiclumos.bugunneoldu.security.PinHasher
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.launch

@HiltViewModel
class LockSetupViewModel @Inject constructor(private val lock: AppLockManager) : ViewModel() {
    suspend fun enable(pin: String) = lock.enable(pin)
}

/** PIN iki kez girilir; eşleşirse kilit açılır. PIN 4–6 rakam. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LockSetupScreen(onDone: () -> Unit, viewModel: LockSetupViewModel = hiltViewModel()) {
    var first by rememberSaveable { mutableStateOf<String?>(null) }
    var pin by rememberSaveable { mutableStateOf("") }
    var error by rememberSaveable { mutableStateOf<Int?>(null) }
    var saving by rememberSaveable { mutableStateOf(false) }
    val scope = rememberCoroutineScope()

    fun next() {
        if (!PinHasher.isValidPin(pin)) {
            error = R.string.lock_setup_invalid
            return
        }
        val f = first
        if (f == null) {
            first = pin
            pin = ""
            error = null
        } else if (f != pin) {
            first = null
            pin = ""
            error = R.string.lock_setup_mismatch
        } else {
            saving = true
            scope.launch {
                viewModel.enable(pin)
                onDone()
            }
        }
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.lock_setup_title)) },
                navigationIcon = {
                    IconButton(onClick = onDone) {
                        Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = stringResource(R.string.action_back))
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.background),
            )
        },
    ) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(Spacing.screen),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Text(
                stringResource(if (first == null) R.string.lock_setup_enter else R.string.lock_setup_repeat),
                style = MaterialTheme.typography.titleMedium,
                textAlign = TextAlign.Center,
            )
            VSpace(Spacing.sm)
            Text(
                stringResource(R.string.lock_setup_note),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
            VSpace(Spacing.xl)
            PinDots(pin.length)
            VSpace(Spacing.sm)
            Text(
                error?.let { stringResource(it) } ?: " ",
                color = MaterialTheme.colorScheme.error,
                style = MaterialTheme.typography.bodySmall,
                modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite },
            )
            VSpace(Spacing.md)
            PinPad(
                onDigit = { if (pin.length < PinHasher.MAX_LENGTH) pin += it; error = null },
                onDelete = { pin = pin.dropLast(1) },
                enabled = !saving,
            )
            VSpace(Spacing.lg)
            Button(onClick = ::next, enabled = pin.length >= PinHasher.MIN_LENGTH && !saving) {
                Text(stringResource(if (first == null) R.string.action_continue else R.string.lock_setup_enable))
            }
        }
    }
}
