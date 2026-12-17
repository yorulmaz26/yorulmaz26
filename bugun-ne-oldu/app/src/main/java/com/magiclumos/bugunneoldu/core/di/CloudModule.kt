package com.magiclumos.bugunneoldu.core.di

import android.content.Context
import com.magiclumos.bugunneoldu.data.billing.BillingGateway
import com.magiclumos.bugunneoldu.data.billing.PlayBillingGateway
import com.magiclumos.bugunneoldu.data.cloud.CloudServices
import com.magiclumos.bugunneoldu.data.telemetry.FirebaseTelemetryBackend
import com.magiclumos.bugunneoldu.data.telemetry.TelemetryBackend
import com.magiclumos.bugunneoldu.data.cloud.FirebaseCloudServices
import com.magiclumos.bugunneoldu.data.cloud.SyncScheduler
import com.magiclumos.bugunneoldu.data.cloud.WorkManagerSyncScheduler
import dagger.Binds
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object CloudModule {
    /** google-services.json yoksa configured=false olur ve tüm bulut çağrıları NOT_CONFIGURED hatası verir. */
    @Provides @Singleton
    fun cloudServices(@ApplicationContext context: Context): CloudServices = FirebaseCloudServices(context)
}

@Module
@InstallIn(SingletonComponent::class)
abstract class CloudBindings {
    @Binds abstract fun syncScheduler(impl: WorkManagerSyncScheduler): SyncScheduler
    @Binds abstract fun billingGateway(impl: PlayBillingGateway): BillingGateway
    @Binds abstract fun telemetryBackend(impl: FirebaseTelemetryBackend): TelemetryBackend
}
