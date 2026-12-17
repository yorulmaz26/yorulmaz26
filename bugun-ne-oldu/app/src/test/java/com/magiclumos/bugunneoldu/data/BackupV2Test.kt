package com.magiclumos.bugunneoldu.data

import android.net.Uri
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.TestMediaProvider
import com.magiclumos.bugunneoldu.data.backup.BackupFormatException
import com.magiclumos.bugunneoldu.data.backup.BackupManager
import com.magiclumos.bugunneoldu.data.backup.BackupManifest
import com.magiclumos.bugunneoldu.data.backup.ImportMode
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.EventDraft
import com.magiclumos.bugunneoldu.domain.EventCategory
import com.magiclumos.bugunneoldu.domain.Recurrence
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.time.LocalDate
import java.util.zip.ZipEntry
import java.util.zip.ZipInputStream
import java.util.zip.ZipOutputStream
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner

/** Yedek biçimi v2: video/ses/küçük resim, zaman kapsülleri, yaşam olayları; v1 yedekleriyle uyumluluk. */
@RunWith(RobolectricTestRunner::class)
class BackupV2Test {
    private val env = TestEnv()
    private val backup = BackupManager(
        env.context, env.db, env.dao, env.db.capsuleDao(), env.db.eventDao(), env.media,
        { env.capsuleReschedules++ }, env.appClock, Dispatchers.IO,
    )

    @Before fun setUp() {
        Robolectric.setupContentProvider(TestMediaProvider::class.java, TestMediaProvider.AUTHORITY)
    }

    @After fun tearDown() = env.close()

    private fun bytes(name: String, size: Int) = File(env.context.cacheDir, name).apply { writeBytes(ByteArray(size) { (it % 251).toByte() }) }

    private data class Seed(val entry: String, val capsule: String, val event: String, val categoryId: String)

    private suspend fun seed(): Seed {
        val entry = env.repo.createEntry(EntryDraft("Doğum günü", "Pasta", "", LocalDate.of(2026, 3, 10)), false)
        env.repo.addPhotos(entry, listOf(Uri.fromFile(env.samplePhoto("f.jpg", 3000))))
        env.repo.attachVideo(entry, env.media.importVideo(TestMediaProvider.register("v.mp4", bytes("v.mp4", 9000), "video/mp4")))
        val audioName = env.media.adoptRecording(File(env.media.tempDir, "rec.m4a").apply { writeBytes(ByteArray(4000) { 3 }) })
        env.repo.attachAudio(entry, audioName, 4_200, 4000, "audio/mp4")
        val capsule = env.capsules.create("Gelecekteki ben", "Merhaba!", env.media.importSingleImage(Uri.fromFile(env.samplePhoto("c.jpg", 1500))), LocalDate.of(2027, 6, 1))
        val cat = env.events.addCategory("Mezuniyet")
        val event = env.events.save(
            null,
            EventDraft("Kızımın doğumu", "Hoş geldin", LocalDate.of(2020, 3, 10), EventCategory.CUSTOM, cat.id, Recurrence.YEARLY,
                env.media.importSingleImage(Uri.fromFile(env.samplePhoto("e.jpg", 1800)))),
        )
        env.events.link(event, entry)
        return Seed(entry, capsule, event, cat.id)
    }

    private suspend fun exportBytes(): ByteArray = ByteArrayOutputStream().also { backup.export(it) }.toByteArray()

    private fun zipNames(bytes: ByteArray) = ZipInputStream(ByteArrayInputStream(bytes)).use { z -> generateSequence { z.nextEntry }.map { it.name }.toList() }

    private fun zip(vararg files: Pair<String, ByteArray>): ByteArray = ByteArrayOutputStream().also { out ->
        ZipOutputStream(out).use { z -> files.forEach { (n, c) -> z.putNextEntry(ZipEntry(n)); z.write(c); z.closeEntry() } }
    }.toByteArray()

