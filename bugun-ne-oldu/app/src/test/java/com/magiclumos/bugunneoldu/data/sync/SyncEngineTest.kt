package com.magiclumos.bugunneoldu.data.sync

import android.net.Uri
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.db.SyncTriggers
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.data.repo.EventDraft
import com.magiclumos.bugunneoldu.domain.EventCategory
import java.io.File
import java.time.LocalDate
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.jsonPrimitive
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** İki "cihaz" (ayrı Room + ayrı dosya klasörü) ve tek sahte bulut ile senkron senaryoları. */
@RunWith(RobolectricTestRunner::class)
class SyncEngineTest {
    private lateinit var a: TestEnv
    private lateinit var b: TestEnv
    private val cloud = FakeRemoteStore()
    private lateinit var syncA: SyncEngine
    private lateinit var syncB: SyncEngine
    private val day = LocalDate.of(2026, 12, 1)

    @Before fun setUp() {
        a = TestEnv(deviceName = "deviceA")
        b = TestEnv(deviceName = "deviceB")
        syncA = SyncEngine(a.db, a.media, cloud) { a.clock.millis() }
        syncB = SyncEngine(b.db, b.media, cloud) { b.clock.millis() }
    }

    @After fun tearDown() { a.close(); b.close() }

    private fun photo(env: TestEnv, name: String): Uri {
        val bmp = android.graphics.Bitmap.createBitmap(64, 48, android.graphics.Bitmap.Config.ARGB_8888)
        bmp.eraseColor(0xFF7562A8.toInt())
        val f = File(env.context.cacheDir, name)
        f.outputStream().use { bmp.compress(android.graphics.Bitmap.CompressFormat.JPEG, 90, it) }
        return Uri.fromFile(f)
    }

    private suspend fun entryWithPhoto(env: TestEnv, title: String): String {
        val id = env.repo.createEntry(EntryDraft(title = title, content = "metin $title", entryDate = day), isDraft = false)
        val r = env.repo.addPhotos(id, listOf(photo(env, "$title.jpg")))
        check(r.added == 1) { "fotoğraf eklenemedi: ${r.error}" }
        return id
    }

    private suspend fun outboxCount(env: TestEnv) = env.db.syncDao().observeOutboxCount().first()

    @Test fun initialBackup_restoresEverythingOnSecondDevice() = runBlocking<Unit> {
        val e1 = entryWithPhoto(a, "Deniz")
        a.repo.createEntry(EntryDraft(title = "Taslak", entryDate = day), isDraft = true)
        val cat = a.events.addCategory("Aile")
        val ev = a.events.save(null, EventDraft(title = "Mezuniyet", date = day, category = EventCategory.CUSTOM, customCategoryId = cat.id))
        a.events.link(ev, e1)
        a.capsules.create("Gelecek", "Merhaba", null, day.plusYears(1))

        syncA.enqueueAll()
        val report = syncA.sync()
        assertEquals(0, outboxCount(a))
        assertEquals(1, report.mediaUploaded)
        assertEquals(1, cloud.live(SyncTriggers.ENTRY).size, "taslak buluta gitmez")
        assertEquals(1, cloud.live(SyncTriggers.LINK).size)

        syncB.sync()
        val restored = assertNotNull(b.repo.getEntry(e1))
        assertEquals("Deniz", restored.title)
        val photoName = a.db.journalDao().getEntry(e1)!!.media.single().localPath
        assertContentEquals(a.media.fileFor(photoName).readBytes(), b.media.fileFor(photoName).readBytes())
        assertEquals(1, b.db.capsuleDao().all().size)
        assertEquals(cat.id, b.db.eventDao().get(ev)!!.customCategoryId)
        assertEquals(1, b.db.eventDao().allLinks().size)
        // Uygulanan uzak değişiklikler B'nin giden kutusuna geri yazılmaz (yankı yok).
        assertEquals(0, outboxCount(b))
    }

