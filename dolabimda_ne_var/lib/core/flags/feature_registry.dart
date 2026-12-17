/// Tek merkezi özellik ve rota kaydı.
///
/// Kimlikler (featureId), rotalar, ikon tokenları ve etiket anahtarları
/// SÜRÜMLER BOYUNCA DEĞİŞMEZ. UI (kartlar, menüler), deep link, testler ve
/// erişim kontrolü bu tek kaynaktan beslenir. Değişiklik yalnızca yeni kayıt
/// eklemek veya `implementedIn` / availability güncellemek şeklinde olur.
library;

/// Uygulamanın şu anki ürün sürümü (V1 = ilk yayın).
const int kCurrentProductVersion = 3;

enum FeatureAvailability {
  comingSoon,
  available,
  temporarilyUnavailable,
  premiumRequired,
}

enum Entitlement { free, premium }

/// Alt sekmeler: sıra ve kimlikler sabittir.
enum AppTab { home, wardrobe, outfits, styleWorld, profile }

const appTabIds = {
  AppTab.home: 'home',
  AppTab.wardrobe: 'wardrobe',
  AppTab.outfits: 'outfits',
  AppTab.styleWorld: 'style_world',
  AppTab.profile: 'profile',
};

class FeatureDef {
  const FeatureDef({
    required this.featureId,
    required this.route,
    required this.iconToken,
    required this.labelKey,
    required this.minVersion,
    required this.tab,
    this.descKey,
    this.entitlement = Entitlement.free,
    this.parent,
    this.implementedIn,
    this.isTool = false,
    this.inShell = true,
    this.requires,
  });

  /// Kalıcı kimlik (snake_case).
  final String featureId;

  /// Kalıcı rota kalıbı (GoRouter yolu; `:param` içerebilir).
  final String route;

  /// AppIcon eşlemesindeki ikon tokenı.
  final String iconToken;

  /// i18n etiket anahtarı.
  final String labelKey;

  /// Kısa fayda açıklaması anahtarı (Yakında ekranında gösterilir).
  final String? descKey;

  /// İlk kullanıma açılacağı ürün sürümü (1, 2, 3).
  final int minVersion;

  final Entitlement entitlement;

  /// Üst özellik (alt modüller ayrı ana sekme yaratmaz).
  final String? parent;

  final AppTab tab;

  /// Bu derlemede gerçek, çalışan kodun bulunduğu sürüm. `null` ise kod yoktur
  /// ve sunucu bayrağı bu özelliği ETKİNLEŞTİREMEZ.
  final int? implementedIn;

  /// Ana sayfa araç kartı olarak listelenir mi.
  final bool isTool;

  /// Alt menülü ana iskelet içinde mi açılır (açılış/giriş akışı hariç).
  final bool inShell;

  /// Çalışması için gereken sunucu yeteneği (bkz. `Capability`). Yetenek
  /// gerçekten kurulu değilse özellik "geçici olarak kullanılamıyor" görünür;
  /// sahte servisle açılmaz.
  final String? requires;

  bool get hasCode =>
      implementedIn != null && implementedIn! <= kCurrentProductVersion;
}

const _v1 = 1;
const _v2 = 2;
const _v3 = 3;

