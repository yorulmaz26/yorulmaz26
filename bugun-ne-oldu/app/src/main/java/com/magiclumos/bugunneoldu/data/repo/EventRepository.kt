package com.magiclumos.bugunneoldu.data.repo

import android.net.Uri
import androidx.room.withTransaction
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.EventCategoryEntity
import com.magiclumos.bugunneoldu.data.db.EventDao
import com.magiclumos.bugunneoldu.data.db.EventEntryLinkEntity
import com.magiclumos.bugunneoldu.data.db.LifeEventEntity
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.domain.CustomCategory
import com.magiclumos.bugunneoldu.domain.EventCategory
import com.magiclumos.bugunneoldu.domain.EventOccurrence
import com.magiclumos.bugunneoldu.domain.LifeEvent
import com.magiclumos.bugunneoldu.domain.Recurrence
import java.time.LocalDate
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.map

data class EventDraft(
    val title: String,
    val description: String = "",
    val date: LocalDate,
    val category: EventCategory = EventCategory.OTHER,
    val customCategoryId: String? = null,
    val recurrence: Recurrence = Recurrence.NONE,
    val coverName: String? = null,
)

class EventValidationException : IllegalArgumentException("event title is blank")

/** Önemli yaşam olayları, özel kategoriler ve olay↔kayıt bağlantıları. */
@Singleton
class EventRepository @Inject constructor(
    private val db: AppDatabase,
    private val dao: EventDao,
    private val mediaStore: MediaFileStore,
    private val clock: AppClock,
) {
    fun observeAll(): Flow<List<LifeEvent>> =
        combine(dao.observeAll(), dao.observeCategories()) { events, cats ->
            val byId = cats.associateBy { it.id }
            events.map { it.toDomain(byId) }
        }

    fun observe(id: String): Flow<LifeEvent?> =
        combine(dao.observe(id), dao.observeCategories()) { e, cats -> e?.toDomain(cats.associateBy { it.id }) }

    fun observeCategories(): Flow<List<CustomCategory>> =
        dao.observeCategories().map { list -> list.map { CustomCategory(it.id, it.name) } }

    /** [from]..[to] aralığındaki bütün görünmeler (asıl tarih + yıllık tekrarlar), tarihe göre sıralı. */
    fun observeOccurrences(from: LocalDate, to: LocalDate): Flow<List<EventOccurrence>> =
        observeAll().map { events -> occurrences(events, from, to) }

    fun observeEventsForEntry(entryId: String): Flow<List<LifeEvent>> =
        combine(dao.observeEventsForEntry(entryId), dao.observeCategories()) { events, cats ->
            val byId = cats.associateBy { it.id }
            events.map { it.toDomain(byId) }
        }

    fun observeLinkedEntryIds(eventId: String): Flow<List<String>> = dao.observeLinkedEntryIds(eventId)

    suspend fun importCover(uri: Uri): String = mediaStore.importSingleImage(uri)

    suspend fun discardCover(name: String) = mediaStore.delete(name)

    /** [id] null ise yeni olay. Kapak değiştiyse eski kapak dosyası silinir. */
    suspend fun save(id: String?, draft: EventDraft): String {
        if (draft.title.isBlank()) throw EventValidationException()
        val now = clock.nowMillis()
        val category = if (draft.customCategoryId != null) EventCategory.CUSTOM else draft.category
        if (id == null) {
            val newId = UUID.randomUUID().toString()
            dao.insert(
                LifeEventEntity(
                    id = newId,
                    title = draft.title.trim(),
                    description = draft.description.trim(),
                    eventDate = draft.date,
                    category = category.key,
                    customCategoryId = draft.customCategoryId,
                    recurrence = draft.recurrence.name,
                    coverPath = draft.coverName,
                    createdAt = now,
                    updatedAt = now,
                ),
            )
            return newId
        }
        val current = dao.get(id) ?: throw IllegalStateException("event not found")
        dao.update(
            current.copy(
                title = draft.title.trim(),
                description = draft.description.trim(),
                eventDate = draft.date,
                category = category.key,
                customCategoryId = draft.customCategoryId,
                recurrence = draft.recurrence.name,
                coverPath = draft.coverName,
                updatedAt = now,
            ),
        )
        if (current.coverPath != null && current.coverPath != draft.coverName) mediaStore.delete(current.coverPath)
        return id
    }

    suspend fun get(id: String): LifeEvent? {
        val e = dao.get(id) ?: return null
        return e.toDomain(dao.allCategories().associateBy { it.id })
    }

    suspend fun delete(id: String) {
        val e = dao.get(id) ?: return
        dao.delete(id) // bağlantılar CASCADE ile silinir; günlük kayıtlarına dokunulmaz
        e.coverPath?.let { mediaStore.delete(it) }
    }

    /** Aynı adda (büyük/küçük harf duyarsız) kategori varsa onu döndürür. */
    suspend fun addCategory(name: String): CustomCategory {
        val clean = name.trim().take(40)
        require(clean.isNotEmpty())
        dao.categoryByName(clean)?.let { return CustomCategory(it.id, it.name) }
        val c = EventCategoryEntity(UUID.randomUUID().toString(), clean, clock.nowMillis())
        dao.insertCategory(c)
        return CustomCategory(c.id, c.name)
    }

    /** Kategoriyi siler; bu kategorideki olaylar silinmez, "Diğer" olarak görünür. */
    suspend fun deleteCategory(id: String) {
        db.withTransaction {
            dao.deleteCategory(id)
        }
    }

    suspend fun link(eventId: String, entryId: String) =
        dao.insertLinks(listOf(EventEntryLinkEntity(eventId, entryId, clock.nowMillis())))

    suspend fun unlink(eventId: String, entryId: String) = dao.deleteLink(eventId, entryId)

    private fun LifeEventEntity.toDomain(categories: Map<String, EventCategoryEntity>): LifeEvent {
        val custom = customCategoryId?.let(categories::get)
        val cat = EventCategory.fromKey(category).let { if (it == EventCategory.CUSTOM && custom == null) EventCategory.OTHER else it }
        return LifeEvent(
            id = id,
            title = title,
            description = description,
            date = eventDate,
            category = cat,
            customCategory = custom?.let { CustomCategory(it.id, it.name) },
            recurrence = Recurrence.fromKey(recurrence),
            cover = coverPath?.let(mediaStore::fileFor),
            createdAt = createdAt,
        )
    }

    companion object {
        fun occurrences(events: List<LifeEvent>, from: LocalDate, to: LocalDate): List<EventOccurrence> =
            events.flatMap { e -> e.occurrencesBetween(from, to).map { EventOccurrence(e, it) } }
                .sortedWith(compareBy({ it.date }, { it.event.title }))
    }
}
