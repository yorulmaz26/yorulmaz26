package com.magiclumos.bugunneoldu.data.ai

import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.cloud.CloudException
import com.magiclumos.bugunneoldu.data.cloud.CloudPrefs
import com.magiclumos.bugunneoldu.data.cloud.CloudServices
import com.magiclumos.bugunneoldu.data.cloud.CloudSyncManager
import com.magiclumos.bugunneoldu.data.db.JournalDao
import java.security.MessageDigest
import java.time.LocalDate
import java.util.Locale
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonArray
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.intOrNull
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put

enum class AiTask { SUMMARY, YEAR_SUMMARY, SEARCH, TITLES, SPELLING }

/** AI'a gönderilebilecek veri türleri; her biri için AYRI onay alınır. Medya hiçbir koşulda gönderilmez. */
enum class AiDataType { TITLE, TEXT, MOOD }

data class AiConsent(val version: Int, val types: Set<AiDataType>) {
    val granted: Boolean get() = version == AiAssistant.CONSENT_VERSION && (AiDataType.TITLE in types || AiDataType.TEXT in types)
}

/** AI'a gönderilecek tek kayıt (onaylanmamış alanlar boş bırakılır). */
data class AiEntryInput(val id: String, val date: LocalDate, val title: String, val text: String, val mood: String?)

data class AiSource(val id: String, val date: LocalDate, val title: String)
data class AiItem(val text: String, val sources: List<AiSource>)

/** AI yanıtı. Her zaman "AI tarafından oluşturuldu" etiketiyle gösterilir ve OTOMATİK KAYDEDİLMEZ. */
data class AiResult(
    val task: AiTask,
    val items: List<AiItem>,
    val remaining: Int?,
    val usedEntries: Int,
    /** Sınırlar nedeniyle bazı kayıtlar ya da metinler kısaltıldıysa true. */
    val truncated: Boolean,
    val fromCache: Boolean,
)

class AiException(val kind: Kind) : Exception(kind.name) {
    enum class Kind { NOT_CONFIGURED, NEED_SIGN_IN, NEED_PREMIUM, NEED_CONSENT, NO_DATA, QUOTA, TIMEOUT, NETWORK, REFUSED, UNAVAILABLE }
}

/** Sunucuya gidecek istek ve neyin kullanıldığı. */
data class PreparedRequest(val json: JsonObject, val entries: List<AiEntryInput>, val truncated: Boolean)

/**
 * Onaylı AI özellikleri. İlkeler:
 * - Her veri türü ayrı onaylıdır; istekte yalnızca onaylı alanlar bulunur.
 * - Veri yoksa istek gönderilmez (model "boşluktan" üretmez).
 * - Yanıt yalnızca gönderilen kayıtlara dayanır; kaynak gösteremeyen öğe atılır, her öğe kaynağa geri bağlanır.
 * - Tanı/klinik yorum yapılmaz (sunucu sistem istemi). Kota sunucudadır; aynı istek için oturum içi önbellek kullanılır.
 * - AI çalışmazsa uygulamanın geri kalanı etkilenmez; tüm hatalar [AiException] olarak döner.
 */
