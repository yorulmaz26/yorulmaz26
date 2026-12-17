package com.magiclumos.bugunneoldu

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.magiclumos.bugunneoldu.core.time.FixedAppClock
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.PreMigrationBackup
import com.magiclumos.bugunneoldu.data.media.AudioRecorderEngine
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.data.media.MediaInspector
import com.magiclumos.bugunneoldu.data.media.VideoInfo
import com.magiclumos.bugunneoldu.data.repo.CapsuleRepository
import com.magiclumos.bugunneoldu.data.repo.EventRepository
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import java.io.File
import java.time.Clock
import java.time.Instant
import java.time.ZoneId
import kotlin.coroutines.CoroutineContext
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers

/** Testler için gerçek Room (bellek içi), gerçek dosya deposu ve sabit saat. */
class TestEnv(
    zone: ZoneId = ZoneId.of("Europe/Istanbul"),
    instant: Instant = Instant.parse("2026-12-17T10:00:00Z"),
    dispatcher: CoroutineDispatcher = Dispatchers.IO,
    queryContext: CoroutineContext? = null,
    /** İkinci bir "cihaz" için ayrı dosya klasörü (ör. senkron testleri). */
    deviceName: String? = null,
) {
    val context: Context = ApplicationProvider.getApplicationContext<Context>().let { base ->
        if (deviceName == null) base else object : android.content.ContextWrapper(base) {
            override fun getFilesDir() = File(base.filesDir, deviceName).apply { mkdirs() }
            override fun getCacheDir() = File(base.cacheDir, deviceName).apply { mkdirs() }
            override fun getApplicationContext(): Context = this
        }
    }
    val clock = MutableClock(instant, zone)
    val appClock = object : com.magiclumos.bugunneoldu.core.time.AppClock() {
        override fun clock(): Clock = clock
    }
    val db: AppDatabase = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
        .allowMainThreadQueries()
        .addCallback(com.magiclumos.bugunneoldu.data.db.SyncTriggers.callback)
        .apply { if (queryContext != null) setQueryCoroutineContext(queryContext) }
        .build()
    val dao = db.journalDao()
    val inspector = FakeMediaInspector()
    val media = MediaFileStore(context, dispatcher, inspector)
    val preMigrationBackup = PreMigrationBackup(context, "unused-test.db", AppDatabase.VERSION)
    val repo = JournalRepository(db, dao, db.capsuleDao(), db.eventDao(), media, preMigrationBackup, appClock)
    var capsuleReschedules = 0
    val capsules = CapsuleRepository(db.capsuleDao(), media, appClock) { capsuleReschedules++ }
    val events = EventRepository(db, db.eventDao(), media, appClock)

    init {
        media.mediaDir.listFiles()?.forEach { it.delete() }
    }

    fun samplePhoto(name: String = "photo.jpg", bytes: Int = 2048): File =
        File(context.cacheDir, name).apply { writeBytes(ByteArray(bytes) { (it % 251).toByte() }) }

    fun close() = db.close()
}

/** MediaMetadataRetriever Robolectric'te çalışmadığı için: dosya adı/içeriğine göre davranan sahte denetleyici. */
class FakeMediaInspector : MediaInspector {
    var videoDurationMs: Long? = 12_000
    var isVideo: (File) -> Boolean = { true }
    var thumbnailOk = true
    var audioDuration: Long? = 5_000

    override fun inspectVideo(file: File): VideoInfo? = if (isVideo(file)) VideoInfo(videoDurationMs, 1920, 1080) else null
    override fun createVideoThumbnail(video: File, target: File, maxSize: Int): Boolean {
        if (!thumbnailOk) return false
        target.writeBytes(ByteArray(64) { 7 })
        return true
    }
    override fun audioDurationMs(file: File): Long? = audioDuration
}

/** Sahte kayıt motoru: başlatıldığında çıktı dosyasına veri yazar; geri çağrılar testten tetiklenir. */
class FakeAudioRecorderEngine : AudioRecorderEngine {
    var failOnStart = false
    var stopResult = true
    var started = 0
    var released = 0
    var output: File? = null
    var onLimit: (() -> Unit)? = null
    var onInterrupt: (() -> Unit)? = null

    override fun start(output: File, maxDurationMs: Int, maxBytes: Long, onLimitReached: () -> Unit, onInterrupted: () -> Unit) {
        if (failOnStart) throw IllegalStateException("mikrofon meşgul")
        started++
        this.output = output
        output.writeBytes(ByteArray(4096) { (it % 127).toByte() })
        onLimit = onLimitReached
        onInterrupt = onInterrupted
    }
    override fun stop(): Boolean = stopResult.also { output = null }
    override fun maxAmplitude(): Int = 16000
    override fun release() {
        released++
    }
}

class MutableClock(var instant: Instant, private val zoneId: ZoneId) : Clock() {
    override fun getZone(): ZoneId = zoneId
    override fun withZone(zone: ZoneId): Clock = MutableClock(instant, zone)
    override fun instant(): Instant = instant
    fun advanceMillis(ms: Long) {
        instant = instant.plusMillis(ms)
    }
}

@Suppress("unused")
private val unusedFixed = FixedAppClock::class
