package com.magiclumos.kararver.cloud

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.Json
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import java.io.IOException
import java.util.concurrent.TimeUnit

/** Sunucu veya ağ hatası. [code] API.md'deki hata kodlarıdır; ağ hatası için "network". */
class ApiException(val code: String, val status: Int, val retryAfterSeconds: Long? = null) :
    Exception("API error $status $code") {
    val isAuth get() = status == 401
    companion object { const val NETWORK = "network" }
}

/**
 * Karar Ver backend istemcisi. Erişim belirteci süresi dolmak üzereyse önce yenilenir; sunucu
 * token_expired derse bir kez yenilenip yeniden denenir. Yenileme reddedilirse oturum silinir.
 * İstek/yanıt gövdeleri loglanmaz.
 */
class ApiClient(
    baseUrl: String,
    private val sessions: SessionStore,
    private val versionCode: Int,
    private val clock: () -> Long = System::currentTimeMillis,
    private val http: OkHttpClient = defaultHttp(),
    /** Oturum sunucu tarafından sonlandırıldığında çağrılır. */
    var onSessionEnded: suspend () -> Unit = {},
) {
    private val base = baseUrl.trimEnd('/')
    private val refreshMutex = Mutex()
    val json = Json { ignoreUnknownKeys = true; explicitNulls = false; encodeDefaults = true }

    suspend fun <T> get(path: String, out: KSerializer<T>, auth: Boolean = true): T = call("GET", path, null, out, auth)

    suspend fun <B, T> post(path: String, body: B, inS: KSerializer<B>, out: KSerializer<T>?, auth: Boolean = true): T =
        call("POST", path, json.encodeToString(inS, body), out, auth)

    suspend fun <B, T> put(path: String, body: B, inS: KSerializer<B>, out: KSerializer<T>?): T =
        call("PUT", path, json.encodeToString(inS, body), out, true)

    suspend fun delete(path: String) { call<Unit>("DELETE", path, null, null, true) }

    @Suppress("UNCHECKED_CAST")
    private suspend fun <T> call(method: String, path: String, body: String?, out: KSerializer<T>?, auth: Boolean): T {
        var token = if (auth) validAccessToken() else null
        repeat(2) { attempt ->
            val res = execute(method, path, body, token)
            if (res.status == 401 && auth && attempt == 0 && res.code == "token_expired") {
                token = refresh(force = true)
                return@repeat
            }
            if (res.status in 200..299) {
                return if (out == null || res.body.isBlank()) Unit as T else json.decodeFromString(out, res.body)
            }
            if (res.status == 401 && auth) endSession()
            throw ApiException(res.code ?: "http_${res.status}", res.status, res.retryAfter)
        }
        throw ApiException("unauthorized", 401)
    }

    private data class Raw(val status: Int, val body: String, val code: String?, val retryAfter: Long?)

    private suspend fun execute(method: String, path: String, body: String?, token: String?): Raw = withContext(Dispatchers.IO) {
        val rb = body?.toRequestBody(JSON)
        val req = Request.Builder()
            .url(base + path)
            .method(method, rb ?: if (method == "POST" || method == "PUT") "{}".toRequestBody(JSON) else null)
            .header("X-App-Version", versionCode.toString())
            .header("X-Platform", "android")
            .apply { if (token != null) header("Authorization", "Bearer $token") }
            .build()
        try {
            http.newCall(req).execute().use { r ->
                val text = r.body?.string().orEmpty()
                val code = if (r.isSuccessful) null else runCatching { json.decodeFromString(ApiErrorBody.serializer(), text).error.code }.getOrNull()
                Raw(r.code, text, code, r.header("Retry-After")?.toLongOrNull())
            }
        } catch (e: IOException) {
            throw ApiException(ApiException.NETWORK, 0)
        }
    }

    private suspend fun validAccessToken(): String {
        val s = sessions.load() ?: throw ApiException("unauthorized", 401)
        return if (s.accessTokenExpiresAt - 60_000 > clock()) s.accessToken else refresh(force = false)
    }

    /** Eşzamanlı isteklerde tek bir yenileme yapılır (yenileme belirteci tek kullanımlıktır). */
    private suspend fun refresh(force: Boolean): String = refreshMutex.withLock {
        val s = sessions.load() ?: throw ApiException("unauthorized", 401)
        if (!force && s.accessTokenExpiresAt - 60_000 > clock()) return s.accessToken
        val res = execute("POST", "/v1/auth/refresh", json.encodeToString(RefreshRequest.serializer(), RefreshRequest(s.refreshToken)), null)
        if (res.status !in 200..299) {
            if (res.status == 401 || res.status == 403) endSession()
            throw ApiException(res.code ?: "http_${res.status}", res.status, res.retryAfter)
        }
        val dto = json.decodeFromString(SessionDto.serializer(), res.body)
        storeSession(dto)
        dto.accessToken
    }

    suspend fun storeSession(dto: SessionDto) = sessions.save(
        StoredSession(dto.user.id, dto.accessToken, dto.accessTokenExpiresAt, dto.refreshToken, dto.refreshTokenExpiresAt),
    )

    private suspend fun endSession() {
        sessions.clear()
        onSessionEnded()
    }

    companion object {
        private val JSON = "application/json; charset=utf-8".toMediaType()
        fun defaultHttp(): OkHttpClient = OkHttpClient.Builder()
            .connectTimeout(15, TimeUnit.SECONDS)
            .readTimeout(60, TimeUnit.SECONDS)
            .callTimeout(90, TimeUnit.SECONDS)
            .build()
    }
}
