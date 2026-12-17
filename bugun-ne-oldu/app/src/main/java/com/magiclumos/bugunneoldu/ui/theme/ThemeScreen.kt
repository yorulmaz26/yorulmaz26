package com.magiclumos.bugunneoldu.ui.theme

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.designsystem.AppCard
import com.magiclumos.bugunneoldu.core.designsystem.AppTheme
import com.magiclumos.bugunneoldu.core.designsystem.Spacing
import com.magiclumos.bugunneoldu.data.billing.PremiumManager
import com.magiclumos.bugunneoldu.data.settings.SettingsRepository
import com.magiclumos.bugunneoldu.ui.components.BackTopBar
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class ThemeUiState(val selected: AppTheme = AppTheme.CLASSIC, val premiumActive: Boolean = false)

@HiltViewModel
class ThemeViewModel @Inject constructor(
    private val settings: SettingsRepository,
    premium: PremiumManager,
    private val telemetry: com.magiclumos.bugunneoldu.data.telemetry.Telemetry,
) : ViewModel() {
    val state: StateFlow<ThemeUiState> = combine(settings.settings, premium.premiumActive) { s, active ->
        ThemeUiState(AppTheme.of(s.themeKey), active)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), ThemeUiState())

    /** Premium tema yalnızca Premium etkinse seçilir; değilse false döner (Premium ekranı açılır). */
    fun select(theme: AppTheme): Boolean {
        if (theme.premium && !state.value.premiumActive) return false
        viewModelScope.launch { settings.setTheme(theme.key) }
        telemetry.event(com.magiclumos.bugunneoldu.data.telemetry.TelemetryEvent.ThemeChanged(theme.key))
        return true
    }
}

@Composable
fun ThemeScreen(onBack: () -> Unit, onOpenPremium: () -> Unit, viewModel: ThemeViewModel = hiltViewModel()) {
    val s by viewModel.state.collectAsStateWithLifecycle()
    Scaffold(topBar = { BackTopBar(stringResource(R.string.theme_title), onBack) }) { padding ->
        LazyColumn(
            Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(start = Spacing.screen, end = Spacing.screen, bottom = Spacing.xxl),
            verticalArrangement = Arrangement.spacedBy(Spacing.md),
        ) {
            item {
                Text(
                    stringResource(R.string.theme_note),
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            items(AppTheme.entries) { theme ->
                val locked = theme.premium && !s.premiumActive
                val applied = AppTheme.effective(s.selected.key, s.premiumActive) == theme
                AppCard(contentPadding = 0.dp) {
                    Row(
                        Modifier
                            .fillMaxWidth()
                            .heightIn(min = 64.dp)
                            .selectable(selected = applied, role = Role.RadioButton) {
                                if (!viewModel.select(theme)) onOpenPremium()
                            }
                            .padding(horizontal = Spacing.lg, vertical = Spacing.md),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(Spacing.md),
                    ) {
                        Swatches(theme)
                        Column(Modifier.weight(1f)) {
                            Text(stringResource(theme.nameRes), style = MaterialTheme.typography.titleSmall)
                            Text(
                                stringResource(if (theme.premium) R.string.theme_premium else R.string.theme_free),
                                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                        }
                        if (locked) {
                            Icon(Icons.Outlined.Lock, contentDescription = stringResource(R.string.theme_locked_cd))
                        } else {
                            RadioButton(selected = applied, onClick = null)
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun Swatches(theme: AppTheme) {
    val p = theme.palette
    Box(
        Modifier.size(44.dp).background(p.background, CircleShape).border(1.dp, p.outline, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
            listOf(p.primary, p.secondary, p.tertiary).forEach { c: Color ->
                Box(Modifier.size(10.dp).background(c, CircleShape))
            }
        }
    }
}
