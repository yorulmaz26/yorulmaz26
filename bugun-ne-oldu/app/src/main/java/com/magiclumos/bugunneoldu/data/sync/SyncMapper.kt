package com.magiclumos.bugunneoldu.data.sync

import com.magiclumos.bugunneoldu.core.text.SearchNormalizer
import com.magiclumos.bugunneoldu.data.db.EventCategoryEntity
import com.magiclumos.bugunneoldu.data.db.EventEntryLinkEntity
import com.magiclumos.bugunneoldu.data.db.JournalEntryEntity
import com.magiclumos.bugunneoldu.data.db.LifeEventEntity
import com.magiclumos.bugunneoldu.data.db.MediaAttachmentEntity
import com.magiclumos.bugunneoldu.data.db.MediaTypes
import com.magiclumos.bugunneoldu.data.db.SyncDao
import com.magiclumos.bugunneoldu.data.db.SyncTriggers
import com.magiclumos.bugunneoldu.data.db.TimeCapsuleEntity
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.buildJsonArray
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.longOrNull
import kotlinx.serialization.json.put
import java.time.LocalDate
import java.util.UUID

/** Yerel varlığın bulut biçimi + başvurduğu medya dosyaları. */
data class LocalDoc(val data: JsonObject, val files: List<String>)

/**
 * Room varlıkları ↔ bulut belgesi dönüşümü. Alan adları docs/stage3/ARCHITECTURE.md § 4 ile aynıdır.
 * Arama metni gibi türetilmiş alanlar gönderilmez; uygulanırken yeniden hesaplanır.
 */
class SyncMapper(private val dao: SyncDao) {

    suspend fun read(type: String, id: String): LocalDoc? = when (type) {
        SyncTriggers.ENTRY -> dao.entry(id)?.takeIf { !it.isDraft }?.let { entryDoc(it, dao.mediaOf(id)) }
        SyncTriggers.CAPSULE -> dao.capsule(id)?.let(::capsuleDoc)
        SyncTriggers.EVENT -> dao.event(id)?.let(::eventDoc)
        SyncTriggers.CATEGORY -> dao.category(id)?.let { LocalDoc(buildJsonObject { put("name", it.name); put("createdAt", it.createdAt); put("updatedAt", it.createdAt) }, emptyList()) }
        SyncTriggers.LINK -> splitLink(id)?.let { (ev, en) -> dao.link(ev, en) }?.let {
            LocalDoc(buildJsonObject { put("eventId", it.eventId); put("entryId", it.entryId); put("createdAt", it.createdAt); put("updatedAt", it.createdAt) }, emptyList())
        }
        else -> null
    }

    /** Uzak belgedeki medya dosyaları (indirme için). */
    fun filesOf(type: String, data: JsonObject): List<String> = when (type) {
        SyncTriggers.ENTRY -> data["media"]?.jsonArray.orEmpty().flatMap { m ->
            listOfNotNull(m.jsonObject.str("file"), m.jsonObject.str("thumb"))
        }
        SyncTriggers.CAPSULE -> listOfNotNull(data.str("photo"))
        SyncTriggers.EVENT -> listOfNotNull(data.str("cover"))
        else -> emptyList()
    }