    @Test fun roundTrip_replace_restoresAllTablesAndMedia() = runBlocking<Unit> {
        val s = seed()
        val bytes = exportBytes()
        val names = zipNames(bytes)
        assertTrue(listOf("manifest.json", "entries.json", "capsules.json", "events.json").all { it in names })
        // foto + video + küçük resim + ses + kapsül fotoğrafı + olay kapağı
        assertEquals(6, names.count { it.startsWith("media/") })

        env.repo.deleteAll()
        env.capsuleReschedules = 0
        val preview = backup.prepareImport(ByteArrayInputStream(bytes))
        assertEquals(BackupManifest.CURRENT_VERSION, preview.manifest.formatVersion)
        assertEquals(1, preview.capsuleCount)
        assertEquals(1, preview.eventCount)
        val result = backup.import(preview, ImportMode.REPLACE)
        assertEquals(1, result.capsules)
        assertEquals(1, result.events)
        assertEquals(1, env.capsuleReschedules, "kapsül bildirimi yeniden planlanmalı")

        val entry = env.repo.getEntry(s.entry)!!
        assertEquals(3000L, entry.photos.single().file.length())
        val video = entry.videos.single()
        assertEquals(9000L, video.file.length())
        assertNotNull(video.thumbnail).also { assertTrue(it.isFile) }
        assertEquals(4_200L, entry.audios.single().durationMs)
        assertEquals("audio/mp4", env.dao.getEntry(s.entry)!!.media.first { it.mediaType == "AUDIO" }.mimeType)

        val capsule = env.db.capsuleDao().get(s.capsule)!!
        assertEquals("Merhaba!", capsule.message)
        assertEquals(LocalDate.of(2027, 6, 1), capsule.openDate)
        assertEquals(1500L, env.media.fileFor(capsule.photoPath!!).length())

        val event = env.db.eventDao().get(s.event)!!
        assertEquals(s.categoryId, event.customCategoryId)
        assertEquals("YEARLY", event.recurrence)
        assertEquals(1800L, env.media.fileFor(event.coverPath!!).length())
        assertEquals(listOf(s.entry), env.events.observeLinkedEntryIds(s.event).first())
        assertEquals(listOf("Mezuniyet"), env.db.eventDao().allCategories().map { it.name })
    }

    @Test fun replace_deletesOldCapsuleAndEventFiles() = runBlocking<Unit> {
        seed()
        val bytes = exportBytes()
        val before = env.media.mediaDir.list()!!.toSet()
        backup.import(backup.prepareImport(ByteArrayInputStream(bytes)), ImportMode.REPLACE)
        val after = env.media.mediaDir.list()!!.toSet()
        assertTrue(before.intersect(after).isEmpty(), "eski dosyalar silinmeli")
        assertEquals(before.size, after.size)
    }

    @Test fun merge_skipsExisting_mergesCategoryByName_andKeepsLinksValid() = runBlocking<Unit> {
        val s = seed()
        val bytes = exportBytes()
        // Cihazda: olay ve kapsül silinmiş, aynı adlı kategori farklı kimlikle yeniden oluşturulmuş.
        env.events.delete(s.event)
        env.events.deleteCategory(s.categoryId)
        val sameName = env.events.addCategory("mezuniyet")
        val preview = backup.prepareImport(ByteArrayInputStream(bytes))
        assertEquals(1, preview.duplicateCount)
        val result = backup.import(preview, ImportMode.MERGE)
        assertEquals(0, result.capsules, "aynı kimlikli kapsül atlanır")
        assertEquals(1, result.events)
        assertEquals(1, env.db.capsuleDao().all().size)
        assertEquals(listOf(sameName.id), env.db.eventDao().allCategories().map { it.id })
        assertEquals(sameName.id, env.db.eventDao().get(s.event)!!.customCategoryId)
        // Kayıt cihazda zaten vardı; bağlantı yine kurulur.
        assertEquals(listOf(s.entry), env.events.observeLinkedEntryIds(s.event).first())
    }

