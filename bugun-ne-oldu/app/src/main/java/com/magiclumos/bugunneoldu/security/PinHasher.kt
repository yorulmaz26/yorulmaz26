package com.magiclumos.bugunneoldu.security

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import com.magiclumos.bugunneoldu.data.settings.StoredPin
import java.security.KeyStore
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.KeyGenerator
import javax.crypto.Mac
import javax.crypto.SecretKey
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import javax.inject.Inject
import javax.inject.Singleton

/** Cihaza bağlı gizli anahtarla HMAC. Gerçek uygulamada anahtar Android Keystore'dadır ve dışarı çıkarılamaz. */
fun interface DeviceSecret {
    fun mac(data: ByteArray): ByteArray
}

/** Android Keystore'da üretilen, dışa aktarılamayan HMAC-SHA256 anahtarı. */
@Singleton
class KeystoreDeviceSecret @Inject constructor() : DeviceSecret {
    override fun mac(data: ByteArray): ByteArray {
        val mac = Mac.getInstance("HmacSHA256")
        mac.init(key())
        return mac.doFinal(data)
    }

    private fun key(): SecretKey {
        val ks = KeyStore.getInstance(PROVIDER).apply { load(null) }
        (ks.getEntry(ALIAS, null) as? KeyStore.SecretKeyEntry)?.let { return it.secretKey }
        val gen = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_HMAC_SHA256, PROVIDER)
        gen.init(KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_SIGN).build())
        return gen.generateKey()
    }

    private companion object {
        const val PROVIDER = "AndroidKeyStore"
        const val ALIAS = "bno_app_lock_pin_v1"
    }
}

/**
 * PIN asla düz metin saklanmaz: PBKDF2-HMAC-SHA256 (rastgele tuz, yüksek tekrar) ile türetilir,
 * ardından Keystore'daki cihaza bağlı anahtarla HMAC'lenir. Böylece ayar dosyası kopyalansa bile
 * başka cihazda kaba kuvvetle PIN denenemez. Kendi algoritmamız yoktur; yalnızca standart JCA API'leri kullanılır.
 */
@Singleton
class PinHasher @Inject constructor(private val deviceSecret: DeviceSecret) {

    fun hash(pin: CharArray, iterations: Int = DEFAULT_ITERATIONS): StoredPin {
        val salt = ByteArray(16).also { SecureRandom().nextBytes(it) }
        val digest = derive(pin, salt, iterations)
        return StoredPin(encode(salt), encode(digest), iterations)
    }

    fun verify(pin: CharArray, stored: StoredPin): Boolean {
        val salt = decode(stored.salt)
        val expected = decode(stored.hash)
        val actual = derive(pin, salt, stored.iterations)
        return MessageDigest.isEqual(expected, actual)
    }

    private fun derive(pin: CharArray, salt: ByteArray, iterations: Int): ByteArray {
        val spec = PBEKeySpec(pin, salt, iterations, 256)
        try {
            val stretched = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).encoded
            return deviceSecret.mac(stretched)
        } finally {
            spec.clearPassword()
        }
    }

    private fun encode(b: ByteArray) = Base64.encodeToString(b, Base64.NO_WRAP)
    private fun decode(s: String) = Base64.decode(s, Base64.NO_WRAP)

    companion object {
        const val DEFAULT_ITERATIONS = 120_000
        const val MIN_LENGTH = 4
        const val MAX_LENGTH = 6
        fun isValidPin(pin: String) = pin.length in MIN_LENGTH..MAX_LENGTH && pin.all { it in '0'..'9' }
    }
}