    /**
     * Uzak sürümü yerele uygular (çağıran, applying=1 ve transaction sağlar). Silinen medya dosyalarının adlarını döner.
     * Bağlantının iki ucundan biri yoksa false döner (uygulanamadı).
     */
    suspend fun apply(type: String, id: String, deleted: Boolean, data: JsonObject): ApplyResult {
        if (deleted) return delete(type, id)
        when (type) {
            SyncTriggers.ENTRY -> {
                val old = dao.mediaOf(id)
                val title = data.str("title").orEmpty()
                val content = data.str("text").orEmpty()
                val highlight = data.str("highlight").orEmpty()
                val existing = dao.entry(id)
                dao.upsertEntry(
                    JournalEntryEntity(
                        id = id, title = title, content = content, highlight = highlight,
                        entryDate = LocalDate.parse(data.str("entryDate")),
                        createdAt = data.long("createdAt") ?: existing?.createdAt ?: 0,
                        updatedAt = data.long("updatedAt") ?: 0,
                        mood = data.str("mood"), isFavorite = data.bool("isFavorite") ?: false,
                        isDraft = false, searchText = SearchNormalizer.forEntry(title, content, highlight),
                    ),
                )
                val media = data["media"]?.jsonArray.orEmpty().map { el ->
                    val m = el.jsonObject
                    MediaAttachmentEntity(
                        id = m.str("id")!!, entryId = id, localPath = m.str("file")!!,
                        displayOrder = m.long("order")?.toInt() ?: 0, createdAt = m.long("createdAt") ?: 0,
                        mediaType = m.str("type") ?: MediaTypes.IMAGE, mimeType = m.str("mime"),
                        durationMs = m.long("durationMs"), sizeBytes = m.long("sizeBytes"), thumbnailPath = m.str("thumb"),
                    )
                }
                dao.deleteMediaExcept(id, media.map { it.id })
                dao.upsertMedia(media)
                val kept = media.flatMap { listOfNotNull(it.localPath, it.thumbnailPath) }.toSet()
                return ApplyResult(true, old.flatMap { listOfNotNull(it.localPath, it.thumbnailPath) }.filterNot { it in kept })
            }
            SyncTriggers.CAPSULE -> {
                val old = dao.capsule(id)?.photoPath
                dao.upsertCapsule(
                    TimeCapsuleEntity(
                        id = id, title = data.str("title").orEmpty(), message = data.str("message").orEmpty(),
                        photoPath = data.str("photo"), openDate = LocalDate.parse(data.str("openDate")),
                        createdAt = data.long("createdAt") ?: 0, updatedAt = data.long("updatedAt") ?: 0,
                        notifiedAt = data.long("notifiedAt"), openedAt = data.long("openedAt"),
                    ),
                )
                return ApplyResult(true, listOfNotNull(old).filter { it != data.str("photo") })
            }
            SyncTriggers.EVENT -> {
                val old = dao.event(id)?.coverPath
                val customId = data.str("customCategoryId")?.takeIf { dao.category(it) != null }
                dao.upsertEvent(
                    LifeEventEntity(
                        id = id, title = data.str("title").orEmpty(), description = data.str("description").orEmpty(),
                        eventDate = LocalDate.parse(data.str("eventDate")), category = data.str("category") ?: "OTHER",
                        customCategoryId = customId, recurrence = data.str("recurrence") ?: "NONE",
                        coverPath = data.str("cover"), createdAt = data.long("createdAt") ?: 0, updatedAt = data.long("updatedAt") ?: 0,
                    ),
                )
                return ApplyResult(true, listOfNotNull(old).filter { it != data.str("cover") })
            }
            SyncTriggers.CATEGORY -> {
                dao.upsertCategory(EventCategoryEntity(id, data.str("name").orEmpty(), data.long("createdAt") ?: 0))
                return ApplyResult(true, emptyList())
            }
            SyncTriggers.LINK -> {
                val (ev, en) = splitLink(id) ?: return ApplyResult(false, emptyList())
                if (dao.event(ev) == null || dao.entry(en) == null) return ApplyResult(false, emptyList())
                dao.insertLink(EventEntryLinkEntity(ev, en, data.long("createdAt") ?: 0))
                return ApplyResult(true, emptyList())
            }
        }
        return ApplyResult(false, emptyList())
    }

    private suspend fun delete(type: String, id: String): ApplyResult = when (type) {
        SyncTriggers.ENTRY -> {
            val files = dao.mediaOf(id).flatMap { listOfNotNull(it.localPath, it.thumbnailPath) }
            dao.deleteEntry(id)
            ApplyResult(true, files)
        }
        SyncTriggers.CAPSULE -> { val f = dao.capsule(id)?.photoPath; dao.deleteCapsule(id); ApplyResult(true, listOfNotNull(f)) }
        SyncTriggers.EVENT -> { val f = dao.event(id)?.coverPath; dao.deleteEvent(id); ApplyResult(true, listOfNotNull(f)) }
        SyncTriggers.CATEGORY -> { dao.deleteCategory(id); ApplyResult(true, emptyList()) }
        SyncTriggers.LINK -> { splitLink(id)?.let { (a, b) -> dao.deleteLink(a, b) }; ApplyResult(true, emptyList()) }
        else -> ApplyResult(false, emptyList())
    }

