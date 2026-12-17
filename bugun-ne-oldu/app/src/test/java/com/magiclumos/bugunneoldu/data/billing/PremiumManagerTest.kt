package com.magiclumos.bugunneoldu.data.billing

import android.app.Activity
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.cloud.CloudException
import com.magiclumos.bugunneoldu.data.cloud.CloudPrefs
import com.magiclumos.bugunneoldu.data.cloud.CloudSyncManager
import com.magiclumos.bugunneoldu.data.cloud.Entitlement
import com.magiclumos.bugunneoldu.data.cloud.FakeCloudServices
import com.magiclumos.bugunneoldu.data.cloud.FakeSyncScheduler
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.runTest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner

class FakeBillingGateway : BillingGateway {
    val flow = MutableSharedFlow<PurchaseEvent>(extraBufferCapacity = 8)
    override val events = flow
    var offerList = listOf(
        PremiumOffer(PREMIUM_PRODUCT_ID, "monthly", null, "tok-m", "₺49,99", "P1M", "P7D", null, null, 0),
    )
    var offersError: BillingError? = null
    var owned = mutableListOf<StorePurchase>()
    val launches = mutableListOf<Pair<PremiumOffer, String>>()
    /** launch sonrası Play'in ne döndüreceği; null ise kullanıcı ekranda kalır. */
    var onLaunch: ((String) -> PurchaseEvent)? = null

    override suspend fun offers(): List<PremiumOffer> { offersError?.let { throw BillingException(it) }; return offerList }
    override suspend fun launch(activity: Activity, offer: PremiumOffer, obfuscatedAccountId: String) {
        launches += offer to obfuscatedAccountId
        onLaunch?.let { flow.emit(it(obfuscatedAccountId)) }
    }
    override suspend fun activePurchases() = owned.toList()
}

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
class PremiumManagerTest {
    private lateinit var env: TestEnv
    private lateinit var cloud: FakeCloudServices
    private lateinit var billing: FakeBillingGateway
    private lateinit var prefs: CloudPrefs
    private lateinit var sync: CloudSyncManager
    private var billingCreated = false
    private lateinit var activity: Activity

    private val active = Entitlement(true, "ACTIVE", 2_000_000_000_000, true, 50L shl 30)
    private val expired = Entitlement(false, "EXPIRED", 1_000, false, Entitlement.FREE_QUOTA_BYTES)

    @Before fun setUp() {
        activity = Robolectric.buildActivity(Activity::class.java).get()
        env = TestEnv()
        cloud = FakeCloudServices()
        billing = FakeBillingGateway()
        prefs = CloudPrefs(env.context)
        runBlocking { prefs.clear() }
        sync = CloudSyncManager(cloud, env.db, env.media, prefs, env.appClock, FakeSyncScheduler())
    }

    @After fun tearDown() = env.close()

    private fun TestScope.manager() = PremiumManager(cloud, sync, { billingCreated = true; billing }, backgroundScope)

    /** Satın alma sonucu Play dinleyicisinden eşzamansız gelir; ara aşamalar bitene kadar bekle. */
    private suspend fun PremiumManager.settled(): PremiumState =
        state.first { it.phase != PremiumPhase.Purchasing && it.phase != PremiumPhase.Verifying }

    private fun purchase(token: String, account: String? = PremiumManager.accountIdFor("uid-1"), state: StorePurchaseState = StorePurchaseState.PURCHASED) =
        StorePurchase(token, listOf(PREMIUM_PRODUCT_ID), state, acknowledged = false, obfuscatedAccountId = account)

    @Test fun accountId_matchesBackendHash() {
        // Arka uçtaki obfuscatedAccountId("uid-1") (Node crypto ile hesaplandı).
        assertEquals("4020b9b1de4e964fcb588c36c887be88b27bf8324ab3e1ecbf4d0c7122892e61", PremiumManager.accountIdFor("uid-1"))
    }

