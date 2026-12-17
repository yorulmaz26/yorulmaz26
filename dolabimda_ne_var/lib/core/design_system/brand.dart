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

  // Paket 05/07 – sekme başlıkları (geniş şerit)
  static const outfitsTab = 'assets/photos/outfits_tab.jpg';
  static const profile = 'assets/photos/profile.jpg';
  /// Kaynak dosya kesik geldi; sağlam üst kısmı geniş şerit olarak kırpıldı.
  static const profileStatsBasic = 'assets/photos/profile_stats_basic.jpg';
  static const calendarTab = 'assets/photos/calendar.jpg';

  // Paket 08/09 – boş durumlar ve durum ekranları (kıyafet içermez)
  static const emptyWardrobe = 'assets/photos/empty_wardrobe.jpg';
  static const emptyOutfits = 'assets/photos/empty_outfits.jpg';
  static const emptyCalendar = 'assets/photos/empty_calendar.jpg';
  static const emptySearch = 'assets/photos/empty_search.jpg';
  static const stateError = 'assets/photos/state_error.jpg';
  static const stateOffline = 'assets/photos/state_offline.jpg';
  static const stateUnavailable = 'assets/photos/state_unavailable.jpg';
  static const stateComingSoon = 'assets/photos/state_coming_soon.jpg';
  static const statePermission = 'assets/photos/state_permission.jpg';
  static const profilePremium = 'assets/photos/profile_premium.jpg';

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
    'cat.jewelry': 'assets/photos/cat_jewelry.jpg',
    'cat.watches': 'assets/photos/cat_watches.jpg',
    'cat.scarves': 'assets/photos/cat_scarves.jpg',
    'cat.ties': 'assets/photos/cat_ties.jpg',
    'cat.accessories': 'assets/photos/cat_accessories.jpg',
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
    // Paket 04 – dolap araçları
    'wardrobe_add': 'assets/photos/wardrobe_add.jpg',
    'wardrobe_batch': 'assets/photos/wardrobe_batch.jpg',
    'wardrobe_care_basic': 'assets/photos/wardrobe_care_basic.jpg',
    'wardrobe_filter': 'assets/photos/wardrobe_filter.jpg',
    'wardrobe_locations': 'assets/photos/wardrobe_locations.jpg',
    // Paket 06 – kombin araçları
    'outfits_one_five': 'assets/photos/outfits_one_five.jpg',
    'outfits_replace': 'assets/photos/outfits_replace.jpg',
    'outfits_mood': 'assets/photos/outfits_mood.jpg',
    'outfits_recreate': 'assets/photos/outfits_recreate.jpg',
    'outfits_refresh': 'assets/photos/outfits_refresh.jpg',
    'outfits_poll': 'assets/photos/outfits_poll.jpg',
    'outfits_couple': 'assets/photos/outfits_couple.jpg',
    'outfits_accessories': 'assets/photos/outfits_accessories.jpg',
    // Paket 05 – dolap modülleri ve kombinler
    'wardrobe_care_advanced': 'assets/photos/wardrobe_care_advanced.jpg',
    'wardrobe_archive': 'assets/photos/wardrobe_archive.jpg',
    'wardrobe_capsule': 'assets/photos/wardrobe_capsule.jpg',
    'wardrobe_optimize': 'assets/photos/wardrobe_optimize.jpg',
    'wardrobe_import': 'assets/photos/wardrobe_import.jpg',
    'wardrobe_challenges': 'assets/photos/wardrobe_challenges.jpg',
    'outfits_create': 'assets/photos/outfits_create.jpg',
    'outfits_suggest_advanced': 'assets/photos/outfits_weather.jpg',
    'outfits_try_on': 'assets/photos/outfits_try_on.jpg',
    // Paket 07 – takvim ve profil
    'calendar_week_plan': 'assets/photos/calendar_week_plan.jpg',
    'calendar_weather': 'assets/photos/calendar_weather.jpg',
    'calendar_journal': 'assets/photos/calendar_journal.jpg',
    'profile_style_basic': 'assets/photos/profile_style_basic.jpg',
    'profile_style_advanced': 'assets/photos/profile_style_advanced.jpg',
    'profile_color_analysis': 'assets/photos/profile_color_analysis.jpg',
    'profile_sizes': 'assets/photos/profile_sizes.jpg',
    'profile_family': 'assets/photos/profile_family.jpg',
    'profile_stats_basic': 'assets/photos/profile_stats_basic.jpg',
    // Paket 08 – profil
    'profile_stats_advanced': 'assets/photos/profile_health.jpg',
    'profile_sync': 'assets/photos/profile_sync.jpg',
    'profile_premium': 'assets/photos/profile_premium.jpg',
    'profile_appearance': 'assets/photos/profile_appearance.jpg',
    'profile_privacy': 'assets/photos/profile_privacy.jpg',
    'profile_support': 'assets/photos/profile_support.jpg',
    'profile_permissions': 'assets/photos/state_permission.jpg',
    // Paket 09/10 – Stil Dünyası (yakında ekranlarında; kartlarda simge kalır)
    'style_world': 'assets/photos/sw_explore.jpg',
    'style_world_trends': 'assets/photos/sw_trends.jpg',
    'style_world_collections': 'assets/photos/sw_collections.jpg',
    'style_world_challenges': 'assets/photos/sw_challenges.jpg',
    'style_world_clubs': 'assets/photos/sw_clubs.jpg',
    'style_world_advice': 'assets/photos/sw_advice.jpg',
    'style_world_collab': 'assets/photos/sw_collab.jpg',
    'style_world_badges': 'assets/photos/sw_badges.jpg',
    'style_world_wardrobe_match': 'assets/photos/sw_wardrobe_match.jpg',
    'style_world_lineage': 'assets/photos/sw_lineage.jpg',
    'style_world_budget': 'assets/photos/sw_budget.jpg',
    'style_world_brands': 'assets/photos/sw_brands.jpg',
    'style_world_global': 'assets/photos/sw_global.jpg',
    'style_world_privacy': 'assets/photos/sw_privacy.jpg',
    'style_world_report': 'assets/photos/sw_report.jpg',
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
