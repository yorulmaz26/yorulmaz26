package com.magiclumos.bugunneoldu.data.cloud

import android.app.Activity
import android.content.Context
import android.net.Uri
import androidx.credentials.CredentialManager
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import com.google.firebase.FirebaseApp
import com.google.firebase.FirebaseNetworkException
import com.google.firebase.appcheck.FirebaseAppCheck
import com.google.firebase.appcheck.playintegrity.PlayIntegrityAppCheckProviderFactory
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.GoogleAuthProvider
import com.google.firebase.firestore.FieldPath
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FirebaseFirestoreException
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.SetOptions
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import com.google.firebase.storage.FirebaseStorage
import com.google.firebase.storage.StorageException
import com.google.firebase.storage.StorageMetadata
import com.magiclumos.bugunneoldu.BuildConfig
import com.magiclumos.bugunneoldu.data.db.SyncTriggers
import com.magiclumos.bugunneoldu.data.sync.PutResult
import com.magiclumos.bugunneoldu.data.sync.QuotaExceededException
import com.magiclumos.bugunneoldu.data.sync.RemoteDoc
import com.magiclumos.bugunneoldu.data.sync.RemoteStore
import com.magiclumos.bugunneoldu.data.sync.SyncCursor
import com.magiclumos.bugunneoldu.data.sync.SyncNetworkException
import java.io.File
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.tasks.await
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.doubleOrNull
import kotlinx.serialization.json.longOrNull

/**
 * Firebase uygulaması. Yalnızca google-services.json ile derlenen sürümde etkindir ([BuildConfig.CLOUD_CONFIGURED]).
 * Bölge: europe-west1. Bu sınıf emülatörsüz birim testinde çalıştırılamaz; sözleşme [RemoteStore] testleriyle,
 * sunucu tarafı kurallar ve fonksiyonlar backend/ altındaki emülatör testleriyle doğrulanır.
 */
class FirebaseCloudServices(private val context: Context) : CloudServices {
    override val configured: Boolean =
        BuildConfig.CLOUD_CONFIGURED && runCatching { FirebaseApp.getApps(context).isNotEmpty() }.getOrDefault(false)

    init {
        if (configured) {
            FirebaseAppCheck.getInstance().installAppCheckProviderFactory(PlayIntegrityAppCheckProviderFactory.getInstance())
        }
    }

    private val firebaseAuth by lazy { FirebaseAuth.getInstance() }
    private val firestore by lazy { FirebaseFirestore.getInstance() }
    private val storage by lazy { FirebaseStorage.getInstance() }
    private val functions by lazy { FirebaseFunctions.getInstance(REGION) }

    override val auth: CloudAuth = object : CloudAuth {
        private val state = MutableStateFlow(if (configured) firebaseAuth.currentUser?.toCloudUser() else null)
        override val user: StateFlow<CloudUser?> = state

        init {
            if (configured) firebaseAuth.addAuthStateListener { state.value = it.currentUser?.toCloudUser() }
        }

        override suspend fun signIn(activity: Activity): CloudUser {
            requireConfigured()
            val idToken = googleIdToken(activity)
            val result = mapErrors { firebaseAuth.signInWithCredential(GoogleAuthProvider.getCredential(idToken, null)).await() }
            return result.user?.toCloudUser() ?: throw CloudException(CloudException.Kind.UNKNOWN)
        }

        override suspend fun reauthenticate(activity: Activity) {
            requireConfigured()
            val user = firebaseAuth.currentUser ?: throw CloudException(CloudException.Kind.PERMISSION)
            val idToken = googleIdToken(activity)
            mapErrors { user.reauthenticate(GoogleAuthProvider.getCredential(idToken, null)).await() }
        }

        override suspend fun signOut() {
            if (!configured) return
            firebaseAuth.signOut()
            runCatching { CredentialManager.create(context).clearCredentialState(androidx.credentials.ClearCredentialStateRequest()) }
        }
    }

