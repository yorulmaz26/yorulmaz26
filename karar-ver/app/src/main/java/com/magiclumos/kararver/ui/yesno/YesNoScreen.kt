package com.magiclumos.kararver.ui.yesno

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.CheckCircle
import androidx.compose.material.icons.outlined.Cancel
import androidx.compose.material3.Button
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.LocalAppSettings
import com.magiclumos.kararver.ui.components.rememberResultFeedback
import com.magiclumos.kararver.ui.theme.ResultTextStyle

@Composable
fun YesNoScreen(viewModel: YesNoViewModel, onBack: () -> Unit) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val settings = LocalAppSettings.current
    val feedback = rememberResultFeedback(settings)
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    val defaultTitle = stringResource(R.string.yn_default_title)
    val yes = stringResource(R.string.yn_yes)
    val no = stringResource(R.string.yn_no)

    val message = state.message
    LaunchedEffect(message) {
        if (message != null) {
            snackbar.showSnackbar(message.resolve(context))
            viewModel.messageShown()
        }
    }

    Scaffold(
        topBar = { AppTopBar(stringResource(R.string.yn_title), onBack = onBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        Column(
            Modifier
                .fillMaxSize()
                .padding(padding)
                .imePadding()
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            OutlinedTextField(
                value = state.question,
                onValueChange = viewModel::onQuestionChange,
                label = { Text(stringResource(R.string.yn_question_hint)) },
                modifier = Modifier.fillMaxWidth(),
                singleLine = false,
                maxLines = 3,
            )
            Box(
                Modifier
                    .size(220.dp)
                    .semantics { liveRegion = LiveRegionMode.Polite }
                    .testTag("yn_result"),
                contentAlignment = Alignment.Center,
            ) {
                val answer = state.answer
                AnimatedContent(
                    targetState = answer to state.askCount,
                    transitionSpec = {
                        if (settings.reduceMotion) fadeIn() togetherWith fadeOut()
                        else (scaleIn(initialScale = 0.7f) + fadeIn()) togetherWith fadeOut()
                    },
                    label = "yesno",
                ) { (a, _) ->
                    Surface(
                        shape = CircleShape,
                        color = when (a) {
                            true -> MaterialTheme.colorScheme.secondaryContainer
                            false -> MaterialTheme.colorScheme.tertiaryContainer
                            null -> MaterialTheme.colorScheme.surfaceContainerHigh
                        },
                        modifier = Modifier.size(220.dp),
                    ) {
                        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
                            when (a) {
                                null -> Text(
                                    stringResource(R.string.yn_tap_hint),
                                    textAlign = TextAlign.Center,
                                    modifier = Modifier.padding(24.dp),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                )
                                else -> {
                                    Icon(if (a) Icons.Outlined.CheckCircle else Icons.Outlined.Cancel, contentDescription = null, modifier = Modifier.size(40.dp))
                                    Text(if (a) yes else no, style = ResultTextStyle)
                                }
                            }
                        }
                    }
                }
            }
            Button(
                onClick = {
                    viewModel.ask()
                    feedback()
                },
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(min = 52.dp)
                    .testTag("yn_ask"),
            ) { Text(stringResource(if (state.answer == null) R.string.yn_ask else R.string.yn_ask_again)) }
            FilledTonalButton(
                onClick = { viewModel.save(defaultTitle, yes, no) },
                enabled = state.answer != null && !state.saved,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("yn_save"),
            ) { Text(stringResource(R.string.yn_save)) }
            InfoNote(stringResource(R.string.yn_random_note))
        }
    }
}
