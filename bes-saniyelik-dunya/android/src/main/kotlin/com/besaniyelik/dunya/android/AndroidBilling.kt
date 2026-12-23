package com.besaniyelik.dunya.android

import android.app.Activity
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.android.billingclient.api.*
import com.badlogic.gdx.Gdx
import com.besaniyelik.dunya.billing.BillingListener
import com.besaniyelik.dunya.billing.BillingService
import com.besaniyelik.dunya.billing.Products

/**
 * Google Play Billing (kitaplık 9.x). Bütün mağaza çağrıları UI iş parçacığında yapılır; sonuçlar oyunun GL
 * iş parçacığına aktarılır. Kurallar:
 *  - Reklamsız sürüm (tüketilmeyen) satın alınınca onaylanır (acknowledge); onaylanmayan satın alma 3 gün sonra
 *    Play tarafından iade edilir.
 *  - Can paketi (tüketilen) önce tüketilir, ödül ancak tüketim başarılı olunca verilir; uygulama arada kapanırsa
 *    bir sonraki açılışta yarım kalan satın alma bulunup tamamlanır.
 *  - Bekleyen (ödemesi henüz onaylanmamış) satın almalar ödül vermez; onaylanınca verilir.
 */
class AndroidBilling(private val activity: Activity) : BillingService, PurchasesUpdatedListener {
    private val main = Handler(Looper.getMainLooper())
    private var listener: BillingListener? = null
    private val details = HashMap<String, ProductDetails>()
    @Volatile private var prices: Map<String, String> = emptyMap()
    private var connecting = false
    private var retryMs = 2_000L

    private val client: BillingClient = BillingClient.newBuilder(activity)
        .setListener(this)
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
        .enableAutoServiceReconnection()
        .build()

    private fun toGame(f: (BillingListener) -> Unit) {
        val l = listener ?: return
        val app = Gdx.app ?: return
        app.postRunnable { f(l) }
    }

    override fun start(listener: BillingListener) {
        this.listener = listener
        main.post { connect() }
    }

    private fun connect() {
        if (connecting || client.isReady) { if (client.isReady) onReady(); return }
        connecting = true
        client.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(result: BillingResult) {
                main.post {
                    connecting = false
                    if (result.responseCode == BillingClient.BillingResponseCode.OK) { retryMs = 2_000L; onReady() }
                    else { Log.w(TAG, "bağlantı kurulamadı: ${result.responseCode} ${result.debugMessage}"); retryLater() }
                }
            }
            override fun onBillingServiceDisconnected() { main.post { connecting = false } }
        })
    }

    private fun retryLater() { main.postDelayed({ connect() }, retryMs); retryMs = (retryMs * 2).coerceAtMost(120_000L) }

    private fun onReady() { queryProducts(); queryPurchases() }

    private fun queryProducts() {
        val params = QueryProductDetailsParams.newBuilder().setProductList(Products.ALL.map {
            QueryProductDetailsParams.Product.newBuilder().setProductId(it).setProductType(BillingClient.ProductType.INAPP).build()
        }).build()
        client.queryProductDetailsAsync(params) { result, res ->
            main.post {
                if (result.responseCode != BillingClient.BillingResponseCode.OK) { Log.w(TAG, "ürünler alınamadı: ${result.debugMessage}"); return@post }
                val p = HashMap<String, String>()
                for (pd in res.productDetailsList) {
                    details[pd.productId] = pd
                    pd.oneTimePurchaseOfferDetails?.formattedPrice?.let { p[pd.productId] = it }
                }
                prices = p
                toGame { it.onProductsChanged() }
            }
        }
    }

    /** Sahip olunan ve yarım kalan satın almaları işler; sonucu geri yükleme olarak bildirir. */
    private fun queryPurchases() {
        client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build()) { result, purchases ->
            main.post {
                if (result.responseCode != BillingClient.BillingResponseCode.OK) { toGame { it.onRestoreResult(null) }; return@post }
                val owned = HashSet<String>()
                for (p in purchases) {
                    if (p.purchaseState != Purchase.PurchaseState.PURCHASED) continue
                    process(p, restored = true)
                    owned.addAll(p.products.filter { it !in Products.CONSUMABLE })
                }
                toGame { it.onRestoreResult(owned) }
            }
        }
    }

    override fun onPurchasesUpdated(result: BillingResult, purchases: MutableList<Purchase>?) {
        main.post {
            when (result.responseCode) {
                BillingClient.BillingResponseCode.OK -> purchases?.forEach { p ->
                    when (p.purchaseState) {
                        Purchase.PurchaseState.PURCHASED -> process(p, restored = false)
                        Purchase.PurchaseState.PENDING -> p.products.forEach { id -> toGame { it.onPending(id) } }
                        else -> {}
                    }
                }
                BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED -> queryPurchases() // ör. başka cihazda alınmış
                BillingClient.BillingResponseCode.USER_CANCELED -> lastLaunched?.let { id -> toGame { it.onFailed(id, true) } }
                else -> lastLaunched?.let { id -> toGame { it.onFailed(id, false) } }
            }
        }
    }

    private fun process(p: Purchase, restored: Boolean) {
        for (id in p.products) {
            if (id in Products.CONSUMABLE) {
                client.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(p.purchaseToken).build()) { r, token ->
                    if (r.responseCode == BillingClient.BillingResponseCode.OK) toGame { it.onConsumed(id, token) }
                    else Log.w(TAG, "tüketilemedi ($id): ${r.debugMessage}") // sonraki açılışta yeniden denenir
                }
            } else {
                if (!p.isAcknowledged) {
                    client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder().setPurchaseToken(p.purchaseToken).build()) { r ->
                        if (r.responseCode != BillingClient.BillingResponseCode.OK) Log.w(TAG, "onaylanamadı ($id): ${r.debugMessage}")
                    }
                }
                toGame { it.onOwned(id, restored) }
            }
        }
    }

    @Volatile private var lastLaunched: String? = null

    override fun price(productId: String): String? = prices[productId]

    override fun launch(productId: String) {
        main.post {
            val pd = details[productId]
            if (pd == null || !client.isReady) { toGame { it.onFailed(productId, false) }; connect(); return@post }
            lastLaunched = productId
            val params = BillingFlowParams.newBuilder()
                .setProductDetailsParamsList(listOf(BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(pd).build()))
                .build()
            val r = client.launchBillingFlow(activity, params)
            if (r.responseCode != BillingClient.BillingResponseCode.OK) toGame { it.onFailed(productId, r.responseCode == BillingClient.BillingResponseCode.USER_CANCELED) }
        }
    }

    override fun restore() { main.post { if (client.isReady) queryPurchases() else { connect(); toGame { it.onRestoreResult(null) } } } }

    /** Uygulamaya dönülünce: bekleyen ödemeler onaylanmış olabilir. */
    override fun onResume() { main.post { if (client.isReady) queryPurchases() else connect() } }

    fun destroy() { main.removeCallbacksAndMessages(null); try { client.endConnection() } catch (_: Throwable) {} }

    companion object { private const val TAG = "Satinalma" }
}
