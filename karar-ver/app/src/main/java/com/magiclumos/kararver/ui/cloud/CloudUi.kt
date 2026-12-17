package com.magiclumos.kararver.ui.cloud

import androidx.compose.runtime.compositionLocalOf
import com.magiclumos.kararver.BuildConfig
import com.magiclumos.kararver.cloud.AccountRepository
import com.magiclumos.kararver.cloud.ApiException
import com.magiclumos.kararver.cloud.CloudState
import com.magiclumos.kararver.R
import com.magiclumos.kararver.ui.components.UiText

/** Arayüzün bulut/premium durumuna erişimi. Backend yapılandırılmamışsa [enabled] false ve her şey gizlidir. */
data class CloudUiState(val enabled: Boolean = false, val state: CloudState = CloudState()) {
    fun has(feature: String, now: Long = System.currentTimeMillis()) = AccountRepository.hasFeature(state, feature, now)
    val upgradeRequired: Boolean
        get() = (state.config?.minSupportedVersionCode ?: 0) > BuildConfig.VERSION_CODE
}

val LocalCloud = compositionLocalOf { CloudUiState() }

/** Sunucu/ağ hatasını kullanıcıya kişisel veri içermeyen kısa bir mesaja çevirir. */
fun Throwable.toUiText(): UiText = when {
    this is ApiException && code == ApiException.NETWORK -> UiText(R.string.account_network_error)
    this is ApiException && code == "upgrade_required" -> UiText(R.string.account_upgrade_required)
    this is ApiException -> UiText(R.string.account_generic_error, listOf(code))
    else -> UiText(R.string.account_generic_error, listOf(javaClass.simpleName))
}
