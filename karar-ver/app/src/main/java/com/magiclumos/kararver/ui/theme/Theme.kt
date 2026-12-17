package com.magiclumos.kararver.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.magiclumos.kararver.data.settings.ThemeMode

// Marka paleti
val Navy = Color(0xFF14243A)
val Turquoise = Color(0xFF20B8A6)
val Gold = Color(0xFFD6AD60)
val Cream = Color(0xFFF7F5F1)

// Kontrast için türetilmiş tonlar (WCAG AA: metin ≥ 4.5:1)
val TurquoiseDeep = Color(0xFF0B6E63)   // beyaz üzerinde 5.9:1
val GoldDeep = Color(0xFF7A5A14)        // krem üzerinde 5.8:1
val NavySoft = Color(0xFF22395A)
val Ink = Color(0xFF1B1F24)

private val LightColors = lightColorScheme(
    primary = Navy,
    onPrimary = Color.White,
    primaryContainer = Color(0xFFD6E3F5),
    onPrimaryContainer = Navy,
    secondary = TurquoiseDeep,
    onSecondary = Color.White,
    secondaryContainer = Color(0xFFC7F0EA),
    onSecondaryContainer = Color(0xFF00382F),
    tertiary = GoldDeep,
    onTertiary = Color.White,
    tertiaryContainer = Color(0xFFF6E5C2),
    onTertiaryContainer = Color(0xFF3A2A00),
    background = Cream,
    onBackground = Ink,
    surface = Cream,
    onSurface = Ink,
    surfaceVariant = Color(0xFFE9E5DD),
    onSurfaceVariant = Color(0xFF4A4740),
    surfaceContainerLowest = Color.White,
    surfaceContainerLow = Color(0xFFFCFAF6),
    surfaceContainer = Color(0xFFF1EEE8),
    surfaceContainerHigh = Color(0xFFECE8E1),
    surfaceContainerHighest = Color(0xFFE6E2DA),
    outline = Color(0xFF7A766E),
    outlineVariant = Color(0xFFCFCAC0),
    error = Color(0xFFB3261E),
)

private val DarkColors = darkColorScheme(
    primary = Turquoise,
    onPrimary = Navy,
    primaryContainer = Color(0xFF0E4F48),
    onPrimaryContainer = Color(0xFFC7F0EA),
    secondary = Color(0xFF7FDCCF),
    onSecondary = Color(0xFF00382F),
    secondaryContainer = Color(0xFF16413C),
    onSecondaryContainer = Color(0xFFC7F0EA),
    tertiary = Gold,
    onTertiary = Navy,
    tertiaryContainer = Color(0xFF5A4513),
    onTertiaryContainer = Color(0xFFF6E5C2),
    background = Color(0xFF0D1828),
    onBackground = Color(0xFFE8ECF2),
    surface = Color(0xFF0D1828),
    onSurface = Color(0xFFE8ECF2),
    surfaceVariant = Color(0xFF2A3A50),
    onSurfaceVariant = Color(0xFFC2CBD8),
    surfaceContainerLowest = Color(0xFF091220),
    surfaceContainerLow = Color(0xFF111E30),
    surfaceContainer = Navy,
    surfaceContainerHigh = Color(0xFF1C2E46),
    surfaceContainerHighest = NavySoft,
    outline = Color(0xFF8C98AA),
    outlineVariant = Color(0xFF3A4A60),
)

private val AppTypography = Typography().run {
    copy(
        headlineMedium = headlineMedium.copy(fontWeight = FontWeight.SemiBold),
        headlineSmall = headlineSmall.copy(fontWeight = FontWeight.SemiBold),
        titleLarge = titleLarge.copy(fontWeight = FontWeight.SemiBold),
        titleMedium = titleMedium.copy(fontWeight = FontWeight.SemiBold),
    )
}

val ResultTextStyle = TextStyle(fontSize = 32.sp, fontWeight = FontWeight.Bold, lineHeight = 38.sp)

@Composable
fun KararVerTheme(themeMode: ThemeMode = ThemeMode.SYSTEM, content: @Composable () -> Unit) {
    val dark = when (themeMode) {
        ThemeMode.SYSTEM -> isSystemInDarkTheme()
        ThemeMode.LIGHT -> false
        ThemeMode.DARK -> true
    }
    MaterialTheme(
        colorScheme = if (dark) DarkColors else LightColors,
        typography = AppTypography,
        content = content,
    )
}

/** Seçili çark temasının (arka plan, metin) renk çiftleri. */
fun wheelColors(p: com.magiclumos.kararver.data.settings.WheelPalette): List<Pair<Color, Color>> = when (p) {
    com.magiclumos.kararver.data.settings.WheelPalette.CLASSIC -> WheelColors
    com.magiclumos.kararver.data.settings.WheelPalette.OCEAN -> listOf(
        Color(0xFF0B3C5D) to Color.White, Color(0xFF328CC1) to Color.White, Color(0xFFA9D6E5) to Navy,
        Color(0xFF1D7874) to Color.White, Color(0xFFD9F0F3) to Navy,
    )
    com.magiclumos.kararver.data.settings.WheelPalette.SUNSET -> listOf(
        Color(0xFF6D2E46) to Color.White, Color(0xFFD6AD60) to Navy, Color(0xFFA26769) to Color.White,
        Color(0xFFF4D6A0) to Navy, Color(0xFF3B2C35) to Color.White,
    )
    com.magiclumos.kararver.data.settings.WheelPalette.HIGH_CONTRAST -> listOf(
        Color.Black to Color.White, Color(0xFFFFD500) to Color.Black, Color.White to Color.Black, Color(0xFF0047AB) to Color.White,
    )
    com.magiclumos.kararver.data.settings.WheelPalette.FOREST -> listOf(
        Color(0xFF1B4332) to Color.White, Color(0xFF95D5B2) to Navy, Color(0xFF40916C) to Color.White,
        Color(0xFFD8F3DC) to Navy, Color(0xFF6B4F2A) to Color.White,
    )
    com.magiclumos.kararver.data.settings.WheelPalette.LAVENDER -> listOf(
        Color(0xFF4A3B6B) to Color.White, Color(0xFFD7C9F0) to Navy, Color(0xFF7B61A8) to Color.White,
        Color(0xFFF2EAFB) to Navy, Color(0xFF2E2440) to Color.White,
    )
}

/** Çark dilimleri için sıralı renkler ve üzerlerindeki metin rengi (kontrast ≥ 4.5:1). */
val WheelColors: List<Pair<Color, Color>> = listOf(
    Navy to Color.White,
    Turquoise to Navy,
    Gold to Navy,
    Color(0xFF3D5A80) to Color.White,
    Color(0xFF9EE5DA) to Navy,
    Color(0xFFF1DDB0) to Navy,
)
