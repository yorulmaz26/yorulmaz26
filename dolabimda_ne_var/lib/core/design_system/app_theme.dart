import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';
import 'luxe.dart';

/// Sistem yazı ölçeğine uyumlu tipografi (sp tabanlı, sabit ölçek yok).
abstract final class AppTypography {
  static TextTheme textTheme(AppPalette p) {
    final base = Typography.material2021(
      platform: TargetPlatform.android,
    ).black;
    final colored = base.apply(
      bodyColor: p.textPrimary,
      displayColor: p.textPrimary,
    );
    return colored.copyWith(
      headlineSmall: colored.headlineSmall
          ?.copyWith(fontWeight: FontWeight.w600, height: 1.25),
      titleLarge:
          colored.titleLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
      titleMedium: colored.titleMedium
          ?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
      bodyMedium: colored.bodyMedium?.copyWith(height: 1.4),
      bodySmall:
          colored.bodySmall?.copyWith(color: p.textSecondary, height: 1.35),
      labelLarge:
          colored.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

abstract final class AppTheme {
  static ThemeData build({
    required LookProfile profile,
    required Brightness brightness,
    required LookDensity density,
    bool reducedMotion = false,
  }) {
    final p = AppPalettes.resolve(profile, brightness);
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.secondary,
      onSecondary: p.onSecondary,
      secondaryContainer: p.surfaceVariant,
      onSecondaryContainer: p.textPrimary,
      tertiary: p.accent,
      onTertiary: p.onPrimary,
      error: p.error,
      onError: p.onError,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.background,
      surfaceContainer: p.surfaceVariant,
      surfaceContainerHigh: p.surfaceVariant,
      surfaceContainerHighest: p.surfaceVariant,
      outline: p.outline,
      outlineVariant: p.outline.withValues(alpha: 0.4),
    );
    final text = AppTypography.textTheme(p);
    const shapeMd = RoundedRectangleBorder(borderRadius: AppRadius.mdAll);
    const minSize = Size(AppSizes.minTouchTarget, AppSizes.minTouchTarget);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      // Zemin her sayfada AppBackdrop ile boyanır (geçiş oluşturucusu).
      scaffoldBackgroundColor: const Color(0x00000000),
      textTheme: text,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [
        AppTokens(
          palette: p,
          profile: profile,
          density: density,
          reducedMotion: reducedMotion,
        ),
      ],
      pageTransitionsTheme: PageTransitionsTheme(builders: {
        for (final pl in TargetPlatform.values)
          pl: BackdropPageTransitionsBuilder(reducedMotion
              ? const _NoTransitionBuilder()
              : const PageTransitionsTheme().builders[pl] ??
                  const ZoomPageTransitionsBuilder()),
      }),
      appBarTheme: AppBarTheme(
        // Üstte zemin görünür; içerik altına kayınca opak olur.
        backgroundColor: WidgetStateColor.resolveWith((s) =>
            s.contains(WidgetState.scrolledUnder)
                ? p.background
                : p.background.withValues(alpha: 0)),
        surfaceTintColor: const Color(0x00000000),
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: p.outline.withValues(alpha: 0.25)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minSize,
          shape: shapeMd,
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l, vertical: AppSpacing.s),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minSize,
          shape: shapeMd,
          foregroundColor: p.primary,
          side: BorderSide(color: p.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minSize, foregroundColor: p.primary),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minSize),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        border: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: p.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smAll,
          borderSide: BorderSide(color: p.outline.withValues(alpha: 0.6)),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m, vertical: AppSpacing.m),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: p.outline.withValues(alpha: 0.5)),
        selectedColor: p.primaryContainer,
        labelStyle: text.labelLarge?.copyWith(color: p.textPrimary),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelSmall?.copyWith(color: p.textPrimary),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? p.onPrimaryContainer
                : p.textSecondary,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        shape: shapeMd,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      dividerTheme: DividerThemeData(color: p.outline.withValues(alpha: 0.25)),
    );
  }
}

class _NoTransitionBuilder extends PageTransitionsBuilder {
  const _NoTransitionBuilder();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
          Animation<double> a, Animation<double> s, Widget child) =>
      child;
}
