package com.magiclumos.kararver

import android.app.Application
import android.content.Context
import com.magiclumos.kararver.reminders.ReviewNotifications

class KararVerApp : Application() {
    lateinit var container: AppContainer
        private set

    override fun onCreate() {
        super.onCreate()
        container = AppContainer(this)
        ReviewNotifications.createChannel(this)
    }
}

val Context.appContainer: AppContainer
    get() = (applicationContext as KararVerApp).container
