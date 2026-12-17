package com.magiclumos.bugunneoldu.data.sync

import kotlinx.serialization.json.JsonObject
import java.io.File

/**
 * Bellek içi bulut: Firestore işlem (transaction) + Storage devam ettirilebilir yükleme davranışını taklit eder.
 * Hata enjeksiyonu ile çevrimdışı ve yarıda kesilen yükleme senaryoları sınanır.
 */
class FakeRemoteStore : RemoteStore {
    val docs = mutableMapOf<String, MutableMap<String, RemoteDoc>>()
    val files = mutableMapOf<String, ByteArray>()
    private var clock = 1_000L

    var offline = false
    /** Bu kadar başarılı put'tan sonra ağ kopar (çağrı yarıda). */
    var failPutAfter: Int? = null
    var putCalls = 0
    /** Bir sonraki yüklemede oturum açılır, ilk yarı gönderilir, sonra bağlantı kopar. */
    var interruptNextUpload = false
    val sessions = mutableMapOf<String, Int>() // oturum → gönderilen bayt
    val resumedSessions = mutableListOf<String>()
    var quotaBytes: Long = Long.MAX_VALUE

    private fun check() { if (offline) throw SyncNetworkException("offline") }

    override suspend fun get(type: String, id: String): RemoteDoc? { check(); return docs[type]?.get(id) }

    override suspend fun put(type: String, id: String, baseRev: Long, deleted: Boolean, data: JsonObject): PutResult {
        check()
        failPutAfter?.let { if (putCalls >= it) throw SyncNetworkException("dropped") }
        putCalls++
        val col = docs.getOrPut(type) { mutableMapOf() }
        val cur = col[id]
        if ((cur?.rev ?: 0) != baseRev) return PutResult.Conflict(cur ?: RemoteDoc(id, 0, true, JsonObject(emptyMap()), 0))
        val doc = RemoteDoc(id, baseRev + 1, deleted, data, ++clock)
        col[id] = doc
        return PutResult.Ok(doc.rev)
    }

    override suspend fun changesSince(type: String, after: SyncCursor, limit: Int): List<RemoteDoc> {
        check()
        return docs[type].orEmpty().values
            .filter { it.serverUpdatedAt > after.time || (it.serverUpdatedAt == after.time && it.id > after.id) }
            .sortedWith(compareBy({ it.serverUpdatedAt }, { it.id }))
            .take(limit)
    }

    override suspend fun uploadMedia(name: String, file: File, mime: String, resumeSession: String?, onSession: suspend (String) -> Unit) {
        check()
        if (files.containsKey(name)) return
        val bytes = file.readBytes()
        if (files.values.sumOf { it.size.toLong() } + bytes.size > quotaBytes) throw QuotaExceededException()
        val session = if (resumeSession != null && sessions.containsKey(resumeSession)) {
            resumedSessions += resumeSession
            resumeSession
        } else {
            "session-$name".also { sessions[it] = 0; onSession(it) }
        }
        if (interruptNextUpload) {
            interruptNextUpload = false
            sessions[session] = bytes.size / 2
            throw SyncNetworkException("connection reset")
        }
        sessions[session] = bytes.size
        files[name] = bytes
    }

    override suspend fun downloadMedia(name: String, target: File): Boolean {
        check()
        val bytes = files[name] ?: return false
        target.parentFile?.mkdirs()
        target.writeBytes(bytes)
        return true
    }

    fun live(type: String) = docs[type].orEmpty().values.filter { !it.deleted }
}
