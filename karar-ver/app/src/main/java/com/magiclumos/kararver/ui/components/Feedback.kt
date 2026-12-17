package com.magiclumos.kararver.ui.components

import android.media.AudioManager
import android.media.ToneGenerator
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.runtime.remember
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import com.magiclumos.kararver.data.settings.AppSettings

val LocalAppSettings = compositionLocalOf { AppSettings() }

/** Sonuç gösterildiğinde ayarlara göre titreşim ve kısa ses. */
@Composable
fun rememberResultFeedback(settings: AppSettings): () -> Unit {
    val haptic = LocalHapticFeedback.current
    val tone = remember(settings.sound) {
        if (settings.sound) runCatching { ToneGenerator(AudioManager.STREAM_MUSIC, 60) }.getOrNull() else null
    }
    DisposableEffect(tone) { onDispose { tone?.release() } }
    return remember(settings.haptics, tone) {
        {
            if (settings.haptics) haptic.performHapticFeedback(HapticFeedbackType.LongPress)
            tone?.startTone(ToneGenerator.TONE_PROP_ACK, 150)
        }
    }
}
