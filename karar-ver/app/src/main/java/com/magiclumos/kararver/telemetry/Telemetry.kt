package com.magiclumos.kararver.telemetry

import android.os.Build
import com.magiclumos.kararver.cloud.ApiClient
import com.magiclumos.kararver.cloud.CloudPrefs
import com.magiclumos.kararver.cloud.ErrorReport
import com.magiclumos.kararver.cloud.TelemetryBatch
import com.magiclumos.kararver.cloud.TelemetryEvent
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.Json
import java.io.File
import java.security.MessageDigest

/**
 * Yalnızca kullanıcı onay verdiyse çalışan, en aza indirilmiş analitik. Olaylar sabit bir izin listesinden seçilir
 * ve hiçbir zaman karar başlığı, seçenek, not gibi serbest metin içermez. Hesap kimliği eklenmez.
 */
class Telemetry(
    private val api: ApiClient?,
    private val prefs: CloudPrefs,
    private val versionCode: Int,
) {
    private val queue = ArrayDeque<TelemetryEvent>()

    /** İzin listesi: olay adı → izinli özellik adları ve değerleri. */
    private val allowed: Map<String, Map<String, Set<String>>> = mapOf(
        "app_open" to emptyMap(),
        "decision_saved" to mapOf("type" to setOf("QUICK_PICK", "YES_NO", "COMPARE", "PROS_CONS")),
        "template_used" to mapOf("kind" to setOf("QUICK_PICK", "COMPARE", "PROS_CONS")),
        "ai_requested" to mapOf("task" to setOf("options", "pros_cons", "criteria", "summary")),
        "sync_completed" to mapOf("result" to setOf("success", "conflict", "error")),
        "purchase_flow" to mapOf("step" to setOf("view", "start", "success", "pending", "cancel", "error")),
    )

    @Synchronized
    fun track(name: String, props: Map<String, String> = emptyMap()) {
        val spec = allowed[name] ?: return
        val clean = props.filter { (k, v) -> spec[k]?.contains(v) == true }
        if (queue.size < 100) queue.addLast(TelemetryEvent(name, clean))
    }

    suspend fun flush() {
        val a = api ?: return
        val events = synchronized(this) { queue.toList().also { queue.clear() } }
        if (events.isEmpty() || !prefs.current().analyticsConsent) return
        runCatching {
            a.post("/v1/telemetry/events", TelemetryBatch(prefs.installId(), versionCode, events), TelemetryBatch.serializer(), Unit.serializer(), auth = false)
        }
    }
}

/**
 * Çökme bilgisini yerelde (yalnızca istisna türü ve yığın özetinin SHA-256'sı) saklar; mesaj veya kullanıcı
 * içeriği tutulmaz. Onay varsa bir sonraki açılışta gönderilir, yoksa silinir.
 */
class CrashReporter(
    private val dir: File,
    private val api: ApiClient?,
    private val prefs: CloudPrefs,
    private val versionCode: Int,
) {
    @Serializable data class Pending(val errorType: String, val stackHash: String)
    private val file get() = File(dir, "pending_crash.json")
    private val json = Json { ignoreUnknownKeys = true }

    fun install() {
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { t, e ->
            runCatching { file.writeText(json.encodeToString(Pending.serializer(), summarize(e))) }
            previous?.uncaughtException(t, e)
        }
    }

    suspend fun flush() {
        val f = file
        if (!f.exists()) return
        val pending = runCatching { json.decodeFromString(Pending.serializer(), f.readText()) }.getOrNull()
        f.delete()
        val a = api ?: return
        if (pending == null || !prefs.current().analyticsConsent) return
        runCatching {
            a.post(
                "/v1/telemetry/errors",
                ErrorReport(prefs.installId(), versionCode, Build.VERSION.SDK_INT, pending.errorType, pending.stackHash),
                ErrorReport.serializer(), Unit.serializer(), auth = false,
            )
        }
    }

    companion object {
        /** Yalnızca sınıf/metot adlarından (satır numarası ve mesaj olmadan) türetilen özet. */
        fun summarize(e: Throwable): Pending {
            val frames = e.stackTrace.take(15).joinToString("|") { "${it.className}.${it.methodName}" }
            val digest = MessageDigest.getInstance("SHA-256").digest(frames.toByteArray())
            return Pending(e.javaClass.name.take(100), digest.joinToString("") { "%02x".format(it) })
        }
    }
}
