package com.magiclumos.bugunneoldu.core.di

import android.content.Context
import androidx.room.Room
import com.magiclumos.bugunneoldu.data.db.AppDatabase
import com.magiclumos.bugunneoldu.data.db.JournalDao
import com.magiclumos.bugunneoldu.data.db.Migrations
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
            .build()

    @Provides
    fun journalDao(db: AppDatabase): JournalDao = db.journalDao()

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
