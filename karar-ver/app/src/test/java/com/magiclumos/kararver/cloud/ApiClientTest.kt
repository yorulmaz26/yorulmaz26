package com.magiclumos.kararver.cloud

import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.runBlocking
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

/** Oturum yenileme, belirteç süresi, oturum sonlandırma ve hata eşleme. */
class ApiClientTest {
    private val backend = FakeBackend()
    @After fun tearDown() = backend.shutdown()

    private fun client(sessions: SessionStore, onEnd: () -> Unit = {}) =
        ApiClient(backend.url, sessions, 3, backend.clock).also { it.onSessionEnded = { onEnd() } }

    private fun stored(dto: SessionDto) = StoredSession(dto.user.id, dto.accessToken, dto.accessTokenExpiresAt, dto.refreshToken, dto.refreshTokenExpiresAt)

    @Test fun expiredAccessTokenIsRefreshedBeforeCallAndRotated() = runBlocking {
        val s = backend.issueSession("u1")
        val store = InMemorySessionStore(stored(s).copy(accessTokenExpiresAt = 0))
        val me = client(store).get("/v1/me", MeDto.serializer())
        assertEquals("u1", me.id)
        assertEquals(listOf("POST /v1/auth/refresh", "GET /v1/me"), backend.paths())
        assertTrue(store.session!!.refreshToken != s.refreshToken) // döndürüldü
        assertTrue(s.refreshToken !in backend.refreshTokens) // eskisi tek kullanımlık
    }

    @Test fun tokenExpiredResponseTriggersOneRefreshAndRetry() = runBlocking {
        val s = backend.issueSession("u1")
        val store = InMemorySessionStore(stored(s).copy(accessToken = "expired-x"))
        val me = client(store).get("/v1/me", MeDto.serializer())
        assertEquals("u1", me.id)
        assertEquals(listOf("GET /v1/me", "POST /v1/auth/refresh", "GET /v1/me"), backend.paths())
    }

    @Test fun rejectedRefreshEndsSession() = runBlocking {
        var ended = false
        val store = InMemorySessionStore(StoredSession("u1", "a", 0, "unknown-refresh", Long.MAX_VALUE))
        try {
            client(store) { ended = true }.get("/v1/me", MeDto.serializer())
            fail()
        } catch (e: ApiException) {
            assertEquals("invalid_refresh_token", e.code)
        }
        assertNull(store.session)
        assertTrue(ended)
    }

    @Test fun concurrentCallsShareOneRefresh() = runBlocking {
        val s = backend.issueSession("u1")
        val store = InMemorySessionStore(stored(s).copy(accessTokenExpiresAt = 0))
        val c = client(store)
        (1..5).map { async { c.get("/v1/me", MeDto.serializer()) } }.awaitAll()
        assertEquals(1, backend.paths().count { it == "POST /v1/auth/refresh" })
    }

    @Test fun headersAndErrorMapping() = runBlocking {
        val server = MockWebServer()
        server.enqueue(MockResponse().setResponseCode(429).setHeader("Retry-After", "30").setBody("""{"error":{"code":"rate_limited","message":"m"}}"""))
        server.enqueue(MockResponse().setResponseCode(426).setBody("""{"error":{"code":"upgrade_required","message":"m"}}"""))
        server.start()
        val c = ApiClient(server.url("/").toString(), InMemorySessionStore(), 3)
        val e = runCatching { c.get("/v1/config", RemoteConfig.serializer(), auth = false) }.exceptionOrNull() as ApiException
        assertEquals("rate_limited", e.code); assertEquals(30L, e.retryAfterSeconds)
        val e2 = runCatching { c.get("/v1/config", RemoteConfig.serializer(), auth = false) }.exceptionOrNull() as ApiException
        assertEquals("upgrade_required", e2.code)
        val req = server.takeRequest()
        assertEquals("3", req.getHeader("X-App-Version"))
        assertEquals("android", req.getHeader("X-Platform"))
        assertNull(req.getHeader("Authorization"))
        server.shutdown()
    }

    @Test fun noSessionMeansNoRequest() = runBlocking {
        val e = runCatching { client(InMemorySessionStore()).get("/v1/me", MeDto.serializer()) }.exceptionOrNull() as ApiException
        assertEquals(401, e.status)
        assertTrue(backend.requests.isEmpty())
    }
}