    @Test fun notConfigured_neverCreatesBillingClient() = runTest(UnconfinedTestDispatcher()) {
        cloud.configured = false
        val m = manager()
        m.loadOffers()
        m.buy(activity, billing.offerList.first())
        val s = m.settled()
        assertEquals(PremiumError.NOT_CONFIGURED, s.offersError)
        assertEquals(PremiumPhase.Failed(PremiumError.NOT_CONFIGURED), s.phase)
        assertFalse(billingCreated)
    }

    @Test fun offers_comeFromPlay_andErrorsAreReported() = runTest(UnconfinedTestDispatcher()) {
        val m = manager()
        m.loadOffers()
        assertEquals("₺49,99", m.settled().offers.single().formattedPrice)
        billing.offersError = BillingError.UNAVAILABLE
        m.loadOffers()
        assertEquals(PremiumError.BILLING_UNAVAILABLE, m.settled().offersError)
    }

    @Test fun buy_signsIn_launchesWithHashedAccount_andGrantsOnlyAfterServerVerify() = runTest(UnconfinedTestDispatcher()) {
        cloud.verify = { active }
        billing.onLaunch = { acc -> PurchaseEvent.Updated(listOf(purchase("token-1234567", acc))) }
        val m = manager()
        m.buy(activity, billing.offerList.first())

        assertEquals(1, cloud.signInCalls)
        assertEquals(PremiumManager.accountIdFor("uid-1"), billing.launches.single().second)
        assertFalse("uid kendisi Play'e gönderilmez", billing.launches.single().second.contains("uid-1"))
        assertEquals(listOf("token-1234567"), cloud.verifiedTokens)
        val s = m.settled()
        assertEquals(PremiumPhase.Success, s.phase)
        assertTrue(s.entitlement.premium)
        assertTrue(s.premiumActive)
        assertEquals(active.expiryTime, prefs.current().premiumUntil)
        // Giriş bulut yedeklemeyi kendiliğinden açmaz.
        assertFalse(prefs.current().cloudEnabled)
    }

    @Test fun signInCancelled_noPurchaseFlow() = runTest(UnconfinedTestDispatcher()) {
        cloud.signInError = CloudException(CloudException.Kind.CANCELLED)
        val m = manager()
        m.buy(activity, billing.offerList.first())
        assertTrue(billing.launches.isEmpty())
        assertEquals(PremiumPhase.Failed(PremiumError.SIGN_IN_CANCELLED), m.settled().phase)
    }

    @Test fun pendingPurchase_grantsNothing() = runTest(UnconfinedTestDispatcher()) {
        billing.onLaunch = { acc -> PurchaseEvent.Updated(listOf(purchase("token-pending1", acc, StorePurchaseState.PENDING))) }
        val m = manager()
        m.buy(activity, billing.offerList.first())
        val s = m.settled()
        assertEquals(PremiumPhase.Pending, s.phase)
        assertTrue(cloud.verifiedTokens.isEmpty())
        assertFalse(s.premiumActive)
    }

    @Test fun userCancel_changesNothing() = runTest(UnconfinedTestDispatcher()) {
        billing.onLaunch = { PurchaseEvent.Canceled }
        val m = manager()
        m.buy(activity, billing.offerList.first())
        val s = m.settled()
        assertEquals(PremiumPhase.Canceled, s.phase)
        assertFalse(s.premiumActive)
        assertNull(prefs.current().premiumUntil)
    }

    @Test fun serverSaysInactive_isNotPremium() = runTest(UnconfinedTestDispatcher()) {
        cloud.verify = { expired }
        billing.onLaunch = { acc -> PurchaseEvent.Updated(listOf(purchase("token-expired1", acc))) }
        val m = manager()
        m.buy(activity, billing.offerList.first())
        val s = m.settled()
        assertEquals(PremiumPhase.Failed(PremiumError.NOT_ACTIVE), s.phase)
        assertFalse(s.premiumActive)
    }