/// Minimum kapsam. Kimlikler kalıcıdır.
const List<FeatureDef> featureDefs = [
  // ───────────── Açılış akışı (alt menü dışında) ─────────────
  FeatureDef(featureId: 'splash', route: '/splash', iconToken: 'home', labelKey: 'app.name', minVersion: _v1, tab: AppTab.home, implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'welcome_language', route: '/welcome/language', iconToken: 'language', labelKey: 'feature.welcome_language', minVersion: _v1, tab: AppTab.home, implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'onboarding', route: '/onboarding', iconToken: 'home', labelKey: 'feature.onboarding', minVersion: _v1, tab: AppTab.home, implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'welcome_auth', route: '/welcome/auth', iconToken: 'login', labelKey: 'feature.welcome_auth', minVersion: _v1, tab: AppTab.home, implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'onboarding_style', route: '/onboarding/style', iconToken: 'style', labelKey: 'feature.onboarding_style', minVersion: _v1, tab: AppTab.home, implementedIn: _v1, inShell: false),

  // ───────────── Ana Sayfa ─────────────
  FeatureDef(featureId: 'home', route: '/home', iconToken: 'home', labelKey: 'tab.home', minVersion: _v1, tab: AppTab.home, implementedIn: _v1),
  FeatureDef(featureId: 'notifications', route: '/notifications', iconToken: 'notifications', labelKey: 'feature.notifications', minVersion: _v1, tab: AppTab.home, parent: 'home', implementedIn: _v1),
  FeatureDef(featureId: 'daily_style', route: '/daily-style', iconToken: 'sun', labelKey: 'feature.daily_style', descKey: 'feature.daily_style.desc', minVersion: _v2, tab: AppTab.home, parent: 'home', implementedIn: _v2),
  FeatureDef(featureId: 'style_chat', route: '/style-chat', iconToken: 'chat', labelKey: 'feature.style_chat', descKey: 'feature.style_chat.desc', minVersion: _v2, tab: AppTab.home, parent: 'home', isTool: true, requires: 'ai', implementedIn: _v2),
  FeatureDef(featureId: 'shopping', route: '/shopping', iconToken: 'shopping', labelKey: 'feature.shopping', descKey: 'feature.shopping.desc', minVersion: _v1, tab: AppTab.home, parent: 'home', implementedIn: _v1, isTool: true),
  FeatureDef(featureId: 'shopping_add', route: '/shopping/add', iconToken: 'shopping', labelKey: 'feature.shopping_add', minVersion: _v1, tab: AppTab.home, parent: 'shopping', implementedIn: _v1),
  FeatureDef(featureId: 'shopping_item', route: '/shopping/item/:id', iconToken: 'shopping', labelKey: 'feature.shopping_item', minVersion: _v1, tab: AppTab.home, parent: 'shopping', implementedIn: _v1),
  FeatureDef(featureId: 'shopping_analyze', route: '/shopping/analyze', iconToken: 'analyze', labelKey: 'feature.shopping_analyze', descKey: 'feature.shopping_analyze.desc', minVersion: _v2, tab: AppTab.home, parent: 'shopping', implementedIn: _v2),
  FeatureDef(featureId: 'travel', route: '/travel', iconToken: 'luggage', labelKey: 'feature.travel', descKey: 'feature.travel.desc', minVersion: _v2, tab: AppTab.home, parent: 'home', isTool: true, implementedIn: _v2),
  FeatureDef(featureId: 'inspiration', route: '/inspiration', iconToken: 'inspiration', labelKey: 'feature.inspiration', descKey: 'feature.inspiration.desc', minVersion: _v2, tab: AppTab.home, parent: 'home', isTool: true, implementedIn: _v2),
  FeatureDef(featureId: 'special_events', route: '/special-events', iconToken: 'event', labelKey: 'feature.special_events', descKey: 'feature.special_events.desc', minVersion: _v2, tab: AppTab.home, parent: 'home', implementedIn: _v2),

  // ───────────── Dolabım ─────────────
  FeatureDef(featureId: 'wardrobe', route: '/wardrobe', iconToken: 'wardrobe', labelKey: 'tab.wardrobe', minVersion: _v1, tab: AppTab.wardrobe, implementedIn: _v1),
  FeatureDef(featureId: 'wardrobe_add', route: '/wardrobe/add', iconToken: 'add_photo', labelKey: 'feature.wardrobe_add', descKey: 'feature.wardrobe_add.desc', minVersion: _v1, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v1, isTool: true),
  FeatureDef(featureId: 'wardrobe_batch', route: '/wardrobe/batch', iconToken: 'batch', labelKey: 'feature.wardrobe_batch', minVersion: _v1, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v1),
  FeatureDef(featureId: 'wardrobe_item', route: '/wardrobe/item/:id', iconToken: 'garment', labelKey: 'feature.wardrobe_item', minVersion: _v1, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v1),
  FeatureDef(featureId: 'wardrobe_item_edit', route: '/wardrobe/item/:id/edit', iconToken: 'garment', labelKey: 'feature.wardrobe_item_edit', minVersion: _v1, tab: AppTab.wardrobe, parent: 'wardrobe_item', implementedIn: _v1),
  FeatureDef(featureId: 'wardrobe_filter', route: '/wardrobe/filter', iconToken: 'filter', labelKey: 'feature.wardrobe_filter', minVersion: _v1, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v1),
  FeatureDef(featureId: 'wardrobe_care_basic', route: '/wardrobe/care/basic', iconToken: 'care', labelKey: 'feature.wardrobe_care_basic', minVersion: _v1, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v1),
  FeatureDef(featureId: 'wardrobe_locations', route: '/wardrobe/locations', iconToken: 'location', labelKey: 'feature.wardrobe_locations', descKey: 'feature.wardrobe_locations.desc', minVersion: _v2, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v2),
  FeatureDef(featureId: 'wardrobe_care_advanced', route: '/wardrobe/care/advanced', iconToken: 'care', labelKey: 'feature.wardrobe_care_advanced', descKey: 'feature.wardrobe_care_advanced.desc', minVersion: _v2, tab: AppTab.wardrobe, parent: 'wardrobe_care_basic', implementedIn: _v2),
  FeatureDef(featureId: 'wardrobe_archive', route: '/wardrobe/archive', iconToken: 'archive', labelKey: 'feature.wardrobe_archive', descKey: 'feature.wardrobe_archive.desc', minVersion: _v2, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v2),
  FeatureDef(featureId: 'wardrobe_capsule', route: '/wardrobe/capsule', iconToken: 'capsule', labelKey: 'feature.wardrobe_capsule', descKey: 'feature.wardrobe_capsule.desc', minVersion: _v2, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v2),
  FeatureDef(featureId: 'wardrobe_optimize', route: '/wardrobe/optimize', iconToken: 'optimize', labelKey: 'feature.wardrobe_optimize', descKey: 'feature.wardrobe_optimize.desc', minVersion: _v2, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v2),
  FeatureDef(featureId: 'wardrobe_import', route: '/wardrobe/import', iconToken: 'import', labelKey: 'feature.wardrobe_import', descKey: 'feature.wardrobe_import.desc', minVersion: _v2, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v2),
  FeatureDef(featureId: 'wardrobe_challenges', route: '/wardrobe/challenges', iconToken: 'challenge', labelKey: 'feature.wardrobe_challenges', descKey: 'feature.wardrobe_challenges.desc', minVersion: _v2, tab: AppTab.wardrobe, parent: 'wardrobe', implementedIn: _v2),

  // ───────────── Kombinler ─────────────
  FeatureDef(featureId: 'outfits', route: '/outfits', iconToken: 'outfit', labelKey: 'tab.outfits', minVersion: _v1, tab: AppTab.outfits, implementedIn: _v1),
  FeatureDef(featureId: 'outfits_create', route: '/outfits/create', iconToken: 'outfit_add', labelKey: 'feature.outfits_create', minVersion: _v1, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v1),
  FeatureDef(featureId: 'outfits_suggest_basic', route: '/outfits/suggest/basic', iconToken: 'smart', labelKey: 'feature.outfits_suggest_basic', descKey: 'feature.outfits_suggest_basic.desc', minVersion: _v1, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v1, isTool: true),
  FeatureDef(featureId: 'outfits_suggest_advanced', route: '/outfits/suggest/advanced', iconToken: 'weather', labelKey: 'feature.outfits_suggest_advanced', descKey: 'feature.outfits_suggest_advanced.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits_suggest_basic', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_try_on', route: '/outfits/try-on', iconToken: 'try_on', labelKey: 'feature.outfits_try_on', descKey: 'feature.outfits_try_on.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', entitlement: Entitlement.premium, isTool: true, requires: 'tryOn', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_one_five', route: '/outfits/one-five', iconToken: 'one_five', labelKey: 'feature.outfits_one_five', descKey: 'feature.outfits_one_five.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_replace', route: '/outfits/replace', iconToken: 'swap', labelKey: 'feature.outfits_replace', descKey: 'feature.outfits_replace.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_mood', route: '/outfits/mood', iconToken: 'mood', labelKey: 'feature.outfits_mood', descKey: 'feature.outfits_mood.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_recreate', route: '/outfits/recreate', iconToken: 'recreate', labelKey: 'feature.outfits_recreate', descKey: 'feature.outfits_recreate.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits'),
  FeatureDef(featureId: 'outfits_refresh', route: '/outfits/refresh', iconToken: 'refresh', labelKey: 'feature.outfits_refresh', descKey: 'feature.outfits_refresh.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_poll', route: '/outfits/poll', iconToken: 'poll', labelKey: 'feature.outfits_poll', descKey: 'feature.outfits_poll.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', requires: 'polls', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_couple', route: '/outfits/couple', iconToken: 'couple', labelKey: 'feature.outfits_couple', descKey: 'feature.outfits_couple.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', requires: 'family', implementedIn: _v2),
  FeatureDef(featureId: 'outfits_accessories', route: '/outfits/accessories', iconToken: 'accessory', labelKey: 'feature.outfits_accessories', descKey: 'feature.outfits_accessories.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v2),
  // /outfits/:id en sonda: sabit alt yollar önce eşleşir.
  FeatureDef(featureId: 'outfit_edit', route: '/outfits/:id/edit', iconToken: 'outfit', labelKey: 'feature.outfit_edit', minVersion: _v1, tab: AppTab.outfits, parent: 'outfit_detail', implementedIn: _v1),
  FeatureDef(featureId: 'outfit_detail', route: '/outfits/:id', iconToken: 'outfit', labelKey: 'feature.outfit_detail', minVersion: _v1, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v1),

  // ───────────── Kombinler › Takvim ─────────────
  FeatureDef(featureId: 'calendar', route: '/calendar', iconToken: 'calendar', labelKey: 'feature.calendar', minVersion: _v1, tab: AppTab.outfits, parent: 'outfits', implementedIn: _v1),
  FeatureDef(featureId: 'calendar_day', route: '/calendar/day/:date', iconToken: 'calendar', labelKey: 'feature.calendar_day', minVersion: _v1, tab: AppTab.outfits, parent: 'calendar', implementedIn: _v1),
  FeatureDef(featureId: 'calendar_week_plan', route: '/calendar/week-plan', iconToken: 'week', labelKey: 'feature.calendar_week_plan', descKey: 'feature.calendar_week_plan.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'calendar', implementedIn: _v2),
  FeatureDef(featureId: 'calendar_weather', route: '/calendar/weather', iconToken: 'weather', labelKey: 'feature.calendar_weather', descKey: 'feature.calendar_weather.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'calendar', implementedIn: _v2),
  FeatureDef(featureId: 'calendar_journal', route: '/calendar/journal', iconToken: 'journal', labelKey: 'feature.calendar_journal', descKey: 'feature.calendar_journal.desc', minVersion: _v2, tab: AppTab.outfits, parent: 'calendar', implementedIn: _v2),

  // ───────────── Stil Dünyası ─────────────
  FeatureDef(featureId: 'style_world', route: '/style-world', iconToken: 'explore', labelKey: 'tab.style_world', descKey: 'feature.style_world.desc', minVersion: _v2, tab: AppTab.styleWorld),
  FeatureDef(featureId: 'style_world_following', route: '/style-world/following', iconToken: 'following', labelKey: 'feature.style_world_following', descKey: 'feature.style_world_following.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_trends', route: '/style-world/trends', iconToken: 'trend', labelKey: 'feature.style_world_trends', descKey: 'feature.style_world_trends.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_search', route: '/style-world/search', iconToken: 'search', labelKey: 'feature.style_world_search', descKey: 'feature.style_world_search.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_wardrobe_match', route: '/style-world/wardrobe-match', iconToken: 'match', labelKey: 'feature.style_world_wardrobe_match', descKey: 'feature.style_world_wardrobe_match.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_post', route: '/style-world/post/:id', iconToken: 'post', labelKey: 'feature.style_world_post', descKey: 'feature.style_world_post.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_publish', route: '/style-world/publish', iconToken: 'publish', labelKey: 'feature.style_world_publish', descKey: 'feature.style_world_publish.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_user', route: '/style-world/user/:id', iconToken: 'person', labelKey: 'feature.style_world_user', descKey: 'feature.style_world_user.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_collections', route: '/style-world/collections', iconToken: 'collection', labelKey: 'feature.style_world_collections', descKey: 'feature.style_world_collections.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_remix', route: '/style-world/remix/:id', iconToken: 'recreate', labelKey: 'feature.style_world_remix', descKey: 'feature.style_world_remix.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_lineage', route: '/style-world/lineage/:id', iconToken: 'lineage', labelKey: 'feature.style_world_lineage', descKey: 'feature.style_world_lineage.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_budget', route: '/style-world/budget/:id', iconToken: 'budget', labelKey: 'feature.style_world_budget', descKey: 'feature.style_world_budget.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_try_on', route: '/style-world/try-on/:id', iconToken: 'try_on', labelKey: 'feature.style_world_try_on', descKey: 'feature.style_world_try_on.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world', entitlement: Entitlement.premium),
  FeatureDef(featureId: 'style_world_challenges', route: '/style-world/challenges', iconToken: 'challenge', labelKey: 'feature.style_world_challenges', descKey: 'feature.style_world_challenges.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_battles', route: '/style-world/battles', iconToken: 'poll', labelKey: 'feature.style_world_battles', descKey: 'feature.style_world_battles.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_clubs', route: '/style-world/clubs', iconToken: 'club', labelKey: 'feature.style_world_clubs', descKey: 'feature.style_world_clubs.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_advice', route: '/style-world/advice', iconToken: 'chat', labelKey: 'feature.style_world_advice', descKey: 'feature.style_world_advice.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_collab', route: '/style-world/collab', iconToken: 'couple', labelKey: 'feature.style_world_collab', descKey: 'feature.style_world_collab.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_badges', route: '/style-world/badges', iconToken: 'badge', labelKey: 'feature.style_world_badges', descKey: 'feature.style_world_badges.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_creator', route: '/style-world/creator', iconToken: 'stats', labelKey: 'feature.style_world_creator', descKey: 'feature.style_world_creator.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_report', route: '/style-world/report', iconToken: 'report', labelKey: 'feature.style_world_report', descKey: 'feature.style_world_report.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_privacy', route: '/style-world/privacy', iconToken: 'privacy', labelKey: 'feature.style_world_privacy', descKey: 'feature.style_world_privacy.desc', minVersion: _v2, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_brands', route: '/style-world/brands', iconToken: 'brand', labelKey: 'feature.style_world_brands', descKey: 'feature.style_world_brands.desc', minVersion: _v3, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_affiliate', route: '/style-world/affiliate', iconToken: 'link', labelKey: 'feature.style_world_affiliate', descKey: 'feature.style_world_affiliate.desc', minVersion: _v3, tab: AppTab.styleWorld, parent: 'style_world'),
  FeatureDef(featureId: 'style_world_global', route: '/style-world/global', iconToken: 'globe', labelKey: 'feature.style_world_global', descKey: 'feature.style_world_global.desc', minVersion: _v3, tab: AppTab.styleWorld, parent: 'style_world'),

  // ───────────── Profil ─────────────
  FeatureDef(featureId: 'auth_sign_in', route: '/auth/sign-in', iconToken: 'login', labelKey: 'feature.auth_sign_in', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'auth_sign_up', route: '/auth/sign-up', iconToken: 'person_add', labelKey: 'feature.auth_sign_up', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'auth_verify', route: '/auth/verify', iconToken: 'mail', labelKey: 'feature.auth_verify', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'auth_reset', route: '/auth/reset', iconToken: 'key', labelKey: 'feature.auth_reset', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1, inShell: false),
  FeatureDef(featureId: 'profile', route: '/profile', iconToken: 'person', labelKey: 'tab.profile', minVersion: _v1, tab: AppTab.profile, implementedIn: _v1),
  FeatureDef(featureId: 'profile_settings', route: '/profile/settings', iconToken: 'settings', labelKey: 'feature.profile_settings', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1),
  FeatureDef(featureId: 'profile_privacy', route: '/profile/privacy', iconToken: 'privacy', labelKey: 'feature.profile_privacy', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1),
  FeatureDef(featureId: 'profile_style_basic', route: '/profile/style/basic', iconToken: 'style', labelKey: 'feature.profile_style_basic', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1),
  FeatureDef(featureId: 'profile_stats_basic', route: '/profile/stats/basic', iconToken: 'stats', labelKey: 'feature.profile_stats_basic', descKey: 'feature.profile_stats_basic.desc', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1, isTool: true),
  FeatureDef(featureId: 'profile_account', route: '/profile/account', iconToken: 'account', labelKey: 'feature.profile_account', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1),
  FeatureDef(featureId: 'profile_permissions', route: '/profile/permissions', iconToken: 'permission', labelKey: 'feature.profile_permissions', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1),
  FeatureDef(featureId: 'profile_support', route: '/profile/support', iconToken: 'help', labelKey: 'feature.profile_support', minVersion: _v1, tab: AppTab.profile, parent: 'profile', implementedIn: _v1),
  FeatureDef(featureId: 'profile_appearance', route: '/profile/appearance', iconToken: 'palette', labelKey: 'feature.profile_appearance', minVersion: _v1, tab: AppTab.profile, parent: 'profile_settings', implementedIn: _v1),
  FeatureDef(featureId: 'profile_style_advanced', route: '/profile/style/advanced', iconToken: 'style', labelKey: 'feature.profile_style_advanced', descKey: 'feature.profile_style_advanced.desc', minVersion: _v2, tab: AppTab.profile, parent: 'profile_style_basic', implementedIn: _v2),
  FeatureDef(featureId: 'profile_color_analysis', route: '/profile/color-analysis', iconToken: 'palette', labelKey: 'feature.profile_color_analysis', descKey: 'feature.profile_color_analysis.desc', minVersion: _v2, tab: AppTab.profile, parent: 'profile', implementedIn: _v2),
  FeatureDef(featureId: 'profile_sizes', route: '/profile/sizes', iconToken: 'ruler', labelKey: 'feature.profile_sizes', descKey: 'feature.profile_sizes.desc', minVersion: _v2, tab: AppTab.profile, parent: 'profile', implementedIn: _v2),
  FeatureDef(featureId: 'profile_family', route: '/profile/family', iconToken: 'family', labelKey: 'feature.profile_family', descKey: 'feature.profile_family.desc', minVersion: _v2, tab: AppTab.profile, parent: 'profile', requires: 'family', implementedIn: _v2),
  FeatureDef(featureId: 'profile_stats_advanced', route: '/profile/stats/advanced', iconToken: 'health', labelKey: 'feature.profile_stats_advanced', descKey: 'feature.profile_stats_advanced.desc', minVersion: _v2, tab: AppTab.profile, parent: 'profile_stats_basic', implementedIn: _v2),
  FeatureDef(featureId: 'profile_sync', route: '/profile/sync', iconToken: 'sync', labelKey: 'feature.profile_sync', descKey: 'feature.profile_sync.desc', minVersion: _v2, tab: AppTab.profile, parent: 'profile', requires: 'cloudSync', implementedIn: _v2),
  FeatureDef(featureId: 'profile_premium', route: '/profile/premium', iconToken: 'premium', labelKey: 'feature.profile_premium', descKey: 'feature.profile_premium.desc', minVersion: _v2, tab: AppTab.profile, parent: 'profile', requires: 'billing', implementedIn: _v2),
];

/// Ana sayfa araç kartlarının SABİT sırası.
const homeToolOrder = [
  'outfits_suggest_basic', // akıllı kombin
  'wardrobe_add', // kıyafet ekle
  'shopping', // alışveriş
  'travel', // valiz
  'style_chat', // stil asistanı
  'profile_stats_basic', // gardırop analizi
  'outfits_try_on', // sanal deneme
  'inspiration', // ilham panosu
];

/// Kapsam dışı (kesinlikle kart/rota konmaz): fiş-garanti takibi (19),
/// ana ekran widget'ı (21). Testlerde bu kimliklerin bulunmadığı doğrulanır.
const excludedFeatureIds = ['receipts', 'warranty', 'home_widget'];

/// Uzak yapılandırmadan gelen bayraklar. Yalnızca gerçekten var olan kodu
/// etkinleştirebilir ya da geçici olarak kapatabilir.
class RemoteFlags {
  const RemoteFlags({this.enabled = const {}, this.disabled = const {}});
  final Set<String> enabled;
  final Set<String> disabled;
  static const empty = RemoteFlags();
}

class FeatureRegistry {
  FeatureRegistry({
    List<FeatureDef> defs = featureDefs,
    this.productVersion = kCurrentProductVersion,
    this.flags = RemoteFlags.empty,
    this.hasPremium = false,
    this.capabilities = const {},
  }) : _byId = {for (final d in defs) d.featureId: d},
       defs = List.unmodifiable(defs);

  final List<FeatureDef> defs;
  final Map<String, FeatureDef> _byId;
  final int productVersion;
  final RemoteFlags flags;
  final bool hasPremium;

  /// Sunucuda gerçekten kurulu yetenekler (`config/capabilities`).
  final Set<String> capabilities;

  FeatureDef byId(String id) {
    final d = _byId[id];
    if (d == null) throw ArgumentError('Bilinmeyen featureId: $id');
    return d;
  }

  FeatureDef? maybeById(String id) => _byId[id];

  bool _codeExists(FeatureDef d) =>
      d.implementedIn != null && d.implementedIn! <= productVersion;

  FeatureAvailability availabilityOf(String id) {
    final d = byId(id);
    final code = _codeExists(d);
    if (flags.disabled.contains(id) && code) {
      return FeatureAvailability.temporarilyUnavailable;
    }
    final released = d.minVersion <= productVersion ||
        (flags.enabled.contains(id) && code);
    if (!released || !code) return FeatureAvailability.comingSoon;
    if (d.requires != null && !capabilities.contains(d.requires)) {
      return FeatureAvailability.temporarilyUnavailable;
    }
    if (d.entitlement == Entitlement.premium && !hasPremium) {
      return FeatureAvailability.premiumRequired;
    }
    return FeatureAvailability.available;
  }

  bool isAvailable(String id) =>
      availabilityOf(id) == FeatureAvailability.available;

  List<FeatureDef> get homeTools => [for (final id in homeToolOrder) byId(id)];

  List<FeatureDef> childrenOf(String parentId) =>
      defs.where((d) => d.parent == parentId).toList();

  List<FeatureDef> forTab(AppTab tab) =>
      defs.where((d) => d.tab == tab).toList();

  /// Rota kalıbından (ör. `/outfits/:id`) özellik bulur.
  FeatureDef? byRoute(String routePattern) {
    for (final d in defs) {
      if (d.route == routePattern) return d;
    }
    return null;
  }

  /// Somut bir yolu (ör. `/outfits/123`) özelliğe eşler; sabit yollar önceliklidir.
  FeatureDef? matchLocation(String location) {
    final path = Uri.parse(location).path;
    final segs = path.split('/').where((s) => s.isNotEmpty).toList();
    FeatureDef? paramMatch;
    for (final d in defs) {
      final rs = d.route.split('/').where((s) => s.isNotEmpty).toList();
      if (rs.length != segs.length) continue;
      var ok = true;
      var hasParam = false;
      for (var i = 0; i < rs.length; i++) {
        if (rs[i].startsWith(':')) {
          hasParam = true;
        } else if (rs[i] != segs[i]) {
          ok = false;
          break;
        }
      }
      if (!ok) continue;
      if (!hasParam) return d;
      paramMatch ??= d;
    }
    return paramMatch;
  }
}
