package com.magiclumos.kararver.cloud

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import java.util.concurrent.CopyOnWriteArrayList

/**
 * docs/api/API.md sözleşmesini bellek içinde uygulayan sahte sunucu (istemci testleri için).
 * Gerçek backend'in kendi entegrasyon testleri backend/ altında PostgreSQL ile çalışır.
 */
class FakeBackend {
    val server = MockWebServer()
    private val json = Json { ignoreUnknownKeys = true; explicitNulls = false; encodeDefaults = true }

    data class Doc(val collection: String, val id: String, val version: Long, val deleted: Boolean, val updatedAt: Long, val payload: JsonObject?, val seq: Long)

    /** userId → (collection,id) → doc */
    val docs = mutableMapOf<String, MutableMap<Pair<String, String>, Doc>>()
    private var seq = 0L
    private var tokenN = 0
    /** accessToken → userId */
    val accessTokens = mutableMapOf<String, String>()
    /** refreshToken → userId (tek kullanımlık) */
    val refreshTokens = mutableMapOf<String, String>()
    val requests = CopyOnWriteArrayList<RecordedRequest>()
    /** İstek gövdeleri (RecordedRequest gövdesi bir kez okunabildiği için ayrıca saklanır): yol → gövde. */
    val bodies = CopyOnWriteArrayList<Pair<String, String>>()
    fun lastBody(path: String) = bodies.last { it.first == path }.second
    var consents = mutableMapOf<String, ConsentsDto>()
    var entitlement = EntitlementDto()
    var verifyStatus = 200
    var failAll: Int? = null
    /** Gerçek backend davranışı: baseVersion > 0 ama belge yoksa server = null döner. */
    var nullServerOnConflict = true
    var aiResponse = AiResponse("ok", null, listOf(AiSuggestion("Seçenek A", "option")), "orta", "Fikirdir.", "m")
    var accessTtl = 15 * 60_000L
    var clock: () -> Long = System::currentTimeMillis
    val deletedUsers = mutableSetOf<String>()

