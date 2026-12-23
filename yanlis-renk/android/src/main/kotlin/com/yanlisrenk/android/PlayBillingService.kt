package com.yanlisrenk.android

import android.app.Activity
import android.util.Base64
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
import com.badlogic.gdx.Gdx
import com.yanlisrenk.game.BillingService
import com.yanlisrenk.logic.iap.IapCatalog
import java.security.KeyFactory
import java.security.Signature
import java.security.spec.X509EncodedKeySpec

/**
 * Google Play Faturalandırma (Billing Library 8).
 * - Ürünler: [IapCatalog] (1 kalıcı: reklamsız, 2 tüketilen: can paketleri).
 * - Akış: satın alma PURCHASED olunca (isteğe bağlı imza doğrulaması) → oyun ödülü verir → tüketilen ürün
 *   consume edilir, kalıcı ürün acknowledge edilir. 3 gün içinde onaylanmayan satın alma Google tarafından iade edilir;
 *   bu yüzden açılışta [restore] tamamlanmamış satın almaları da işler.
 * - [licenseKey]: Play Console → Para kazanma kurulumu → Lisanslama'daki Base64 genel anahtar (boşsa imza denetlenmez).
 *   Sunucu tarafı doğrulama bu sürümde yoktur.
 */
class PlayBillingService(private val activity: Activity, private val licenseKey: String) : BillingService, PurchasesUpdatedListener {
    private val details = HashMap<String, ProductDetails>()
    private var pendingResult: ((BillingService.Result) -> Unit)? = null
    override var onPurchased: ((String, String) -> Unit)? = null
    override var onReady: (() -> Unit)? = null
    @Volatile private var connected = false

    private val client: BillingClient = BillingClient.newBuilder(activity)
        .setListener(this)
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
        .enableAutoServiceReconnection()
        .build()

    override val available: Boolean get() = connected && details.isNotEmpty()

    fun start() {
        client.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(result: BillingResult) {
                if (result.responseCode == BillingClient.BillingResponseCode.OK) { connected = true; queryProducts() }
            }
            override fun onBillingServiceDisconnected() { connected = false }
        })
    }

    private fun queryProducts() {
        val products = IapCatalog.ALL.map {
            QueryProductDetailsParams.Product.newBuilder().setProductId(it).setProductType(BillingClient.ProductType.INAPP).build()
        }
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(products).build()) { result, res ->
            if (result.responseCode == BillingClient.BillingResponseCode.OK) {
                synchronized(details) { res.productDetailsList.forEach { details[it.productId] = it } }
                Gdx.app.postRunnable { onReady?.invoke() }
            }
        }
    }

    override fun price(productId: String): String? = synchronized(details) { details[productId] }?.oneTimePurchaseOfferDetails?.formattedPrice

    override fun purchase(productId: String, onResult: (BillingService.Result) -> Unit) {
        val pd = synchronized(details) { details[productId] }
        if (!connected || pd == null) { onResult(BillingService.Result.UNAVAILABLE); return }
        pendingResult = onResult
        val params = BillingFlowParams.newBuilder().setProductDetailsParamsList(
            listOf(BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(pd).build())
        ).build()
        activity.runOnUiThread {
            val r = client.launchBillingFlow(activity, params)
            if (r.responseCode != BillingClient.BillingResponseCode.OK) deliver(map(r.responseCode))
        }
    }

    override fun onPurchasesUpdated(result: BillingResult, purchases: MutableList<Purchase>?) {
        when (result.responseCode) {
            BillingClient.BillingResponseCode.OK -> {
                var pending = false
                purchases?.forEach { p -> if (p.purchaseState == Purchase.PurchaseState.PENDING) pending = true else handle(p) }
                deliver(if (pending) BillingService.Result.PENDING else BillingService.Result.OK)
            }
            else -> deliver(map(result.responseCode))
        }
    }

    private fun map(code: Int) = when (code) {
        BillingClient.BillingResponseCode.USER_CANCELED -> BillingService.Result.CANCELLED
        BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED -> BillingService.Result.ALREADY_OWNED
        BillingClient.BillingResponseCode.OK -> BillingService.Result.OK
        else -> BillingService.Result.ERROR
    }

    private fun deliver(r: BillingService.Result) {
        val cb = pendingResult ?: return
        pendingResult = null
        Gdx.app.postRunnable { cb(r) }
        if (r == BillingService.Result.ALREADY_OWNED) restore { _, _ -> }
    }

    /** Onaylanmış satın almayı oyuna bildirir, ardından tüketir/onaylar. */
    private fun handle(p: Purchase) {
        if (p.purchaseState != Purchase.PurchaseState.PURCHASED) return
        if (!verify(p.originalJson, p.signature)) return
        val token = p.purchaseToken
        for (id in p.products) {
            Gdx.app.postRunnable {
                onPurchased?.invoke(id, token)
                // oyun ödülü kaydettikten sonra Play tarafını kapat
                if (IapCatalog.isConsumable(id)) {
                    client.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(token).build()) { _, _ -> }
                } else if (!p.isAcknowledged) {
                    client.acknowledgePurchase(AcknowledgePurchaseParams.newBuilder().setPurchaseToken(token).build()) { }
                }
            }
        }
    }

    override fun restore(onDone: (Boolean, Boolean) -> Unit) {
        if (!connected) { Gdx.app.postRunnable { onDone(false, false) }; return }
        client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build()) { result, list ->
            if (result.responseCode != BillingClient.BillingResponseCode.OK) { Gdx.app.postRunnable { onDone(false, false) }; return@queryPurchasesAsync }
            var removeAds = false
            for (p in list) {
                if (p.purchaseState == Purchase.PurchaseState.PURCHASED && IapCatalog.REMOVE_ADS in p.products && verify(p.originalJson, p.signature)) removeAds = true
                handle(p)
            }
            val owned = removeAds
            Gdx.app.postRunnable { onDone(true, owned) }
        }
    }

    /** Play lisans anahtarıyla RSA/SHA1 imza doğrulaması (anahtar verilmemişse atlanır). */
    private fun verify(json: String, signature: String): Boolean {
        if (licenseKey.isBlank()) return true
        return runCatching {
            val key = KeyFactory.getInstance("RSA").generatePublic(X509EncodedKeySpec(Base64.decode(licenseKey, Base64.DEFAULT)))
            val sig = Signature.getInstance("SHA1withRSA")
            sig.initVerify(key); sig.update(json.toByteArray())
            sig.verify(Base64.decode(signature, Base64.DEFAULT))
        }.getOrDefault(false)
    }

    fun destroy() = runCatching { client.endConnection() }
}
