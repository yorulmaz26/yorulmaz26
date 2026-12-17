package com.magiclumos.kararver

import android.content.Context
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.domain.RandomSource
import com.magiclumos.kararver.reminders.InMemoryReviewReminders
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import java.io.File
import java.util.UUID

/** Sıradaki değerleri sırayla döndüren deterministik rastgelelik kaynağı. */
class ScriptedRandom(vararg values: Int) : RandomSource {
    private val queue = ArrayDeque(values.toList())
    var calls = 0
        private set
    override fun nextInt(bound: Int): Int {
        calls++
        val v = queue.removeFirstOrNull() ?: 0
        return v.coerceIn(0, bound - 1)
    }
}

fun inMemoryDb(context: Context = ApplicationProvider.getApplicationContext()): KararVerDatabase =
    Room.inMemoryDatabaseBuilder(context, KararVerDatabase::class.java)
        .allowMainThreadQueries()
        .build()

fun testContainer(
    random: RandomSource = ScriptedRandom(),
    onboardingDone: Boolean = true,
    reminders: InMemoryReviewReminders = InMemoryReviewReminders(),
    clock: () -> Long = System::currentTimeMillis,
): AppContainer {
    val context = ApplicationProvider.getApplicationContext<Context>()
    val file = File(context.cacheDir, "settings-${UUID.randomUUID()}.preferences_pb")
    val store = PreferenceDataStoreFactory.create(scope = CoroutineScope(Dispatchers.IO + SupervisorJob())) { file }
    val container = AppContainer(context, random, inMemoryDb(context), store, reminders, clock)
    if (onboardingDone) kotlinx.coroutines.runBlocking { container.settings.setOnboardingDone(true) }
    return container
}
