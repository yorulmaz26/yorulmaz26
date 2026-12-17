package com.magiclumos.bugunneoldu.data.telemetry

import androidx.test.core.app.ApplicationProvider
import com.magiclumos.bugunneoldu.data.cloud.CloudPrefs
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

private class RecordingBackend : TelemetryBackend {
    val applied = mutableListOf<Pair<Boolean, Boolean>>()
    val logged = mutableListOf<Pair<String, Map<String, String>>>()
    override fun apply(analytics: Boolean, crashReports: Boolean) { applied += analytics to crashReports }
    override fun log(name: String, params: Map<String, String>) { logged += name to params }
}

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
class TelemetryTest {
    private lateinit var prefs: CloudPrefs

    @Before fun setUp() {
        prefs = CloudPrefs(ApplicationProvider.getApplicationContext())
        runBlocking { prefs.clear() }
    }

    @Test fun offByDefault_nothingSent() = runTest(UnconfinedTestDispatcher()) {
        val backend = RecordingBackend()
        val t = Telemetry(prefs, backend, backgroundScope)
        t.start()
        t.event(TelemetryEvent.BackupExported)
        assertTrue(backend.logged.isEmpty())
        assertFalse(prefs.current().analyticsEnabled)
        assertFalse(prefs.current().crashReportsEnabled)
        assertEquals(false to false, backend.applied.last())
    }

    @Test fun optIn_sendsOnlyAllowlistedValues_andOptOutStops() = runTest(UnconfinedTestDispatcher()) {
        val backend = RecordingBackend()
        val t = Telemetry(prefs, backend, backgroundScope)
        t.start()
        t.setPreferences(analytics = true, crashReports = false)
        t.event(TelemetryEvent.AiUsed("SUMMARY"))
        t.event(TelemetryEvent.AiUsed("Bugün denize gittim")) // serbest metin asla gönderilmez
        assertEquals("ai_used" to mapOf("task" to "SUMMARY"), backend.logged[0])
        assertEquals("ai_used" to emptyMap<String, String>(), backend.logged[1])

        t.setPreferences(analytics = false, crashReports = false)
        t.event(TelemetryEvent.BackupExported)
        assertEquals(2, backend.logged.size)
        assertEquals(false to false, backend.applied.last())
    }

    @Test fun crashReports_independentOfAnalytics() = runTest(UnconfinedTestDispatcher()) {
        val backend = RecordingBackend()
        val t = Telemetry(prefs, backend, backgroundScope)
        t.setPreferences(analytics = false, crashReports = true)
        assertEquals(false to true, backend.applied.last())
        t.event(TelemetryEvent.CloudEnabled)
        assertTrue(backend.logged.isEmpty())
    }
}
