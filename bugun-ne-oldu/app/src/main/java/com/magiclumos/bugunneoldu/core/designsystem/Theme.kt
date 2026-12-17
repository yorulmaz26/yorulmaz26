package com.magiclumos.bugunneoldu.core.designsystem

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.Typography
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.magiclumos.bugunneoldu.R

/** Marka renkleri (1. aşama tasarım belgesi). */
object BrandColors {
    val Background = Color(0xFFF8F6F2)
    val Primary = Color(0xFF7562A8)
    val Secondary = Color(0xFFB9A8D8)
    val Accent = Color(0xFFE9B982)
    val TextPrimary = Color(0xFF292536)
    val Card = Color(0xFFFFFFFF)
    val TextSecondary = Color(0xFF85808D)

    /**
     * #85808D krem zemin üzerinde ~3.6:1 kontrast verir; küçük metinde WCAG AA (4.5:1) için yetersiz.
     * Küçük ikincil metinlerde aynı tonun koyulaştırılmış hâli kullanılır (~5.3:1).
     */
    val TextSecondaryAccessible = Color(0xFF6B6674)
    val PrimarySoft = Color(0xFFEDE8F6)
    val AccentSoft = Color(0xFFFBF0E3)
    val Outline = Color(0xFFE6E1EA)
    val Error = Color(0xFFB3261E)
}

/**
 * Bir temanın renk paleti. Her palet, küçük metinde WCAG AA (4.5:1) kontrastı sağlayacak şekilde seçilmiştir
 * (ThemeContrastTest bunu denetler).
 */
data class ThemePalette(
    val primary: Color,
    val primaryContainer: Color,
    val onPrimaryContainer: Color,
    val secondary: Color,
    val secondaryContainer: Color,
    val tertiary: Color,
    val tertiaryContainer: Color,
    val onTertiaryContainer: Color,
    val background: Color,
    val onBackground: Color,
    val onSurfaceVariant: Color,
    val surfaceVariant: Color,
    val surfaceContainer: Color,
    val surfaceContainerHighest: Color,
    val outline: Color,
    val outlineVariant: Color,
)

fun ThemePalette.toColorScheme() = lightColorScheme(
    primary = primary,
    onPrimary = Color.White,
    primaryContainer = primaryContainer,
    onPrimaryContainer = onPrimaryContainer,
    secondary = secondary,
    onSecondary = onBackground,
    secondaryContainer = secondaryContainer,
    onSecondaryContainer = onBackground,
    tertiary = tertiary,
    onTertiary = onBackground,
    tertiaryContainer = tertiaryContainer,
    onTertiaryContainer = onTertiaryContainer,
    background = background,
    onBackground = onBackground,
    surface = background,
    onSurface = onBackground,
    surfaceVariant = surfaceVariant,
    onSurfaceVariant = onSurfaceVariant,
    surfaceContainerLowest = Color.White,
    surfaceContainerLow = Color.White,
    surfaceContainer = surfaceContainer,
    surfaceContainerHigh = Color.White,
    surfaceContainerHighest = surfaceContainerHighest,
    outline = outline,
    outlineVariant = outlineVariant,
    error = BrandColors.Error,
)

