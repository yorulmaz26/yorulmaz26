package com.magiclumos.bugunneoldu.data.db

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.util.Log
import androidx.sqlite.db.SupportSQLiteOpenHelper
import java.io.File

/**
 * Şema yükseltmesinden (migration) ÖNCE veritabanı dosyasının bir kopyasını alır.
 * Migration beklenmedik biçimde başarısız olursa kullanıcının verisi bu kopyadan kurtarılabilir.
 *
 *  - Kopya yalnızca cihazdaki sürüm, uygulamanın beklediği sürümden düşükse alınır (normal açılışlarda maliyet yok).
 *  - noBackupFilesDir altında tutulur: başka uygulamalara kapalıdır ve Android yedeğine girmez.
 *  - Yalnızca en son kopya saklanır; "Tüm verileri sil" bu kopyayı da siler.
 */
class PreMigrationBackup(
    private val context: Context,
    private val databaseName: String,
    private val targetVersion: Int,
) {
    val dir: File get() = File(context.noBackupFilesDir, DIR)

    /** Gerekirse kopyalar; kopyalanan ana dosyayı döndürür. Hiçbir durumda istisna fırlatmaz. */
    fun backupIfNeeded(): File? = try {
        val dbFile = context.getDatabasePath(databaseName)
        if (!dbFile.exists()) {
            null
        } else {
            val version = SQLiteDatabase.openDatabase(dbFile.path, null, SQLiteDatabase.OPEN_READONLY).use { it.version }
            if (version in 1 until targetVersion) copy(dbFile, version) else null
        }
    } catch (e: Exception) {
        Log.w(TAG, "Migration öncesi kopya alınamadı: ${e.javaClass.simpleName}")
        null
    }

    fun latest(): File? = dir.listFiles { f -> f.name.endsWith(".db") }?.maxByOrNull { it.lastModified() }

    fun deleteAll() {
        dir.deleteRecursively()
    }

    private fun copy(dbFile: File, version: Int): File {
        deleteAll()
        dir.mkdirs()
        val base = "${databaseName.removeSuffix(".db")}-v$version"
        val target = File(dir, "$base.db")
        dbFile.copyTo(target, overwrite = true)
        // WAL kipinde son yazımlar -wal dosyasında olabilir; birlikte kopyalanır.
        for (suffix in listOf("-wal", "-shm")) {
            val side = File(dbFile.path + suffix)
            if (side.exists()) side.copyTo(File(dir, "$base.db$suffix"), overwrite = true)
        }
        return target
    }

    private companion object {
        const val DIR = "db-backups"
        const val TAG = "PreMigrationBackup"
    }
}

/** Room veritabanını ilk açmadan hemen önce (arka plan iş parçacığında) [PreMigrationBackup] çalıştırır. */
class BackupBeforeOpenFactory(
    private val delegate: SupportSQLiteOpenHelper.Factory,
    private val backup: PreMigrationBackup,
) : SupportSQLiteOpenHelper.Factory {
    override fun create(configuration: SupportSQLiteOpenHelper.Configuration): SupportSQLiteOpenHelper {
        val helper = delegate.create(configuration)
        return object : SupportSQLiteOpenHelper by helper {
            @Volatile private var checked = false

            private fun ensureBackup() {
                if (checked) return
                synchronized(this) {
                    if (!checked) {
                        backup.backupIfNeeded()
                        checked = true
                    }
                }
            }

            override val writableDatabase get() = ensureBackup().let { helper.writableDatabase }
            override val readableDatabase get() = ensureBackup().let { helper.readableDatabase }
        }
    }
}
