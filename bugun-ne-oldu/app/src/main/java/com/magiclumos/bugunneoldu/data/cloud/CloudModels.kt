package com.magiclumos.bugunneoldu.data.cloud

import android.app.Activity
import com.magiclumos.bugunneoldu.data.sync.RemoteStore
import kotlinx.coroutines.flow.StateFlow
import kotlinx.serialization.json.JsonObject

data class CloudUser(val uid: String, val email: String?, val displayName: String?)

/** Sunucunun yazdığı yetki (users/{uid}/private/entitlement). İstemci bunu ASLA kendisi belirlemez. */
data class Entitlement(
    val premium: Boolean,
    val state: String,
    val expiryTime: Long?,
    val autoRenewing: Boolean,
    val quotaBytes: Long,
) {
    companion object {
        const val FREE_QUOTA_BYTES = 1L * 1024 * 1024 * 1024
        val FREE = Entitlement(premium = false, state = "NONE", expiryTime = null, autoRenewing = false, quotaBytes = FREE_QUOTA_BYTES)
    }
}

data class CloudUsage(val storageBytes: Long, val aiMonth: String?, val aiCount: Int)

/** Bulut çağrılarının kullanıcıya gösterilebilir hata türleri. */
class CloudException(val kind: Kind, message: String? = null, cause: Throwable? = null) : Exception(message ?: kind.name, cause) {
    enum class Kind { NOT_CONFIGURED, CANCELLED, NETWORK, PERMISSION, QUOTA, RECENT_LOGIN, OWNED_BY_OTHER_ACCOUNT, REFUSED, NO_DATA, INVALID, UNAVAILABLE, TIMEOUT, UNKNOWN }
}

/** Hesap girişi (Google). */
interface CloudAuth {
    val user: StateFlow<CloudUser?>
    suspend fun signIn(activity: Activity): CloudUser
    /** Hesap silme gibi hassas işlemlerden önce yeniden doğrulama. */
    suspend fun reauthenticate(activity: Activity)
    suspend fun signOut()
}

/** Sunucu tarafı işlemler (callable fonksiyonlar ve yalnızca-okunur private belgeler). */
interface CloudBackend {
    suspend fun ensureUserDoc(uid: String, now: Long)
    suspend fun entitlement(uid: String): Entitlement
    suspend fun usage(uid: String): CloudUsage
    suspend fun verifyPurchase(productId: String, purchaseToken: String): Entitlement
    suspend fun aiGenerate(request: JsonObject): JsonObject
    suspend fun deleteAccount()
}

/** Bulut bileşenlerinin tamamı; yapılandırılmamış sürümde [configured] false'tur. */
interface CloudServices {
    val configured: Boolean
    val auth: CloudAuth
    val backend: CloudBackend
    fun remoteStore(uid: String): RemoteStore
}
