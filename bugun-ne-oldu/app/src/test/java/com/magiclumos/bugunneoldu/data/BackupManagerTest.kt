package com.magiclumos.bugunneoldu.data

import android.net.Uri
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.backup.BackupFormatException
import com.magiclumos.bugunneoldu.data.backup.BackupManager
import com.magiclumos.bugunneoldu.data.backup.ImportMode
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.domain.Mood
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.time.LocalDate
import java.util.zip.ZipEntry
import java.util.zip.ZipInputStream
import java.util.zip.ZipOutputStream
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class BackupManagerTest {
    private val env = TestEnv()
    private val repo = env.repo
    private val backup = BackupManager(
        env.context, env.db, env.dao, env.db.capsuleDao(), env.db.eventDao(), env.media,
        { env.capsuleReschedules++ }, env.appClock, Dispatchers.IO,
    )

    @After fun tearDown() = env.close()

    private suspend fun seed(): Pair<String, String> {
        val a = repo.createEntry(EntryDraft("Deniz", "Güneşli bir gün", "Dalgalar", LocalDate.of(2025, 7, 3), Mood.HAPPY), false)
        val b = repo.createEntry(EntryDraft("Taslak", "", "", LocalDate.of(2026, 12, 17), null), true)
        repo.setFavorite(a, true)
        repo.addPhotos(a, listOf(Uri.fromFile(env.samplePhoto("1.jpg", 1111)), Uri.fromFile(env.samplePhoto("2.jpg", 2222))))
        return a to b
    }

    private suspend fun exportBytes(): ByteArray = ByteArrayOutputStream().also { backup.export(it) }.toByteArray()

    @Test fun exportThenReplaceRestoresEverything() = runTest {
        val (a, b) = seed()
        val bytes = exportBytes()
        val names = ZipInputStream(ByteArrayInputStream(bytes)).use { z ->
            generateSequence { z.nextEntry }.map { it.name }.toList()
        }
        assertTrue("manifest.json" in names && "entries.json" in names)
        assertEquals(2, names.count { it.startsWith("media/") })

        repo.deleteAll()
        val preview = backup.prepareImport(ByteArrayInputStream(bytes))
        assertEquals(2, preview.newCount)
        val result = backup.import(preview, ImportMode.REPLACE)
        assertEquals(2, result.imported)
        assertEquals(2, result.photos)

        val restored = repo.getEntry(a)!!
        assertEquals("Deniz", restored.title)
        assertEquals("Dalgalar", restored.highlight)
        assertEquals(Mood.HAPPY, restored.mood)
        assertTrue(restored.isFavorite)
        assertEquals(LocalDate.of(2025, 7, 3), restored.entryDate)
        assertEquals(listOf(1111L, 2222L), restored.photos.map { it.file.length() })
        assertTrue(repo.getEntry(b)!!.isDraft)
    }

    @Test fun mergeSkipsExistingAndAddsNew() = runTest {
        val (a, _) = seed()
        val bytes = exportBytes()
        repo.updateEntry(a, EntryDraft("Cihazda değişti", "", "", LocalDate.of(2025, 7, 3), null))
        val c = repo.createEntry(EntryDraft("Yeni", "", "", LocalDate.of(2026, 12, 1), null), false)

        val preview = backup.prepareImport(ByteArrayInputStream(bytes))
        assertEquals(0, preview.newCount)
        assertEquals(2, preview.duplicateCount)
        val r = backup.import(preview, ImportMode.MERGE)
        assertEquals(0, r.imported)
        assertEquals(2, r.skipped)
        assertEquals("Cihazda değişti", repo.getEntry(a)!!.title, "birleştirme cihazdaki kaydı ezmemeli")
        assertEquals("Yeni", repo.getEntry(c)!!.title)
        assertEquals(3, env.dao.entryCount())
    }

    @Test fun replaceRemovesOldPhotoFiles() = runTest {
        seed()
        val bytes = exportBytes()
        val oldFiles = env.media.mediaDir.listFiles()!!.map { it.name }.toSet()
        backup.import(backup.prepareImport(ByteArrayInputStream(bytes)), ImportMode.REPLACE)
        val nowFiles = env.media.mediaDir.listFiles()!!.map { it.name }.toSet()
        assertEquals(2, nowFiles.size)
        assertTrue(oldFiles.intersect(nowFiles).isEmpty())
    }

    private fun zip(vararg files: Pair<String, String>): ByteArray = ByteArrayOutputStream().also { out ->
        ZipOutputStream(out).use { z -> files.forEach { (n, c) -> z.putNextEntry(ZipEntry(n)); z.write(c.toByteArray()); z.closeEntry() } }
    }.toByteArray()

    @Test fun rejectsPathTraversal() = runTest {
        val bytes = zip("../../evil.txt" to "x")
        assertFailsWith<BackupFormatException> { backup.prepareImport(ByteArrayInputStream(bytes)) }
    }

    @Test fun rejectsNonBackupZip() = runTest {
        assertFailsWith<BackupFormatException> { backup.prepareImport(ByteArrayInputStream(zip("foo.txt" to "x"))) }
    }

    @Test fun rejectsNewerFormatVersion() = runTest {
        val manifest = """{"format":"bugun-ne-oldu-backup","formatVersion":99,"appVersion":"9","exportedAt":"x","entryCount":0,"mediaCount":0}"""
        val e = assertFailsWith<BackupFormatException> {
            backup.prepareImport(ByteArrayInputStream(zip("manifest.json" to manifest, "entries.json" to "[]")))
        }
        assertEquals(BackupFormatException.Reason.NEWER_VERSION, e.reason)
    }

    @Test fun rejectsMissingMediaReference() = runTest {
        val manifest = """{"format":"bugun-ne-oldu-backup","formatVersion":1,"appVersion":"1","exportedAt":"x","entryCount":1,"mediaCount":1}"""
        val entries = """[{"id":"a","entryDate":"2026-01-01","createdAt":1,"updatedAt":1,"media":[{"id":"m","file":"media/yok.jpg","displayOrder":0,"createdAt":1}]}]"""
        assertFailsWith<BackupFormatException> {
            backup.prepareImport(ByteArrayInputStream(zip("manifest.json" to manifest, "entries.json" to entries)))
        }
        assertEquals(0, env.dao.entryCount(), "doğrulama başarısızsa veri değişmemeli")
    }

    @Test fun unknownFieldsFromNewerMinorVersionAreIgnored() = runTest {
        val manifest = """{"format":"bugun-ne-oldu-backup","formatVersion":1,"appVersion":"1","exportedAt":"x","entryCount":1,"mediaCount":0,"extra":true}"""
        val entries = """[{"id":"a","title":"t","entryDate":"2026-01-01","createdAt":1,"updatedAt":1,"futureField":5}]"""
        val p = backup.prepareImport(ByteArrayInputStream(zip("manifest.json" to manifest, "entries.json" to entries)))
        backup.import(p, ImportMode.MERGE)
        assertEquals("t", repo.getEntry("a")!!.title)
    }
}
