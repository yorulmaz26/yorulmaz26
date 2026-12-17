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

private val colorScheme = lightColorScheme(
    primary = BrandColors.Primary,
    onPrimary = Color.White,
    primaryContainer = BrandColors.PrimarySoft,
    onPrimaryContainer = Color(0xFF3D2F6B),
    secondary = BrandColors.Secondary,
    onSecondary = BrandColors.TextPrimary,
    secondaryContainer = Color(0xFFE7DFF3),
    onSecondaryContainer = BrandColors.TextPrimary,
    tertiary = BrandColors.Accent,
    onTertiary = BrandColors.TextPrimary,
    tertiaryContainer = BrandColors.AccentSoft,
    onTertiaryContainer = Color(0xFF5A3D14),
    background = BrandColors.Background,
    onBackground = BrandColors.TextPrimary,
    surface = BrandColors.Background,
    onSurface = BrandColors.TextPrimary,
    surfaceVariant = Color(0xFFF1EDF4),
    onSurfaceVariant = BrandColors.TextSecondaryAccessible,
    surfaceContainerLowest = Color.White,
    surfaceContainerLow = Color.White,
    surfaceContainer = Color(0xFFFDFCFA),
    surfaceContainerHigh = Color.White,
    surfaceContainerHighest = Color(0xFFF3F0F6),
    outline = Color(0xFFCBC5D1),
    outlineVariant = BrandColors.Outline,
    error = BrandColors.Error,
)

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
fun BugunNeOlduTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = colorScheme, typography = typography, shapes = shapes, content = content)
}
