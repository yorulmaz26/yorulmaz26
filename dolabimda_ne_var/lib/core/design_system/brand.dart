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

/// Ekran üstü dekoratif marka fotoğrafları (docs/brand/photo-prompts ile
/// üretildi; dosya adları prompttaki teslim adlarıdır). Yazı içermez.
abstract final class BrandPhotos {
  static const onbLanguage = 'assets/photos/onb_language.jpg';
  static const onbPage1 = 'assets/photos/onb_page1.jpg';
  static const onbPage2 = 'assets/photos/onb_page2.jpg';
  static const onbPage3 = 'assets/photos/onb_page3.jpg';
  static const welcomeAuth = 'assets/photos/welcome_auth.jpg';
  static const onbStyle = 'assets/photos/onb_style.jpg';
  static const authSignIn = 'assets/photos/auth_sign_in.jpg';
  static const authSignUp = 'assets/photos/auth_sign_up.jpg';
  static const authVerify = 'assets/photos/auth_verify.jpg';
  static const authReset = 'assets/photos/auth_reset.jpg';

  // Paket 02 – ana sayfa araçları
  static const homeDailyStyle = 'assets/photos/home_daily_style.jpg';
  static const homeStyleChat = 'assets/photos/home_style_chat.jpg';
  static const homeShopping = 'assets/photos/home_shopping.jpg';
  static const homeShoppingAnalyze = 'assets/photos/home_shopping_analyze.jpg';
  static const homeTravel = 'assets/photos/home_travel.jpg';
  static const homeInspiration = 'assets/photos/home_inspiration.jpg';
  static const homeSpecialEvents = 'assets/photos/home_special_events.jpg';
  static const homeNotifications = 'assets/photos/home_notifications.jpg';
  static const homeSmartOutfit = 'assets/photos/home_smart_outfit.jpg';
  static const homeWeekSummary = 'assets/photos/home_week_summary.jpg';

  // Paket 03/04 – kategoriler (üst kategori kimliği → fotoğraf). Yalnızca
  // kategori seçiminde/çiplerinde kullanılır; kullanıcının fotoğrafsız
  // kıyafeti için yer tutucu olarak KULLANILMAZ (kendi kıyafeti sanılmasın).
  static const byCategory = <String, String>{
    'cat.tops': 'assets/photos/cat_tops.jpg',
    'cat.bottoms': 'assets/photos/cat_bottoms.jpg',
    'cat.dresses': 'assets/photos/cat_dresses.jpg',
    'cat.skirts': 'assets/photos/cat_skirts.jpg',
    'cat.jumpsuits': 'assets/photos/cat_jumpsuits.jpg',
    'cat.suits': 'assets/photos/cat_suits.jpg',
    'cat.outerwear': 'assets/photos/cat_outerwear.jpg',
    'cat.shoes': 'assets/photos/cat_shoes.jpg',
    'cat.bags': 'assets/photos/cat_bags.jpg',
    'cat.belts': 'assets/photos/cat_belts.jpg',
  };

  /// Araç kartlarında simge yerine gösterilen küçük fotoğraf (özellik kimliği).
  /// Yakında olan özellikler fotoğrafla tanıtılmaz; simgeleri kalır.
  static const byFeature = <String, String>{
    'outfits_suggest_basic': homeSmartOutfit,
    'daily_style': homeDailyStyle,
    'style_chat': homeStyleChat,
    'shopping': homeShopping,
    'shopping_analyze': homeShoppingAnalyze,
    'travel': homeTravel,
    'inspiration': homeInspiration,
    'special_events': homeSpecialEvents,
    'notifications': homeNotifications,
  };
}

/// Dekoratif fotoğraf: oranı korunur, yüksekliği ekranın [maxHeightFactor]
/// kadarıyla sınırlanır (küçük ekranda formu aşağı itmesin). Ekran okuyucudan
/// gizlenir; dosya yüklenemezse yer kaplamaz.
class BrandPhoto extends StatelessWidget {
  const BrandPhoto(this.asset,
      {required this.aspectRatio, this.maxHeightFactor = 0.3, super.key});
  final String asset;
  final double aspectRatio;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final maxH = mq.size.height * maxHeightFactor;
    return ExcludeSemantics(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                cacheWidth: (maxH * aspectRatio * mq.devicePixelRatio).ceil(),
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Küçük, dekoratif fotoğraf (kart simgesi, kategori çipi). Ekran okuyucudan
/// gizlidir; yüklenemezse aynı boyutta boşluk bırakır.
class BrandThumb extends StatelessWidget {
  const BrandThumb(this.asset,
      {required this.size, this.circle = false, this.radius = 8, super.key});
  final String asset;
  final double size;
  final bool circle;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      errorBuilder: (_, _, _) => SizedBox(width: size, height: size),
    );
    return ExcludeSemantics(
      child: circle
          ? ClipOval(child: img)
          : ClipRRect(borderRadius: BorderRadius.circular(radius), child: img),
    );
  }
}

/// Marka renkleri (görsel paketindeki önerilen tokenlar).
/// Altın yalnızca dekor/vurgu içindir; küçük metinde kullanılmaz.
abstract final class BrandColors {
  static const cream = Color(0xFFFAF6EE);
  static const anthracite = Color(0xFF302D2A);
  static const gold = Color(0xFFB58A4A);
  static const taupe = Color(0xFFB8A79A);
}
