package com.magiclumos.bugunneoldu.data.sync

import kotlinx.serialization.json.JsonObject
import java.io.File

/** Bulutta saklanan bir varlık sürümü. [data] içerik alanlarıdır; tombstone'da yalnızca updatedAt bulunur. */
data class RemoteDoc(
    val id: String,
    val rev: Long,
    val deleted: Boolean,
    val data: JsonObject,
    val serverUpdatedAt: Long,
)

/** Çekme imleci: (serverUpdatedAt, id) — aynı zaman damgalı belgeler sayfa sınırında kaybolmaz. */
data class SyncCursor(val time: Long, val id: String) {
    fun encode() = "$time|$id"

    companion object {
        val START = SyncCursor(0, "")
        fun decode(s: String?): SyncCursor = s?.split('|', limit = 2)?.takeIf { it.size == 2 }
            ?.let { SyncCursor(it[0].toLongOrNull() ?: 0, it[1]) } ?: START
    }
}

sealed interface PutResult {
    data class Ok(val rev: Long) : PutResult
    /** Uzak sürüm baseRev'den farklı: başka cihaz araya girdi. */
    data class Conflict(val remote: RemoteDoc) : PutResult
}

/** Ağ/sunucu hatası: senkron durur, giden kutusu korunur, sonra kaldığı yerden yeniden denenir. */
open class SyncNetworkException(message: String, cause: Throwable? = null) : Exception(message, cause)

/** Bulut kotası doldu: yeni medya yüklenmez, hiçbir şey silinmez. */
class QuotaExceededException : SyncNetworkException("quota")

/**
 * Bulut deposu sözleşmesi. Firestore/Storage uygulaması [FirebaseRemoteStore]; testlerde [FakeRemoteStore].
 * Tüm yazmalar idempotenttir: aynı kimlik + aynı baseRev ile tekrar = ya Ok ya Conflict, asla çift kayıt.
 */
interface RemoteStore {
    suspend fun get(type: String, id: String): RemoteDoc?

    /** Uzak rev == [baseRev] (yoksa 0) ise rev+1 yazar; değilse Conflict döner. Tek işlem (transaction) içinde. */
    suspend fun put(type: String, id: String, baseRev: Long, deleted: Boolean, data: JsonObject): PutResult

    /** [after] imlecinden sonraki değişiklikler, (serverUpdatedAt, id) sırasıyla. */
    suspend fun changesSince(type: String, after: SyncCursor, limit: Int): List<RemoteDoc>

    /**
     * Dosyayı yükler. [resumeSession] doluysa kesilen yüklemeye devam edilir; yeni oturum açılınca [onSession] çağrılır.
     * Aynı ad zaten yüklüyse başarı sayılır.
     */
    suspend fun uploadMedia(name: String, file: File, mime: String, resumeSession: String?, onSession: suspend (String) -> Unit)

    /** Dosyayı [target]'a indirir; bulutta yoksa false. */
    suspend fun downloadMedia(name: String, target: File): Boolean
}
