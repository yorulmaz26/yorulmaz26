package com.magiclumos.bugunneoldu.ui.premium

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.CloudSync
import androidx.compose.material.icons.outlined.Palette
import androidx.compose.material.icons.outlined.Verified
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.LoadingBox
import com.magiclumos.bugunneoldu.core.designsystem.SectionTitle
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.data.billing.PremiumError
import com.magiclumos.bugunneoldu.data.billing.PremiumManager
import com.magiclumos.bugunneoldu.data.billing.PremiumOffer
import com.magiclumos.bugunneoldu.data.billing.PremiumPhase
import com.magiclumos.bugunneoldu.data.billing.PremiumState
import com.magiclumos.bugunneoldu.ui.cloud.findActivity
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import com.magiclumos.bugunneoldu.ui.navigation.LocalLockSuppressor
import java.time.Instant
import java.time.Period
import java.time.ZoneId

@Composable
fun PremiumScreen(onBack: () -> Unit, viewModel: PremiumViewModel = hiltViewModel()) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val snackbar = remember { SnackbarHostState() }
    val context = LocalContext.current
    val suppressLock = LocalLockSuppressor.current

    val phaseText = state?.phase?.let { phaseMessage(it) }?.let { stringResource(it) }
    LaunchedEffect(phaseText) {
        if (phaseText != null && state?.phase !is PremiumPhase.Pending) {
            snackbar.showSnackbar(phaseText)
            viewModel.phaseShown()
        }
    }

    Scaffold(
        topBar = { BackTopBar(stringResource(R.string.premium_title), onBack) },
        snackbarHost = { SnackbarHost(snackbar) },
    ) { padding ->
        val s = state
        if (s == null) { LoadingBox(Modifier.padding(padding)); return@Scaffold }
        LazyColumn(
            Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item { Benefits() }
            when {
                !s.configured -> item { InfoCard(R.string.premium_not_configured_title, R.string.premium_not_configured_desc) }
                s.entitlement.premium -> item {
                    ActiveCard(s) {
                        context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(PremiumManager.manageUrl(context.packageName))))
                    }
                }
                else -> {
                    if (s.phase is PremiumPhase.Pending) item { InfoCard(R.string.premium_pending_title, R.string.premium_pending_desc) }
                    if (s.entitlement.state == "ON_HOLD") item { InfoCard(R.string.premium_on_hold_title, R.string.premium_on_hold_desc) }
                    item { SectionTitle(stringResource(R.string.premium_section_plans)) }
                    when {
                        s.offersLoading -> item { LoadingBox(Modifier.fillMaxWidth().heightIn(min = 96.dp)) }
                        s.offersError != null -> item {
                            AppCard {
                                Text(stringResource(errorMessage(s.offersError)), style = MaterialTheme.typography.bodyMedium)
                                TextButton(onClick = viewModel::reload) { Text(stringResource(R.string.premium_retry)) }
                            }
                        }
                        s.offers.isEmpty() -> item { InfoCard(R.string.premium_no_offers_title, R.string.premium_no_offers_desc) }
                        else -> s.offers.forEach { offer ->
                            item(key = offer.offerToken) {
                                OfferCard(offer, busy = s.phase == PremiumPhase.Purchasing || s.phase == PremiumPhase.Verifying) {
                                    val activity = context.findActivity() ?: return@OfferCard
                                    suppressLock()
                                    viewModel.buy(activity, offer)
                                }
                            }
                        }
                    }
                    item {
                        Text(
                            stringResource(if (s.user == null) R.string.premium_account_note else R.string.premium_account_signed_in, s.user?.email.orEmpty()),
                            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }
                    item {
                        OutlinedButton(
                            onClick = {
                                val activity = context.findActivity() ?: return@OutlinedButton
                                suppressLock()
                                viewModel.restore(activity)
                            },
                            enabled = s.phase != PremiumPhase.Verifying,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            if (s.phase == PremiumPhase.Verifying) {
                                CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                            } else {
                                Text(stringResource(R.string.premium_restore))
                            }
                        }
                    }
                }
            }
            item {
                Text(
                    stringResource(R.string.premium_legal_note),
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}

@Composable
private fun Benefits() {
    AppCard {
        Text(stringResource(R.string.premium_headline), style = MaterialTheme.typography.titleMedium)
        Column(Modifier.padding(top = Spacing.md), verticalArrangement = Arrangement.spacedBy(Spacing.md)) {
            Benefit(Icons.Outlined.CloudSync, R.string.premium_benefit_cloud)
            Benefit(Icons.Outlined.AutoAwesome, R.string.premium_benefit_ai)
            Benefit(Icons.Outlined.Palette, R.string.premium_benefit_themes)
        }
        Text(
            stringResource(R.string.premium_free_forever),
            Modifier.padding(top = Spacing.md),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
}

@Composable
private fun Benefit(icon: ImageVector, text: Int) {
    Row(verticalAlignment = Alignment.Top, horizontalArrangement = Arrangement.spacedBy(Spacing.md)) {
        Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
        Text(stringResource(text), style = MaterialTheme.typography.bodyMedium)
    }
}

@Composable
private fun InfoCard(title: Int, desc: Int) {
    AppCard {
        Text(stringResource(title), style = MaterialTheme.typography.titleSmall)
        Text(stringResource(desc), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
private fun OfferCard(offer: PremiumOffer, busy: Boolean, onBuy: () -> Unit) {
    AppCard {
        Text(
            stringResource(R.string.premium_price_per, offer.formattedPrice, periodLabel(offer.billingPeriod, bareWhenOne = true)),
            style = MaterialTheme.typography.titleMedium,
        )
        offer.freeTrialPeriod?.let {
            Text(stringResource(R.string.premium_free_trial, periodLabel(it)), style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.primary)
        }
        if (offer.introPrice != null && offer.introPeriod != null) {
            Text(
                stringResource(R.string.premium_intro_price, offer.introPrice, periodLabel(offer.introPeriod)),
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.primary,
            )
        }
        Text(
            stringResource(R.string.premium_renews_note, periodLabel(offer.billingPeriod)),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        Button(onClick = onBuy, enabled = !busy, modifier = Modifier.fillMaxWidth().padding(top = Spacing.md)) {
            Text(stringResource(R.string.premium_subscribe))
        }
    }
}

@Composable
private fun ActiveCard(s: PremiumState, onManage: () -> Unit) {
    val e = s.entitlement
    AppCard {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(Spacing.sm)) {
            Icon(Icons.Outlined.Verified, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
            Text(stringResource(R.string.premium_active_title), style = MaterialTheme.typography.titleMedium)
        }
        val date = e.expiryTime?.let { DateFormats.dayMonthYear(Instant.ofEpochMilli(it).atZone(ZoneId.systemDefault()).toLocalDate()) }
        val line = when {
            e.state == "IN_GRACE_PERIOD" -> stringResource(R.string.premium_grace)
            e.state == "CANCELED" && date != null -> stringResource(R.string.premium_canceled_until, date)
            e.autoRenewing && date != null -> stringResource(R.string.premium_renews_on, date)
            else -> null
        }
        line?.let { Text(it, style = MaterialTheme.typography.bodyMedium, modifier = Modifier.padding(top = Spacing.sm)) }
        Text(
            stringResource(R.string.premium_end_note),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.padding(top = Spacing.sm),
        )
        OutlinedButton(onClick = onManage, modifier = Modifier.fillMaxWidth().padding(top = Spacing.md)) {
            Text(stringResource(R.string.premium_manage))
        }
    }
}

/**
 * ISO-8601 süreyi ("P1M", "P1Y", "P1W", "P3D") yerelleştirilmiş metne çevirir.
 * [bareWhenOne] true ise tek birimlik süre sayısız yazılır ("₺49,99 / ay"); aksi halde sayıyla ("1 ay").
 */
@Composable
private fun periodLabel(iso: String, bareWhenOne: Boolean = false): String {
    val p = runCatching { Period.parse(iso) }.getOrNull() ?: return iso
    val (count, plural, unit) = when {
        p.years > 0 -> Triple(p.years, R.plurals.period_years, R.string.period_unit_year)
        p.months > 0 -> Triple(p.months, R.plurals.period_months, R.string.period_unit_month)
        p.days % 7 == 0 && p.days > 0 -> Triple(p.days / 7, R.plurals.period_weeks, R.string.period_unit_week)
        else -> Triple(p.days, R.plurals.period_days, R.string.period_unit_day)
    }
    return if (bareWhenOne && count == 1) stringResource(unit) else pluralStringResource(plural, count, count)
}

private fun phaseMessage(p: PremiumPhase): Int? = when (p) {
    PremiumPhase.Success -> R.string.premium_success
    PremiumPhase.Canceled -> R.string.premium_canceled
    PremiumPhase.NothingToRestore -> R.string.premium_nothing_to_restore
    PremiumPhase.Pending -> R.string.premium_pending_title
    is PremiumPhase.Failed -> errorMessage(p.reason)
    else -> null
}

private fun errorMessage(e: PremiumError): Int = when (e) {
    PremiumError.NOT_CONFIGURED -> R.string.premium_not_configured_title
    PremiumError.SIGN_IN_CANCELLED -> R.string.premium_error_sign_in
    PremiumError.BILLING_UNAVAILABLE -> R.string.premium_error_billing_unavailable
    PremiumError.PRODUCT_UNAVAILABLE -> R.string.premium_no_offers_title
    PremiumError.NETWORK -> R.string.premium_error_network
    PremiumError.OWNED_BY_OTHER_ACCOUNT -> R.string.premium_error_other_account
    PremiumError.NOT_ACTIVE -> R.string.premium_error_not_active
    PremiumError.VERIFY_FAILED, PremiumError.UNKNOWN -> R.string.premium_error_unknown
}
