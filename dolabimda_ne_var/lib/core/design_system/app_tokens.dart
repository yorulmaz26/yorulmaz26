import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Görünüm profili: renk paleti ve vurgu (kadın odaklı / erkek odaklı / nötr).
/// Cinsiyet seçiminden bağımsız olarak kullanıcı tarafından değiştirilebilir.
enum LookProfile { feminine, masculine, neutral }

/// Yoğunluk: detaylı (görsel zengin, alt kategori odaklı) veya sade
/// (hızlı eylemler, özet odaklı). Tüm yetenekler her iki modda da aynıdır.
enum LookDensity { detailed, simple }

/// Ham renk tokenları. Widget içine sabit renk yazılmaz; her renk buradan gelir.
/// Marka renkleri (ör. pudra #D9A8AE, şampanya #B89560) metin için yeterli
/// kontrast sağlamadığından yalnızca yüzey/vurgu olarak kullanılır; metin ve
/// buton renkleri WCAG AA (4.5:1) sağlayan koyulaştırılmış türevlerdir.
/// Gerekçe: docs/design-system.md › "Kontrast düzeltmeleri".
@immutable
class AppPalette {
  const AppPalette({
    required this.id,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.error,
    required this.onError,
    required this.success,
    required this.brightness,
  });

  final String id;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;
  final Color error;
  final Color onError;
  final Color success;
  final Brightness brightness;

  /// Kontrast doğrulaması yapılan metin/arka plan çiftleri (test edilir).
  Map<String, (Color, Color)> get contrastPairs => {
        'textPrimary/background': (textPrimary, background),
        'textPrimary/surface': (textPrimary, surface),
        'textSecondary/background': (textSecondary, background),
        'textSecondary/surface': (textSecondary, surface),
        'onPrimary/primary': (onPrimary, primary),
        'onPrimaryContainer/primaryContainer':
            (onPrimaryContainer, primaryContainer),
        'onSecondary/secondary': (onSecondary, secondary),
        'onError/error': (onError, error),
        'primary/background': (primary, background),
        'error/surface': (error, surface),
      };
}

/// Tüm paletler. Kimlikler kalıcıdır (golden testler ve token JSON ile eşleşir).
abstract final class AppPalettes {
  // Kadın odaklı detaylı profil: ivory, pudra, şampanya, koyu metin.
  static const feminineLight = AppPalette(
    id: 'feminine.light',
    background: Color(0xFFFAF7F2), // ivory
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF3E6E4),
    primary: Color(0xFF8A4A53), // pudra'nın erişilebilir koyu türevi
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD9A8AE), // pudra
    onPrimaryContainer: Color(0xFF302B2B),
    secondary: Color(0xFF6F5428), // şampanya'nın erişilebilir koyu türevi
    onSecondary: Color(0xFFFFFFFF),
    accent: Color(0xFFB89560), // şampanya (yalnız süs/ikon arka planı)
    textPrimary: Color(0xFF302B2B), // koyu metin
    textSecondary: Color(0xFF5E5454),
    outline: Color(0xFF8C8080),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    success: Color(0xFF2E6B3A),
    brightness: Brightness.light,
  );

  static const feminineDark = AppPalette(
    id: 'feminine.dark',
    background: Color(0xFF1C1818),
    surface: Color(0xFF262121),
    surfaceVariant: Color(0xFF3A3030),
    primary: Color(0xFFE7BCC1),
    onPrimary: Color(0xFF302B2B),
    primaryContainer: Color(0xFF6A3A41),
    onPrimaryContainer: Color(0xFFFBEFF0),
    secondary: Color(0xFFD9BC8C),
    onSecondary: Color(0xFF2A2010),
    accent: Color(0xFFB89560),
    textPrimary: Color(0xFFF5EEEE),
    textSecondary: Color(0xFFCFC3C3),
    outline: Color(0xFF9A8E8E),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    success: Color(0xFF9AD3A5),
    brightness: Brightness.dark,
  );

  // Erkek odaklı sade profil: kırık beyaz, lacivert, antrasit, mavi-yeşil vurgu.
  static const masculineLight = AppPalette(
    id: 'masculine.light',
    background: Color(0xFFF7F8FA), // kırık beyaz
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE6EAF0),
    primary: Color(0xFF14243A), // lacivert
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD3E0EE),
    onPrimaryContainer: Color(0xFF14243A),
    secondary: Color(0xFF1F6A6E), // mavi-yeşil #287C80'in metin için koyu türevi
    onSecondary: Color(0xFFFFFFFF),
    accent: Color(0xFF287C80), // mavi-yeşil vurgu
    textPrimary: Color(0xFF14243A),
    textSecondary: Color(0xFF303A46), // antrasit
    outline: Color(0xFF6B7684),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    success: Color(0xFF2E6B3A),
    brightness: Brightness.light,
  );

  static const masculineDark = AppPalette(
    id: 'masculine.dark',
    background: Color(0xFF0E1622),
    surface: Color(0xFF17212E),
    surfaceVariant: Color(0xFF303A46), // antrasit
    primary: Color(0xFF9CC4E8),
    onPrimary: Color(0xFF0E1622),
    primaryContainer: Color(0xFF26405F),
    onPrimaryContainer: Color(0xFFE3EEF9),
    secondary: Color(0xFF7FC9CC),
    onSecondary: Color(0xFF0E1622),
    accent: Color(0xFF287C80),
    textPrimary: Color(0xFFEEF2F6),
    textSecondary: Color(0xFFC3CBD5),
    outline: Color(0xFF8792A0),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    success: Color(0xFF9AD3A5),
    brightness: Brightness.dark,
  );

  // Nötr profil: iki paletin ortak, cinsiyetten bağımsız sade türevi.
  // ClosetNexa varsayılan paleti: krem / antrasit / altın (görsel paketi).
  // Altın (accent) yalnızca dekor içindir; küçük metinde kullanılmaz.
  static const neutralLight = AppPalette(
    id: 'neutral.light',
    background: Color(0xFFFAF6EE),
    surface: Color(0xFFFFFDF9),
    surfaceVariant: Color(0xFFEEE6DB),
    primary: Color(0xFF302D2A),
    onPrimary: Color(0xFFFAF6EE),
    primaryContainer: Color(0xFFE9DCC6),
    onPrimaryContainer: Color(0xFF302D2A),
    secondary: Color(0xFF7A5A2B),
    onSecondary: Color(0xFFFFFFFF),
    accent: Color(0xFFB58A4A),
    textPrimary: Color(0xFF302D2A),
    textSecondary: Color(0xFF5E554D),
    outline: Color(0xFF8C8279),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    success: Color(0xFF2E6B3A),
    brightness: Brightness.light,
  );

  static const neutralDark = AppPalette(
    id: 'neutral.dark',
    background: Color(0xFF1C1A18),
    surface: Color(0xFF262320),
    surfaceVariant: Color(0xFF3A3530),
    primary: Color(0xFFE2C48F),
    onPrimary: Color(0xFF302D2A),
    primaryContainer: Color(0xFF4A3D2A),
    onPrimaryContainer: Color(0xFFF3E6CF),
    secondary: Color(0xFFD8B27A),
    onSecondary: Color(0xFF302D2A),
    accent: Color(0xFFB58A4A),
    textPrimary: Color(0xFFF3EEE6),
    textSecondary: Color(0xFFCFC6BB),
    outline: Color(0xFF9A9087),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    success: Color(0xFF9AD3A5),
    brightness: Brightness.dark,
  );

  static const all = [
    feminineLight,
    feminineDark,
    masculineLight,
    masculineDark,
    neutralLight,
    neutralDark,
  ];

  static AppPalette resolve(LookProfile profile, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (profile) {
      LookProfile.feminine => dark ? feminineDark : feminineLight,
      LookProfile.masculine => dark ? masculineDark : masculineLight,
      LookProfile.neutral => dark ? neutralDark : neutralLight,
    };
  }
}

