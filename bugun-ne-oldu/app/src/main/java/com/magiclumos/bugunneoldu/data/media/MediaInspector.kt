package com.magiclumos.bugunneoldu.data.media

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Build
import java.io.File
import javax.inject.Inject

data class VideoInfo(val durationMs: Long?, val width: Int?, val height: Int?)

/** Medya dosyalarının meta verisini okur. Testlerde sahte uygulamayla değiştirilir. */
interface MediaInspector {
    /** Dosya oynatılabilir bir video değilse null. */
    fun inspectVideo(file: File): VideoInfo?
    fun createVideoThumbnail(video: File, target: File, maxSize: Int): Boolean
    fun audioDurationMs(file: File): Long?
}

/** MediaMetadataRetriever tabanlı uygulama: dosyayı belleğe almadan, yalnızca gerekli kareyi çözer. */
class AndroidMediaInspector @Inject constructor() : MediaInspector {

    override fun inspectVideo(file: File): VideoInfo? = withRetriever(file) { r ->
        if (r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_VIDEO) != "yes") return@withRetriever null
        VideoInfo(
            durationMs = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull(),
            width = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull(),
            height = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toIntOrNull(),
        )
    }

    override fun createVideoThumbnail(video: File, target: File, maxSize: Int): Boolean = withRetriever(video) { r ->
        val durationUs = (r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L) * 1000
        val atUs = minOf(1_000_000L, durationUs / 2)
        val frame: Bitmap = if (Build.VERSION.SDK_INT >= 27) {
            r.getScaledFrameAtTime(atUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC, maxSize, maxSize)
        } else {
            r.getFrameAtTime(atUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)?.let { scaleDown(it, maxSize) }
        } ?: return@withRetriever false
        try {
            target.outputStream().use { frame.compress(Bitmap.CompressFormat.JPEG, 85, it) }
        } finally {
            frame.recycle()
        }
        true
    } ?: false

    override fun audioDurationMs(file: File): Long? = withRetriever(file) { r ->
        r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()
    }

    private fun <T> withRetriever(file: File, block: (MediaMetadataRetriever) -> T?): T? {
        val r = MediaMetadataRetriever()
        return try {
            r.setDataSource(file.absolutePath)
            block(r)
        } catch (_: Exception) {
            null
        } finally {
            runCatching { r.release() }
        }
    }

    private fun scaleDown(src: Bitmap, maxSize: Int): Bitmap {
        val scale = maxSize.toFloat() / maxOf(src.width, src.height)
        if (scale >= 1f) return src
        val out = Bitmap.createScaledBitmap(src, (src.width * scale).toInt(), (src.height * scale).toInt(), true)
        if (out !== src) src.recycle()
        return out
    }
}
