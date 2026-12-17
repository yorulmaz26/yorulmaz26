package com.magiclumos.kararver.ui.cloud

import android.app.Activity
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.android.billingclient.api.BillingClient
import com.magiclumos.kararver.R
import com.magiclumos.kararver.billing.PurchaseInfo
import com.magiclumos.kararver.billing.PurchaseState
import com.magiclumos.kararver.billing.PurchaseUpdate
import com.magiclumos.kararver.billing.SubscriptionOffer
import com.magiclumos.kararver.cloud.ApiException
import com.magiclumos.kararver.cloud.CloudContainer
import com.magiclumos.kararver.cloud.CloudState
import com.magiclumos.kararver.ui.components.UiText
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

sealed interface OffersUi {
    data object Loading : OffersUi
    data class Loaded(val offers: List<SubscriptionOffer>) : OffersUi
    data object Unavailable : OffersUi
}

data class PremiumUi(val offers: OffersUi = OffersUi.Loading, val busy: Boolean = false, val pending: Boolean = false, val message: UiText? = null)

/**
 * Satın alma akışı. Önemli: Premium hiçbir zaman istemci tarafında “açılmaz”. Play'den gelen satın alma
 * belirteci sunucuya gönderilir; sunucu Google Play Developer API ile doğrular, onaylar (acknowledge) ve
 * yetkiyi döner. Doğrulama başarısız olursa satın alma kaybolmaz: “Geri yükle” ile yeniden denenir.
 */
class PremiumViewModel(private val cloud: CloudContainer, private val productId: String) : ViewModel() {
    val cloudState: StateFlow<CloudState> = cloud.prefs.state.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), CloudState())
    private val _ui = MutableStateFlow(PremiumUi())
    val ui: StateFlow<PremiumUi> = _ui.asStateFlow()

    init {
        cloud.telemetry.track("purchase_flow", mapOf("step" to "view"))
        viewModelScope.launch {
            val r = cloud.billing.offers(productId)
            _ui.update { it.copy(offers = r.fold({ list -> if (list.isEmpty()) OffersUi.Unavailable else OffersUi.Loaded(list) }, { OffersUi.Unavailable })) }
        }
        viewModelScope.launch {
            cloud.billing.updates.collect { u ->
                when (u) {
                    is PurchaseUpdate.Purchases -> handle(u.items, restore = false)
                    PurchaseUpdate.Canceled -> cloud.telemetry.track("purchase_flow", mapOf("step" to "cancel"))
                    is PurchaseUpdate.Error -> {
                        cloud.telemetry.track("purchase_flow", mapOf("step" to "error"))
                        _ui.update { it.copy(message = UiText(R.string.premium_purchase_error, listOf(u.code))) }
                    }
                }
            }
        }
        // Daha önce tamamlanmış ama doğrulanamamış (ör. çevrimdışıyken) satın alımları sessizce tamamla.
        viewModelScope.launch {
            if (cloud.prefs.current().signedIn) {
                cloud.billing.activePurchases().getOrNull()?.filter { !it.acknowledged }?.let { if (it.isNotEmpty()) handle(it, restore = false) }
            }
        }
    }

    fun buy(activity: Activity, offer: SubscriptionOffer) {
        cloud.telemetry.track("purchase_flow", mapOf("step" to "start"))
        val code = cloud.billing.launch(activity, offer)
        if (code != BillingClient.BillingResponseCode.OK) _ui.update { it.copy(message = UiText(R.string.premium_purchase_error, listOf(code))) }
    }

    fun restore() {
        _ui.update { it.copy(busy = true) }
        viewModelScope.launch {
            val r = cloud.billing.activePurchases()
            r.onSuccess { list ->
                if (list.isEmpty()) {
                    // Sunucudaki yetkiyi de tazele (başka cihazda satın alınmış olabilir).
                    runCatching { cloud.account.refreshMe() }
                    _ui.update { it.copy(message = UiText(if (cloudState.value.entitlement.premium) R.string.premium_restored else R.string.premium_nothing_to_restore)) }
                } else {
                    handle(list, restore = true)
                }
            }.onFailure { _ui.update { it.copy(message = UiText(R.string.premium_unavailable)) } }
            _ui.update { it.copy(busy = false) }
        }
    }

    private suspend fun handle(items: List<PurchaseInfo>, restore: Boolean) {
        val mine = items.filter { productId in it.productIds }
        if (mine.any { it.state == PurchaseState.PENDING }) {
            cloud.telemetry.track("purchase_flow", mapOf("step" to "pending"))
            _ui.update { it.copy(pending = true, message = UiText(R.string.premium_pending)) }
        }
        for (p in mine.filter { it.state == PurchaseState.PURCHASED }) {
            try {
                cloud.account.verifyPurchase(productId, p.token)
                cloud.telemetry.track("purchase_flow", mapOf("step" to "success"))
                _ui.update { it.copy(pending = false, message = UiText(if (restore) R.string.premium_restored else R.string.premium_active)) }
            } catch (e: ApiException) {
                _ui.update {
                    it.copy(message = UiText(if (e.status == 409) R.string.premium_linked_other else R.string.premium_verify_failed))
                }
            }
        }
    }

    fun messageShown() = _ui.update { it.copy(message = null) }
}
