package com.magiclumos.bugunneoldu.data.sync

import androidx.room.withTransaction
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.MediaUploadEntity
import com.magiclumos.bugunneoldu.data.db.SyncConflictEntity
import com.magiclumos.bugunneoldu.data.db.SyncMetaEntity
import com.magiclumos.bugunneoldu.data.db.SyncOutboxEntity
import com.magiclumos.bugunneoldu.data.db.SyncStateEntity
import com.magiclumos.bugunneoldu.data.db.SyncTriggers
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.put
import java.io.File
import kotlin.coroutines.coroutineContext

data class SyncReport(
    val pushed: Int,
    val pulled: Int,
    val conflicts: Int,
    val mediaUploaded: Int,
    val mediaDownloaded: Int,
)

enum class ConflictChoice { KEEP_MINE, KEEP_THEIRS, KEEP_BOTH }

/**
 * Senkron motoru (docs/stage3/ARCHITECTURE.md § 5).
 *  1. Gönder: giden kutusundaki her varlık için önce medya, sonra belge (rev denetimli). Uzak sürüm değişmişse
 *     ve içerik farklıysa çakışma kaydedilir; hiçbir taraf sessizce ezilmez.
 *  2. Çek: her tür için imleçten sonraki değişiklikler; bekleyen yerel değişiklikle çakışırsa yine çakışma.
 *  3. Eksik medya: yerelde başvurulan ama olmayan dosyalar indirilir (kesilen indirmeler kendiliğinden tamamlanır).
 * Ağ hatasında durur; giden kutusu ve imleçler yalnızca başarıyla biten adımlardan sonra ilerler → güvenle yeniden denenir.
 */
