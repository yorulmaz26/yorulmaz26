package com.magiclumos.bugunneoldu.data.media

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaRecorder
import android.os.Build
import dagger.hilt.android.qualifiers.ApplicationContext
import java.io.File
import javax.inject.Inject

/**
 * Ses kaydı motoru. Gerçek uygulama MediaRecorder kullanır (AAC, MPEG-4 kapsayıcı, tek kanal, 64 kbps);
 * testlerde sahte motorla değiştirilir.
 */
interface AudioRecorderEngine {
    /**
     * Kaydı başlatır. [onLimitReached] süre/boyut sınırında, [onInterrupted] başka bir uygulama (ör. telefon araması)
     * ses odağını aldığında veya kayıt hatasında çağrılır. Başlatılamazsa istisna fırlatır.
     */
    fun start(output: File, maxDurationMs: Int, maxBytes: Long, onLimitReached: () -> Unit, onInterrupted: () -> Unit)

    /** Kaydı bitirir. Dosya geçerli bir kayıt içeriyorsa true (çok kısa/bozuk kayıtta false). */
    fun stop(): Boolean

    /** 0..32767 arası son tepe genliği (seviye göstergesi için). */
    fun maxAmplitude(): Int

    fun release()
}

class MediaRecorderEngine @Inject constructor(
    @ApplicationContext private val context: Context,
) : AudioRecorderEngine {
    private var recorder: MediaRecorder? = null
    private var focusRequest: AudioFocusRequest? = null
    private val audioManager get() = context.getSystemService(AudioManager::class.java)

    override fun start(output: File, maxDurationMs: Int, maxBytes: Long, onLimitReached: () -> Unit, onInterrupted: () -> Unit) {
        release()
        val r = if (Build.VERSION.SDK_INT >= 31) MediaRecorder(context) else @Suppress("DEPRECATION") MediaRecorder()
        try {
            r.setAudioSource(MediaRecorder.AudioSource.MIC)
            r.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            r.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            r.setAudioChannels(1)
            r.setAudioSamplingRate(44_100)
            r.setAudioEncodingBitRate(64_000)
            r.setMaxDuration(maxDurationMs)
            r.setMaxFileSize(maxBytes)
            r.setOutputFile(output.absolutePath)
            r.setOnInfoListener { _, what, _ ->
                if (what == MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED ||
                    what == MediaRecorder.MEDIA_RECORDER_INFO_MAX_FILESIZE_REACHED
                ) {
                    onLimitReached()
                }
            }
            r.setOnErrorListener { _, _, _ -> onInterrupted() }
            r.prepare()
            requestFocus(onInterrupted)
            r.start()
            recorder = r
        } catch (e: Exception) {
            r.release()
            abandonFocus()
            output.delete()
            throw e
        }
    }

    override fun stop(): Boolean {
        val r = recorder ?: return false
        recorder = null
        return try {
            r.stop()
            true
        } catch (_: RuntimeException) {
            // MediaRecorder, hiç veri yazılmadan durdurulursa (ör. çok kısa kayıt) RuntimeException fırlatır.
            false
        } finally {
            r.release()
            abandonFocus()
        }
    }

    override fun maxAmplitude(): Int = try {
        recorder?.maxAmplitude ?: 0
    } catch (_: Exception) {
        0
    }

    override fun release() {
        recorder?.let { runCatching { it.stop() }; it.release() }
        recorder = null
        abandonFocus()
    }

    private fun requestFocus(onInterrupted: () -> Unit) {
        val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build(),
            )
            .setOnAudioFocusChangeListener { change ->
                if (change == AudioManager.AUDIOFOCUS_LOSS || change == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT) onInterrupted()
            }
            .build()
        focusRequest = req
        runCatching { audioManager.requestAudioFocus(req) }
    }

    private fun abandonFocus() {
        focusRequest?.let { runCatching { audioManager.abandonAudioFocusRequest(it) } }
        focusRequest = null
    }
}
