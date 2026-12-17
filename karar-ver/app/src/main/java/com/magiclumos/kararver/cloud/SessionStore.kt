package com.magiclumos.kararver.cloud

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

@Serializable
data class StoredSession(
    val userId: String,
    val accessToken: String,
    val accessTokenExpiresAt: Long,
    val refreshToken: String,
    val refreshTokenExpiresAt: Long,
)

/** Oturum belirteçlerinin saklandığı yer. Belirteçler asla loglanmaz. */
interface SessionStore {
    suspend fun load(): StoredSession?
    suspend fun save(session: StoredSession)
    suspend fun clear()
}

class InMemorySessionStore(var session: StoredSession? = null) : SessionStore {
    override suspend fun load() = session
    override suspend fun save(session: StoredSession) { this.session = session }
    override suspend fun clear() { session = null }
}

/**
 * Belirteçleri Android Keystore'daki (dışa aktarılamayan) AES-256-GCM anahtarıyla şifreleyerek saklar.
 * Dosya yedeklemeden ve cihaz aktarımından hariç tutulur (res/xml kuralları); anahtar zaten cihazdan çıkamaz.
 */
class KeystoreSessionStore(context: Context) : SessionStore {
    private val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private val json = Json { ignoreUnknownKeys = true }

    override suspend fun load(): StoredSession? = withContext(Dispatchers.IO) {
        val blob = prefs.getString(KEY, null) ?: return@withContext null
        runCatching {
            val raw = Base64.decode(blob, Base64.NO_WRAP)
            val iv = raw.copyOfRange(0, 12)
            val cipher = Cipher.getInstance(TRANSFORMATION)
            cipher.init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, iv))
            json.decodeFromString<StoredSession>(String(cipher.doFinal(raw, 12, raw.size - 12), Charsets.UTF_8))
        }.getOrElse {
            // Anahtar kaybolduysa (ör. kilit ekranı sıfırlandı) oturum sessizce sonlandırılır; yerel veriler etkilenmez.
            prefs.edit().remove(KEY).apply()
            null
        }
    }

    override suspend fun save(session: StoredSession) = withContext(Dispatchers.IO) {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, key())
        val enc = cipher.doFinal(json.encodeToString(StoredSession.serializer(), session).toByteArray(Charsets.UTF_8))
        prefs.edit().putString(KEY, Base64.encodeToString(cipher.iv + enc, Base64.NO_WRAP)).apply()
    }

    override suspend fun clear() = withContext(Dispatchers.IO) { prefs.edit().remove(KEY).apply() }

    private fun key(): SecretKey {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (ks.getEntry(ALIAS, null) as? KeyStore.SecretKeyEntry)?.let { return it.secretKey }
        val gen = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        gen.init(
            KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return gen.generateKey()
    }

    companion object {
        const val PREFS = "session_secure"
        private const val KEY = "session"
        private const val ALIAS = "kararver_session_key"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
    }
}
