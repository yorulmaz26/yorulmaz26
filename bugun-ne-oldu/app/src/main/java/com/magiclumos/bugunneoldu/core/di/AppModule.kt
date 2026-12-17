package com.magiclumos.bugunneoldu.core.di

import android.content.Context
import androidx.room.Room
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import androidx.sqlite.db.framework.FrameworkSQLiteOpenHelperFactory
import com.magiclumos.bugunneoldu.data.db.BackupBeforeOpenFactory
import com.magiclumos.bugunneoldu.data.db.CapsuleDao
import com.magiclumos.bugunneoldu.data.db.EventDao
import com.magiclumos.bugunneoldu.data.db.JournalDao
import com.magiclumos.bugunneoldu.data.db.PreMigrationBackup
import com.magiclumos.bugunneoldu.data.db.StatsDao
import com.magiclumos.bugunneoldu.data.db.Migrations
import com.magiclumos.bugunneoldu.data.db.SyncTriggers
import com.magiclumos.bugunneoldu.capsule.CapsuleScheduler
import com.magiclumos.bugunneoldu.data.media.AndroidMediaInspector
import com.magiclumos.bugunneoldu.data.repo.CapsuleScheduleHook
import com.magiclumos.bugunneoldu.data.media.AudioRecorderEngine
import com.magiclumos.bugunneoldu.data.media.MediaRecorderEngine
import com.magiclumos.bugunneoldu.data.media.MediaInspector
import com.magiclumos.bugunneoldu.security.DeviceSecret
import com.magiclumos.bugunneoldu.security.KeystoreDeviceSecret
import dagger.Binds
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob

@Module
@InstallIn(SingletonComponent::class)
object AppModule {

    @Provides
    @Singleton
    fun database(@ApplicationContext context: Context): AppDatabase =
        Room.databaseBuilder(context, AppDatabase::class.java, AppDatabase.NAME)
            .addMigrations(*Migrations.ALL)
            .addCallback(SyncTriggers.callback)
            .openHelperFactory(BackupBeforeOpenFactory(FrameworkSQLiteOpenHelperFactory(), preMigrationBackup(context)))
            .build()

    @Provides
    fun preMigrationBackup(@ApplicationContext context: Context): PreMigrationBackup =
        PreMigrationBackup(context, AppDatabase.NAME, AppDatabase.VERSION)

    @Provides
    fun journalDao(db: AppDatabase): JournalDao = db.journalDao()

    @Provides
    fun capsuleDao(db: AppDatabase): CapsuleDao = db.capsuleDao()

    @Provides
    fun eventDao(db: AppDatabase): EventDao = db.eventDao()

    @Provides
    fun statsDao(db: AppDatabase): StatsDao = db.statsDao()

    @Provides
    @IoDispatcher
    fun ioDispatcher(): CoroutineDispatcher = Dispatchers.IO

    @Provides
    @Singleton
    @ApplicationScope
    fun applicationScope(): CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
}

@Module
@InstallIn(SingletonComponent::class)
abstract class BindingsModule {
    @Binds
    abstract fun deviceSecret(impl: KeystoreDeviceSecret): DeviceSecret
}

@Module
@InstallIn(SingletonComponent::class)
abstract class MediaModule {
    @Binds
    abstract fun mediaInspector(impl: AndroidMediaInspector): MediaInspector

    @Binds
    abstract fun capsuleScheduleHook(impl: CapsuleScheduler): CapsuleScheduleHook

    /** Kapsamsız: her editör kendi kayıt motorunu alır. */
    @Binds
    abstract fun audioRecorderEngine(impl: MediaRecorderEngine): AudioRecorderEngine
}