    private suspend fun googleIdToken(activity: Activity): String {
        val clientIdRes = context.resources.getIdentifier("default_web_client_id", "string", context.packageName)
        if (clientIdRes == 0) throw CloudException(CloudException.Kind.NOT_CONFIGURED)
        val option = GetSignInWithGoogleOption.Builder(context.getString(clientIdRes)).build()
        val request = GetCredentialRequest.Builder().addCredentialOption(option).build()
        val response = try {
            CredentialManager.create(activity).getCredential(activity, request)
        } catch (e: GetCredentialCancellationException) {
            throw CloudException(CloudException.Kind.CANCELLED, cause = e)
        } catch (e: GetCredentialException) {
            throw CloudException(CloudException.Kind.UNAVAILABLE, cause = e)
        }
        val cred = response.credential
        if (cred is CustomCredential && cred.type == GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL) {
            return GoogleIdTokenCredential.createFrom(cred.data).idToken
        }
        throw CloudException(CloudException.Kind.INVALID)
    }

    override val backend: CloudBackend = object : CloudBackend {
        override suspend fun ensureUserDoc(uid: String, now: Long) {
            requireConfigured()
            mapErrors {
                firestore.document("users/$uid")
                    .set(mapOf("createdAt" to now, "cloudEnabledAt" to now), SetOptions.merge()).await()
            }
        }

        override suspend fun entitlement(uid: String): Entitlement {
            requireConfigured()
            val snap = mapErrors { firestore.document("users/$uid/private/entitlement").get().await() }
            if (!snap.exists()) return Entitlement.FREE
            return Entitlement(
                premium = snap.getBoolean("premium") ?: false,
                state = snap.getString("state") ?: "NONE",
                expiryTime = snap.getLong("expiryTime"),
                autoRenewing = snap.getBoolean("autoRenewing") ?: false,
                quotaBytes = (snap.getLong("quotaBytes") ?: 0L).takeIf { it > 0 } ?: Entitlement.FREE_QUOTA_BYTES,
            )
        }

        override suspend fun usage(uid: String): CloudUsage {
            requireConfigured()
            val snap = mapErrors { firestore.document("users/$uid/private/usage").get().await() }
            return CloudUsage(snap.getLong("storageBytes") ?: 0, snap.getString("aiMonth"), (snap.getLong("aiCount") ?: 0).toInt())
        }

        override suspend fun verifyPurchase(productId: String, purchaseToken: String): Entitlement {
            requireConfigured()
            val res = mapErrors {
                functions.getHttpsCallable("verifyPurchase")
                    .call(mapOf("productId" to productId, "purchaseToken" to purchaseToken)).await()
            }
            @Suppress("UNCHECKED_CAST")
            val e = ((res.getData() as? Map<String, Any?>)?.get("entitlement") as? Map<String, Any?>).orEmpty()
            return Entitlement(
                premium = e["premium"] as? Boolean ?: false,
                state = e["state"] as? String ?: "NONE",
                expiryTime = (e["expiryTime"] as? Number)?.toLong(),
                autoRenewing = e["autoRenewing"] as? Boolean ?: false,
                quotaBytes = (e["quotaBytes"] as? Number)?.toLong()?.takeIf { it > 0 } ?: Entitlement.FREE_QUOTA_BYTES,
            )
        }

        override suspend fun aiGenerate(request: JsonObject): JsonObject {
            requireConfigured()
            val res = mapErrors {
                functions.getHttpsCallable("aiGenerate").call(toPlain(request)).await()
            }
            return (toJson(res.getData()) as? JsonObject) ?: throw CloudException(CloudException.Kind.INVALID)
        }

        override suspend fun deleteAccount() {
            requireConfigured()
            mapErrors { functions.getHttpsCallable("deleteAccount").call(emptyMap<String, Any>()).await() }
        }
    }

    override fun remoteStore(uid: String): RemoteStore = FirestoreRemoteStore(uid)

