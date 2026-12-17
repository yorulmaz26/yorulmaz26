package com.magiclumos.bugunneoldu.data.repo

import android.net.Uri
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.data.db.CapsuleDao
import com.magiclumos.bugunneoldu.data.db.TimeCapsuleEntity
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.domain.TimeCapsule
import java.time.LocalDate
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

class CapsuleValidationException(val reason: Reason) : IllegalArgumentException(reason.name) {
    enum class Reason { EMPTY_TITLE, EMPTY_MESSAGE, DATE_NOT_IN_FUTURE, SEALED, ALREADY_OPEN }
}

/** Kapsül değiştiğinde açılış bildiriminin yeniden planlanması için (WorkManager'a bağımlılığı testlerden ayırır). */
fun interface CapsuleScheduleHook {
    fun reschedule()
}

/**
 * Zaman kapsülü verisi. Kurallar [TimeCapsule] belgesindedir. Mühürlü kapsülün metni ve fotoğrafı bu katmandan
 * dışarı hiç verilmez (UI yanlışlıkla gösteremez).
 */
@Singleton
class CapsuleRepository @Inject constructor(
    private val dao: CapsuleDao,
    private val mediaStore: MediaFileStore,
    private val clock: AppClock,
    private val scheduleHook: CapsuleScheduleHook,
) {
    fun observeAll(today: LocalDate): Flow<List<TimeCapsule>> = dao.observeAll().map { list -> list.map { it.toDomain(today) } }

    fun observe(id: String, today: LocalDate): Flow<TimeCapsule?> = dao.observe(id).map { it?.toDomain(today) }

    /** Açılma günü gelmiş ama henüz okunmamış kapsüller (ana sayfada uygulama içi bildirim). */
    fun observeReadyUnread(today: LocalDate): Flow<List<TimeCapsule>> =
        dao.observeReadyUnread(today).map { list -> list.map { it.toDomain(today) } }

    /** Fotoğraf, kapsül kaydedilmeden önce kopyalanır; kapsül oluşturulmazsa yetim dosya temizliği siler. */
    suspend fun importPhoto(uri: Uri): String = mediaStore.importSingleImage(uri)

    suspend fun discardPhoto(name: String) = mediaStore.delete(name)

    suspend fun create(title: String, message: String, photoName: String?, openDate: LocalDate): String {
        val today = clock.today()
        when {
            title.isBlank() -> throw CapsuleValidationException(CapsuleValidationException.Reason.EMPTY_TITLE)
            message.isBlank() -> throw CapsuleValidationException(CapsuleValidationException.Reason.EMPTY_MESSAGE)
            !TimeCapsule.isValidOpenDate(openDate, today) ->
                throw CapsuleValidationException(CapsuleValidationException.Reason.DATE_NOT_IN_FUTURE)
        }
        val now = clock.nowMillis()
        val id = UUID.randomUUID().toString()
        dao.insert(
            TimeCapsuleEntity(
                id = id,
                title = title.trim(),
                message = message,
                photoPath = photoName,
                openDate = openDate,
                createdAt = now,
                updatedAt = now,
                notifiedAt = null,
                openedAt = null,
            ),
        )
        scheduleHook.reschedule()
        return id
    }

    /** Yalnızca mühürlü kapsülün açılış tarihi, yine gelecekteki bir güne taşınabilir. */
    suspend fun changeOpenDate(id: String, newDate: LocalDate) {
        val c = dao.get(id) ?: return
        val today = clock.today()
        if (TimeCapsule.isOpenOn(c.openDate, today)) throw CapsuleValidationException(CapsuleValidationException.Reason.ALREADY_OPEN)
        if (!TimeCapsule.isValidOpenDate(newDate, today)) {
            throw CapsuleValidationException(CapsuleValidationException.Reason.DATE_NOT_IN_FUTURE)
        }
        dao.update(c.copy(openDate = newDate, updatedAt = clock.nowMillis(), notifiedAt = null))
        scheduleHook.reschedule()
    }

    /** Açılmış kapsül ilk kez görüntülendiğinde. Mühürlü kapsülde hiçbir şey yapmaz. */
    suspend fun markOpened(id: String) {
        val c = dao.get(id) ?: return
        if (TimeCapsule.isOpenOn(c.openDate, clock.today())) dao.markOpened(id, clock.nowMillis())
    }

    suspend fun delete(id: String) {
        val c = dao.get(id) ?: return
        dao.delete(id)
        c.photoPath?.let { mediaStore.delete(it) }
        scheduleHook.reschedule()
    }

    // ---- Bildirim zamanlayıcısı için ----

    suspend fun dueForNotification(): List<TimeCapsuleEntity> = dao.dueForNotification(clock.today())

    suspend fun markNotified(ids: List<String>) {
        if (ids.isNotEmpty()) dao.markNotified(ids, clock.nowMillis())
    }

    suspend fun nextPendingOpenDate(): LocalDate? = dao.nextPendingOpenDate()

    private fun TimeCapsuleEntity.toDomain(today: LocalDate): TimeCapsule {
        val open = TimeCapsule.isOpenOn(openDate, today)
        return TimeCapsule(
            id = id,
            title = title,
            message = if (open) message else "",
            photo = if (open) photoPath?.let(mediaStore::fileFor) else null,
            openDate = openDate,
            createdAt = createdAt,
            openedAt = openedAt,
            isOpen = open,
        )
    }
}
