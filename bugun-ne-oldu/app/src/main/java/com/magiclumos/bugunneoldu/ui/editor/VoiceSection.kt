package com.magiclumos.bugunneoldu.ui.editor

import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Mic
import androidx.compose.material.icons.outlined.Stop
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.text.MediaFormats
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.domain.AudioClip
import com.magiclumos.bugunneoldu.ui.media.AudioClipRow
import com.magiclumos.bugunneoldu.ui.media.AudioPlaybackState

/** Editördeki "Sesli günlük" bölümü: kayıtlar, kayıt göstergesi ve kayıt başlat düğmesi. */
@Composable
fun VoiceSection(
    audios: List<AudioClip>,
    recorder: RecorderState,
    playback: AudioPlaybackState,
    onRecord: (replacing: AudioClip?) -> Unit,
    onStop: () -> Unit,
    onDelete: (AudioClip) -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
        audios.forEachIndexed { index, clip ->
            AudioClipRow(
                clip = clip,
                index = index,
                playback = playback,
                enabled = recorder == RecorderState.Idle,
                onDelete = { onDelete(clip) },
                onReRecord = { onRecord(clip) },
            )
        }
        when (recorder) {
            is RecorderState.Recording -> RecordingCard(recorder, onStop)
            RecorderState.Saving -> AppCard(Modifier.fillMaxWidth()) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    CircularProgressIndicator(Modifier.size(24.dp))
                    Text(stringResource(R.string.audio_saving), modifier = Modifier.padding(start = Spacing.md))
                }
            }
            RecorderState.Idle -> if (audios.size < EditorViewModel.MAX_AUDIO) {
                OutlinedButton(
                    onClick = { onRecord(null) },
                    modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                ) {
                    Icon(Icons.Outlined.Mic, contentDescription = null)
                    Text(stringResource(R.string.audio_record), modifier = Modifier.padding(start = Spacing.sm))
                }
            } else {
                Text(
                    stringResource(R.string.audio_limit_count),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}

@Composable
private fun RecordingCard(state: RecorderState.Recording, onStop: () -> Unit) {
    val pulse by rememberInfiniteTransition(label = "rec").animateFloat(
        initialValue = 1f,
        targetValue = 0.3f,
        animationSpec = infiniteRepeatable(tween(700), RepeatMode.Reverse),
        label = "recDot",
    )
    AppCard(Modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(
                    Modifier
                        .size(12.dp)
                        .alpha(pulse)
                        .background(MaterialTheme.colorScheme.error, CircleShape),
                )
                Text(
                    stringResource(R.string.audio_recording),
                    style = MaterialTheme.typography.titleSmall,
                    modifier = Modifier.padding(start = Spacing.sm).weight(1f),
                )
                Text(
                    "${MediaFormats.duration(state.elapsedMs)} / ${MediaFormats.duration(MediaFileStore.MAX_AUDIO_DURATION_MS.toLong())}",
                    style = MaterialTheme.typography.labelLarge,
                )
            }
            LinearProgressIndicator(
                progress = { state.level },
                modifier = Modifier.fillMaxWidth(),
                color = MaterialTheme.colorScheme.primary,
            )
            if (state.replacing) {
                Text(
                    stringResource(R.string.audio_replacing_hint),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            Button(
                onClick = onStop,
                modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error),
            ) {
                Icon(Icons.Outlined.Stop, contentDescription = null)
                Text(stringResource(R.string.audio_stop), modifier = Modifier.padding(start = Spacing.sm))
            }
        }
    }
}
