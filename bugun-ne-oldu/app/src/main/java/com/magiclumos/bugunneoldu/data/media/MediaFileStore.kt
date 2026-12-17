package com.magiclumos.bugunneoldu.data.media

import android.content.ContentResolver
import android.content.Context
import android.net.Uri
import android.webkit.MimeTypeMap
import com.magiclumos.bugunneoldu.core.di.IoDispatcher
import dagger.hilt.android.qualifiers.ApplicationContext
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.withContext

class InsufficientStorageException : IOException("Yetersiz depolama alanı")
class UnsupportedMediaException : IOException("Desteklenmeyen dosya türü")
class MediaTooLargeException(val limitBytes: Long) : IOException("Dosya çok büyük")

/** Medya klasörüne kopyalanmış dosya. */
data class ImportedFile(val name: String, val mimeType: String?, val sizeBytes: Long)

/** Medya klasörüne kopyalanmış ve doğrulanmış video. */
data class ImportedVideo(
    val name: String,
    val mimeType: String,
    val sizeBytes: Long,
    val durationMs: Long?,
    val thumbnailName: String?,
)

/** Seçilen içeriğin kopyalanmadan önceki özeti (büyük dosya uyarısı için). */
data class SourceInfo(val mimeType: String?, val sizeBytes: Long)

/**
 * Fotoğraflar seçildikleri anda uygulamanın özel klasörüne (filesDir/media) kopyalanır.
 * Böylece galeri izni sonradan değişse, fotoğraf galeriden silinse veya geçici URI izni sona erse bile anı kaybolmaz.
 * Bu klasör diğer uygulamalara kapalıdır ve otomatik Android yedeklemesine dahil edilmez (bkz. data_extraction_rules).
 */
