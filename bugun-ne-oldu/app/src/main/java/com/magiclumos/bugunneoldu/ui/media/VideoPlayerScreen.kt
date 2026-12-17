package com.magiclumos.bugunneoldu.ui.media

import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBack
import androidx.compose.material.icons.outlined.VideocamOff
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.viewinterop.AndroidView
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.LifecycleEventEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewModelScope
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.PlayerView
import androidx.navigation.toRoute
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.VideoClip
import com.magiclumos.bugunneoldu.ui.navigation.VideoPlayerRoute
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

sealed interface VideoLoad {
    data object Loading : VideoLoad
    data object Missing : VideoLoad
    data class Ready(val clip: VideoClip) : VideoLoad
}

@HiltViewModel
class VideoPlayerViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    repository: JournalRepository,
) : ViewModel() {
    private val route = savedStateHandle.toRoute<VideoPlayerRoute>()
    private val _state = MutableStateFlow<VideoLoad>(VideoLoad.Loading)
    val state: StateFlow<VideoLoad> = _state

    /** Ekran döndürmede/geri gelişte kaldığı yerden devam için. */
    var positionMs: Long = 0

    init {
        viewModelScope.launch {
            val clip = repository.getVideo(route.mediaId)
            _state.value = if (clip == null || !clip.file.exists()) VideoLoad.Missing else VideoLoad.Ready(clip)
        }
    }
}

/**
 * Tam ekran video oynatıcı (Media3 PlayerView: oynat/duraklat, sarma, süre). Dosya akış hâlinde okunur,
 * belleğe alınmaz. Ekran görünmez olunca duraklar, çıkınca oynatıcı serbest bırakılır.
 */
@Composable
fun VideoPlayerScreen(onBack: () -> Unit, viewModel: VideoPlayerViewModel = hiltViewModel()) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    Box(
        Modifier
            .fillMaxSize()
            .background(Color.Black),
    ) {
        when (val s = state) {
            VideoLoad.Loading -> CircularProgressIndicator(Modifier.align(Alignment.Center), color = Color.White)
            VideoLoad.Missing -> VideoError(stringResource(R.string.video_missing), Modifier.align(Alignment.Center))
            is VideoLoad.Ready -> Player(s.clip, viewModel)
        }
        IconButton(onClick = onBack, modifier = Modifier.statusBarsPadding().padding(Spacing.sm)) {
            Icon(Icons.AutoMirrored.Outlined.ArrowBack, contentDescription = stringResource(R.string.action_back), tint = Color.White)
        }
    }
}

@Composable
private fun Player(clip: VideoClip, viewModel: VideoPlayerViewModel) {
    val context = LocalContext.current
    var error by remember { mutableStateOf(false) }
    val player = remember {
        ExoPlayer.Builder(context).build().apply {
            setMediaItem(MediaItem.fromUri(Uri.fromFile(clip.file)))
            seekTo(viewModel.positionMs)
            prepare()
            playWhenReady = true
        }
    }
    DisposableEffect(player) {
        val listener = object : Player.Listener {
            override fun onPlayerError(e: PlaybackException) {
                error = true
            }
        }
        player.addListener(listener)
        onDispose {
            viewModel.positionMs = player.currentPosition
            player.removeListener(listener)
            player.release()
        }
    }
    LifecycleEventEffect(Lifecycle.Event.ON_STOP) { player.pause() }

    if (error) {
        Box(Modifier.fillMaxSize()) {
            VideoError(stringResource(R.string.video_cannot_play), Modifier.align(Alignment.Center))
        }
    } else {
        AndroidView(
            factory = { ctx -> PlayerView(ctx).apply { this.player = player } },
            modifier = Modifier.fillMaxSize(),
        )
    }
}

@Composable
private fun VideoError(text: String, modifier: Modifier) {
    Column(modifier.padding(Spacing.xl), horizontalAlignment = Alignment.CenterHorizontally) {
        Icon(Icons.Outlined.VideocamOff, contentDescription = null, tint = Color.White)
        Text(text, color = Color.White, style = MaterialTheme.typography.bodyLarge, textAlign = TextAlign.Center, modifier = Modifier.padding(top = Spacing.sm))
    }
}
