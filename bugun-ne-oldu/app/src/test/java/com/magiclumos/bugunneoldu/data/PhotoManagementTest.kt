package com.magiclumos.bugunneoldu.data

import android.net.Uri
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import java.io.File
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class PhotoManagementTest {
    private val env = TestEnv()
    private val repo = env.repo

    @After fun tearDown() = env.close()

    private suspend fun entry() = repo.createEntry(EntryDraft(entryDate = LocalDate.of(2026, 12, 17)), isDraft = false)

    @Test fun photosAreCopiedSoOriginalCanDisappear() = runTest {
        val id = entry()
        val src = env.samplePhoto("orijinal.jpg")
        repo.addPhotos(id, listOf(Uri.fromFile(src)))
        src.delete() // galeriden silindi / izin geri alındı
        val photo = repo.getEntry(id)!!.photos.single()
        assertTrue(photo.file.exists())
        assertEquals(2048, photo.file.length())
        assertTrue(photo.file.parentFile == env.media.mediaDir)
    }

    @Test fun multiplePhotosKeepOrderAndCanBeReordered() = runTest {
        val id = entry()
        val uris = (1..3).map { Uri.fromFile(env.samplePhoto("p$it.jpg", 1000 + it)) }
        assertEquals(3, repo.addPhotos(id, uris).added)
        val photos = repo.getEntry(id)!!.photos
        assertEquals(listOf(1001L, 1002L, 1003L), photos.map { it.file.length() })

        repo.reorderPhotos(id, listOf(photos[2].id, photos[0].id, photos[1].id))
        assertEquals(listOf(1003L, 1001L, 1002L), repo.getEntry(id)!!.photos.map { it.file.length() })
    }

    @Test fun removingPhotoDeletesFileAndCompactsOrder() = runTest {
        val id = entry()
        repo.addPhotos(id, (1..3).map { Uri.fromFile(env.samplePhoto("p$it.jpg", 100 + it)) })
        val photos = repo.getEntry(id)!!.photos
        repo.removePhoto(photos[1].id)
        val after = repo.getEntry(id)!!.photos
        assertEquals(listOf(0, 1), after.map { it.displayOrder })
        assertFalse(photos[1].file.exists())
    }

    @Test fun unreadableUriIsReportedAndLeavesNoFile() = runTest {
        val id = entry()
        val before = env.media.mediaDir.listFiles()!!.size
        val r = repo.addPhotos(id, listOf(Uri.fromFile(File(env.context.cacheDir, "yok.jpg"))))
        assertEquals(0, r.added)
        assertEquals(1, r.failed)
        assertEquals(before, env.media.mediaDir.listFiles()!!.size)
    }

    @Test fun orphanFilesAreCleaned() = runTest {
        val orphan = File(env.media.mediaDir, "yetim.jpg").apply { writeText("x") }
        env.clock.instant = java.time.Instant.ofEpochMilli(orphan.lastModified())
        val id = entry()
        repo.addPhotos(id, listOf(Uri.fromFile(env.samplePhoto())))
        env.clock.advanceMillis(2 * 60 * 60 * 1000L)
        assertEquals(1, repo.cleanOrphanMedia())
        assertFalse(orphan.exists())
        assertTrue(repo.getEntry(id)!!.photos.single().file.exists())
    }

    @Test fun deleteAllRemovesEverything() = runTest {
        val id = entry()
        repo.addPhotos(id, listOf(Uri.fromFile(env.samplePhoto())))
        repo.deleteAll()
        assertEquals(0, env.dao.entryCount())
        assertEquals(0, env.media.mediaDir.listFiles()!!.size)
    }
}