@Singleton
class MediaFileStore @Inject constructor(
    @ApplicationContext private val context: Context,
    @IoDispatcher private val io: CoroutineDispatcher,
    private val inspector: MediaInspector,
) {
    val mediaDir: File
        get() = File(context.filesDir, DIR).apply { mkdirs() }

    /** Kayıt sürerken ses dosyasının yazıldığı geçici klasör. Kabul edilen kayıt medya klasörüne taşınır. */
    val tempDir: File
        get() = File(context.cacheDir, TEMP_DIR).apply { mkdirs() }

    /** Paylaşım/kaydetme için üretilen PDF'lerin geçici klasörü (yalnızca bu klasör FileProvider ile açılır). */
    val exportsDir: File
        get() = File(context.cacheDir, EXPORTS_DIR).apply { mkdirs() }

    fun clearExports() {
        exportsDir.listFiles()?.forEach { it.delete() }
    }

    fun fileFor(localPath: String): File = File(mediaDir, File(localPath).name)

    /** Seçilen içeriği kopyalar. Yer yoksa veya resim değilse hata fırlatır. */
    suspend fun importImage(uri: Uri): ImportedFile = withContext(io) {
        val resolver = context.contentResolver
        val mime = resolver.getType(uri)
        if (mime != null && !mime.startsWith("image/")) throw UnsupportedMediaException()
        val ext = extensionFor(mime) ?: "jpg"
        val size = querySize(resolver, uri)
        ensureSpace(size)
        val name = "${UUID.randomUUID()}.$ext"
        val target = File(mediaDir, name)
        try {
            val input = resolver.openInputStream(uri) ?: throw IOException("Dosya açılamadı")
            input.use { copyTo(it, target) }
        } catch (e: Exception) {
            target.delete()
            throw e
        }
        ImportedFile(name, mime, target.length())
    }

    /** Kopyalamadan önce tür ve boyut bilgisi (boyut bilinmiyorsa -1). */
    suspend fun sourceInfo(uri: Uri): SourceInfo = withContext(io) {
        SourceInfo(context.contentResolver.getType(uri), querySize(context.contentResolver, uri))
    }

    /**
     * Videoyu akış hâlinde (belleğe almadan) kopyalar, oynatılabilir bir video olduğunu doğrular ve küçük resim üretir.
     * Desteklenmeyen tür, bozuk dosya, boyut sınırı veya yer yetersizliğinde kopya silinir ve hata fırlatılır.
     */
    suspend fun importVideo(uri: Uri, onProgress: (Float) -> Unit = {}): ImportedVideo = withContext(io) {
        val resolver = context.contentResolver
        val mime = resolver.getType(uri)
        if (mime == null || mime !in SUPPORTED_VIDEO_MIMES) throw UnsupportedMediaException()
        val size = querySize(resolver, uri)
        if (size > MAX_VIDEO_BYTES) throw MediaTooLargeException(MAX_VIDEO_BYTES)
        ensureSpace(size)
        val name = "${UUID.randomUUID()}.${extensionFor(mime) ?: "mp4"}"
        val target = File(mediaDir, name)
        var thumbName: String? = null
        try {
            val input = resolver.openInputStream(uri) ?: throw IOException("Dosya açılamadı")
            input.use { inp ->
                target.outputStream().use { out ->
                    val buf = ByteArray(256 * 1024)
                    var copied = 0L
                    while (true) {
                        val n = inp.read(buf)
                        if (n < 0) break
                        copied += n
                        if (copied > MAX_VIDEO_BYTES) throw MediaTooLargeException(MAX_VIDEO_BYTES)
                        out.write(buf, 0, n)
                        if (size > 0) onProgress((copied.toFloat() / size).coerceAtMost(1f))
                    }
                }
            }
            val info = inspector.inspectVideo(target) ?: throw UnsupportedMediaException()
            val thumb = File(mediaDir, "${UUID.randomUUID()}.jpg")
            thumbName = if (inspector.createVideoThumbnail(target, thumb, THUMB_SIZE)) thumb.name else null
            ImportedVideo(name, mime, target.length(), info.durationMs, thumbName)
        } catch (e: Exception) {
            target.delete()
            thumbName?.let { File(mediaDir, it).delete() }
            throw e
        }
    }

    /** Yeni ses kaydı için geçici dosya (kayıt öncesi yer kontrolü yapılır). */
    fun newRecordingFile(): File {
        ensureSpace(MAX_AUDIO_BYTES)
        return File(tempDir, "rec-${UUID.randomUUID()}.m4a")
    }

    /** Kabul edilen geçici kaydı medya klasörüne taşır ve yeni adını döndürür. */
    suspend fun adoptRecording(temp: File): String = withContext(io) {
        val name = "${UUID.randomUUID()}.m4a"
        val target = File(mediaDir, name)
        if (!temp.renameTo(target)) {
            try {
                temp.inputStream().use { copyTo(it, target) }
            } catch (e: Exception) {
                target.delete()
                throw e
            }
            temp.delete()
        }
        name
    }

    fun audioDurationMs(file: File): Long? = inspector.audioDurationMs(file)

    /** Geçici klasördeki (yarım kalmış kayıtlar vb.) dosyaları siler; [olderThanMillis] verilirse yalnızca eskileri. */
    fun clearTemp(olderThanMillis: Long = 0, nowMillis: Long = System.currentTimeMillis()) {
        File(context.cacheDir, TEMP_DIR).listFiles()?.forEach { f ->
            if (olderThanMillis == 0L || nowMillis - f.lastModified() > olderThanMillis) f.deleteRecursively()
        }
    }

    /** Başka bir modülün (kapsül, olay kapağı) tek fotoğrafı için: kopyalar ve dosya adını döndürür. */
    suspend fun importSingleImage(uri: Uri): String = importImage(uri).name

    /** Yedekten gelen dosyayı medya klasörüne yeni bir adla taşır/kopyalar. */
    suspend fun importFile(source: File, extension: String): String = withContext(io) {
        ensureSpace(source.length())
        val safeExt = extension.lowercase().filter { it.isLetterOrDigit() }.take(5).ifEmpty { "jpg" }
        val name = "${UUID.randomUUID()}.$safeExt"
        val target = File(mediaDir, name)
        try {
            source.inputStream().use { copyTo(it, target) }
        } catch (e: Exception) {
            target.delete()
            throw e
        }
        name
    }

    suspend fun delete(localPath: String) = withContext(io) {
        fileFor(localPath).delete()
        Unit
    }

    /** Veritabanında karşılığı olmayan (ör. yarıda kalmış kopyalama) dosyaları temizler. */
    suspend fun deleteOrphans(referenced: Set<String>, olderThanMillis: Long, nowMillis: Long): Int = withContext(io) {
        var removed = 0
        mediaDir.listFiles()?.forEach { f ->
            if (f.isFile && f.name !in referenced && nowMillis - f.lastModified() > olderThanMillis) {
                if (f.delete()) removed++
            }
        }
        removed
    }

    suspend fun deleteAll() = withContext(io) {
        mediaDir.listFiles()?.forEach { it.delete() }
        Unit
    }

    fun totalBytes(): Long = mediaDir.listFiles()?.sumOf { it.length() } ?: 0L

    private fun copyTo(input: InputStream, target: File) {
        target.outputStream().use { out -> input.copyTo(out, 64 * 1024) }
    }

    private fun ensureSpace(required: Long) {
        // Kopya + 50 MB güvenlik payı (veritabanı ve sistemin çalışmaya devam edebilmesi için).
        if (required > 0 && context.filesDir.usableSpace < required + SAFETY_MARGIN) throw InsufficientStorageException()
        if (context.filesDir.usableSpace < SAFETY_MARGIN) throw InsufficientStorageException()
    }

    private fun querySize(resolver: ContentResolver, uri: Uri): Long = try {
        resolver.query(uri, arrayOf(android.provider.OpenableColumns.SIZE), null, null, null)?.use { c ->
            if (c.moveToFirst() && !c.isNull(0)) c.getLong(0) else -1L
        } ?: -1L
    } catch (_: Exception) {
        -1L
    }

    private fun extensionFor(mime: String?): String? = when (mime) {
        null -> null
        "image/jpeg" -> "jpg"
        "video/quicktime" -> "mov"
        "video/x-matroska" -> "mkv"
        else -> MimeTypeMap.getSingleton().getExtensionFromMimeType(mime)
    }

    companion object {
        const val DIR = "media"
        const val EXPORTS_DIR = "exports"
        const val TEMP_DIR = "media-temp"
        private const val SAFETY_MARGIN = 50L * 1024 * 1024
        private const val THUMB_SIZE = 512

        /** Tek video için üst sınır. Daha büyük dosyalar kopyalanmaz (depolama ve yedek boyutu). */
        const val MAX_VIDEO_BYTES = 1024L * 1024 * 1024

        /** Bu boyutun üstündeki videolar için kullanıcıdan onay istenir. */
        const val LARGE_VIDEO_BYTES = 200L * 1024 * 1024

        /** Ses kaydı üst sınırı: 15 dk × 64 kbps ≈ 7,2 MB; MediaRecorder'a bu boyut sınırı da verilir. */
        const val MAX_AUDIO_BYTES = 10L * 1024 * 1024
        const val MAX_AUDIO_DURATION_MS = 15 * 60 * 1000

        val SUPPORTED_VIDEO_MIMES = setOf(
            "video/mp4", "video/3gpp", "video/3gpp2", "video/webm", "video/x-matroska", "video/quicktime",
        )
    }
}