    @Test fun purchaseOfOtherAccount_isNotVerifiedHere() = runTest(UnconfinedTestDispatcher()) {
        billing.owned += purchase("token-other123", account = PremiumManager.accountIdFor("someone-else"))
        val m = manager()
        m.restore(activity)
        assertTrue(cloud.verifiedTokens.isEmpty())
        assertEquals(PremiumPhase.Failed(PremiumError.OWNED_BY_OTHER_ACCOUNT), m.settled().phase)
    }

    @Test fun serverRejectsTokenBoundElsewhere() = runTest(UnconfinedTestDispatcher()) {
        cloud.verify = { throw CloudException(CloudException.Kind.OWNED_BY_OTHER_ACCOUNT) }
        billing.owned += purchase("token-bound123", account = null)
        val m = manager()
        m.restore(activity)
        assertEquals(PremiumPhase.Failed(PremiumError.OWNED_BY_OTHER_ACCOUNT), m.settled().phase)
        assertFalse(m.settled().premiumActive)
    }

    @Test fun restore_onNewDevice_verifiesExistingSubscription() = runTest(UnconfinedTestDispatcher()) {
        cloud.verify = { active }
        billing.owned += purchase("token-restore1")
        val m = manager()
        m.restore(activity)
        assertEquals(listOf("token-restore1"), cloud.verifiedTokens)
        assertEquals(PremiumPhase.Success, m.settled().phase)
    }

    @Test fun restore_nothingFound() = runTest(UnconfinedTestDispatcher()) {
        val m = manager()
        m.restore(activity)
        assertEquals(PremiumPhase.NothingToRestore, m.settled().phase)
    }

    @Test fun alreadyOwned_triggersRestore() = runTest(UnconfinedTestDispatcher()) {
        cloud.verify = { active }
        billing.owned += purchase("token-owned123")
        billing.onLaunch = { PurchaseEvent.AlreadyOwned }
        val m = manager()
        m.buy(activity, billing.offerList.first())
        assertEquals(listOf("token-owned123"), cloud.verifiedTokens)
        assertTrue(m.settled().premiumActive)
    }

    @Test fun refundOrExpiry_fromServer_endsPremium_withoutTouchingData() = runTest(UnconfinedTestDispatcher()) {
        env.repo.createEntry(com.magiclumos.bugunneoldu.data.repo.EntryDraft(title = "Kalıcı anı", entryDate = java.time.LocalDate.of(2026, 1, 5)), isDraft = false)
        cloud.verify = { active }
        billing.owned += purchase("token-refund12")
        val m = manager()
        m.restore(activity)
        assertTrue(m.settled().premiumActive)

        // Play iade etti (RTDN sunucu yetkisini düşürdü); uygulama açılışında tazelenir.
        cloud.serverEntitlement = Entitlement(false, "REVOKED", null, false, Entitlement.FREE_QUOTA_BYTES)
        billing.owned.clear()
        m.syncOnStart()
        assertFalse(m.settled().premiumActive)
        assertNull(prefs.current().premiumUntil)
        assertEquals(1, env.dao.entryCount())
    }

    @Test fun graceAndCanceled_stayPremiumUntilServerSaysOtherwise() = runTest(UnconfinedTestDispatcher()) {
        cloud.auth.user.value = cloud.signInUser
        cloud.serverEntitlement = active.copy(state = "IN_GRACE_PERIOD")
        val m = manager()
        m.syncOnStart()
        assertTrue(m.settled().premiumActive)
        cloud.serverEntitlement = Entitlement(false, "ON_HOLD", null, false, Entitlement.FREE_QUOTA_BYTES)
        m.syncOnStart()
        assertEquals("ON_HOLD", m.settled().entitlement.state)
        assertFalse(m.settled().premiumActive)
    }

    @Test fun signOut_clearsCachedPremium() = runTest(UnconfinedTestDispatcher()) {
        cloud.verify = { active }
        billing.owned += purchase("token-signout1")
        val m = manager()
        m.restore(activity)
        assertNotNull(prefs.current().premiumUntil)
        sync.signOut()
        assertFalse(m.settled().premiumActive)
    }
}
