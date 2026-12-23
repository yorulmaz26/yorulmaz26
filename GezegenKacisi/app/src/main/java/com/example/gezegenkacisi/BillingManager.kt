package com.example.gezegenkacisi

import android.app.Activity
import android.os.Handler
import android.os.Looper
import com.android.billingclient.api.AcknowledgePurchaseParams
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.ConsumeParams
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams

/**
 * Google Play Faturalandırma (Play Billing Library 8). Ödeme tamamen Google Play tarafından yapılır;
 * oyun kart bilgisi görmez. Sunucu yoktur: satın alımlar her açılışta Google Play'den yeniden okunur.
 *
 *  - remove_ads: alınınca onaylanır (acknowledge; onaylanmayan satın alım 3 gün sonra Google tarafından iade edilir).
 *  - lives_refill: alınınca tüketilir (consume), tüketim başarılı olunca canlar doldurulur; böylece aynı satın alma
 *    iki kez sayılmaz, uygulama kapanırsa bir sonraki açılışta tamamlanır.
 */
class BillingManager(private val activity: Activity) : StoreBridge, PurchasesUpdatedListener {
    override var listener: StoreListener? = null

    private val main = Handler(Looper.getMainLooper())
    private val details = HashMap<String, ProductDetails>()
    private val inFlight = HashSet<String>() // tüketimi/onayı süren satın alma kodları
    @Volatile private var destroyed = false
    private var userRestore = false

    private val client: BillingClient = BillingClient.newBuilder(activity)
        .setListener(this)
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
        .enableAutoServiceReconnection()
        .build()

    fun start() {
        client.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(result: BillingResult) {
                if (result.responseCode != BillingClient.BillingResponseCode.OK) return
                queryDetails()
                queryOwned(false)
            }

            override fun onBillingServiceDisconnected() {
                // enableAutoServiceReconnection: bir sonraki çağrıda kütüphane kendisi yeniden bağlanır
            }
        })
    }

    /** Uygulamaya dönülünce (ör. Play Store'da bekleyen ödeme tamamlandıysa) satın alımları yeniden okur. */
    fun onResume() {
        if (client.isReady) queryOwned(false)
    }

    fun destroy() {
        destroyed = true
        main.removeCallbacksAndMessages(null)
        runCatching { client.endConnection() }
    }

    private fun post(block: () -> Unit) = main.post { if (!destroyed) block() }

    private fun queryDetails() {
        val products = Products.ALL.map {
            QueryProductDetailsParams.Product.newBuilder().setProductId(it).setProductType(BillingClient.ProductType.INAPP).build()
        }
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(products).build()) { result, list ->
            if (result.responseCode == BillingClient.BillingResponseCode.OK) {
                post { for (d in list.productDetailsList) details[d.productId] = d }
            }
        }
    }

    private fun queryOwned(fromUser: Boolean) {
        client.queryPurchasesAsync(
            QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build()
        ) { result, purchases ->
            if (result.responseCode != BillingClient.BillingResponseCode.OK) {
                if (fromUser) post { listener?.onStoreMessage(StoreMessage.UNAVAILABLE) }
                return@queryPurchasesAsync
            }
            post {
                val owned = purchases.flatMap { p -> p.products.map { it to p.purchaseState } }
                val noAds = PurchaseRules.ownsNoAds(owned)
                listener?.onAdsRemoved(noAds)
                purchases.forEach { handle(it, announce = false) }
                if (fromUser) listener?.onStoreMessage(if (noAds) StoreMessage.RESTORED else StoreMessage.NOTHING_TO_RESTORE)
            }
        }
    }

    override fun price(productId: String): String? =
        details[productId]?.oneTimePurchaseOfferDetails?.formattedPrice

    override fun buy(productId: String): Boolean {
        val d = details[productId]
        if (!client.isReady || d == null) {
            listener?.onStoreMessage(StoreMessage.UNAVAILABLE)
            if (client.isReady) queryDetails()
            return false
        }
        val params = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(listOf(BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(d).build()))
            .build()
        val r = client.launchBillingFlow(activity, params)
        if (r.responseCode != BillingClient.BillingResponseCode.OK) {
            listener?.onStoreMessage(StoreMessage.FAILED)
            return false
        }
        return true
    }

    override fun restore() {
        if (!client.isReady) {
            listener?.onStoreMessage(StoreMessage.UNAVAILABLE)
            return
        }
        queryOwned(true)
    }

    override fun onPurchasesUpdated(result: BillingResult, purchases: MutableList<Purchase>?) {
        post {
            when (result.responseCode) {
                BillingClient.BillingResponseCode.OK -> purchases.orEmpty().forEach { handle(it, announce = true) }
                BillingClient.BillingResponseCode.USER_CANCELED -> Unit
                BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED -> {
                    listener?.onStoreMessage(StoreMessage.ALREADY_OWNED)
                    queryOwned(false)
                }
                else -> listener?.onStoreMessage(StoreMessage.FAILED)
            }
        }
    }

    /** Ana iş parçacığında çağrılır. */
    private fun handle(p: Purchase, announce: Boolean) {
        for (id in p.products) {
            when (PurchaseRules.decide(id, p.purchaseState, p.isAcknowledged)) {
                PurchaseRules.Action.GRANT_NO_ADS -> listener?.onAdsRemoved(true)
                PurchaseRules.Action.GRANT_NO_ADS_AND_ACKNOWLEDGE -> {
                    listener?.onAdsRemoved(true)
                    if (announce) listener?.onStoreMessage(StoreMessage.THANKS_NO_ADS)
                    if (inFlight.add(p.purchaseToken)) {
                        client.acknowledgePurchase(
                            AcknowledgePurchaseParams.newBuilder().setPurchaseToken(p.purchaseToken).build()
                        ) { post { inFlight.remove(p.purchaseToken) } }
                    }
                }
                PurchaseRules.Action.CONSUME_THEN_REFILL -> if (inFlight.add(p.purchaseToken)) {
                    client.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(p.purchaseToken).build()) { r, _ ->
                        post {
                            inFlight.remove(p.purchaseToken)
                            if (r.responseCode == BillingClient.BillingResponseCode.OK) listener?.onLivesRefilled()
                        }
                    }
                }
                PurchaseRules.Action.WAIT_PENDING -> if (announce) listener?.onStoreMessage(StoreMessage.PENDING)
                PurchaseRules.Action.IGNORE -> Unit
            }
        }
    }
}
