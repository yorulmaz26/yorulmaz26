package com.magiclumos.kararver.billing

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import kotlinx.coroutines.channels.BufferOverflow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume

/** Mağazada gösterilecek abonelik teklifi (fiyat Play'den gelir; uygulamada sabit fiyat yoktur). */
data class SubscriptionOffer(
    val productId: String,
    val basePlanId: String,
    val offerToken: String,
    /** Yerelleştirilmiş, yinelenen fiyat (ör. “₺49,99”). */
    val formattedPrice: String,
    /** ISO 8601 süre (P1M, P1Y). */
    val billingPeriod: String,
    /** Ücretsiz deneme süresi (ISO 8601) veya null. */
    val freeTrialPeriod: String?,
    /** İndirimli giriş fiyatı veya null. */
    val introPrice: String?,
)

enum class PurchaseState { PURCHASED, PENDING, UNSPECIFIED }

data class PurchaseInfo(val token: String, val productIds: List<String>, val state: PurchaseState, val acknowledged: Boolean)

sealed interface PurchaseUpdate {
    data class Purchases(val items: List<PurchaseInfo>) : PurchaseUpdate
    data object Canceled : PurchaseUpdate
    data class Error(val code: Int) : PurchaseUpdate
}

/** Google Play Billing soyutlaması (testlerde sahtesi kullanılır). Yetki asla istemcide verilmez; sunucu doğrular. */
interface BillingGateway {
    val updates: SharedFlow<PurchaseUpdate>
    suspend fun offers(productId: String): Result<List<SubscriptionOffer>>
    /** @return BillingResponseCode */
    fun launch(activity: Activity, offer: SubscriptionOffer): Int
    suspend fun activePurchases(): Result<List<PurchaseInfo>>
}

class BillingUnavailable(val code: Int) : Exception("billing unavailable $code")

class PlayBillingGateway(context: Context) : BillingGateway {
    private val _updates = MutableSharedFlow<PurchaseUpdate>(extraBufferCapacity = 8, onBufferOverflow = BufferOverflow.DROP_OLDEST)
    override val updates: SharedFlow<PurchaseUpdate> = _updates
    private val details = mutableMapOf<String, ProductDetails>()

    private val client: BillingClient = BillingClient.newBuilder(context.applicationContext)
        .setListener { result, purchases ->
            _updates.tryEmit(
                when (result.responseCode) {
                    BillingClient.BillingResponseCode.OK -> PurchaseUpdate.Purchases(purchases.orEmpty().map { it.toInfo() })
                    BillingClient.BillingResponseCode.USER_CANCELED -> PurchaseUpdate.Canceled
                    else -> PurchaseUpdate.Error(result.responseCode)
                },
            )
        }
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().enablePrepaidPlans().build())
        .enableAutoServiceReconnection()
        .build()

    private suspend fun connect(): BillingResult {
        if (client.isReady) return BillingResult.newBuilder().setResponseCode(BillingClient.BillingResponseCode.OK).build()
        return suspendCancellableCoroutine { cont ->
            client.startConnection(object : BillingClientStateListener {
                override fun onBillingSetupFinished(result: BillingResult) { if (cont.isActive) cont.resume(result) }
                override fun onBillingServiceDisconnected() {
                    if (cont.isActive) cont.resume(BillingResult.newBuilder().setResponseCode(BillingClient.BillingResponseCode.SERVICE_DISCONNECTED).build())
                }
            })
        }
    }

    override suspend fun offers(productId: String): Result<List<SubscriptionOffer>> {
        val c = connect()
        if (c.responseCode != BillingClient.BillingResponseCode.OK) return Result.failure(BillingUnavailable(c.responseCode))
        val params = QueryProductDetailsParams.newBuilder().setProductList(
            listOf(QueryProductDetailsParams.Product.newBuilder().setProductId(productId).setProductType(BillingClient.ProductType.SUBS).build()),
        ).build()
        return suspendCancellableCoroutine { cont ->
            client.queryProductDetailsAsync(params) { result, list ->
                if (result.responseCode != BillingClient.BillingResponseCode.OK) {
                    cont.resume(Result.failure(BillingUnavailable(result.responseCode)))
                    return@queryProductDetailsAsync
                }
                val out = list.productDetailsList.flatMap { pd ->
                    details[pd.productId] = pd
                    pd.subscriptionOfferDetails.orEmpty().mapNotNull { o ->
                        val phases = o.pricingPhases.pricingPhaseList
                        val recurring = phases.lastOrNull() ?: return@mapNotNull null
                        SubscriptionOffer(
                            productId = pd.productId, basePlanId = o.basePlanId, offerToken = o.offerToken,
                            formattedPrice = recurring.formattedPrice, billingPeriod = recurring.billingPeriod,
                            freeTrialPeriod = phases.firstOrNull { it.priceAmountMicros == 0L }?.billingPeriod,
                            introPrice = phases.firstOrNull { it.priceAmountMicros > 0 && it !== recurring }?.formattedPrice,
                        )
                    }
                }
                cont.resume(Result.success(out))
            }
        }
    }

    override fun launch(activity: Activity, offer: SubscriptionOffer): Int {
        val pd = details[offer.productId] ?: return BillingClient.BillingResponseCode.ITEM_UNAVAILABLE
        val params = BillingFlowParams.newBuilder().setProductDetailsParamsList(
            listOf(BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(pd).setOfferToken(offer.offerToken).build()),
        ).build()
        return client.launchBillingFlow(activity, params).responseCode
    }

    override suspend fun activePurchases(): Result<List<PurchaseInfo>> {
        val c = connect()
        if (c.responseCode != BillingClient.BillingResponseCode.OK) return Result.failure(BillingUnavailable(c.responseCode))
        return suspendCancellableCoroutine { cont ->
            client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.SUBS).build()) { result, purchases ->
                cont.resume(
                    if (result.responseCode == BillingClient.BillingResponseCode.OK) Result.success(purchases.map { it.toInfo() })
                    else Result.failure(BillingUnavailable(result.responseCode)),
                )
            }
        }
    }

    private fun Purchase.toInfo() = PurchaseInfo(
        token = purchaseToken,
        productIds = products,
        state = when (purchaseState) {
            Purchase.PurchaseState.PURCHASED -> PurchaseState.PURCHASED
            Purchase.PurchaseState.PENDING -> PurchaseState.PENDING
            else -> PurchaseState.UNSPECIFIED
        },
        acknowledged = isAcknowledged,
    )
}
