package com.magiclumos.bugunneoldu.security

import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** Robolectric'te Android Keystore yoktur; cihaz anahtarı yerine sabit anahtarlı HMAC kullanılır. */
private class FakeDeviceSecret(seed: String = "device-1") : DeviceSecret {
    private val key = SecretKeySpec(seed.toByteArray(), "HmacSHA256")
    override fun mac(data: ByteArray): ByteArray = Mac.getInstance("HmacSHA256").apply { init(key) }.doFinal(data)
}

@RunWith(RobolectricTestRunner::class)
class AppLockTest {
    private val env = TestEnv()
    private val settings = SettingsRepository(env.context)
    private val hasher = PinHasher(FakeDeviceSecret())
    private val manager = AppLockManager(
        settings, hasher, env.appClock, CoroutineScope(SupervisorJob() + Dispatchers.Unconfined), Dispatchers.Unconfined,
    )

    @Before fun reset() = runTest { settings.disableLock() }

    @Test fun pinIsNeverStoredInPlainText() = runTest {
        val stored = hasher.hash("1234".toCharArray(), iterations = 1000)
        assertFalse(stored.hash.contains("1234"))
        assertTrue(hasher.verify("1234".toCharArray(), stored))
        assertFalse(hasher.verify("1235".toCharArray(), stored))
        // Aynı PIN farklı tuzla farklı özet verir.
        assertNotEquals(stored.hash, hasher.hash("1234".toCharArray(), iterations = 1000).hash)
    }

    @Test fun hashFromAnotherDeviceDoesNotVerify() {
        val stored = hasher.hash("1234".toCharArray(), iterations = 1000)
        val otherDevice = PinHasher(FakeDeviceSecret("device-2"))
        assertFalse(otherDevice.verify("1234".toCharArray(), stored))
    }

    @Test fun pinValidation() {
        assertTrue(PinHasher.isValidPin("1234"))
        assertTrue(PinHasher.isValidPin("123456"))
        assertFalse(PinHasher.isValidPin("123"))
        assertFalse(PinHasher.isValidPin("1234567"))
        assertFalse(PinHasher.isValidPin("12a4"))
    }

    @Test fun lockFlow_enable_unlock_wrongAttempts_lockout() = runTest {
        manager.start()
        // DataStore gerçek G/Ç iş parçacığında okunur: zaman aşımı sanal değil gerçek zamanla ölçülmeli.
        withContext(Dispatchers.Default.limitedParallelism(1)) { withTimeout(5_000) { manager.ready.first { it } } }
        manager.enable("2468")
        assertTrue(settings.current().appLockEnabled)
        assertFalse(manager.locked.value, "kilit yeni açıldığında kullanıcı içeride kalır")

        manager.onStop(androidx.lifecycle.ProcessLifecycleOwner.get())
        assertTrue(manager.locked.value, "arka plana geçince kilitlenmeli")

        assertIs<UnlockResult.Wrong>(manager.unlockWithPin("0000"))
        assertTrue(manager.locked.value)
        assertEquals(UnlockResult.Success, manager.unlockWithPin("2468"))
        assertFalse(manager.locked.value)

        manager.onStop(androidx.lifecycle.ProcessLifecycleOwner.get())
        repeat(4) { assertIs<UnlockResult.Wrong>(manager.unlockWithPin("1111")) }
        assertIs<UnlockResult.LockedOut>(manager.unlockWithPin("1111"))
        // Bekleme süresince doğru PIN bile kabul edilmez.
        assertIs<UnlockResult.LockedOut>(manager.unlockWithPin("2468"))
        env.clock.advanceMillis(31_000)
        assertEquals(UnlockResult.Success, manager.unlockWithPin("2468"))
    }

    @Test fun suppressedLockSurvivesSystemPicker() = runTest {
        manager.start()
        // DataStore gerçek G/Ç iş parçacığında okunur: zaman aşımı sanal değil gerçek zamanla ölçülmeli.
        withContext(Dispatchers.Default.limitedParallelism(1)) { withTimeout(5_000) { manager.ready.first { it } } }
        manager.enable("2468")
        manager.suppressNextLock()
        manager.onStop(androidx.lifecycle.ProcessLifecycleOwner.get())
        assertFalse(manager.locked.value, "fotoğraf seçiciden dönüşte kilit sorulmamalı")
        manager.onStart(androidx.lifecycle.ProcessLifecycleOwner.get())
        manager.onStop(androidx.lifecycle.ProcessLifecycleOwner.get())
        assertTrue(manager.locked.value, "muafiyet yalnızca bir kez geçerli")
    }

    @Test fun disableRemovesPinData() = runTest {
        manager.enable("2468")
        manager.disable()
        assertFalse(settings.current().appLockEnabled)
        assertEquals(null, settings.storedPin())
    }
}