class SyncEngine(
    private val db: AppDatabase,
    private val media: MediaFileStore,
    private val remote: RemoteStore,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private val dao = db.syncDao()
    private val mapper = SyncMapper(dao)
    private val mutex = Mutex()
    private val json = Json

    /** Uygulama sırası: bağlantıların iki ucu ve kategoriler önce gelir. */
    private val pullOrder = listOf(SyncTriggers.CATEGORY, SyncTriggers.ENTRY, SyncTriggers.CAPSULE, SyncTriggers.EVENT, SyncTriggers.LINK)

    /** Bulut ilk açıldığında (veya yeni hesapta) bütün yerel kayıtları sıraya alır. */
    suspend fun enqueueAll() {
        val now = clock()
        val rows = dao.allCategoryIds().map { SyncOutboxEntity(SyncTriggers.CATEGORY, it, now) } +
            dao.allEntryIds().map { SyncOutboxEntity(SyncTriggers.ENTRY, it, now) } +
            dao.allCapsuleIds().map { SyncOutboxEntity(SyncTriggers.CAPSULE, it, now) } +
            dao.allEventIds().map { SyncOutboxEntity(SyncTriggers.EVENT, it, now) } +
            dao.allLinkIds().map { SyncOutboxEntity(SyncTriggers.LINK, it, now) }
        dao.enqueueAll(rows)
    }

    /** Hesaptan çıkış / hesap silme / yerel sıfırlama: senkron durumu temizlenir, yerel kayıtlar korunur. */
    suspend fun reset() = mutex.withLock {
        db.withTransaction {
            dao.clearOutbox(); dao.clearState(); dao.clearConflicts(); dao.clearUploads(); dao.clearMeta()
        }
    }

    suspend fun sync(): SyncReport = mutex.withLock {
        try {
            val push = push()
            val pulled = pull()
            val downloaded = downloadMissingMedia()
            dao.setMeta(SyncMetaEntity(META_LAST_SUCCESS, clock().toString()))
            dao.deleteMeta(META_LAST_ERROR)
            SyncReport(push.first, pulled.first, push.third + pulled.second, push.second, downloaded)
        } catch (e: SyncNetworkException) {
            dao.setMeta(SyncMetaEntity(META_LAST_ERROR, if (e is QuotaExceededException) ERROR_QUOTA else ERROR_NETWORK))
            throw e
        }
    }

    /** (gönderilen belge, yüklenen dosya, yeni çakışma) */
    private suspend fun push(): Triple<Int, Int, Int> {
        var pushed = 0; var uploaded = 0; var conflicts = 0
        while (true) {
            val batch = dao.outbox(BATCH)
            if (batch.isEmpty()) break
            for (row in batch) {
                coroutineContext.ensureActive()
                val type = row.entityType; val id = row.entityId
                if (dao.conflict(type, id) != null) { dao.removeOutbox(type, id); continue }
                val base = dao.baseRev(type, id)
                val local = mapper.read(type, id)
                if (local == null && base == null) { dao.ackOutbox(type, id, row.changedAt); continue } // hiç yüklenmemişti
                if (local != null) uploaded += uploadFiles(local.files)
                val deleted = local == null
                val data = local?.data ?: buildJsonObject { put("updatedAt", clock()) }
                when (val r = remote.put(type, id, base ?: 0, deleted, data)) {
                    is PutResult.Ok -> {
                        db.withTransaction {
                            dao.setState(SyncStateEntity(type, id, r.rev))
                            dao.ackOutbox(type, id, row.changedAt)
                        }
                        pushed++
                    }
                    is PutResult.Conflict -> {
                        if (r.remote.deleted == deleted && (deleted || SyncMapper.sameContent(r.remote.data, data))) {
                            db.withTransaction {
                                dao.setState(SyncStateEntity(type, id, r.remote.rev))
                                dao.ackOutbox(type, id, row.changedAt)
                            }
                        } else {
                            recordConflict(type, id, local?.data, r.remote)
                            conflicts++
                        }
                    }
                }
            }
        }
        return Triple(pushed, uploaded, conflicts)
    }

    /** (uygulanan, yeni çakışma) */
    private suspend fun pull(): Pair<Int, Int> {
        var applied = 0; var conflicts = 0
        for (type in pullOrder) {
            var cursor = SyncCursor.decode(dao.meta(cursorKey(type)))
            while (true) {
                coroutineContext.ensureActive()
                val page = remote.changesSince(type, cursor, BATCH)
                if (page.isEmpty()) break
                val removedFiles = mutableListOf<String>()
                db.withTransaction {
                    dao.setApplying(1)
                    try {
                        for (doc in page) {
                            val existing = dao.conflict(type, doc.id)
                            if (existing != null) {
                                dao.putConflict(existing.copy(remoteJson = doc.takeUnless { it.deleted }?.data?.toString(), remoteRev = doc.rev))
                                continue
                            }
                            val base = dao.baseRev(type, doc.id) ?: 0
                            if (doc.rev <= base) continue // kendi yazdığımız ya da zaten uygulanmış
                            val pending = dao.outboxRow(type, doc.id)
                            if (pending != null) {
                                val local = mapper.read(type, doc.id)
                                val same = (local == null && doc.deleted) ||
                                    (local != null && !doc.deleted && SyncMapper.sameContent(local.data, doc.data))
                                if (same) {
                                    dao.setState(SyncStateEntity(type, doc.id, doc.rev))
                                    dao.removeOutbox(type, doc.id)
                                } else {
                                    recordConflict(type, doc.id, local?.data, doc)
                                    conflicts++
                                }
                                continue
                            }
                            val result = mapper.apply(type, doc.id, doc.deleted, doc.data)
                            removedFiles += result.removedFiles
                            dao.setState(SyncStateEntity(type, doc.id, doc.rev))
                            if (result.applied) applied++
                        }
                        cursor = page.last().let { SyncCursor(it.serverUpdatedAt, it.id) }
                        dao.setMeta(SyncMetaEntity(cursorKey(type), cursor.encode()))
                    } finally {
                        dao.setApplying(0)
                    }
                }
                removedFiles.filter { it !in dao.referencedFiles() }.forEach { media.fileFor(it).delete() }
                if (page.size < BATCH) break
            }
        }
        return applied to conflicts
    }

    private suspend fun recordConflict(type: String, id: String, local: JsonObject?, remoteDoc: RemoteDoc) {
        db.withTransaction {
            dao.putConflict(
                SyncConflictEntity(
                    entityType = type, entityId = id, localJson = local?.toString(),
                    remoteJson = remoteDoc.takeUnless { it.deleted }?.data?.toString(), remoteRev = remoteDoc.rev, detectedAt = clock(),
                ),
            )
            dao.removeOutbox(type, id)
        }
    }

    private suspend fun uploadFiles(files: List<String>): Int {
        var count = 0
        for (name in files.distinct()) {
            val state = dao.upload(name)
            if (state?.uploadedAt != null) continue
            val file = media.fileFor(name)
            if (!file.exists()) continue // yerelde kaybolmuş dosya: belge yine gönderilir, diğer cihaz "eksik" gösterir
            remote.uploadMedia(name, file, mimeOf(name), state?.sessionUri) { session ->
                dao.setUpload(MediaUploadEntity(name, session, null))
            }
            dao.setUpload(MediaUploadEntity(name, null, clock()))
            count++
        }
        return count
    }

    private suspend fun downloadMissingMedia(): Int {
        var count = 0
        for (name in dao.referencedFiles()) {
            coroutineContext.ensureActive()
            val target = media.fileFor(name)
            if (target.exists()) continue
            val tmp = File(target.parentFile, "$name.part")
            if (remote.downloadMedia(name, tmp)) {
                if (tmp.renameTo(target)) {
                    dao.setUpload(MediaUploadEntity(name, null, clock()))
                    count++
                }
            }
            tmp.delete()
        }
        return count
    }

    /** Kullanıcının seçimine göre çakışmayı çözer. Hiçbir seçenek iki sürümü birden kaybettirmez. */
    suspend fun resolve(type: String, id: String, choice: ConflictChoice) = mutex.withLock {
        val c = dao.conflict(type, id) ?: return@withLock
        val local = c.localJson?.let { json.parseToJsonElement(it) as JsonObject }
        val remoteData = c.remoteJson?.let { json.parseToJsonElement(it) as JsonObject }
        val effective = when {
            choice != ConflictChoice.KEEP_BOTH -> choice
            local == null -> ConflictChoice.KEEP_THEIRS
            remoteData == null -> ConflictChoice.KEEP_MINE
            else -> ConflictChoice.KEEP_BOTH
        }
        val removed = mutableListOf<String>()
        db.withTransaction {
            when (effective) {
                ConflictChoice.KEEP_MINE -> {
                    // Yerel sürüm (ya da yerel silme) uzak sürümün üzerine gönderilir.
                    dao.setState(SyncStateEntity(type, id, c.remoteRev))
                    dao.enqueue(SyncOutboxEntity(type, id, clock()))
                }
                ConflictChoice.KEEP_THEIRS -> {
                    dao.setApplying(1)
                    try {
                        removed += mapper.apply(type, id, remoteData == null, remoteData ?: JsonObject(emptyMap())).removedFiles
                    } finally { dao.setApplying(0) }
                    dao.setState(SyncStateEntity(type, id, c.remoteRev))
                    dao.removeOutbox(type, id)
                }
                ConflictChoice.KEEP_BOTH -> {
                    val (newId, copy) = mapper.duplicate(type, local!!) { old -> copyMedia(old) }
                        ?: (id to local) // kopyalanamayan tür (kategori/bağlantı): yerel tutulur
                    dao.setApplying(1)
                    try {
                        mapper.apply(type, id, false, remoteData!!)
                    } finally { dao.setApplying(0) }
                    dao.setState(SyncStateEntity(type, id, c.remoteRev))
                    if (newId != id) {
                        // Kopya normal yerel kayıt gibi eklenir ve giden kutusuna yazılır.
                        mapper.apply(type, newId, false, copy)
                        dao.enqueue(SyncOutboxEntity(type, newId, clock()))
                    }
                }
            }
            dao.deleteConflict(type, id)
        }
        removed.filter { it !in dao.referencedFiles() }.forEach { media.fileFor(it).delete() }
    }

    private fun copyMedia(name: String): String? {
        val src = media.fileFor(name)
        if (!src.exists()) return null
        val ext = name.substringAfterLast('.', "bin")
        val target = media.fileFor("${java.util.UUID.randomUUID()}.$ext")
        src.copyTo(target)
        return target.name
    }

    companion object {
        const val BATCH = 200
        const val META_LAST_SUCCESS = "lastSuccessAt"
        const val META_LAST_ERROR = "lastError"
        const val ERROR_NETWORK = "network"
        const val ERROR_QUOTA = "quota"
        fun cursorKey(type: String) = "cursor_$type"

        fun mimeOf(name: String): String = when (name.substringAfterLast('.').lowercase()) {
            "jpg", "jpeg" -> "image/jpeg"; "png" -> "image/png"; "webp" -> "image/webp"; "heic" -> "image/heic"
            "mp4" -> "video/mp4"; "3gp" -> "video/3gpp"; "webm" -> "video/webm"; "mov" -> "video/quicktime"
            "m4a" -> "audio/mp4"; "aac" -> "audio/aac"; "mp3" -> "audio/mpeg"; "ogg" -> "audio/ogg"
            else -> "application/octet-stream"
        }
    }
}
