package com.magiclumos.kararver.ui.cloud

import android.app.Activity
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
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
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.magiclumos.kararver.R
import com.magiclumos.kararver.billing.SubscriptionOffer
import com.magiclumos.kararver.ui.components.AppTopBar
import com.magiclumos.kararver.ui.components.InfoNote
import com.magiclumos.kararver.ui.components.SectionHeader
import com.magiclumos.kararver.ui.components.formatDateTime

@Composable
fun PremiumScreen(vm: PremiumViewModel, onBack: () -> Unit, onAccount: () -> Unit) {
    val st by vm.cloudState.collectAsStateWithLifecycle()
    val ui by vm.ui.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val snackbar = remember { SnackbarHostState() }
    LaunchedEffect(ui.message) { ui.message?.let { snackbar.showSnackbar(it.resolve(context)); vm.messageShown() } }
    val e = st.entitlement

    Scaffold(topBar = { AppTopBar(stringResource(R.string.premium_title), onBack = onBack) }, snackbarHost = { SnackbarHost(snackbar) }) { padding ->
        Column(
            Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(16.dp).testTag("premium"),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Text(stringResource(R.string.premium_intro), style = MaterialTheme.typography.bodyLarge)
            Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest)) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text(stringResource(R.string.premium_free_header), style = MaterialTheme.typography.titleMedium)
                    Text(stringResource(R.string.premium_free_list))
                    Text(stringResource(R.string.premium_paid_header), style = MaterialTheme.typography.titleMedium, modifier = Modifier.padding(top = 8.dp))
                    Text(stringResource(R.string.premium_paid_list))
                }
            }
            // Mevcut durum (sunucunun bildirdiği)
            when {
                e.state == "grace" -> InfoNote(stringResource(R.string.premium_grace))
                e.state == "on_hold" -> InfoNote(stringResource(R.string.premium_on_hold))
                e.state == "pending" || ui.pending -> InfoNote(stringResource(R.string.premium_pending))
                e.premium && e.state == "canceled" && e.expiresAt != null -> InfoNote(stringResource(R.string.premium_canceled_until, formatDateTime(e.expiresAt)))
                e.premium && e.expiresAt != null -> InfoNote(stringResource(R.string.premium_active_until, formatDateTime(e.expiresAt)))
                e.premium -> InfoNote(stringResource(R.string.premium_active))
            }

            if (!st.signedIn) {
                InfoNote(stringResource(R.string.premium_sign_in_needed))
                Button(onClick = onAccount, modifier = Modifier.fillMaxWidth().testTag("premium_sign_in")) { Text(stringResource(R.string.account_sign_in_google)) }
            } else if (!e.premium) {
                SectionHeader(stringResource(R.string.premium_paid_header))
                when (val o = ui.offers) {
                    OffersUi.Loading -> Text(stringResource(R.string.premium_loading))
                    OffersUi.Unavailable -> InfoNote(stringResource(R.string.premium_unavailable))
                    is OffersUi.Loaded -> o.offers.forEach { offer -> OfferCard(offer) { (context as? Activity)?.let { vm.buy(it, offer) } } }
                }
            }
            Text(stringResource(R.string.premium_terms), style = MaterialTheme.typography.bodySmall)
            if (st.signedIn) {
                OutlinedButton(onClick = vm::restore, enabled = !ui.busy, modifier = Modifier.fillMaxWidth().testTag("premium_restore")) {
                    Text(stringResource(R.string.premium_restore))
                }
            }
            TextButton(onClick = { context.startActivity(manageSubscriptionIntent(e.productId)) }) { Text(stringResource(R.string.manage_subscription)) }
        }
    }
}

@Composable
private fun OfferCard(offer: SubscriptionOffer, onBuy: () -> Unit) {
    val period = stringResource(if (offer.billingPeriod.endsWith("Y")) R.string.premium_period_year else R.string.premium_period_month)
    val price = stringResource(R.string.premium_price, offer.formattedPrice, period)
    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.secondaryContainer), modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Text(price, style = MaterialTheme.typography.titleLarge)
            offer.freeTrialPeriod?.let { Text(stringResource(R.string.premium_trial, isoPeriodLabel(it), price)) }
            offer.introPrice?.let { Text(stringResource(R.string.premium_intro_price, it)) }
            Button(onClick = onBuy, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("premium_buy_${offer.basePlanId}")) {
                Text(stringResource(R.string.premium_subscribe))
            }
        }
    }
}

/** “P7D”, “P1M” gibi ISO süreleri yerel, kısa biçime çevirir (ör. 7 gün). */
@Composable
fun isoPeriodLabel(iso: String): String {
    val m = Regex("P(\\d+)([DWMY])").matchEntire(iso) ?: return iso
    val n = m.groupValues[1].toInt()
    val res = when (m.groupValues[2]) { "D" -> R.plurals.period_days; "W" -> R.plurals.period_weeks; "M" -> R.plurals.period_months; else -> R.plurals.period_years }
    return androidx.compose.ui.res.pluralStringResource(res, n, n)
}