    private inner class FirestoreRemoteStore(private val uid: String) : RemoteStore {
        private fun col(type: String) = firestore.collection("users/$uid/${collectionOf(type)}")

        override suspend fun get(type: String, id: String): RemoteDoc? = net {
            val snap = col(type).document(id).get().await()
            if (snap.exists()) toRemoteDoc(id, snap.data.orEmpty()) else null
        }

        override suspend fun put(type: String, id: String, baseRev: Long, deleted: Boolean, data: JsonObject): PutResult = net {
            val ref = col(type).document(id)
            firestore.runTransaction { tx ->
                val snap = tx.get(ref)
                val current = if (snap.exists()) snap.getLong("rev") ?: 0 else 0
                if (current != baseRev) {
                    PutResult.Conflict(toRemoteDoc(id, snap.data.orEmpty()))
                } else {
                    val fields = HashMap<String, Any?>()
                    @Suppress("UNCHECKED_CAST")
                    fields.putAll(toPlain(data) as Map<String, Any?>)
                    fields["rev"] = baseRev + 1
                    fields["deleted"] = deleted
                    fields["updatedAt"] = (data["updatedAt"] as? JsonPrimitive)?.longOrNull ?: System.currentTimeMillis()
                    fields["serverUpdatedAt"] = FieldValue.serverTimestamp()
                    tx.set(ref, fields) // tam yazım: tombstone'da eski içerik kalmaz
                    PutResult.Ok(baseRev + 1)
                }
            }.await()
        }

        override suspend fun changesSince(type: String, after: SyncCursor, limit: Int): List<RemoteDoc> = net {
            var q: Query = col(type).orderBy("serverUpdatedAt").orderBy(FieldPath.documentId())
            if (after.time > 0) {
                q = q.startAfter(com.google.firebase.Timestamp(after.time / 1000, ((after.time % 1000) * 1_000_000).toInt()), after.id)
            }
            q.limit(limit.toLong()).get().await().documents.map { toRemoteDoc(it.id, it.data.orEmpty()) }
        }

        override suspend fun uploadMedia(name: String, file: File, mime: String, resumeSession: String?, onSession: suspend (String) -> Unit) {
            val ref = storage.reference.child("users/$uid/media/$name")
            // Aynı ad daha önce yüklendiyse tekrar gönderilmez.
            val exists = try { ref.metadata.await(); true } catch (e: StorageException) {
                if (e.errorCode == StorageException.ERROR_OBJECT_NOT_FOUND) false else throw mapStorage(e)
            }
            if (exists) return
            checkQuota(file.length())
            val metadata = StorageMetadata.Builder().setContentType(mime).build()
            val task = if (resumeSession != null) {
                ref.putFile(Uri.fromFile(file), metadata, Uri.parse(resumeSession))
            } else {
                ref.putFile(Uri.fromFile(file), metadata)
            }
            var reported: String? = resumeSession
            val sessions = mutableListOf<String>()
            task.addOnProgressListener { snap ->
                val s = snap.uploadSessionUri?.toString()
                if (s != null && s != reported) { reported = s; synchronized(sessions) { sessions += s } }
            }
            try {
                task.await()
            } catch (e: StorageException) {
                synchronized(sessions) { sessions.lastOrNull() }?.let { onSession(it) }
                throw mapStorage(e)
            } catch (e: Exception) {
                synchronized(sessions) { sessions.lastOrNull() }?.let { onSession(it) }
                throw SyncNetworkException("upload", e)
            }
        }

        private suspend fun checkQuota(extra: Long) {
            val ent = backend.entitlement(uid)
            val used = backend.usage(uid).storageBytes
            if (used + extra > ent.quotaBytes) throw QuotaExceededException()
        }

        override suspend fun downloadMedia(name: String, target: File): Boolean {
            target.parentFile?.mkdirs()
            return try {
                storage.reference.child("users/$uid/media/$name").getFile(target).await()
                true
            } catch (e: StorageException) {
                if (e.errorCode == StorageException.ERROR_OBJECT_NOT_FOUND) false else throw mapStorage(e)
            }
        }
    }

    private fun mapStorage(e: StorageException): SyncNetworkException = when (e.errorCode) {
        StorageException.ERROR_QUOTA_EXCEEDED -> QuotaExceededException()
        else -> SyncNetworkException("storage_${e.errorCode}", e)
    }

    private suspend fun <T> net(block: suspend () -> T): T = try {
        block()
    } catch (e: FirebaseFirestoreException) {
        throw SyncNetworkException("firestore_${e.code}", e)
    } catch (e: FirebaseNetworkException) {
        throw SyncNetworkException("network", e)
    }