    @Test fun offlineThenOnline_noDataLoss() = runBlocking<Unit> {
        cloud.offline = true
        val id = a.repo.createEntry(EntryDraft(title = "Çevrimdışı", entryDate = day), isDraft = false)
        assertFailsWith<SyncNetworkException> { syncA.sync() }
        assertEquals(1, outboxCount(a))
        assertEquals(SyncEngine.ERROR_NETWORK, a.db.syncDao().meta(SyncEngine.META_LAST_ERROR))
        a.repo.updateEntry(id, EntryDraft(title = "Çevrimdışı 2", entryDate = day))
        cloud.offline = false
        syncA.sync()
        assertEquals("Çevrimdışı 2", cloud.live(SyncTriggers.ENTRY).single().data["title"]!!.jsonPrimitive.content)
        assertNull(a.db.syncDao().meta(SyncEngine.META_LAST_ERROR))
        assertNotNull(a.db.syncDao().meta(SyncEngine.META_LAST_SUCCESS))
    }

    @Test fun retryAfterDroppedConnection_createsNoDuplicates() = runBlocking<Unit> {
        repeat(5) { a.repo.createEntry(EntryDraft(title = "K$it", entryDate = day), isDraft = false) }
        cloud.failPutAfter = 2
        assertFailsWith<SyncNetworkException> { syncA.sync() }
        assertEquals(3, outboxCount(a))
        cloud.failPutAfter = null
        syncA.sync()
        syncA.sync()
        val docs = cloud.docs[SyncTriggers.ENTRY]!!.values
        assertEquals(5, docs.size)
        assertTrue(docs.all { it.rev == 1L }, "her belge tam bir kez yazıldı")
    }

    @Test fun interruptedUpload_resumesSameSession() = runBlocking<Unit> {
        val id = entryWithPhoto(a, "Video")
        cloud.interruptNextUpload = true
        assertFailsWith<SyncNetworkException> { syncA.sync() }
        assertTrue(cloud.files.isEmpty())
        assertTrue(cloud.live(SyncTriggers.ENTRY).isEmpty(), "dosya yüklenmeden belge gönderilmez")
        val name = a.db.journalDao().getEntry(id)!!.media.single().localPath
        assertNotNull(a.db.syncDao().upload(name)?.sessionUri)
        syncA.sync()
        assertEquals(listOf("session-$name"), cloud.resumedSessions)
        assertTrue(cloud.files.containsKey(name))
        assertNotNull(a.db.syncDao().upload(name)?.uploadedAt)
    }

    @Test fun quotaExceeded_reportsAndKeepsLocalData() = runBlocking<Unit> {
        cloud.quotaBytes = 10
        val id = entryWithPhoto(a, "Büyük")
        assertFailsWith<QuotaExceededException> { syncA.sync() }
        assertEquals(SyncEngine.ERROR_QUOTA, a.db.syncDao().meta(SyncEngine.META_LAST_ERROR))
        assertNotNull(a.repo.getEntry(id))
        assertEquals(1, outboxCount(a))
    }

    @Test fun concurrentEdits_becomeConflict_keepMineWins() = runBlocking<Unit> {
        val id = a.repo.createEntry(EntryDraft(title = "İlk", entryDate = day), isDraft = false)
        syncA.sync(); syncB.sync()
        a.repo.updateEntry(id, EntryDraft(title = "A'nın", entryDate = day)); syncA.sync()
        b.repo.updateEntry(id, EntryDraft(title = "B'nin", entryDate = day))
        val r = syncB.sync()
        assertEquals(1, r.conflicts)
        // Hiçbir taraf sessizce ezilmedi.
        assertEquals("B'nin", b.repo.getEntry(id)!!.title)
        assertEquals("A'nın", cloud.docs[SyncTriggers.ENTRY]!![id]!!.data["title"]!!.jsonPrimitive.content)
        val c = b.db.syncDao().observeConflicts().first().single()
        assertTrue(c.localJson!!.contains("B'nin") && c.remoteJson!!.contains("A'nın"))

        syncB.resolve(SyncTriggers.ENTRY, id, ConflictChoice.KEEP_MINE)
        syncB.sync()
        assertEquals("B'nin", cloud.docs[SyncTriggers.ENTRY]!![id]!!.data["title"]!!.jsonPrimitive.content)
        assertEquals(3L, cloud.docs[SyncTriggers.ENTRY]!![id]!!.rev)
        syncA.sync()
        assertEquals("B'nin", a.repo.getEntry(id)!!.title)
        assertTrue(b.db.syncDao().observeConflicts().first().isEmpty())
    }

