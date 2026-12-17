package com.magiclumos.kararver.cloud

import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.FakeBilling
import com.magiclumos.kararver.R
import com.magiclumos.kararver.ai.AiBlock
import com.magiclumos.kararver.ai.AiTask
import com.magiclumos.kararver.billing.PurchaseInfo
import com.magiclumos.kararver.billing.PurchaseState
import com.magiclumos.kararver.billing.PurchaseUpdate
import com.magiclumos.kararver.inMemoryDb
import com.magiclumos.kararver.telemetry.CrashReporter
import com.magiclumos.kararver.testCloud
import com.magiclumos.kararver.ui.cloud.AiAssistController
import com.magiclumos.kararver.ui.cloud.AiContext
import com.magiclumos.kararver.ui.cloud.AiPhase
import com.magiclumos.kararver.ui.cloud.OffersUi
import com.magiclumos.kararver.ui.cloud.PremiumViewModel
import com.magiclumos.kararver.vm.MainDispatcherRule
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** Satın alma (sunucu doğrulamalı), AI onay/sınırları ve telemetri gizliliği. */
@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class PremiumAiTelemetryTest {
    @get:Rule val main = MainDispatcherRule()
    private val backend = FakeBackend()
    private val billing = FakeBilling()
    private val cloud = testCloud(inMemoryDb(), backend.url, billing = billing)

    @After fun tearDown() = backend.shutdown()

    private fun signIn() = runBlocking { cloud.account.signInWithGoogle("valid:u1") }
    private fun verifyCalls() = backend.paths().count { it == "POST /v1/billing/verify" }
    private fun waitUntil(cond: () -> Boolean) {
        val end = System.currentTimeMillis() + 5_000
        while (!cond() && System.currentTimeMillis() < end) { org.robolectric.shadows.ShadowLooper.idleMainLooper(); Thread.sleep(10) }
        assertTrue("koşul gerçekleşmedi", cond())
    }

    // ---------- Billing ----------

    @Test fun purchaseIsVerifiedOnServerBeforePremiumUnlocks() {
        signIn()
        val vm = PremiumViewModel(cloud, "karar_ver_premium")
        waitUntil { vm.ui.value.offers is OffersUi.Loaded }
        assertFalse(runBlocking { AccountRepository.hasFeature(cloud.prefs.current(), Features.AI_ASSIST, System.currentTimeMillis()) })
        billing.updates.tryEmit(PurchaseUpdate.Purchases(listOf(PurchaseInfo("tok-1", listOf("karar_ver_premium"), PurchaseState.PURCHASED, false))))
        waitUntil { runBlocking { cloud.prefs.current().entitlement.premium } }
        assertEquals(1, verifyCalls())
        val body = backend.lastBody("/v1/billing/verify")
        assertTrue(body.contains("tok-1"))
        assertTrue(runBlocking { AccountRepository.hasFeature(cloud.prefs.current(), Features.AI_ASSIST, System.currentTimeMillis()) })
        assertEquals(R.string.premium_active, vm.ui.value.message?.id)
    }

    @Test fun pendingPurchaseDoesNotUnlockOrVerify() {
        signIn()
        val vm = PremiumViewModel(cloud, "karar_ver_premium")
        billing.updates.tryEmit(PurchaseUpdate.Purchases(listOf(PurchaseInfo("tok-p", listOf("karar_ver_premium"), PurchaseState.PENDING, false))))
        waitUntil { vm.ui.value.pending }
        assertEquals(0, verifyCalls())
        assertFalse(runBlocking { cloud.prefs.current().entitlement.premium })
    }

    @Test fun canceledAndErrorFlowsChangeNothing() {
        signIn()
        val vm = PremiumViewModel(cloud, "karar_ver_premium")
        billing.updates.tryEmit(PurchaseUpdate.Canceled)
        billing.updates.tryEmit(PurchaseUpdate.Error(6))
        waitUntil { vm.ui.value.message?.id == R.string.premium_purchase_error }
        assertEquals(0, verifyCalls())
        assertFalse(runBlocking { cloud.prefs.current().entitlement.premium })
    }

    @Test fun failedVerificationDoesNotGrantAndRestoreRetries() {
        signIn()
        backend.verifyStatus = 400
        val vm = PremiumViewModel(cloud, "karar_ver_premium")
        billing.updates.tryEmit(PurchaseUpdate.Purchases(listOf(PurchaseInfo("tok-2", listOf("karar_ver_premium"), PurchaseState.PURCHASED, false))))
        waitUntil { vm.ui.value.message?.id == R.string.premium_verify_failed }
        assertFalse(runBlocking { cloud.prefs.current().entitlement.premium })
        // Geri yükleme: Play'deki etkin satın alım yeniden doğrulanır.
        backend.verifyStatus = 200
        billing.active = Result.success(listOf(PurchaseInfo("tok-2", listOf("karar_ver_premium"), PurchaseState.PURCHASED, true)))
        vm.messageShown()
        vm.restore()
        waitUntil { runBlocking { cloud.prefs.current().entitlement.premium } }
        assertEquals(R.string.premium_restored, vm.ui.value.message?.id)
    }

    @Test fun purchaseLinkedToAnotherAccountIsReported() {
        signIn()
        backend.verifyStatus = 409
        val vm = PremiumViewModel(cloud, "karar_ver_premium")
        billing.updates.tryEmit(PurchaseUpdate.Purchases(listOf(PurchaseInfo("tok-3", listOf("karar_ver_premium"), PurchaseState.PURCHASED, false))))
        waitUntil { vm.ui.value.message?.id == R.string.premium_linked_other }
        assertFalse(runBlocking { cloud.prefs.current().entitlement.premium })
    }

    @Test fun restoreWithNothingActiveRefreshesServerEntitlement() {
        signIn()
        val vm = PremiumViewModel(cloud, "karar_ver_premium")
        vm.restore()
        waitUntil { vm.ui.value.message != null }
        assertEquals(R.string.premium_nothing_to_restore, vm.ui.value.message?.id)
        assertTrue(backend.paths().count { it == "GET /v1/me" } >= 2)
    }

    @Test fun playUnavailableShowsMessage() {
        billing.offerList = Result.failure(IllegalStateException("no play"))
        val vm = PremiumViewModel(cloud, "karar_ver_premium")
        waitUntil { vm.ui.value.offers == OffersUi.Unavailable }
    }

    @Test fun expiredEntitlementIsNotHonoured() {
        val now = 1_000L
        val st = CloudState(userId = "u1", entitlement = EntitlementDto(true, "active", "p", expiresAt = 500, features = listOf(Features.AI_ASSIST)))
        assertFalse(AccountRepository.hasFeature(st, Features.AI_ASSIST, now))
        assertTrue(AccountRepository.hasFeature(st, Features.AI_ASSIST, 400))
        // Oturum kapalıysa önbellekteki yetki kullanılmaz.
        assertFalse(AccountRepository.hasFeature(st.copy(userId = null), Features.AI_ASSIST, 400))
    }

    // ---------- AI ----------

    private fun premium() = runBlocking {
        signIn()
        cloud.account.verifyPurchase("karar_ver_premium", "tok")
    }

    @Test fun aiWithoutConsentSendsNothing() = runBlocking {
        premium()
        val c = AiAssistController(cloud, AiTask.OPTIONS, AiContext("Hafta sonu", listOf("Sinema"), notes = "özel not"))
        c.start()
        assertEquals(AiPhase.Blocked(AiBlock.CONSENT), c.phase.value)
        val before = backend.requests.size
        c.send()
        assertEquals(AiPhase.Blocked(AiBlock.CONSENT), c.phase.value)
        assertEquals(before, backend.requests.size)
        assertFalse(backend.paths().contains("POST /v1/ai/assist"))
    }

    @Test fun aiBlocksForGuestAndFreeUsersWithoutNetwork() = runBlocking {
        val c = AiAssistController(cloud, AiTask.OPTIONS, AiContext("X", emptyList()))
        c.start()
        assertEquals(AiPhase.Blocked(AiBlock.SIGN_IN), c.phase.value)
        signIn()
        cloud.account.setAiConsent(true, "2026-12")
        c.start()
        assertEquals(AiPhase.Blocked(AiBlock.PREMIUM), c.phase.value)
        c.send()
        assertFalse(backend.paths().contains("POST /v1/ai/assist"))
    }

    @Test fun aiNotConfiguredWhenNoBackend() = runBlocking {
        val offline = testCloud(inMemoryDb())
        val c = AiAssistController(offline, AiTask.SUMMARY, AiContext("X", emptyList()))
        c.start()
        assertEquals(AiPhase.Blocked(AiBlock.NOT_CONFIGURED), c.phase.value)
    }

    @Test fun aiSendsOnlyPreviewedFieldsAndNotesOnlyWhenChosen() = runBlocking {
        premium()
        cloud.account.setAiConsent(true, "2026-12")
        val c = AiAssistController(cloud, AiTask.PROS_CONS, AiContext("İş teklifi", listOf("Kabul", "Ret"), listOf("Maaş"), "Gizli not"))
        c.start()
        assertEquals(AiPhase.Preview, c.phase.value)
        c.send()
        val body1 = Json.parseToJsonElement(backend.lastBody("/v1/ai/assist")).jsonObject
        assertEquals("pros_cons", body1["task"]!!.jsonPrimitive.content)
        assertNull(body1["input"]!!.jsonObject["notes"])
        assertTrue(c.phase.value is AiPhase.Result)
        c.includeNotes = true
        c.send()
        val body2 = backend.lastBody("/v1/ai/assist")
        assertTrue(body2.contains("Gizli not"))
    }

    @Test fun aiHighRiskAndUncertaintyArePassedThrough() = runBlocking {
        premium()
        cloud.account.setAiConsent(true, "2026-12")
        backend.aiResponse = AiResponse("high_risk", "medical", emptyList(), "yüksek", "Bir uzmana danış.", "m")
        val c = AiAssistController(cloud, AiTask.OPTIONS, AiContext("İlaç dozunu artırayım mı?", emptyList()))
        c.send()
        val r = (c.phase.value as AiPhase.Result).response
        assertEquals("high_risk", r.status)
        assertEquals("medical", r.riskCategory)
        assertTrue(r.suggestions.isEmpty())
    }

    @Test fun aiServerErrorsAreShownNotThrown() = runBlocking {
        premium()
        cloud.account.setAiConsent(true, "2026-12")
        backend.failAll = 429
        val c = AiAssistController(cloud, AiTask.OPTIONS, AiContext("X", emptyList()))
        c.send()
        assertTrue(c.phase.value is AiPhase.Failed)
    }

    @Test fun aiRemoteKillSwitch() = runBlocking {
        premium()
        cloud.account.setAiConsent(true, "2026-12")
        cloud.prefs.setConfig(RemoteConfig(0, 3, "2026-12", RemoteConfig.Flags(cloudSync = true, ai = false, billing = true)))
        val c = AiAssistController(cloud, AiTask.OPTIONS, AiContext("X", emptyList()))
        c.start()
        assertEquals(AiPhase.Blocked(AiBlock.DISABLED_REMOTELY), c.phase.value)
    }

    @Test fun aiRequestIsTrimmedAndCapped() {
        val req = cloud.ai.buildRequest(AiTask.OPTIONS, "de", "  " + "x".repeat(500), List(30) { " o$it " } + "", emptyList(), "   ")
        assertEquals(200, req.input.title.length)
        assertEquals(20, req.input.options.size)
        assertEquals("o0", req.input.options.first())
        assertNull(req.input.notes)
        assertEquals("de", req.locale)
    }

    // ---------- Telemetri ----------

    @Test fun telemetryWithoutConsentSendsNothing() = runBlocking {
        cloud.telemetry.track("app_open")
        cloud.telemetry.flush()
        assertTrue(backend.requests.isEmpty())
    }

    @Test fun telemetrySendsOnlyAllowlistedAnonymousFields() = runBlocking {
        cloud.account.setAnalyticsConsent(true)
        cloud.telemetry.track("decision_saved", mapOf("type" to "COMPARE", "title" to "Gizli başlık"))
        cloud.telemetry.track("decision_saved", mapOf("type" to "Gizli başlık"))
        cloud.telemetry.track("custom_event", mapOf("x" to "y"))
        cloud.telemetry.flush()
        val body = backend.lastBody("/v1/telemetry/events")
        assertFalse(body.contains("Gizli"))
        assertFalse(body.contains("custom_event"))
        assertTrue(body.contains("\"COMPARE\""))
        assertEquals(null, backend.requests.single().getHeader("Authorization"))
    }

    @Test fun turningAnalyticsOffForgetsInstallId() = runBlocking {
        cloud.account.setAnalyticsConsent(true)
        val id1 = cloud.prefs.installId()
        cloud.account.setAnalyticsConsent(false)
        cloud.account.setAnalyticsConsent(true)
        assertTrue(id1 != cloud.prefs.installId())
    }

    @Test fun crashSummaryContainsNoMessageOrUserText() {
        val p = CrashReporter.summarize(IllegalStateException("Kullanıcının kararı: Ali'ye evlenme teklifi"))
        assertEquals("java.lang.IllegalStateException", p.errorType)
        assertEquals(64, p.stackHash.length)
        assertFalse(p.toString().contains("Ali"))
    }
}
