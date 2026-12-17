package com.magiclumos.bugunneoldu

import android.content.ContentProvider
import android.content.ContentValues
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.OpenableColumns
import java.io.File

/**
 * Photo Picker'ın döndürdüğü content:// adreslerini taklit eder: MIME türü ve (isteğe bağlı olarak sahte) boyut bildirir,
 * dosyayı akış olarak açar. Büyük dosya senaryoları gerçek GB'lık dosya yazmadan [reportedSizes] ile test edilir.
 */
class TestMediaProvider : ContentProvider() {
    companion object {
        const val AUTHORITY = "com.magiclumos.bugunneoldu.testmedia"
        val files = mutableMapOf<String, Pair<File, String>>()
        val reportedSizes = mutableMapOf<String, Long>()

        fun register(name: String, file: File, mime: String, reportedSize: Long? = null): Uri {
            files[name] = file to mime
            reportedSize?.let { reportedSizes[name] = it } ?: reportedSizes.remove(name)
            return Uri.parse("content://$AUTHORITY/$name")
        }
    }

    override fun onCreate() = true
    override fun getType(uri: Uri): String? = files[uri.lastPathSegment]?.second

    override fun query(uri: Uri, projection: Array<out String>?, selection: String?, selectionArgs: Array<out String>?, sortOrder: String?): Cursor {
        val name = uri.lastPathSegment
        val c = MatrixCursor(arrayOf(OpenableColumns.SIZE, OpenableColumns.DISPLAY_NAME))
        val f = files[name]?.first
        if (f != null) c.addRow(arrayOf<Any?>(reportedSizes[name] ?: f.length(), name))
        return c
    }

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor? {
        val f = files[uri.lastPathSegment]?.first ?: return null
        return ParcelFileDescriptor.open(f, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?) = 0
    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?) = 0
}