    init {
        server.dispatcher = object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse = synchronized(this@FakeBackend) {
                requests += request
                failAll?.let { return error(it, "unavailable") }
                handle(request)
            }
        }
        server.start()
    }

    val url: String get() = server.url("/").toString().trimEnd('/')

    fun paths() = requests.map { it.method + " " + it.path!!.substringBefore('?') }

    /** Test için doğrudan oturum üretir. */
    fun issueSession(userId: String): SessionDto {
        tokenN++
        val at = "at-$userId-$tokenN"; val rt = "rt-$userId-$tokenN"
        accessTokens[at] = userId; refreshTokens[rt] = userId
        return SessionDto(at, clock() + accessTtl, rt, clock() + 30L * 86_400_000, UserDto(userId, 0))
    }

    private fun error(status: Int, code: String) =
        MockResponse().setResponseCode(status).setBody("""{"error":{"code":"$code","message":"x"}}""")

    private fun ok(body: String) = MockResponse().setResponseCode(200).setHeader("Content-Type", "application/json").setBody(body)

    private fun handle(r: RecordedRequest): MockResponse {
        val path = r.path!!.substringBefore('?')
        val query = r.requestUrl!!
        val body = r.body.readUtf8()
        bodies += path to body
        when (path) {
            "/v1/config" -> return ok(json.encodeToString(RemoteConfig.serializer(), RemoteConfig(0, 3, "2026-12", RemoteConfig.Flags(true, true, true))))
            "/v1/auth/google" -> {
                val req = json.decodeFromString(GoogleSignInRequest.serializer(), body)
                if (!req.idToken.startsWith("valid:")) return error(401, "invalid_id_token")
                return ok(json.encodeToString(SessionDto.serializer(), issueSession(req.idToken.removePrefix("valid:"))))
            }
            "/v1/auth/refresh" -> {
                val req = json.decodeFromString(RefreshRequest.serializer(), body)
                val user = refreshTokens.remove(req.refreshToken) ?: return error(401, "invalid_refresh_token")
                return ok(json.encodeToString(SessionDto.serializer(), issueSession(user)))
            }
            "/v1/auth/logout" -> { refreshTokens.remove(json.decodeFromString(RefreshRequest.serializer(), body).refreshToken); return MockResponse().setResponseCode(204) }
            "/v1/telemetry/events", "/v1/telemetry/errors" -> return MockResponse().setResponseCode(202)
        }
        val auth = r.getHeader("Authorization")?.removePrefix("Bearer ") ?: return error(401, "unauthorized")
        if (auth.startsWith("expired")) return error(401, "token_expired")
        val user = accessTokens[auth] ?: return error(401, "unauthorized")
        if (user in deletedUsers) return error(401, "unauthorized")
        val c = consents.getOrPut(user) { ConsentsDto() }
        return when {
            path == "/v1/me" && r.method == "GET" -> ok(json.encodeToString(MeDto.serializer(), MeDto(user, 0, c, entitlement)))
            path == "/v1/me" && r.method == "DELETE" -> { docs.remove(user); deletedUsers += user; MockResponse().setResponseCode(204) }
            path == "/v1/me/export" -> ok("""{"user":{"id":"$user"},"documents":${docs[user]?.size ?: 0}}""")
            path == "/v1/me/consents" -> {
                val u = json.decodeFromString(ConsentsUpdate.serializer(), body)
                val n = ConsentsDto(u.cloudSync ?: c.cloudSync, u.ai ?: c.ai, clock())
                if (c.cloudSync && !n.cloudSync) docs.remove(user)
                consents[user] = n
                ok(json.encodeToString(ConsentsDto.serializer(), n))
            }
            path == "/v1/sync/changes" -> {
                if (!c.cloudSync) return error(403, "consent_required")
                val since = query.queryParameter("since")?.toLong() ?: 0
                val limit = query.queryParameter("limit")?.toInt() ?: 200
                val all = docs[user].orEmpty().values.filter { it.seq > since }.sortedBy { it.seq }
                val page = all.take(limit)
                val res = ChangesResponse(page.map { it.toSync() }, (page.lastOrNull()?.seq ?: since).toString(), all.size > page.size)
                ok(json.encodeToString(ChangesResponse.serializer(), res))
            }
            path == "/v1/sync/push" -> {
                if (!c.cloudSync) return error(403, "consent_required")
                val req = json.decodeFromString(PushRequest.serializer(), body)
                val mine = docs.getOrPut(user) { mutableMapOf() }
                val results = req.changes.map { ch ->
                    val key = ch.collection to ch.id
                    val cur = mine[key]
                    val curV = cur?.version ?: 0
                    if (ch.baseVersion != curV) PushResult(ch.id, "conflict", server = cur?.toSync())
                    else {
                        val d = Doc(ch.collection, ch.id, curV + 1, ch.deleted, clock(), if (ch.deleted) null else ch.payload, ++seq)
                        mine[key] = d
                        PushResult(ch.id, "applied", d.version, d.updatedAt)
                    }
                }
                ok(json.encodeToString(PushResponse.serializer(), PushResponse(results)))
            }
            path == "/v1/billing/verify" -> {
                if (verifyStatus != 200) return error(verifyStatus, if (verifyStatus == 409) "purchase_linked_to_other_account" else "verification_failed")
                entitlement = EntitlementDto(true, "active", "karar_ver_premium", clock() + 30L * 86_400_000, true,
                    listOf("unlimited_templates", "advanced_export", "extra_themes", "advanced_sync", "ai_assist"))
                ok(json.encodeToString(EntitlementDto.serializer(), entitlement))
            }
            path == "/v1/ai/assist" -> {
                if (!c.ai) return error(403, "consent_required")
                ok(json.encodeToString(AiResponse.serializer(), aiResponse))
            }
            else -> error(404, "not_found")
        }
    }

    private fun Doc.toSync() = SyncDoc(collection, id, version, deleted, updatedAt, payload)

    fun shutdown() = server.shutdown()
}
