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

/**
 * Fotoğraflar seçildikleri anda uygulamanın özel klasörüne (filesDir/media) kopyalanır.
 * Böylece galeri izni sonradan değişse, fotoğraf galeriden silinse veya geçici URI izni sona erse bile anı kaybolmaz.
 * Bu klasör diğer uygulamalara kapalıdır ve otomatik Android yedeklemesine dahil edilmez (bkz. data_extraction_rules).
 */
@Singleton
class MediaFileStore @Inject constructor(
    @ApplicationContext private val context: Context,
    @IoDispatcher private val io: CoroutineDispatcher,
) {
    val mediaDir: File
        get() = File(context.filesDir, DIR).apply { mkdirs() }

    fun fileFor(localPath: String): File = File(mediaDir, File(localPath).name)

    /** Seçilen içeriği kopyalar ve yeni dosya adını döndürür. Yer yoksa veya resim değilse hata fırlatır. */
    suspend fun importImage(uri: Uri): String = withContext(io) {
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
        name
    }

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
        else -> MimeTypeMap.getSingleton().getExtensionFromMimeType(mime)
    }

    companion object {
        const val DIR = "media"
        private const val SAFETY_MARGIN = 50L * 1024 * 1024
    }
}
