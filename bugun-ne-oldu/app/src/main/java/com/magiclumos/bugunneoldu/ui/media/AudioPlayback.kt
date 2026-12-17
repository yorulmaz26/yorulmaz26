package com.magiclumos.bugunneoldu.ui.media

import android.net.Uri
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.ErrorOutline
import androidx.compose.material.icons.outlined.Mic
import androidx.compose.material.icons.outlined.MoreVert
import androidx.compose.material.icons.outlined.Pause
import androidx.compose.material.icons.outlined.PlayArrow
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.FilledIconButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Slider
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.text.MediaFormats
import com.magiclumos.bugunneoldu.domain.AudioClip
import kotlinx.coroutines.delay

/**
 * Bir ekrandaki bütün ses kayıtları için TEK oynatıcı: aynı anda yalnızca bir kayıt çalar.
 * Ekran görünmez olunca duraklar; ekrandan çıkınca oynatıcı serbest bırakılır.
 */
@Stable
class AudioPlaybackState internal constructor(private val player: Player) {
    var currentId by mutableStateOf<String?>(null)
        private set
    var isPlaying by mutableStateOf(false)
        internal set
    var positionMs by mutableLongStateOf(0L)
        internal set
    var durationMs by mutableLongStateOf(0L)
        internal set
    var errorIds by mutableStateOf(emptySet<String>())
        private set

    fun isMissing(clip: AudioClip): Boolean = clip.id in errorIds || !clip.file.exists()

    fun toggle(clip: AudioClip) {
        if (!clip.file.exists()) {
            markError(clip.id)
            return
        }
        if (currentId == clip.id) {
            if (player.isPlaying) {
                player.pause()
            } else {
                if (player.playbackState == Player.STATE_ENDED) player.seekTo(0)
                if (player.playbackState == Player.STATE_IDLE) player.prepare()
                player.play()
            }
            return
        }
        currentId = clip.id
        positionMs = 0
        durationMs = clip.durationMs ?: 0
        player.setMediaItem(MediaItem.fromUri(Uri.fromFile(clip.file)))
        player.prepare()
        player.play()
    }

    fun seekTo(clip: AudioClip, fraction: Float) {
        if (currentId != clip.id) return
        val d = if (durationMs > 0) durationMs else clip.durationMs ?: return
        val target = (d * fraction.coerceIn(0f, 1f)).toLong()
        player.seekTo(target)
        positionMs = target
    }

    fun stopIf(clipId: String) {
        if (currentId == clipId) {
            player.stop()
            currentId = null
            isPlaying = false
        }
    }

    fun pause() = player.pause()

    internal fun sync() {
        positionMs = player.currentPosition.coerceAtLeast(0)
        val d = player.duration
        if (d != C.TIME_UNSET && d > 0) durationMs = d
    }

    internal fun onError() {
        currentId?.let(::markError)
        isPlaying = false
    }

    private fun markError(id: String) {
        errorIds = errorIds + id
    }
}

@Composable
fun rememberAudioPlayback(): AudioPlaybackState {
    val context = LocalContext.current
    val player = remember {
        ExoPlayer.Builder(context)
            .setAudioAttributes(
                AudioAttributes.Builder().setUsage(C.USAGE_MEDIA).setContentType(C.AUDIO_CONTENT_TYPE_SPEECH).build(),
                /* handleAudioFocus = */ true,
            )
            .setHandleAudioBecomingNoisy(true) // kulaklık çıkarılınca duraklat
            .build()
    }
    val state = remember(player) { AudioPlaybackState(player) }
    DisposableEffect(player) {
        val listener = object : Player.Listener {
            override fun onIsPlayingChanged(isPlaying: Boolean) {
                state.isPlaying = isPlaying
                state.sync()
            }
            override fun onPlaybackStateChanged(playbackState: Int) {
                state.sync()
            }
            override fun onPlayerError(error: PlaybackException) {
                state.onError()
            }
        }
        player.addListener(listener)
        onDispose {
            player.removeListener(listener)
            player.release()
        }
    }
    LifecycleEventEffect(Lifecycle.Event.ON_STOP) { player.pause() }
    LaunchedEffect(state.isPlaying) {
        while (state.isPlaying) {
            state.sync()
            delay(200)
        }
    }
    return state
}