/** Uygulama temaları. Klasik tema her zaman ücretsizdir; diğerleri Premium ile açılır. */
enum class AppTheme(val key: String, val premium: Boolean, @androidx.annotation.StringRes val nameRes: Int, val palette: ThemePalette) {
    CLASSIC(
        "classic", false, R.string.theme_classic,
        ThemePalette(
            primary = BrandColors.Primary, primaryContainer = BrandColors.PrimarySoft, onPrimaryContainer = Color(0xFF3D2F6B),
            secondary = BrandColors.Secondary, secondaryContainer = Color(0xFFE7DFF3),
            tertiary = BrandColors.Accent, tertiaryContainer = BrandColors.AccentSoft, onTertiaryContainer = Color(0xFF5A3D14),
            background = BrandColors.Background, onBackground = BrandColors.TextPrimary,
            onSurfaceVariant = BrandColors.TextSecondaryAccessible, surfaceVariant = Color(0xFFF1EDF4),
            surfaceContainer = Color(0xFFFDFCFA), surfaceContainerHighest = Color(0xFFF3F0F6),
            outline = Color(0xFFCBC5D1), outlineVariant = BrandColors.Outline,
        ),
    ),
    OCEAN(
        "ocean", true, R.string.theme_ocean,
        ThemePalette(
            primary = Color(0xFF1D6680), primaryContainer = Color(0xFFDCEEF3), onPrimaryContainer = Color(0xFF0E3A4A),
            secondary = Color(0xFF8CC3D3), secondaryContainer = Color(0xFFD9ECF2),
            tertiary = Color(0xFFF0B67F), tertiaryContainer = Color(0xFFFBEFE3), onTertiaryContainer = Color(0xFF5A3D14),
            background = Color(0xFFF3F7F8), onBackground = Color(0xFF1E2A30),
            onSurfaceVariant = Color(0xFF5B6970), surfaceVariant = Color(0xFFE8F0F2),
            surfaceContainer = Color(0xFFFAFCFC), surfaceContainerHighest = Color(0xFFE6EFF1),
            outline = Color(0xFFB9C9CF), outlineVariant = Color(0xFFDCE6E9),
        ),
    ),
    FOREST(
        "forest", true, R.string.theme_forest,
        ThemePalette(
            primary = Color(0xFF3A6B4A), primaryContainer = Color(0xFFE0ECDF), onPrimaryContainer = Color(0xFF1F3D29),
            secondary = Color(0xFFA9C8A0), secondaryContainer = Color(0xFFE3EEDD),
            tertiary = Color(0xFFD9A86C), tertiaryContainer = Color(0xFFF7EEDD), onTertiaryContainer = Color(0xFF5A4214),
            background = Color(0xFFF4F6F1), onBackground = Color(0xFF222B24),
            onSurfaceVariant = Color(0xFF5E6A60), surfaceVariant = Color(0xFFEAEFE6),
            surfaceContainer = Color(0xFFFBFCFA), surfaceContainerHighest = Color(0xFFE8EDE4),
            outline = Color(0xFFC0CCBF), outlineVariant = Color(0xFFDFE6DC),
        ),
    ),
    SUNSET(
        "sunset", true, R.string.theme_sunset,
        ThemePalette(
            primary = Color(0xFF9A4A2A), primaryContainer = Color(0xFFF7E3D7), onPrimaryContainer = Color(0xFF5A2611),
            secondary = Color(0xFFE8B49A), secondaryContainer = Color(0xFFF6E2D8),
            tertiary = Color(0xFFD6A84A), tertiaryContainer = Color(0xFFFAF0D8), onTertiaryContainer = Color(0xFF5A4612),
            background = Color(0xFFFBF5F0), onBackground = Color(0xFF2E2420),
            onSurfaceVariant = Color(0xFF6E625C), surfaceVariant = Color(0xFFF4EAE3),
            surfaceContainer = Color(0xFFFDFAF7), surfaceContainerHighest = Color(0xFFF2E8E1),
            outline = Color(0xFFD5C4BA), outlineVariant = Color(0xFFEDE1D9),
        ),
    ),
    ROSE(
        "rose", true, R.string.theme_rose,
        ThemePalette(
            primary = Color(0xFF934062), primaryContainer = Color(0xFFF6E1E9), onPrimaryContainer = Color(0xFF4F1A31),
            secondary = Color(0xFFDDB0C2), secondaryContainer = Color(0xFFF3E0E8),
            tertiary = Color(0xFFE9B982), tertiaryContainer = Color(0xFFFBEFE3), onTertiaryContainer = Color(0xFF5A3D14),
            background = Color(0xFFFBF4F6), onBackground = Color(0xFF2E2228),
            onSurfaceVariant = Color(0xFF6E6268), surfaceVariant = Color(0xFFF3E9ED),
            surfaceContainer = Color(0xFFFDFAFB), surfaceContainerHighest = Color(0xFFF1E7EB),
            outline = Color(0xFFD5C3CB), outlineVariant = Color(0xFFEDE1E6),
        ),
    ),
    ;

    companion object {
        fun of(key: String?): AppTheme = entries.firstOrNull { it.key == key } ?: CLASSIC

        /** Premium yoksa Premium tema uygulanmaz (seçim silinmez; Premium dönünce yeniden uygulanır). */
        fun effective(key: String?, premiumActive: Boolean): AppTheme = of(key).let { if (it.premium && !premiumActive) CLASSIC else it }
    }
}

val NunitoSans = FontFamily(
    Font(R.font.nunito_sans_400, FontWeight.Normal),
    Font(R.font.nunito_sans_600, FontWeight.SemiBold),
    Font(R.font.nunito_sans_700, FontWeight.Bold),
    Font(R.font.nunito_sans_800, FontWeight.ExtraBold),
)

private fun style(size: Int, line: Int, weight: FontWeight, spacing: Double = 0.0) = TextStyle(
    fontFamily = NunitoSans,
    fontWeight = weight,
    fontSize = size.sp,
    lineHeight = line.sp,
    letterSpacing = spacing.sp,
)

private val typography = Typography(
    displaySmall = style(34, 42, FontWeight.ExtraBold),
    headlineLarge = style(30, 38, FontWeight.ExtraBold),
    headlineMedium = style(26, 34, FontWeight.ExtraBold),
    headlineSmall = style(22, 30, FontWeight.Bold),
    titleLarge = style(20, 28, FontWeight.Bold),
    titleMedium = style(17, 24, FontWeight.Bold),
    titleSmall = style(15, 22, FontWeight.Bold),
    bodyLarge = style(17, 26, FontWeight.Normal),
    bodyMedium = style(15, 22, FontWeight.Normal),
    bodySmall = style(13, 18, FontWeight.Normal),
    labelLarge = style(15, 20, FontWeight.Bold),
    labelMedium = style(13, 18, FontWeight.SemiBold),
    labelSmall = style(12, 16, FontWeight.SemiBold, 0.2),
)

private val shapes = Shapes(
    extraSmall = RoundedCornerShape(10.dp),
    small = RoundedCornerShape(16.dp),
    medium = RoundedCornerShape(18.dp),
    large = RoundedCornerShape(22.dp),
    extraLarge = RoundedCornerShape(28.dp),
)

object Spacing {
    val xs = 4.dp
    val sm = 8.dp
    val md = 12.dp
    val lg = 16.dp
    val xl = 20.dp
    val xxl = 28.dp
    val screen = 20.dp
}

@Composable
fun BugunNeOlduTheme(theme: AppTheme = AppTheme.CLASSIC, content: @Composable () -> Unit) {
    val scheme = androidx.compose.runtime.remember(theme) { theme.palette.toColorScheme() }
    MaterialTheme(colorScheme = scheme, typography = typography, shapes = shapes, content = content)
}