    /**
     * "İkisini de tut" için yerel sürümün yeni kimlikli kopyası. Medya dosyaları da yeni adla kopyalanır
     * ([copyFile] eski adı alır, yeni adı döner) ki iki kayıt aynı dosyayı paylaşmasın.
     */
    fun duplicate(type: String, data: JsonObject, copyFile: (String) -> String?): Pair<String, JsonObject>? {
        val newId = UUID.randomUUID().toString()
        val copy = when (type) {
            SyncTriggers.ENTRY -> JsonObject(
                data + ("media" to buildJsonArray {
                    data["media"]?.jsonArray.orEmpty().forEach { el ->
                        val m = el.jsonObject
                        val file = m.str("file")?.let(copyFile) ?: return@forEach
                        add(JsonObject(m + mapOf("id" to JsonPrimitive(UUID.randomUUID().toString()), "file" to JsonPrimitive(file), "thumb" to (m.str("thumb")?.let(copyFile)?.let(::JsonPrimitive) ?: JsonNull))))
                    }
                }),
            )
            SyncTriggers.CAPSULE -> JsonObject(data + ("photo" to (data.str("photo")?.let(copyFile)?.let(::JsonPrimitive) ?: JsonNull)))
            SyncTriggers.EVENT -> JsonObject(data + ("cover" to (data.str("cover")?.let(copyFile)?.let(::JsonPrimitive) ?: JsonNull)))
            else -> return null
        }
        return newId to copy
    }

    private fun entryDoc(e: JournalEntryEntity, media: List<MediaAttachmentEntity>) = LocalDoc(
        buildJsonObject {
            put("title", e.title); put("text", e.content); put("highlight", e.highlight)
            put("entryDate", e.entryDate.toString()); put("mood", e.mood); put("isFavorite", e.isFavorite)
            put("createdAt", e.createdAt); put("updatedAt", e.updatedAt)
            put("media", buildJsonArray {
                media.forEach { m ->
                    add(buildJsonObject {
                        put("id", m.id); put("type", m.mediaType); put("mime", m.mimeType); put("durationMs", m.durationMs)
                        put("sizeBytes", m.sizeBytes); put("file", m.localPath); put("thumb", m.thumbnailPath)
                        put("order", m.displayOrder); put("createdAt", m.createdAt)
                    })
                }
            })
        },
        media.flatMap { listOfNotNull(it.localPath, it.thumbnailPath) },
    )

    private fun capsuleDoc(c: TimeCapsuleEntity) = LocalDoc(
        buildJsonObject {
            put("title", c.title); put("message", c.message); put("photo", c.photoPath); put("openDate", c.openDate.toString())
            put("createdAt", c.createdAt); put("updatedAt", c.updatedAt); put("notifiedAt", c.notifiedAt); put("openedAt", c.openedAt)
        },
        listOfNotNull(c.photoPath),
    )

    private fun eventDoc(e: LifeEventEntity) = LocalDoc(
        buildJsonObject {
            put("title", e.title); put("description", e.description); put("eventDate", e.eventDate.toString())
            put("category", e.category); put("customCategoryId", e.customCategoryId); put("recurrence", e.recurrence)
            put("cover", e.coverPath); put("createdAt", e.createdAt); put("updatedAt", e.updatedAt)
        },
        listOfNotNull(e.coverPath),
    )

    companion object {
        fun splitLink(id: String): Pair<String, String>? = id.split('_', limit = 2).takeIf { it.size == 2 }?.let { it[0] to it[1] }

        /** updatedAt dışındaki içerik aynı mı? (İki cihaz aynı sonuca vardıysa çakışma sayılmaz.) */
        fun sameContent(a: JsonObject?, b: JsonObject?): Boolean {
            if (a == null || b == null) return a == b
            return a.filterKeys { it != "updatedAt" && it != "notifiedAt" } == b.filterKeys { it != "updatedAt" && it != "notifiedAt" }
        }
    }
}

data class ApplyResult(val applied: Boolean, val removedFiles: List<String>)

internal fun JsonObject.str(key: String): String? = (this[key] as? JsonPrimitive)?.takeIf { it !is JsonNull }?.contentOrNull
internal fun JsonObject.long(key: String): Long? = (this[key] as? JsonPrimitive)?.takeIf { it !is JsonNull }?.longOrNull
internal fun JsonObject.bool(key: String): Boolean? = (this[key] as? JsonPrimitive)?.takeIf { it !is JsonNull }?.booleanOrNull