    @Test fun conflict_keepTheirs_and_keepBoth() = runBlocking<Unit> {
        val x = a.repo.createEntry(EntryDraft(title = "X", entryDate = day), isDraft = false)
        val y = entryWithPhoto(a, "Y")
        syncA.sync(); syncB.sync()
        a.repo.updateEntry(x, EntryDraft(title = "X-A", entryDate = day))
        a.repo.updateEntry(y, EntryDraft(title = "Y-A", entryDate = day))
        syncA.sync()
        b.repo.updateEntry(x, EntryDraft(title = "X-B", entryDate = day))
        b.repo.updateEntry(y, EntryDraft(title = "Y-B", entryDate = day))
        assertEquals(2, syncB.sync().conflicts)

        syncB.resolve(SyncTriggers.ENTRY, x, ConflictChoice.KEEP_THEIRS)
        assertEquals("X-A", b.repo.getEntry(x)!!.title)

        syncB.resolve(SyncTriggers.ENTRY, y, ConflictChoice.KEEP_BOTH)
        val titles = b.db.syncDao().allEntryIds().map { b.repo.getEntry(it)!!.title }.sorted()
        assertEquals(listOf("X-A", "Y-A", "Y-B"), titles)
        // Kopyanın fotoğrafı ayrı dosyadır; biri silinse diğeri bozulmaz.
        val copyId = b.db.syncDao().allEntryIds().first { b.repo.getEntry(it)!!.title == "Y-B" }
        val origPhoto = b.db.journalDao().getEntry(y)!!.media.single().localPath
        val copyPhoto = b.db.journalDao().getEntry(copyId)!!.media.single().localPath
        assertTrue(origPhoto != copyPhoto && b.media.fileFor(copyPhoto).exists())

        syncB.sync(); syncA.sync()
        assertEquals(3, cloud.live(SyncTriggers.ENTRY).size)
        assertEquals(3, a.db.syncDao().allEntryIds().size)
        assertTrue(a.media.fileFor(copyPhoto).exists())
    }

    @Test fun tombstones_propagateDeletes_andEditVsDeleteIsConflict() = runBlocking<Unit> {
        val gone = entryWithPhoto(a, "Silinecek")
        val disputed = a.repo.createEntry(EntryDraft(title = "Tartışmalı", entryDate = day), isDraft = false)
        syncA.sync(); syncB.sync()
        val photoName = b.db.journalDao().getEntry(gone)!!.media.single().localPath
        assertTrue(b.media.fileFor(photoName).exists())

        a.repo.deleteEntry(gone)
        a.repo.deleteEntry(disputed)
        syncA.sync()
        val tomb = cloud.docs[SyncTriggers.ENTRY]!![gone]!!
        assertTrue(tomb.deleted && tomb.data["title"] == null, "tombstone içerik taşımaz")

        b.repo.updateEntry(disputed, EntryDraft(title = "B düzenledi", entryDate = day))
        val r = syncB.sync()
        assertNull(b.repo.getEntry(gone))
        assertTrue(!b.media.fileFor(photoName).exists(), "silinen kaydın dosyası da kaldırılır")
        assertEquals(1, r.conflicts, "düzenleme ↔ silme çakışması kullanıcıya sorulur")
        assertEquals("B düzenledi", b.repo.getEntry(disputed)!!.title)

        syncB.resolve(SyncTriggers.ENTRY, disputed, ConflictChoice.KEEP_MINE)
        syncB.sync()
        val restored = cloud.docs[SyncTriggers.ENTRY]!![disputed]!!
        assertTrue(!restored.deleted)
        syncA.sync()
        assertEquals("B düzenledi", a.repo.getEntry(disputed)!!.title)
    }

    @Test fun sameEditOnBothDevices_isNotAConflict() = runBlocking<Unit> {
        val id = a.repo.createEntry(EntryDraft(title = "Aynı", entryDate = day), isDraft = false)
        syncA.sync(); syncB.sync()
        a.repo.setFavorite(id, true); syncA.sync()
        b.repo.setFavorite(id, true)
        assertEquals(0, syncB.sync().conflicts)
        assertEquals(0, outboxCount(b))
    }

    @Test fun reset_keepsLocalData() = runBlocking<Unit> {
        val id = a.repo.createEntry(EntryDraft(title = "Kalır", entryDate = day), isDraft = false)
        syncA.sync()
        syncA.reset()
        assertNotNull(a.repo.getEntry(id))
        assertNull(a.db.syncDao().baseRev(SyncTriggers.ENTRY, id))
    }
}
