package com.magiclumos.bugunneoldu.data.cloud

import android.app.Activity
import com.magiclumos.bugunneoldu.data.sync.FakeRemoteStore
import com.magiclumos.bugunneoldu.data.sync.RemoteStore
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.serialization.json.JsonObject

/** Firebase'siz bulut: giriş, sunucu yetkisi ve doğrulama yanıtları test tarafından belirlenir. */
class FakeCloudServices(override var configured: Boolean = true) : CloudServices {
    val remote = FakeRemoteStore()
    var signInUser = CloudUser("uid-1", "kisi@example.com", "Kişi")
    var signInError: CloudException? = null
    var signInCalls = 0

    override val auth = FakeAuth()

    inner class FakeAuth : CloudAuth {
        override val user = MutableStateFlow<CloudUser?>(null)
        override suspend fun signIn(activity: Activity): CloudUser {
            signInCalls++
            signInError?.let { throw it }
            user.value = signInUser
            return signInUser
        }
        override suspend fun reauthenticate(activity: Activity) {}
        override suspend fun signOut() { user.value = null }
    }

    /** Sunucudaki yetki belgesi. */
    var serverEntitlement = Entitlement.FREE
    /** verifyPurchase yanıtı: token → yetki ya da hata. */
    var verify: (String) -> Entitlement = { error("verify beklenmiyordu") }
    val verifiedTokens = mutableListOf<String>()
    var aiHandler: (JsonObject) -> JsonObject = { error("ai beklenmiyordu") }
    val aiRequests = mutableListOf<JsonObject>()

    override val backend = object : CloudBackend {
        override suspend fun ensureUserDoc(uid: String, now: Long) {}
        override suspend fun entitlement(uid: String) = serverEntitlement
        override suspend fun usage(uid: String) = CloudUsage(0, null, 0)
        override suspend fun verifyPurchase(productId: String, purchaseToken: String): Entitlement {
            verifiedTokens += purchaseToken
            return verify(purchaseToken).also { serverEntitlement = it }
        }
        override suspend fun aiGenerate(request: JsonObject): JsonObject { aiRequests += request; return aiHandler(request) }
        override suspend fun deleteAccount() {}
    }

    override fun remoteStore(uid: String): RemoteStore = remote
}

class FakeSyncScheduler : SyncScheduler {
    var periodicOn = false
    var onceRequests = 0
    override fun requestOnce() { onceRequests++ }
    override fun setPeriodic(enabled: Boolean) { periodicOn = enabled }
    override fun cancelAll() { periodicOn = false }
}
