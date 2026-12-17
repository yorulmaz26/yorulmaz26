package com.magiclumos.bugunneoldu.core

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import com.magiclumos.bugunneoldu.core.designsystem.AppTheme
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Her temada küçük metin için WCAG AA (4.5:1) kontrastı. */
class ThemeContrastTest {
    private fun ratio(a: Color, b: Color): Double {
        val (hi, lo) = listOf(a.luminance(), b.luminance()).sortedDescending()
        return (hi + 0.05) / (lo + 0.05)
    }

    @Test fun allThemes_meetAaForText() {
        AppTheme.entries.forEach { t ->
            val p = t.palette
            val pairs = mapOf(
                "onPrimary/primary" to ratio(Color.White, p.primary),
                "primary/background" to ratio(p.primary, p.background),
                "onBackground/background" to ratio(p.onBackground, p.background),
                "onSurfaceVariant/background" to ratio(p.onSurfaceVariant, p.background),
                "onSurfaceVariant/card" to ratio(p.onSurfaceVariant, Color.White),
                "onPrimaryContainer/primaryContainer" to ratio(p.onPrimaryContainer, p.primaryContainer),
                "onTertiaryContainer/tertiaryContainer" to ratio(p.onTertiaryContainer, p.tertiaryContainer),
            )
            pairs.forEach { (name, r) -> assertTrue("${t.name} $name = $r", r >= 4.5) }
        }
    }

    @Test fun premiumTheme_fallsBackToClassicWithoutPremium() {
        assertEquals(AppTheme.CLASSIC, AppTheme.effective("ocean", premiumActive = false))
        assertEquals(AppTheme.OCEAN, AppTheme.effective("ocean", premiumActive = true))
        assertEquals(AppTheme.CLASSIC, AppTheme.effective("bilinmeyen", premiumActive = true))
        assertTrue("klasik tema ücretsiz", !AppTheme.CLASSIC.premium)
    }
}
