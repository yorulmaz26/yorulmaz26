package com.magiclumos.kararver.sync

import androidx.room.withTransaction
import com.magiclumos.kararver.cloud.ApiClient
import com.magiclumos.kararver.cloud.ApiException
import com.magiclumos.kararver.cloud.ChangesResponse
import com.magiclumos.kararver.cloud.CloudPrefs
import com.magiclumos.kararver.cloud.PushRequest
import com.magiclumos.kararver.cloud.PushResponse
import com.magiclumos.kararver.cloud.SyncChange
import com.magiclumos.kararver.cloud.SyncDoc
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.data.db.SyncCollections.DECISIONS
import com.magiclumos.kararver.data.db.SyncCollections.TEMPLATES
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import java.net.URLEncoder
import java.util.UUID

sealed interface SyncOutcome {
    /** [conflicts]: iki tarafta da değişen ve “ikisi de saklandı” ile çözülen kayıt sayısı. */
    data class Done(val pulled: Int, val pushed: Int, val conflicts: Int) : SyncOutcome
    data object Skipped : SyncOutcome
    data class Failed(val code: String) : SyncOutcome
}

/**
 * Onay tabanlı iki yönlü senkronizasyon. Kurallar (docs/api/API.md):
 *  1. Önce sunucudaki değişiklikler çekilir, sonra yerel “kirli” kayıtlar ve silmeler gönderilir.
 *  2. Sunucu iyimser eşzamanlılık uygular; çakışmada hiçbir şey üzerine yazılmaz.
 *  3. Çakışma çözümü SESSİZ VERİ KAYBI OLMADAN yapılır:
 *     - iki tarafta da düzenleme → sunucu sürümü kayda yazılır, yerel sürüm “(çakışma kopyası)” adıyla yeni kayıt olur;
 *     - bir tarafta silme, diğerinde düzenleme → düzenleme korunur (silme geri alınır).
 */
