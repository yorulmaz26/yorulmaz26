package com.magiclumos.bugunneoldu.ui.premium

import android.app.Activity
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.data.billing.PremiumManager
import com.magiclumos.bugunneoldu.data.billing.PremiumOffer
import com.magiclumos.bugunneoldu.data.billing.PremiumState
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

@HiltViewModel
class PremiumViewModel @Inject constructor(
    private val manager: PremiumManager,
    private val telemetry: com.magiclumos.bugunneoldu.data.telemetry.Telemetry,
) : ViewModel() {
    val state: StateFlow<PremiumState?> = manager.state.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)

    init {
        manager.clearPhase()
        viewModelScope.launch {
            manager.state.map { it.phase }.distinctUntilChanged().collect { if (it == com.magiclumos.bugunneoldu.data.billing.PremiumPhase.Success) telemetry.event(com.magiclumos.bugunneoldu.data.telemetry.TelemetryEvent.PremiumPurchased) }
        }
        reload()
    }

    fun reload() {
        viewModelScope.launch {
            manager.loadOffers()
            runCatching { manager.syncOnStart() }
        }
    }

    fun buy(activity: Activity, offer: PremiumOffer) = viewModelScope.launch { manager.buy(activity, offer) }
    fun restore(activity: Activity) = viewModelScope.launch { manager.restore(activity) }
    fun phaseShown() = manager.clearPhase()
}