    private suspend fun <T> mapErrors(block: suspend () -> T): T = try {
        block()
    } catch (e: CloudException) {
        throw e
    } catch (e: FirebaseFunctionsException) {
        throw CloudException(
            when (e.code) {
                FirebaseFunctionsException.Code.PERMISSION_DENIED, FirebaseFunctionsException.Code.UNAUTHENTICATED -> CloudException.Kind.PERMISSION
                FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED -> CloudException.Kind.QUOTA
                FirebaseFunctionsException.Code.DEADLINE_EXCEEDED -> CloudException.Kind.TIMEOUT
                FirebaseFunctionsException.Code.INVALID_ARGUMENT -> CloudException.Kind.INVALID
                FirebaseFunctionsException.Code.UNAVAILABLE -> CloudException.Kind.UNAVAILABLE
                FirebaseFunctionsException.Code.FAILED_PRECONDITION ->
                    when (e.message) {
                        "requires_recent_login" -> CloudException.Kind.RECENT_LOGIN
                        "token_owned_by_other_account" -> CloudException.Kind.OWNED_BY_OTHER_ACCOUNT
                        "refused" -> CloudException.Kind.REFUSED
                        "no_data" -> CloudException.Kind.NO_DATA
                        else -> CloudException.Kind.INVALID
                    }
                else -> CloudException.Kind.UNKNOWN
            },
            e.message, e,
        )
    } catch (e: FirebaseNetworkException) {
        throw CloudException(CloudException.Kind.NETWORK, cause = e)
    } catch (e: FirebaseFirestoreException) {
        throw CloudException(CloudException.Kind.NETWORK, cause = e)
    }

    private fun requireConfigured() {
        if (!configured) throw CloudException(CloudException.Kind.NOT_CONFIGURED)
    }

    companion object {
        const val REGION = "europe-west1"

        fun collectionOf(type: String) = when (type) {
            SyncTriggers.ENTRY -> "entries"
            SyncTriggers.CAPSULE -> "capsules"
            SyncTriggers.EVENT -> "events"
            SyncTriggers.CATEGORY -> "categories"
            SyncTriggers.LINK -> "links"
            else -> error("unknown type $type")
        }

        private val SYSTEM_FIELDS = setOf("rev", "deleted", "serverUpdatedAt")

        fun toRemoteDoc(id: String, fields: Map<String, Any?>): RemoteDoc {
            val ts = fields["serverUpdatedAt"] as? com.google.firebase.Timestamp
            val millis = ts?.let { it.seconds * 1000 + it.nanoseconds / 1_000_000 } ?: 0
            @Suppress("UNCHECKED_CAST")
            val data = toJson(fields.filterKeys { it !in SYSTEM_FIELDS }) as JsonObject
            return RemoteDoc(id, (fields["rev"] as? Number)?.toLong() ?: 0, fields["deleted"] as? Boolean ?: false, data, millis)
        }

        /** Firestore değeri → JSON (Long/Double/Boolean/String/List/Map/null). */
        fun toJson(value: Any?): JsonElement = when (value) {
            null -> JsonNull
            is String -> JsonPrimitive(value)
            is Boolean -> JsonPrimitive(value)
            is Long, is Int -> JsonPrimitive((value as Number).toLong())
            is Number -> JsonPrimitive(value.toDouble())
            is Map<*, *> -> JsonObject(value.entries.associate { (k, v) -> k.toString() to toJson(v) })
            is List<*> -> JsonArray(value.map(::toJson))
            is com.google.firebase.Timestamp -> JsonPrimitive(value.seconds * 1000 + value.nanoseconds / 1_000_000)
            else -> JsonPrimitive(value.toString())
        }

        /** JSON → Firestore/Functions değeri. */
        fun toPlain(e: JsonElement): Any? = when (e) {
            JsonNull -> null
            is JsonObject -> e.mapValues { toPlain(it.value) }
            is JsonArray -> e.map(::toPlain)
            is JsonPrimitive -> when {
                e.isString -> e.content
                e.booleanOrNull != null -> e.booleanOrNull
                e.longOrNull != null -> e.longOrNull
                else -> e.doubleOrNull
            }
        }
    }
}

private fun com.google.firebase.auth.FirebaseUser.toCloudUser() = CloudUser(uid, email, displayName)
