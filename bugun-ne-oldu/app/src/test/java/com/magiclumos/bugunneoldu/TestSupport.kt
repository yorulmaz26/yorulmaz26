package com.magiclumos.bugunneoldu

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.magiclumos.bugunneoldu.core.time.FixedAppClock
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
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
) {
    val context: Context = ApplicationProvider.getApplicationContext()
    val clock = MutableClock(instant, zone)
    val appClock = object : com.magiclumos.bugunneoldu.core.time.AppClock() {
        override fun clock(): Clock = clock
    }
    val db: AppDatabase = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
        .allowMainThreadQueries()
        .apply { if (queryContext != null) setQueryCoroutineContext(queryContext) }
        .build()
    val dao = db.journalDao()
    val media = MediaFileStore(context, dispatcher)
    val repo = JournalRepository(db, dao, media, appClock)

    init {
        media.mediaDir.listFiles()?.forEach { it.delete() }
    }

    fun samplePhoto(name: String = "photo.jpg", bytes: Int = 2048): File =
        File(context.cacheDir, name).apply { writeBytes(ByteArray(bytes) { (it % 251).toByte() }) }

    fun close() = db.close()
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
