package com.magiclumos.bugunneoldu.data.billing

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClient.BillingResponseCode
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import com.android.billingclient.api.queryProductDetails
import com.android.billingclient.api.queryPurchasesAsync
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.channels.BufferOverflow
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeout

/**
 * Google Play Billing Library 9 uygulaması. Satın almayı burada ONAYLAMAZ (acknowledge): onay, sunucu Play'den
 * doğruladıktan sonra sunucuda yapılır. Böylece doğrulanmamış bir satın alma asla kalıcılaşmaz.
 */
@Singleton
class PlayBillingGateway @Inject constructor(@ApplicationContext context: Context) : BillingGateway {

    private val eventFlow = MutableSharedFlow<PurchaseEvent>(extraBufferCapacity = 16, onBufferOverflow = BufferOverflow.DROP_OLDEST)
    override val events: Flow<PurchaseEvent> = eventFlow.asSharedFlow()

    private val listener = PurchasesUpdatedListener { result, purchases ->
        eventFlow.tryEmit(
            when (result.responseCode) {
                BillingResponseCode.OK -> PurchaseEvent.Updated(purchases.orEmpty().map { it.toStore() })
                BillingResponseCode.USER_CANCELED -> PurchaseEvent.Canceled
                BillingResponseCode.ITEM_ALREADY_OWNED -> PurchaseEvent.AlreadyOwned
                else -> PurchaseEvent.Failed(result.toError())
            },
        )
    }

    private val client: BillingClient = BillingClient.newBuilder(context)
        .setListener(listener)
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().enablePrepaidPlans().build())
        .enableAutoServiceReconnection()
        .build()

    private val connectMutex = Mutex()
    private var cachedDetails: ProductDetails? = null

    private suspend fun ensureConnected() = connectMutex.withLock {
        if (client.isReady) return@withLock
        val done = CompletableDeferred<BillingResult>()
        client.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(result: BillingResult) { done.complete(result) }
            override fun onBillingServiceDisconnected() { /* otomatik yeniden bağlanma etkin */ }
        })
        val result = withTimeout(CONNECT_TIMEOUT_MS) { done.await() }
        if (result.responseCode != BillingResponseCode.OK) throw BillingException(result.toError())
    }

    private suspend fun details(): ProductDetails {
        ensureConnected()
        val params = QueryProductDetailsParams.newBuilder().setProductList(
            listOf(
                QueryProductDetailsParams.Product.newBuilder()
                    .setProductId(PREMIUM_PRODUCT_ID)
                    .setProductType(BillingClient.ProductType.SUBS)
                    .build(),
            ),
        ).build()
        val res = client.queryProductDetails(params)
        if (res.billingResult.responseCode != BillingResponseCode.OK) throw BillingException(res.billingResult.toError())
        return res.productDetailsList?.firstOrNull { it.productId == PREMIUM_PRODUCT_ID }
            ?.also { cachedDetails = it }
            ?: throw BillingException(BillingError.PRODUCT_UNAVAILABLE)
    }

    override suspend fun offers(): List<PremiumOffer> {
        val d = details()
        return d.subscriptionOfferDetails.orEmpty().mapNotNull { o ->
            val phases = o.pricingPhases.pricingPhaseList
            val recurring = phases.lastOrNull() ?: return@mapNotNull null
            val trial = phases.firstOrNull { it.priceAmountMicros == 0L && it !== recurring }
            val intro = phases.firstOrNull { it.priceAmountMicros > 0L && it !== recurring }
            PremiumOffer(
                productId = d.productId,
                basePlanId = o.basePlanId,
                offerId = o.offerId,
                offerToken = o.offerToken,
                formattedPrice = recurring.formattedPrice,
                billingPeriod = recurring.billingPeriod,
                freeTrialPeriod = trial?.billingPeriod,
                introPrice = intro?.formattedPrice,
                introPeriod = intro?.billingPeriod,
                introCycles = intro?.billingCycleCount ?: 0,
            )
        }
    }

    override suspend fun launch(activity: Activity, offer: PremiumOffer, obfuscatedAccountId: String) {
        val d = cachedDetails?.takeIf { it.productId == offer.productId } ?: details()
        val params = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(
                listOf(
                    BillingFlowParams.ProductDetailsParams.newBuilder()
                        .setProductDetails(d)
                        .setOfferToken(offer.offerToken)
                        .build(),
                ),
            )
            // Sunucu bu değerin hesabın uid özetiyle eşleştiğini kontrol eder (başka hesaba aktarım engellenir).
            .setObfuscatedAccountId(obfuscatedAccountId)
            .build()
        val result = client.launchBillingFlow(activity, params)
        when (result.responseCode) {
            BillingResponseCode.OK -> Unit // sonuç listener'dan gelir
            BillingResponseCode.USER_CANCELED -> eventFlow.tryEmit(PurchaseEvent.Canceled)
            BillingResponseCode.ITEM_ALREADY_OWNED -> eventFlow.tryEmit(PurchaseEvent.AlreadyOwned)
            else -> throw BillingException(result.toError())
        }
    }

    override suspend fun activePurchases(): List<StorePurchase> {
        ensureConnected()
        val res = client.queryPurchasesAsync(
            QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.SUBS).build(),
        )
        if (res.billingResult.responseCode != BillingResponseCode.OK) throw BillingException(res.billingResult.toError())
        return res.purchasesList.map { it.toStore() }
    }

    private fun Purchase.toStore() = StorePurchase(
        purchaseToken = purchaseToken,
        productIds = products,
        state = when (purchaseState) {
            Purchase.PurchaseState.PURCHASED -> StorePurchaseState.PURCHASED
            Purchase.PurchaseState.PENDING -> StorePurchaseState.PENDING
            else -> StorePurchaseState.UNSPECIFIED
        },
        acknowledged = isAcknowledged,
        obfuscatedAccountId = accountIdentifiers?.obfuscatedAccountId,
    )

    private fun BillingResult.toError(): BillingError = when (responseCode) {
        BillingResponseCode.BILLING_UNAVAILABLE, BillingResponseCode.FEATURE_NOT_SUPPORTED -> BillingError.UNAVAILABLE
        BillingResponseCode.SERVICE_UNAVAILABLE, BillingResponseCode.SERVICE_DISCONNECTED,
        BillingResponseCode.SERVICE_TIMEOUT, BillingResponseCode.NETWORK_ERROR -> BillingError.NETWORK
        BillingResponseCode.ITEM_UNAVAILABLE -> BillingError.PRODUCT_UNAVAILABLE
        BillingResponseCode.DEVELOPER_ERROR -> BillingError.DEVELOPER
        else -> BillingError.UNKNOWN
    }

    private companion object {
        const val CONNECT_TIMEOUT_MS = 15_000L
    }
}
