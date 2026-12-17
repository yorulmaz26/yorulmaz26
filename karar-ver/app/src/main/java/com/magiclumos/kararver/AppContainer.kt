package com.magiclumos.kararver

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.preferencesDataStoreFile
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.data.repo.TemplateRepository
import com.magiclumos.kararver.reminders.ReviewReminders
import com.magiclumos.kararver.reminders.WorkManagerReviewReminders
import com.magiclumos.kararver.data.settings.SettingsRepository
import com.magiclumos.kararver.domain.RandomPicker
import com.magiclumos.kararver.domain.RandomSource
import com.magiclumos.kararver.domain.SecureRandomSource

/**
 * Basit bağımlılık kabı. Proje ölçeğinde Hilt yerine el ile kurulum tercih edildi:
 * daha az derleme adımı ve testlerde kolay değiştirilebilirlik. Uygulama başına tek örnek
 * ([KararVerApp]) oluşturulur; testler kendi örneklerini bellek içi veritabanıyla kurar.
 */
class AppContainer(
    context: Context,
    val randomSource: RandomSource = SecureRandomSource(),
    val database: KararVerDatabase = KararVerDatabase.build(context),
    dataStore: DataStore<Preferences> = PreferenceDataStoreFactory.create { context.preferencesDataStoreFile("settings") },
    val reminders: ReviewReminders = WorkManagerReviewReminders(context.applicationContext),
    val clock: () -> Long = System::currentTimeMillis,
) {
    val decisions = DecisionRepository(database, clock)
    val templates = TemplateRepository(database, clock)
    val settings = SettingsRepository(dataStore)
    val picker = RandomPicker(randomSource)
}
