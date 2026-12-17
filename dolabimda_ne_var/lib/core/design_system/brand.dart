import 'package:material_ui/material_ui.dart';

/// ClosetNexa onaylı görsel paketi (docs/brand/source) — uygulama içi kopyalar.
/// Kaynak dosyalar değiştirilmez; buradakiler boyutu küçültülmüş türevlerdir.
abstract final class BrandAssets {
  /// Dikey açılış görseli (1024x1536). Oranı korunarak gösterilir.
  static const splash = 'assets/branding/closetnexa_splash.jpg';

  /// Yatay marka logosu (3:2). Hakkında/Destek bölümünde, oran korunarak.
  static const logo = 'assets/branding/closetnexa_logo.jpg';
  static const logoAspectRatio = 1536 / 1024;
}

/// Marka renkleri (görsel paketindeki önerilen tokenlar).
/// Altın yalnızca dekor/vurgu içindir; küçük metinde kullanılmaz.
abstract final class BrandColors {
  static const cream = Color(0xFFFAF6EE);
  static const anthracite = Color(0xFF302D2A);
  static const gold = Color(0xFFB58A4A);
  static const taupe = Color(0xFFB8A79A);
}
