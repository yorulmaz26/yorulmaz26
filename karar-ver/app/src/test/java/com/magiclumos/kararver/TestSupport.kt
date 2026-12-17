package com.magiclumos.kararver

import android.app.Activity
import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import com.magiclumos.kararver.billing.BillingGateway
import com.magiclumos.kararver.billing.PurchaseInfo
import com.magiclumos.kararver.billing.PurchaseUpdate
import com.magiclumos.kararver.billing.SubscriptionOffer
import com.magiclumos.kararver.cloud.ApiClient
import com.magiclumos.kararver.cloud.CloudContainer
import com.magiclumos.kararver.cloud.InMemorySessionStore
import com.magiclumos.kararver.cloud.SessionStore
import kotlinx.coroutines.flow.MutableSharedFlow
import okhttp3.OkHttpClient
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

fun tempDataStore(prefix: String): DataStore<Preferences> {
    val context = ApplicationProvider.getApplicationContext<Context>()
    val file = File(context.cacheDir, "$prefix-${UUID.randomUUID()}.preferences_pb")
    return PreferenceDataStoreFactory.create(scope = CoroutineScope(Dispatchers.IO + SupervisorJob())) { file }
}

/** Test için bulut kapsayıcısı: varsayılan olarak backend yok (tamamen çevrimdışı), bellek içi oturum. */
fun testCloud(
    db: KararVerDatabase,
    baseUrl: String = "",
    sessions: SessionStore = InMemorySessionStore(),
    billing: BillingGateway = FakeBilling(),
    clock: () -> Long = System::currentTimeMillis,
    http: OkHttpClient? = null,
): CloudContainer = CloudContainer(
    ApplicationProvider.getApplicationContext(), db, tempDataStore("cloud"), baseUrl, "test-client-id", sessions,
    billingFactory = { billing }, clock = clock, versionCode = 3,
    apiFactory = http?.let { h -> { url, s -> ApiClient(url, s, 3, clock, h) } },
)

fun testContainer(
    random: RandomSource = ScriptedRandom(),
    onboardingDone: Boolean = true,
    reminders: InMemoryReviewReminders = InMemoryReviewReminders(),
    clock: () -> Long = System::currentTimeMillis,
    cloud: ((KararVerDatabase) -> CloudContainer) = { testCloud(it, clock = clock) },
): AppContainer {
    val context = ApplicationProvider.getApplicationContext<Context>()
    val container = AppContainer(context, random, inMemoryDb(context), tempDataStore("settings"), reminders, clock, cloud)
    if (onboardingDone) kotlinx.coroutines.runBlocking { container.settings.setOnboardingDone(true) }
    return container
}

/** Google Play Billing sahtesi: teklifleri, satın alma sonuçlarını ve etkin satın alımları test belirler. */
class FakeBilling(
    var offerList: Result<List<SubscriptionOffer>> = Result.success(
        listOf(SubscriptionOffer("karar_ver_premium", "monthly", "tok-m", "₺49,99", "P1M", "P7D", null)),
    ),
    var active: Result<List<PurchaseInfo>> = Result.success(emptyList()),
) : BillingGateway {
    override val updates = MutableSharedFlow<PurchaseUpdate>(extraBufferCapacity = 8)
    val launched = mutableListOf<SubscriptionOffer>()
    override suspend fun offers(productId: String) = offerList
    override fun launch(activity: Activity, offer: SubscriptionOffer): Int { launched += offer; return 0 }
    override suspend fun activePurchases() = active
}