@Singleton
class AiAssistant @Inject constructor(
    private val services: CloudServices,
    private val cloud: CloudSyncManager,
    private val prefs: CloudPrefs,
    private val dao: JournalDao,
    private val clock: AppClock,
) {
    private val cache = object : LinkedHashMap<String, AiResult>(16, 0.75f, true) {
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<String, AiResult>?) = size > CACHE_SIZE
    }

    val consent: Flow<AiConsent> = prefs.state.map { p ->
        AiConsent(p.aiConsentVersion, p.aiDataTypes.mapNotNull { runCatching { AiDataType.valueOf(it) }.getOrNull() }.toSet())
    }

    suspend fun grantConsent(types: Set<AiDataType>) {
        require(AiDataType.TITLE in types || AiDataType.TEXT in types)
        prefs.setAiConsent(CONSENT_VERSION, types.map { it.name }.toSet())
    }

    suspend fun revokeConsent() {
        prefs.revokeAiConsent()
        synchronized(cache) { cache.clear() }
    }

    suspend fun summarize(from: LocalDate, to: LocalDate) = run(AiTask.SUMMARY, entriesBetween(from, to))

    suspend fun yearSummary(year: Int) =
        run(AiTask.YEAR_SUMMARY, entriesBetween(LocalDate.of(year, 1, 1), LocalDate.of(year, 12, 31)))

    suspend fun search(query: String, from: LocalDate? = null, to: LocalDate? = null) =
        run(AiTask.SEARCH, entriesBetween(from ?: SEARCH_START, to ?: clock.today()), query.trim().take(MAX_QUERY))

    /** Editördeki (henüz kaydedilmemiş olabilir) tek kayıt için başlık/etiket önerisi. */
    suspend fun suggestTitles(entry: AiEntryInput) = run(AiTask.TITLES, listOf(entry))

    /** Yazım ve dil bilgisi önerileri: "yanlış → doğru" biçiminde; uygulamak kullanıcıya kalır. */
    suspend fun spelling(entry: AiEntryInput) = run(AiTask.SPELLING, listOf(entry.copy(title = "")))

    private suspend fun entriesBetween(from: LocalDate, to: LocalDate): List<AiEntryInput> =
        dao.entriesBetween(from, to, favoritesOnly = false).map {
            AiEntryInput(it.entry.id, it.entry.entryDate, it.entry.title, it.entry.content, it.entry.mood)
        }

    private suspend fun run(task: AiTask, entries: List<AiEntryInput>, query: String? = null): AiResult {
        if (!services.configured) throw AiException(AiException.Kind.NOT_CONFIGURED)
        val c = prefs.current()
        val types = c.aiDataTypes.mapNotNull { runCatching { AiDataType.valueOf(it) }.getOrNull() }.toSet()
        if (!AiConsent(c.aiConsentVersion, types).granted) throw AiException(AiException.Kind.NEED_CONSENT)
        val user = services.auth.user.value ?: throw AiException(AiException.Kind.NEED_SIGN_IN)
        if (task == AiTask.SEARCH && query.isNullOrBlank()) throw AiException(AiException.Kind.NO_DATA)

        val prepared = prepare(task, entries, types, query, Locale.getDefault().toLanguageTag())
        if (!cloud.entitlement.value.premium) {
            cloud.refreshAccount()
            if (!cloud.entitlement.value.premium) throw AiException(AiException.Kind.NEED_PREMIUM)
        }

        val key = cacheKey(user.uid, prepared.json)
        synchronized(cache) { cache[key] }?.let { return it.copy(fromCache = true) }

        val response = try {
            withTimeout(CLIENT_TIMEOUT_MS) { services.backend.aiGenerate(prepared.json) }
        } catch (e: TimeoutCancellationException) {
            throw AiException(AiException.Kind.TIMEOUT)
        } catch (e: CloudException) {
            throw AiException(
                when (e.kind) {
                    CloudException.Kind.PERMISSION -> AiException.Kind.NEED_PREMIUM
                    CloudException.Kind.QUOTA -> AiException.Kind.QUOTA
                    CloudException.Kind.TIMEOUT -> AiException.Kind.TIMEOUT
                    CloudException.Kind.NETWORK -> AiException.Kind.NETWORK
                    CloudException.Kind.REFUSED -> AiException.Kind.REFUSED
                    CloudException.Kind.NO_DATA -> AiException.Kind.NO_DATA
                    CloudException.Kind.NOT_CONFIGURED -> AiException.Kind.NOT_CONFIGURED
                    else -> AiException.Kind.UNAVAILABLE
                },
            )
        }
        val result = parseResponse(task, response, prepared)
        synchronized(cache) { cache[key] = result }
        return result
    }

    companion object {
        /** Arka uçtaki AI_CONSENT_VERSION ile aynı; metin değişirse artırılır ve onay yeniden istenir. */
        const val CONSENT_VERSION = 1
        const val MAX_ENTRIES = 200
        /** Sunucu sınırı 120 000; başlık/kimlik payı için biraz altı. */
        const val MAX_CHARS = 110_000
        const val MAX_QUERY = 500
        const val CLIENT_TIMEOUT_MS = 75_000L
        private const val CACHE_SIZE = 20
        private val SEARCH_START: LocalDate = LocalDate.of(1970, 1, 1)

        /**
         * İsteği hazırlar: onaylanmamış alanları boşaltır, boş kalan kayıtları atar, sınırlara göre kısaltır.
         * Kullanılabilir veri yoksa [AiException.Kind.NO_DATA] fırlatır ve hiçbir şey gönderilmez.
         */
        fun prepare(task: AiTask, entries: List<AiEntryInput>, types: Set<AiDataType>, query: String?, locale: String): PreparedRequest {
            val filtered = entries.map {
                it.copy(
                    title = if (AiDataType.TITLE in types) it.title.trim().take(500) else "",
                    text = if (AiDataType.TEXT in types) it.text.trim() else "",
                    mood = if (AiDataType.MOOD in types) it.mood else null,
                )
            }.filter { it.title.isNotEmpty() || it.text.isNotEmpty() }
            if (filtered.isEmpty()) throw AiException(AiException.Kind.NO_DATA)

            // En yeni kayıtlar tutulur (kronolojik sıra korunur).
            var truncated = filtered.size > MAX_ENTRIES
            val kept = filtered.sortedWith(compareBy({ it.date }, { it.id })).takeLast(MAX_ENTRIES)
            val total = kept.sumOf { it.title.length + it.text.length }
            val fitted = if (total <= MAX_CHARS) kept else {
                truncated = true
                val perEntry = MAX_CHARS / kept.size
                kept.map { it.copy(text = it.text.take((perEntry - it.title.length).coerceAtLeast(0))) }
                    .filter { it.title.isNotEmpty() || it.text.isNotEmpty() }
            }

            val json = buildJsonObject {
                put("task", task.name)
                put("consentVersion", CONSENT_VERSION)
                if (task == AiTask.SEARCH && query != null) put("query", query)
                put("locale", locale.take(10))
                put(
                    "entries",
                    buildJsonArray {
                        fitted.forEach { e ->
                            add(
                                buildJsonObject {
                                    put("id", e.id)
                                    put("date", e.date.toString())
                                    put("title", e.title)
                                    put("text", e.text)
                                    e.mood?.let { put("mood", it) }
                                },
                            )
                        }
                    },
                )
            }
            return PreparedRequest(json, fitted, truncated)
        }

        /** Yanıtı çözer; yalnızca bu istekte gönderilmiş kayıtlara bağlanan öğeleri tutar. */
        fun parseResponse(task: AiTask, json: JsonObject, prepared: PreparedRequest): AiResult {
            val byId = prepared.entries.associateBy { it.id }
            val items = (json["items"] as? JsonArray).orEmpty().mapNotNull { el ->
                val o = el as? JsonObject ?: return@mapNotNull null
                val text = o["text"]?.jsonPrimitive?.contentOrNull?.trim().orEmpty()
                val sources = (o["sourceIds"] as? JsonArray).orEmpty()
                    .mapNotNull { (it as? JsonPrimitive)?.contentOrNull }
                    .distinct()
                    .mapNotNull { id -> byId[id]?.let { AiSource(it.id, it.date, it.title) } }
                if (text.isEmpty() || sources.isEmpty()) null else AiItem(text, sources)
            }
            return AiResult(
                task = task,
                items = items,
                remaining = (json["remaining"] as? JsonPrimitive)?.intOrNull,
                usedEntries = prepared.entries.size,
                truncated = prepared.truncated,
                fromCache = false,
            )
        }

        private fun cacheKey(uid: String, json: JsonObject): String =
            MessageDigest.getInstance("SHA-256").digest("$uid|$json".toByteArray()).joinToString("") { "%02x".format(it) }
    }
}