/**
 * Tek ses kaydı satırı: oynat/duraklat, ilerleme çubuğu (sarma), süre; isteğe bağlı yeniden kaydet/sil menüsü.
 * Dosya bulunamazsa anlaşılır hata gösterir ve oynatmayı kapatır.
 */
@Composable
fun AudioClipRow(
    clip: AudioClip,
    index: Int,
    playback: AudioPlaybackState,
    modifier: Modifier = Modifier,
    onDelete: (() -> Unit)? = null,
    onReRecord: (() -> Unit)? = null,
    enabled: Boolean = true,
) {
    val isCurrent = playback.currentId == clip.id
    val playing = isCurrent && playback.isPlaying
    val missing = playback.isMissing(clip)
    val duration = if (isCurrent && playback.durationMs > 0) playback.durationMs else clip.durationMs ?: 0L
    val position = if (isCurrent) playback.positionMs.coerceAtMost(duration) else 0L
    var menu by remember { mutableStateOf(false) }
    var confirmDelete by remember { mutableStateOf(false) }
    val label = stringResource(R.string.audio_clip_label, index + 1)

    AppCard(modifier = modifier.fillMaxWidth(), contentPadding = Spacing.sm) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            FilledIconButton(
                onClick = { playback.toggle(clip) },
                enabled = enabled && !missing,
                modifier = Modifier.size(48.dp),
            ) {
                Icon(
                    if (playing) Icons.Outlined.Pause else Icons.Outlined.PlayArrow,
                    contentDescription = stringResource(if (playing) R.string.cd_pause_audio else R.string.cd_play_audio, label),
                )
            }
            Column(Modifier.weight(1f).padding(start = Spacing.sm)) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    Icon(Icons.Outlined.Mic, contentDescription = null, modifier = Modifier.size(16.dp), tint = MaterialTheme.colorScheme.primary)
                    Text(label, style = MaterialTheme.typography.labelLarge)
                }
                if (missing) {
                    Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(top = 4.dp)) {
                        Icon(Icons.Outlined.ErrorOutline, contentDescription = null, tint = MaterialTheme.colorScheme.error, modifier = Modifier.size(16.dp))
                        Text(
                            stringResource(R.string.audio_missing),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.error,
                            modifier = Modifier.padding(start = 4.dp),
                        )
                    }
                } else {
                    val fraction = if (duration > 0) position.toFloat() / duration else 0f
                    val posText = MediaFormats.duration(position)
                    val durText = MediaFormats.duration(duration)
                    val progressDesc = stringResource(R.string.cd_audio_progress, posText, durText)
                    Slider(
                        value = fraction,
                        onValueChange = { playback.seekTo(clip, it) },
                        enabled = enabled && isCurrent,
                        modifier = Modifier.semantics {
                            contentDescription = progressDesc
                            stateDescription = progressDesc
                        },
                    )
                    Text(
                        "$posText / $durText",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
            if (onDelete != null || onReRecord != null) {
                IconButton(onClick = { menu = true }, enabled = enabled) {
                    Icon(Icons.Outlined.MoreVert, contentDescription = stringResource(R.string.cd_audio_options, label))
                }
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                    if (onReRecord != null) {
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.audio_rerecord)) },
                            leadingIcon = { Icon(Icons.Outlined.Mic, contentDescription = null) },
                            onClick = {
                                menu = false
                                playback.stopIf(clip.id)
                                onReRecord()
                            },
                        )
                    }
                    if (onDelete != null) {
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.action_delete)) },
                            leadingIcon = { Icon(Icons.Outlined.Delete, contentDescription = null) },
                            onClick = {
                                menu = false
                                confirmDelete = true
                            },
                        )
                    }
                }
            }
        }
    }

    if (confirmDelete && onDelete != null) {
        AlertDialog(
            onDismissRequest = { confirmDelete = false },
            title = { Text(stringResource(R.string.audio_delete_title)) },
            text = { Text(stringResource(R.string.audio_delete_message)) },
            confirmButton = {
                TextButton(onClick = {
                    confirmDelete = false
                    playback.stopIf(clip.id)
                    onDelete()
                }) { Text(stringResource(R.string.action_delete), color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}
