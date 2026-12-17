package com.magiclumos.kararver.ui.onboarding

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Casino
import androidx.compose.material.icons.outlined.Lightbulb
import androidx.compose.material.icons.outlined.Tune
import androidx.compose.material3.Button
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.magiclumos.kararver.R

enum class OnboardingChoice { LUCK, COMPARE, HOME }

@Composable
fun OnboardingScreen(onFinish: (OnboardingChoice) -> Unit) {
    val pages = listOf(
        Triple(Icons.Outlined.Lightbulb, R.string.onb_title_1, R.string.onb_body_1),
        Triple(Icons.Outlined.Casino, R.string.onb_title_2, R.string.onb_body_2),
        Triple(Icons.Outlined.Tune, R.string.onb_title_3, R.string.onb_body_3),
    )
    var page by rememberSaveable { mutableIntStateOf(0) }
    Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
        Column(
            Modifier
                .fillMaxSize()
                .safeDrawingPadding()
                .verticalScroll(rememberScrollState())
                .padding(24.dp)
                .testTag("onboarding"),
            verticalArrangement = Arrangement.spacedBy(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                if (page < pages.size) TextButton(onClick = { page = pages.size }) { Text(stringResource(R.string.onb_skip)) }
            }
            if (page < pages.size) {
                val (icon, title, body) = pages[page]
                Spacer(Modifier.heightIn(min = 24.dp))
                Icon(icon, null, Modifier.size(96.dp), tint = MaterialTheme.colorScheme.secondary)
                Text(stringResource(title), style = MaterialTheme.typography.headlineMedium, textAlign = TextAlign.Center, modifier = Modifier.semantics { heading() })
                Text(stringResource(body), style = MaterialTheme.typography.bodyLarge, textAlign = TextAlign.Center)
                Text(stringResource(R.string.onb_page, page + 1, pages.size), style = MaterialTheme.typography.labelMedium)
                Button(onClick = { page++ }, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp).testTag("onb_next")) {
                    Text(stringResource(R.string.onb_next))
                }
            } else {
                Text(stringResource(R.string.onb_choose), style = MaterialTheme.typography.headlineSmall, textAlign = TextAlign.Center, modifier = Modifier.semantics { heading() })
                Button(onClick = { onFinish(OnboardingChoice.LUCK) }, modifier = Modifier.fillMaxWidth().heightIn(min = 56.dp).testTag("onb_luck")) {
                    Icon(Icons.Outlined.Casino, null); Spacer(Modifier.size(8.dp)); Text(stringResource(R.string.onb_start_luck))
                }
                FilledTonalButton(onClick = { onFinish(OnboardingChoice.COMPARE) }, modifier = Modifier.fillMaxWidth().heightIn(min = 56.dp).testTag("onb_compare")) {
                    Icon(Icons.Outlined.Tune, null); Spacer(Modifier.size(8.dp)); Text(stringResource(R.string.onb_start_compare))
                }
                OutlinedButton(onClick = { onFinish(OnboardingChoice.HOME) }, modifier = Modifier.fillMaxWidth().testTag("onb_home")) {
                    Text(stringResource(R.string.onb_start_explore))
                }
            }
        }
    }
}