    @Test fun v1Backup_importsPhotosAsImages_andNoCapsulesOrEvents() = runBlocking<Unit> {
        val manifest = """{"format":"bugun-ne-oldu-backup","formatVersion":1,"appVersion":"1.0.0","exportedAt":"2026-12-01T10:00:00Z","entryCount":1,"mediaCount":2}"""
        val entries = """[{"id":"e1","title":"Eski","content":"","highlight":"","entryDate":"2026-11-01","createdAt":1,"updatedAt":1,"mood":"happy","isFavorite":true,"isDraft":false,
            "media":[{"id":"m1","file":"media/a.jpg","displayOrder":0,"createdAt":1},{"id":"m2","file":"media/b.jpg","displayOrder":1,"createdAt":1}]}]"""
        val bytes = zip(
            "manifest.json" to manifest.toByteArray(),
            "entries.json" to entries.toByteArray(),
            "media/a.jpg" to env.samplePhoto("a.jpg", 700).readBytes(),
            "media/b.jpg" to env.samplePhoto("b.jpg", 800).readBytes(),
        )
        val preview = backup.prepareImport(ByteArrayInputStream(bytes))
        assertEquals(0, preview.capsuleCount)
        assertEquals(0, preview.eventCount)
        backup.import(preview, ImportMode.MERGE)
        val e = env.repo.getEntry("e1")!!
        assertEquals(listOf(700L, 800L), e.photos.map { it.file.length() })
        assertTrue(e.videos.isEmpty() && e.audios.isEmpty())
        assertTrue(env.dao.getEntry("e1")!!.media.all { it.mediaType == "IMAGE" && it.thumbnailPath == null })
    }

    @Test fun rejectsUnknownMediaType_andMissingThumbnail_withoutTouchingData() = runBlocking<Unit> {
        seed()
        val count = env.dao.entryCount()
        val manifest = """{"format":"bugun-ne-oldu-backup","formatVersion":2,"appVersion":"1.1.0","exportedAt":"x","entryCount":1,"mediaCount":1}"""
        val unknown = """[{"id":"x","entryDate":"2026-01-01","createdAt":1,"updatedAt":1,"media":[{"id":"m","file":"media/a.bin","displayOrder":0,"createdAt":1,"mediaType":"HOLOGRAM"}]}]"""
        assertFailsWith<BackupFormatException> {
            backup.prepareImport(ByteArrayInputStream(zip("manifest.json" to manifest.toByteArray(), "entries.json" to unknown.toByteArray(), "media/a.bin" to ByteArray(3))))
        }
        val noThumb = """[{"id":"x","entryDate":"2026-01-01","createdAt":1,"updatedAt":1,"media":[{"id":"m","file":"media/v.mp4","displayOrder":0,"createdAt":1,"mediaType":"VIDEO","thumbnail":"media/yok.jpg"}]}]"""
        assertFailsWith<BackupFormatException> {
            backup.prepareImport(ByteArrayInputStream(zip("manifest.json" to manifest.toByteArray(), "entries.json" to noThumb.toByteArray(), "media/v.mp4" to ByteArray(3))))
        }
        val badCapsule = """[{"id":"c","title":"t","message":"m","openDate":"2027-13-40","createdAt":1,"updatedAt":1}]"""
        assertFailsWith<BackupFormatException> {
            backup.prepareImport(ByteArrayInputStream(zip("manifest.json" to manifest.toByteArray(), "entries.json" to "[]".toByteArray(), "capsules.json" to badCapsule.toByteArray())))
        }
        assertEquals(count, env.dao.entryCount())
    }

    @Test fun linkToMissingEntry_isDropped_andUnknownCategoryIsCleared() = runBlocking<Unit> {
        val manifest = """{"format":"bugun-ne-oldu-backup","formatVersion":2,"appVersion":"1.1.0","exportedAt":"x","entryCount":0,"mediaCount":0,"eventCount":1}"""
        val events = """{"categories":[],"events":[{"id":"ev","title":"Taşınma","eventDate":"2024-05-01","category":"bilinmeyen","customCategoryId":"yok","recurrence":"WEEKLY","createdAt":1,"updatedAt":1}],
            "links":[{"eventId":"ev","entryId":"olmayan","createdAt":1}]}"""
        val p = backup.prepareImport(ByteArrayInputStream(zip("manifest.json" to manifest.toByteArray(), "entries.json" to "[]".toByteArray(), "events.json" to events.toByteArray())))
        backup.import(p, ImportMode.MERGE)
        val ev = env.db.eventDao().get("ev")!!
        assertNull(ev.customCategoryId)
        assertEquals(EventCategory.OTHER.key, ev.category)
        assertEquals("NONE", ev.recurrence)
        assertTrue(env.db.eventDao().allLinks().isEmpty())
    }
}