class SyncEngine(
    private val db: KararVerDatabase,
    private val api: ApiClient,
    private val prefs: CloudPrefs,
    private val conflictSuffix: () -> String,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private val mapper = SyncMapper(db)
    private val sync = db.syncDao()
    private val json get() = api.json
    private val mutex = Mutex()

    suspend fun syncNow(): SyncOutcome = mutex.withLock {
        val st = prefs.current()
        if (!st.signedIn || !st.cloudSyncConsent) return SyncOutcome.Skipped
        if (st.config?.flags?.cloudSync == false) return SyncOutcome.Skipped
        try {
            ensureSameAccount(st.userId!!)
            var conflicts = 0
            val pulled = pull { conflicts++ }
            val pushed = push { conflicts++ }
            prefs.setSyncResult(clock(), conflicts, null)
            SyncOutcome.Done(pulled, pushed, conflicts)
        } catch (e: ApiException) {
            prefs.setSyncResult(clock(), 0, e.code)
            SyncOutcome.Failed(e.code)
        }
    }

    /** Başka bir hesapla senkronize edilmiş meta veriler yeni hesapta geçersizdir: sıfırlanır (veriler korunur). */
    private suspend fun ensureSameAccount(userId: String) {
        if (prefs.syncUserId() != userId) {
            resetLocalSyncState()
            prefs.setSyncUserId(userId)
        }
    }

    /** Sunucu verisi silindiğinde (onay geri alındı / hesap silindi / hesap değişti): yerel kayıtlar korunur. */
    suspend fun resetLocalSyncState() = db.withTransaction {
        sync.resetDecisions()
        sync.resetTemplates()
        sync.clearTombstones()
        prefs.setCursor(null)
    }

    private suspend fun pull(onConflict: () -> Unit): Int {
        var count = 0
        var cursor = prefs.cursor()
        do {
            val q = cursor?.let { "&since=" + URLEncoder.encode(it, "UTF-8") }.orEmpty()
            val page = api.get("/v1/sync/changes?limit=200$q", ChangesResponse.serializer())
            page.changes.forEach { doc -> if (applyRemote(doc, onConflict)) count++ }
            cursor = page.cursor ?: cursor
            prefs.setCursor(cursor)
        } while (page.hasMore)
        return count
    }

    /** @return yerelde bir şey değiştiyse true */
    private suspend fun applyRemote(doc: SyncDoc, onConflict: () -> Unit): Boolean = when (doc.collection) {
        DECISIONS -> applyRemoteDecision(doc, onConflict)
        TEMPLATES -> applyRemoteTemplate(doc, onConflict)
        else -> false
    }

    private suspend fun applyRemoteDecision(doc: SyncDoc, onConflict: () -> Unit): Boolean {
        val local = sync.decisionByUuid(doc.id)
        val tomb = sync.tombstones().firstOrNull { it.collection == DECISIONS && it.uuid == doc.id }
        if (local != null && local.syncVersion >= doc.version) return false // kendi gönderdiğimiz ya da eski
        // Yerelde silinmiş ve silme kaydı bu sürümü zaten biliyor: belge yeni değil, silme gönderilecek.
        if (local == null && tomb != null && tomb.version >= doc.version && !doc.deleted) return false
        val localDirty = local != null && local.syncedAt != local.updatedAt
        when {
            doc.deleted -> {
                if (local == null) { tomb?.let { sync.deleteTombstone(DECISIONS, doc.id) }; return false }
                if (localDirty) {
                    // Uzakta silinmiş, yerelde düzenlenmiş → düzenleme korunur; bir sonraki gönderim kaydı geri getirir.
                    sync.markDecisionSynced(doc.id, doc.version, local.syncedAt)
                    onConflict()
                    return false
                }
                db.decisionDao().deleteDecision(local.id)
                return true
            }
            tomb != null -> {
                // Yerelde silinmiş, uzakta düzenlenmiş → düzenleme korunur.
                sync.deleteTombstone(DECISIONS, doc.id)
                mapper.applyDecision(doc.id, doc.version, decode(doc.payload!!, DecisionPayload.serializer()))
                onConflict()
                return true
            }
            localDirty -> {
                keepBothDecision(local!!.id, doc)
                onConflict()
                return true
            }
            else -> {
                mapper.applyDecision(doc.id, doc.version, decode(doc.payload!!, DecisionPayload.serializer()))
                return true
            }
        }
    }

    /** Yerel sürümü yeni kimlikli “(çakışma kopyası)” olarak saklar, asıl kaydı sunucu sürümüyle günceller. */
    private suspend fun keepBothDecision(localId: Long, server: SyncDoc) = db.withTransaction {
        val local = db.decisionDao().getDecision(localId)!!
        val localPayload = mapper.decisionPayload(local)
        val serverPayload = decode(server.payload!!, DecisionPayload.serializer())
        if (localPayload.copy(updatedAt = 0) == serverPayload.copy(updatedAt = 0)) {
            sync.markDecisionSynced(local.uuid, server.version, local.updatedAt)
            return@withTransaction
        }
        val copyUuid = UUID.randomUUID().toString()
        mapper.applyDecision(copyUuid, 0, localPayload.copy(title = "${localPayload.title} ${conflictSuffix()}"))
        sync.markDecisionSynced(copyUuid, 0, null) // kopya kirli: gönderilecek
        mapper.applyDecision(local.uuid, server.version, serverPayload)
    }

    private suspend fun applyRemoteTemplate(doc: SyncDoc, onConflict: () -> Unit): Boolean {
        val local = sync.templateByUuid(doc.id)
        val tomb = sync.tombstones().firstOrNull { it.collection == TEMPLATES && it.uuid == doc.id }
        if (local != null && local.syncVersion >= doc.version) return false
        if (local == null && tomb != null && tomb.version >= doc.version && !doc.deleted) return false
        val localDirty = local != null && local.syncedAt != local.updatedAt
        when {
            doc.deleted -> {
                if (local == null) { tomb?.let { sync.deleteTombstone(TEMPLATES, doc.id) }; return false }
                if (localDirty) { sync.markTemplateSynced(doc.id, doc.version, local.syncedAt); onConflict(); return false }
                db.templateDao().deleteTemplate(local.id)
                return true
            }
            tomb != null -> {
                sync.deleteTombstone(TEMPLATES, doc.id)
                mapper.applyTemplate(doc.id, doc.version, decode(doc.payload!!, TemplatePayload.serializer()))
                onConflict()
                return true
            }
            localDirty -> {
                db.withTransaction {
                    val lp = mapper.templatePayload(local!!)
                    val sp = decode(doc.payload!!, TemplatePayload.serializer())
                    if (lp.copy(updatedAt = 0) != sp.copy(updatedAt = 0)) {
                        val copyUuid = UUID.randomUUID().toString()
                        mapper.applyTemplate(copyUuid, 0, lp.copy(name = "${lp.name} ${conflictSuffix()}"))
                        sync.markTemplateSynced(copyUuid, 0, null)
                    }
                    mapper.applyTemplate(local.uuid, doc.version, sp)
                }
                onConflict()
                return true
            }
            else -> {
                mapper.applyTemplate(doc.id, doc.version, decode(doc.payload!!, TemplatePayload.serializer()))
                return true
            }
        }
    }

    private suspend fun push(onConflict: () -> Unit): Int {
        // Gönderilen anlık görüntü: (koleksiyon, uuid) → gönderildiği andaki updatedAt
        val sent = mutableMapOf<Pair<String, String>, Long?>()
        val changes = mutableListOf<SyncChange>()
        sync.dirtyDecisions().forEach { d ->
            changes += SyncChange(DECISIONS, d.uuid, d.syncVersion, false, encode(mapper.decisionPayload(d), DecisionPayload.serializer()))
            sent[DECISIONS to d.uuid] = d.updatedAt
        }
        sync.dirtyTemplates().forEach { t ->
            changes += SyncChange(TEMPLATES, t.uuid, t.syncVersion, false, encode(mapper.templatePayload(t), TemplatePayload.serializer()))
            sent[TEMPLATES to t.uuid] = t.updatedAt
        }
        sync.tombstones().forEach { t ->
            changes += SyncChange(t.collection, t.uuid, t.version, true, null)
            sent[t.collection to t.uuid] = null
        }
        var applied = 0
        for (batch in changes.chunked(BATCH)) {
            val res = api.post("/v1/sync/push", PushRequest(batch), PushRequest.serializer(), PushResponse.serializer())
            val byId = batch.associateBy { it.id }
            for (r in res.results) {
                val change = byId[r.id] ?: continue
                if (r.status == "applied") {
                    applied++
                    if (change.deleted) sync.deleteTombstone(change.collection, change.id)
                    else markSynced(change.collection, change.id, r.version ?: continue, sent[change.collection to change.id])
                } else if (r.status == "conflict" && r.server == null) {
                    // Sunucuda belge yok (silme kaydı 90 gün sonra temizlendi veya veri silindi):
                    // silme ise yapılacak bir şey kalmadı; düzenleme ise sürüm 0'dan yeniden gönderilecek (veri kaybı yok).
                    if (change.deleted) sync.deleteTombstone(change.collection, change.id)
                    else markSynced(change.collection, change.id, 0, null)
                    onConflict()
                } else if (r.status == "conflict" && r.server != null) {
                    // Bu arada başka cihaz değiştirmiş: çekme kurallarıyla çöz (yerel kayıt kirli olduğu için “ikisi de saklanır”).
                    if (applyRemote(r.server, onConflict).not() && change.deleted) sync.deleteTombstone(change.collection, change.id)
                }
            }
        }
        return applied
    }

    private suspend fun markSynced(collection: String, uuid: String, version: Long, sentUpdatedAt: Long?) {
        // Gönderim sırasında kullanıcı kaydı yeniden düzenlediyse syncedAt eski kalır → kayıt kirli kalır, sonra yeniden gönderilir.
        if (collection == DECISIONS) sync.markDecisionSynced(uuid, version, sentUpdatedAt)
        else sync.markTemplateSynced(uuid, version, sentUpdatedAt)
    }

    private fun <T> encode(v: T, s: kotlinx.serialization.KSerializer<T>): JsonObject = json.encodeToJsonElement(s, v).jsonObject
    private fun <T> decode(o: JsonObject, s: kotlinx.serialization.KSerializer<T>): T = json.decodeFromJsonElement(s, o)

    companion object { const val BATCH = 100 }
}