/// 8 dp grid tabanlı boşluklar.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16; // varsayılan yatay boşluk
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double screenHorizontal = m;
}

/// Kart yarıçapları: 12 / 16 / 24 dp.
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
}

/// Sabit ölçüler (sürümler boyunca değişmez; golden testlerle korunur).
abstract final class AppSizes {
  static const double minTouchTarget = 48;
  static const double garmentAspect = 3 / 4; // fotoğraf kartı 3:4
  static const double outfitPreviewAspect = 4 / 5; // kombin önizleme
  static const double featureCardHeight = 112;
  static const double featureCardMinWidth = 148;
  static const double iconM = 24;
  static const double iconL = 32;
  static const double iconXl = 56;
  static const double maxContentWidth = 840;

  /// Ekran genişliğine göre adaptif ızgara sütun sayısı.
  static int gridColumns(double width, {double minTile = 150}) {
    final usable = width - AppSpacing.m * 2;
    return (usable / minTile).floor().clamp(2, 6);
  }
}

/// Hareket süreleri; azaltılmış hareket açıksa sıfırlanır.
abstract final class AppMotion {
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static Duration of(Duration d, {required bool reduced}) =>
      reduced ? Duration.zero : d;
}

/// Temaya bağlı, widget'ların okuduğu token uzantısı.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.palette,
    required this.profile,
    required this.density,
    required this.reducedMotion,
  });

  final AppPalette palette;
  final LookProfile profile;
  final LookDensity density;
  final bool reducedMotion;

  bool get isDetailed => density == LookDensity.detailed;

  Duration motion(Duration d) => AppMotion.of(d, reduced: reducedMotion);

  static AppTokens of(BuildContext context) =>
      Theme.of(context).extension<AppTokens>()!;

  @override
  AppTokens copyWith({
    AppPalette? palette,
    LookProfile? profile,
    LookDensity? density,
    bool? reducedMotion,
  }) =>
      AppTokens(
        palette: palette ?? this.palette,
        profile: profile ?? this.profile,
        density: density ?? this.density,
        reducedMotion: reducedMotion ?? this.reducedMotion,
      );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) =>
      t < 0.5 ? this : (other as AppTokens? ?? this);
}

/// WCAG göreli parlaklık ve kontrast oranı (test ve doğrulama için).
double relativeLuminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}
