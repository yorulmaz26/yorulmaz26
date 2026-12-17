package com.magiclumos.bugunneoldu.data.ai

import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.cloud.CloudException
import com.magiclumos.bugunneoldu.data.cloud.CloudPrefs
import com.magiclumos.bugunneoldu.data.cloud.CloudSyncManager
import com.magiclumos.bugunneoldu.data.cloud.Entitlement
import com.magiclumos.bugunneoldu.data.cloud.FakeCloudServices
import com.magiclumos.bugunneoldu.data.cloud.FakeSyncScheduler
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.ui.ai.EditorAiViewModel
import java.time.LocalDate
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonArray
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class AiAssistantTest {
    private lateinit var env: TestEnv
    private lateinit var cloud: FakeCloudServices
    private lateinit var prefs: CloudPrefs
    private lateinit var sync: CloudSyncManager
    private lateinit var ai: AiAssistant
    private val day = LocalDate.of(2026, 3, 10)
    private val premium = Entitlement(true, "ACTIVE", Long.MAX_VALUE, true, 50L shl 30)

    @Before fun setUp() = runBlocking {
        env = TestEnv()
        cloud = FakeCloudServices()
        prefs = CloudPrefs(env.context)
        prefs.clear()
        sync = CloudSyncManager(cloud, env.db, env.media, prefs, env.appClock, FakeSyncScheduler())
        ai = AiAssistant(cloud, sync, prefs, env.dao, env.appClock)
        cloud.auth.user.value = cloud.signInUser
        cloud.serverEntitlement = premium
    }

    @After fun tearDown() = env.close()

    private fun entry(id: String, title: String, text: String, date: LocalDate = day, mood: String? = "happy") =
        AiEntryInput(id, date, title, text, mood)

    private suspend fun expectKind(kind: AiException.Kind, block: suspend () -> Unit) {
        try { block(); fail("$kind bekleniyordu") } catch (e: AiException) { assertEquals(kind, e.kind) }
    }

    /** Sunucu: her kayıt için bir öğe, kaynak olarak o kayıt + uydurma bir kimlik. */
    private fun echoServer(remaining: Int = 59): (JsonObject) -> JsonObject = { req ->
        val ids = (req["entries"] as JsonArray).map { it.jsonObject["id"]!!.jsonPrimitive.content }
        buildJsonObject {
            put("items", buildJsonArray {
                ids.forEach { id -> add(buildJsonObject { put("text", "Özet $id"); put("sourceIds", buildJsonArray { add(kotlinx.serialization.json.JsonPrimitive(id)); add(kotlinx.serialization.json.JsonPrimitive("uydurma")) }) }) }
                add(buildJsonObject { put("text", "Kaynaksız iddia"); put("sourceIds", buildJsonArray {}) })
            })
            put("remaining", remaining)
            put("label", "AI_GENERATED")
        }
    }

    // ---- İstek hazırlama (saf) ----

    @Test fun prepare_sendsOnlyConsentedFields() {
        val p = AiAssistant.prepare(AiTask.SUMMARY, listOf(entry("a", "Başlık", "Gizli metin")), setOf(AiDataType.TITLE), null, "tr-TR")
        val e = (p.json["entries"] as JsonArray).single().jsonObject
        assertEquals("Başlık", e["title"]!!.jsonPrimitive.content)
        assertEquals("", e["text"]!!.jsonPrimitive.content)
        assertNull("ruh hâli onaysız gönderilmez", e["mood"])
        assertFalse(p.json.toString().contains("Gizli metin"))
        assertEquals(AiAssistant.CONSENT_VERSION, p.json["consentVersion"]!!.jsonPrimitive.content.toInt())
        assertNull("arama dışı görevde sorgu yok", p.json["query"])
    }

    @Test fun prepare_moodOnlyWithConsent() {
        val p = AiAssistant.prepare(AiTask.SUMMARY, listOf(entry("a", "", "Metin")), setOf(AiDataType.TEXT, AiDataType.MOOD), null, "tr")
        assertEquals("happy", (p.json["entries"] as JsonArray).single().jsonObject["mood"]!!.jsonPrimitive.content)
    }

    @Test fun prepare_noUsableData_throwsBeforeNetwork() {
        try {
            AiAssistant.prepare(AiTask.SUMMARY, listOf(entry("a", "", "Sadece metin")), setOf(AiDataType.TITLE), null, "tr")
            fail()
        } catch (e: AiException) { assertEquals(AiException.Kind.NO_DATA, e.kind) }
    }

    @Test fun prepare_respectsLimits_keepsNewest() {
        val many = (0 until 250).map { entry("e$it", "", "x".repeat(1000), day.plusDays(it.toLong())) }
        val p = AiAssistant.prepare(AiTask.YEAR_SUMMARY, many, setOf(AiDataType.TEXT), null, "tr")
        assertTrue(p.truncated)
        assertEquals(AiAssistant.MAX_ENTRIES, p.entries.size)
        assertEquals("e249", p.entries.last().id)
        assertEquals("e50", p.entries.first().id)
        assertTrue(p.entries.sumOf { it.title.length + it.text.length } <= AiAssistant.MAX_CHARS)
    }

    @Test fun prepare_longTexts_areShortenedWithinBudget() {
        val big = (0 until 3).map { entry("b$it", "T", "y".repeat(100_000)) }
        val p = AiAssistant.prepare(AiTask.SUMMARY, big, setOf(AiDataType.TITLE, AiDataType.TEXT), null, "tr")
        assertTrue(p.truncated)
        assertEquals(3, p.entries.size)
        assertTrue(p.entries.sumOf { it.title.length + it.text.length } <= AiAssistant.MAX_CHARS)
    }

    @Test fun parse_dropsUngroundedItemsAndUnknownIds() {
        val p = AiAssistant.prepare(AiTask.SUMMARY, listOf(entry("a", "Deniz", "Metin")), setOf(AiDataType.TITLE, AiDataType.TEXT), null, "tr")
        val r = AiAssistant.parseResponse(AiTask.SUMMARY, echoServer()(p.json), p)
        assertEquals(1, r.items.size)
        assertEquals(listOf("a"), r.items.single().sources.map { it.id })
        assertEquals("Deniz", r.items.single().sources.single().title)
        assertEquals(59, r.remaining)
    }

    // ---- Uçtan uca (sahte sunucu) ----

    @Test fun summary_withoutConsent_neverCallsServer() = runBlocking {
        cloud.aiHandler = echoServer()
        expectKind(AiException.Kind.NEED_CONSENT) { ai.summarize(day, day) }
        assertTrue(cloud.aiRequests.isEmpty())
    }

    @Test fun summary_notConfigured() = runBlocking {
        cloud.configured = false
        expectKind(AiException.Kind.NOT_CONFIGURED) { ai.summarize(day, day) }
    }

    @Test fun summary_notPremium_neverCallsServer() = runBlocking {
        ai.grantConsent(setOf(AiDataType.TEXT))
        env.repo.createEntry(EntryDraft(content = "Bir gün", entryDate = day), isDraft = false)
        cloud.serverEntitlement = Entitlement.FREE
        expectKind(AiException.Kind.NEED_PREMIUM) { ai.summarize(day, day) }
        assertTrue(cloud.aiRequests.isEmpty())
    }

    @Test fun summary_emptyPeriod_noGeneration() = runBlocking {
        ai.grantConsent(setOf(AiDataType.TEXT))
        cloud.aiHandler = echoServer()
        expectKind(AiException.Kind.NO_DATA) { ai.summarize(day, day) }
        assertTrue(cloud.aiRequests.isEmpty())
    }

    @Test fun summary_excludesDraftsAndOtherDays_linksBackToSources_andCaches() = runBlocking {
        ai.grantConsent(setOf(AiDataType.TITLE, AiDataType.TEXT))
        val id = env.repo.createEntry(EntryDraft(title = "Deniz", content = "Yürüyüş", entryDate = day, mood = Mood.HAPPY), isDraft = false)
        env.repo.createEntry(EntryDraft(title = "Taslak", content = "yarım", entryDate = day), isDraft = true)
        env.repo.createEntry(EntryDraft(title = "Eski", content = "dışarıda", entryDate = day.minusDays(30)), isDraft = false)
        cloud.aiHandler = echoServer()

        val r = ai.summarize(day.minusDays(6), day)
        assertEquals(1, cloud.aiRequests.size)
        val sent = cloud.aiRequests.single().toString()
        assertFalse(sent.contains("Taslak")); assertFalse(sent.contains("Eski"))
        assertFalse("ruh hâli onaysız", sent.contains("happy"))
        assertEquals(listOf(id), r.items.single().sources.map { it.id })
        assertFalse(r.fromCache)

        val again = ai.summarize(day.minusDays(6), day)
        assertTrue(again.fromCache)
        assertEquals("aynı istek kotadan tekrar düşmez", 1, cloud.aiRequests.size)
    }

    @Test fun search_requiresQuery_andMapsServerErrors() = runBlocking {
        ai.grantConsent(setOf(AiDataType.TEXT))
        env.repo.createEntry(EntryDraft(content = "Denize gittik", entryDate = day), isDraft = false)
        expectKind(AiException.Kind.NO_DATA) { ai.search("   ") }

        cloud.aiHandler = { throw CloudException(CloudException.Kind.QUOTA) }
        expectKind(AiException.Kind.QUOTA) { ai.search("deniz") }
        cloud.aiHandler = { throw CloudException(CloudException.Kind.REFUSED) }
        expectKind(AiException.Kind.REFUSED) { ai.search("deniz 2") }
        cloud.aiHandler = { throw CloudException(CloudException.Kind.UNAVAILABLE) }
        expectKind(AiException.Kind.UNAVAILABLE) { ai.search("deniz 3") }
        // AI çalışmasa da veri yerinde.
        assertEquals(1, env.dao.entryCount())
    }

    @Test fun revokeConsent_blocksFurtherRequests() = runBlocking {
        ai.grantConsent(setOf(AiDataType.TEXT))
        ai.revokeConsent()
        env.repo.createEntry(EntryDraft(content = "x", entryDate = day), isDraft = false)
        expectKind(AiException.Kind.NEED_CONSENT) { ai.summarize(day, day) }
        assertTrue(cloud.aiRequests.isEmpty())
    }

    // ---- Editör yardımcıları ----

    @Test fun editorHelpers_applyOnlyWhatUserPicks() {
        assertEquals("Bugün güzeldi.", EditorAiViewModel.applySpelling("Bugün güzeldı.", "güzeldı → güzeldi"))
        assertNull("metinde yoksa uygulanmaz", EditorAiViewModel.applySpelling("Merhaba", "yok → var"))
        assertEquals("Deniz günü", EditorAiViewModel.titleOf("Deniz günü #yaz #tatil"))
        assertNull(EditorAiViewModel.titleOf("#yaz"))
    }
}
