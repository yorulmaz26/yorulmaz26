package com.magiclumos.kararver.cloud

import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.AppContainer
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.sync.SyncOutcome
import com.magiclumos.kararver.testCloud
import com.magiclumos.kararver.testContainer
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import java.util.concurrent.atomic.AtomicLong

/** Senkronizasyon: iki cihaz, çakışmalar, silme/düzenleme, bağlantı kopması, onay ve hesap değişimi. */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class CloudSyncTest {
    private lateinit var backend: FakeBackend
    private val time = AtomicLong(1_800_000_000_000L)
    private val clock: () -> Long = { time.incrementAndGet() }

    @Before fun setUp() { backend = FakeBackend().also { it.clock = clock } }
    @After fun tearDown() = backend.shutdown()

    private fun device(): AppContainer = testContainer(clock = clock, cloud = { db -> testCloud(db, backend.url, clock = clock) })

    private fun AppContainer.signIn(user: String, consent: Boolean = true) = runBlocking {
        cloud.account.signInWithGoogle("valid:$user")
        if (consent) cloud.account.setCloudSyncConsent(true, "2026-12")
    }

    private fun AppContainer.titles() = runBlocking { decisions.allDecisions().map { it.title }.sorted() }
    private fun AppContainer.sync() = runBlocking { cloud.sync.syncNow() }
    private fun AppContainer.save(title: String) = runBlocking {
        decisions.saveQuickPick(null, title, listOf("A", "B"), null, ResultMethod.INSTANT)
    }

    @Test fun pushThenPullOnSecondDevice() {
        val a = device(); val b = device()
        a.signIn("u1"); b.signIn("u1")
        a.save("Akşam yemeği")
        val r = a.sync() as SyncOutcome.Done
        assertEquals(1, r.pushed)
        assertEquals(0, runBlocking { a.database.syncDao().dirtyDecisionCount() })
        val rb = b.sync() as SyncOutcome.Done
        assertEquals(1, rb.pulled)
        assertEquals(listOf("Akşam yemeği"), b.titles())
        val opts = runBlocking { b.decisions.loadQuickPick(b.decisions.allDecisions().single().id) }
        assertEquals(listOf("A", "B"), opts!!.second)
        // İkinci senkron: değişiklik yok
        assertEquals(SyncOutcome.Done(0, 0, 0), a.sync())
    }

    @Test fun concurrentEditsKeepBothVersions() {
        val a = device(); val b = device()
        a.signIn("u1"); b.signIn("u1")
        val idA = a.save("Tatil")
        a.sync(); b.sync()
        val idB = runBlocking { b.decisions.allDecisions().single().id }
        runBlocking {
            a.decisions.updateMeta(idA, "Tatil – deniz", null)
            b.decisions.updateMeta(idB, "Tatil – dağ", null)
        }
        a.sync()
        val rb = b.sync() as SyncOutcome.Done
        assertEquals(1, rb.conflicts)
        val suffix = "(çakışma kopyası)"
        assertEquals(listOf("Tatil – dağ $suffix", "Tatil – deniz"), b.titles())
        // Kopya diğer cihaza da ulaşır; hiçbir sürüm kaybolmaz.
        a.sync()
        assertEquals(listOf("Tatil – dağ $suffix", "Tatil – deniz"), a.titles())
        assertEquals(0, runBlocking { b.database.syncDao().dirtyDecisionCount() })
    }

    @Test fun deleteOnOneDeviceEditOnOtherKeepsEdit() {
        val a = device(); val b = device()
        a.signIn("u1"); b.signIn("u1")
        val idA = a.save("Araba")
        a.sync(); b.sync()
        val idB = runBlocking { b.decisions.allDecisions().single().id }
        runBlocking { a.decisions.delete(idA) }
        runBlocking { b.decisions.updateMeta(idB, "Araba – elektrikli", null) }
        a.sync()
        val rb = b.sync() as SyncOutcome.Done
        assertEquals(1, rb.conflicts)
        assertEquals(listOf("Araba – elektrikli"), b.titles())
        // Düzenleme sunucuya geri gönderildi; silen cihaz da düzenlenmiş kaydı geri alır.
        a.sync()
        assertEquals(listOf("Araba – elektrikli"), a.titles())
    }

    @Test fun plainDeletePropagates() {
        val a = device(); val b = device()
        a.signIn("u1"); b.signIn("u1")
        val idA = a.save("Silinecek")
        a.sync(); b.sync()
        runBlocking { a.decisions.delete(idA) }
        assertEquals(1, runBlocking { a.database.syncDao().tombstoneCount() })
        a.sync()
        assertEquals(0, runBlocking { a.database.syncDao().tombstoneCount() })
        b.sync()
        assertTrue(b.titles().isEmpty())
    }

    @Test fun networkFailureKeepsLocalDataAndRetries() {
        val a = device()
        a.signIn("u1")
        a.save("Çevrimdışı karar")
        backend.failAll = 503
        val r = a.sync()
        assertTrue(r is SyncOutcome.Failed)
        assertEquals(listOf("Çevrimdışı karar"), a.titles())
        assertEquals(1, runBlocking { a.database.syncDao().dirtyDecisionCount() })
        assertEquals("unavailable", runBlocking { a.cloud.prefs.current().lastSyncError })
        backend.shutdown() // tamamen bağlantısız
        val r2 = a.sync()
        assertEquals(SyncOutcome.Failed(ApiException.NETWORK), r2)
        assertEquals(listOf("Çevrimdışı karar"), a.titles())
    }

    @Test fun retryAfterFailureSucceeds() {
        val a = device()
        a.signIn("u1")
        a.save("Tekrar dene")
        backend.failAll = 503
        assertTrue(a.sync() is SyncOutcome.Failed)
        backend.failAll = null
        assertEquals(1, (a.sync() as SyncOutcome.Done).pushed)
        assertNull(runBlocking { a.cloud.prefs.current().lastSyncError })
    }

    @Test fun withoutConsentNothingIsSent() {
        val a = device()
        a.signIn("u1", consent = false)
        a.save("Gizli")
        val before = backend.requests.size
        assertEquals(SyncOutcome.Skipped, a.sync())
        assertEquals(before, backend.requests.size)
        assertFalse(backend.paths().any { it.contains("/v1/sync") })
    }

    @Test fun guestNeverTouchesNetwork() {
        val a = device()
        a.save("Misafir")
        assertEquals(SyncOutcome.Skipped, a.sync())
        assertTrue(backend.requests.isEmpty())
    }

    @Test fun revokingConsentDeletesServerCopyButKeepsLocal() {
        val a = device()
        a.signIn("u1")
        a.save("Yerelde kalır")
        a.sync()
        assertEquals(1, backend.docs["u1"]!!.size)
        runBlocking { a.cloud.account.setCloudSyncConsent(false, "2026-12") }
        assertNull(backend.docs["u1"])
        assertEquals(listOf("Yerelde kalır"), a.titles())
        // Meta veri sıfırlandı: tekrar açılırsa kayıt yeniden gönderilir.
        assertEquals(1, runBlocking { a.database.syncDao().dirtyDecisionCount() })
    }

    @Test fun switchingAccountsDoesNotMixData() {
        val a = device()
        a.signIn("u1")
        a.save("Bir")
        a.sync()
        runBlocking { a.cloud.account.signOut() }
        a.signIn("u2")
        val r = a.sync() as SyncOutcome.Done
        // Yerel kayıt yeni hesaba sürüm 0'dan (çakışmasız) gönderilir; eski hesabın verisi değişmez.
        assertEquals(1, r.pushed)
        assertEquals(0, r.conflicts)
        assertEquals(1, backend.docs["u1"]!!.size)
        assertEquals(1, backend.docs["u2"]!!.size)
    }

    @Test fun accountDeletionRemovesServerDataAndSignsOut() {
        val a = device()
        a.signIn("u1")
        a.save("Kalıcı silme")
        a.sync()
        runBlocking { a.cloud.account.deleteAccount() }
        assertNull(backend.docs["u1"])
        assertFalse(runBlocking { a.cloud.prefs.current().signedIn })
        assertNull(runBlocking { a.cloud.sessions.load() })
        assertEquals(listOf("Kalıcı silme"), a.titles())
    }

    @Test fun templatesSyncToo() {
        val a = device(); val b = device()
        a.signIn("u1"); b.signIn("u1")
        runBlocking {
            a.templates.save(null, com.magiclumos.kararver.data.repo.TemplateDraft(
                name = "Haftalık menü", category = com.magiclumos.kararver.data.db.DecisionCategory.OTHER,
                kind = com.magiclumos.kararver.data.db.TemplateKind.QUICK_PICK, options = listOf("Makarna", "Çorba"), criteria = emptyList(),
            ))
        }
        a.sync(); b.sync()
        val t = runBlocking { b.templates.observe().first() }
        assertEquals(listOf("Haftalık menü"), t.map { it.name })
    }

    @Test fun serverLostDocumentIsRepushedWithoutDataLoss() {
        val a = device()
        a.signIn("u1")
        val id = a.save("Sunucuda kayboldu")
        a.sync()
        backend.docs["u1"]!!.clear() // ör. mezar taşı temizliği / sunucu verisi silindi
        backend.nullServerOnConflict = true
        runBlocking { a.decisions.updateMeta(id, "Sunucuda kayboldu 2", null) }
        a.sync() // conflict(server=null) → sürüm 0'a döner
        a.sync() // yeniden gönderilir
        assertEquals(1, backend.docs["u1"]!!.size)
        assertEquals(listOf("Sunucuda kayboldu 2"), a.titles())
    }

    @Test fun manyRecordsArePagedAndBatched() {
        val a = device(); val b = device()
        a.signIn("u1"); b.signIn("u1")
        runBlocking { repeat(230) { a.decisions.saveQuickPick(null, "K$it", listOf("x", "y"), null, ResultMethod.INSTANT) } }
        assertEquals(230, (a.sync() as SyncOutcome.Done).pushed)
        assertEquals(230, (b.sync() as SyncOutcome.Done).pulled)
        assertEquals(230, b.titles().size)
    }
}
