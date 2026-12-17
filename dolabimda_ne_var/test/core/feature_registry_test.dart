import 'package:dolabimda_ne_var/app/screen_map.dart';
import 'package:dolabimda_ne_var/core/design_system/app_icon.dart';
import 'package:dolabimda_ne_var/core/flags/feature_registry.dart';
import 'package:dolabimda_ne_var/core/localization/l10n.dart';
import 'package:dolabimda_ne_var/core/routing/app_router.dart';
import 'package:dolabimda_ne_var/core/persistence/device_prefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dolabimda_ne_var/core/design_system/app_tokens.dart';

void main() {
  final reg = FeatureRegistry();

  test('kimlikler ve rotalar benzersiz', () {
    final ids = reg.defs.map((d) => d.featureId).toList();
    final routes = reg.defs.map((d) => d.route).toList();
    expect(ids.toSet().length, ids.length);
    expect(routes.toSet().length, routes.length);
  });

  test('etiket/açıklama anahtarları i18n kaynaklarında, ikonlar tanımlı', () {
    for (final d in reg.defs) {
      expect(L10n.hasKey(d.labelKey), isTrue, reason: d.labelKey);
      if (d.descKey != null) {
        expect(L10n.hasKey(d.descKey!), isTrue, reason: d.descKey);
      }
      expect(AppIcon.has(d.iconToken), isTrue, reason: d.iconToken);
    }
  });

  test('V2/V3 özelliklerinin açıklaması var (Yakında ekranı için)', () {
    for (final d in reg.defs.where((d) => d.minVersion > 1)) {
      expect(d.descKey, isNotNull, reason: d.featureId);
    }
  });

  test('ana sayfa araç sırası sabit', () {
    expect(reg.homeTools.map((d) => d.featureId), [
      'outfits_suggest_basic',
      'wardrobe_add',
      'shopping',
      'travel',
      'style_chat',
      'profile_stats_basic',
      'outfits_try_on',
      'inspiration',
    ]);
  });

  test('kapsam dışı özellikler (fiş/garanti, widget) yok', () {
    for (final id in excludedFeatureIds) {
      expect(reg.maybeById(id), isNull);
    }
    for (final d in reg.defs) {
      expect(d.route.contains('receipt') || d.route.contains('warranty') || d.route.contains('widget'), isFalse);
    }
  });

  test('V2 kullanılabilirlik: kodu olan aktif, sağlayıcısı yoksa geçici kapalı, kodu yoksa Yakında', () {
    for (final d in reg.defs) {
      final a = reg.availabilityOf(d.featureId);
      if (!d.hasCode || d.minVersion > kCurrentProductVersion) {
        expect(a, FeatureAvailability.comingSoon, reason: d.featureId);
      } else if (d.requires != null) {
        expect(a, FeatureAvailability.temporarilyUnavailable, reason: d.featureId);
      } else {
        expect(a, FeatureAvailability.available, reason: d.featureId);
      }
    }
    // Stil Dünyası: gerçek moderasyon olmadan kapalı.
    for (final d in reg.childrenOf('style_world')) {
      expect(reg.availabilityOf(d.featureId), FeatureAvailability.comingSoon,
          reason: d.featureId);
    }
    expect(reg.availabilityOf('style_world'), FeatureAvailability.comingSoon);
    expect(reg.availabilityOf('profile_premium'), FeatureAvailability.temporarilyUnavailable);
  });

  test('her aktif V1 özelliğinin gerçek ekranı var; V2 için ekran yok', () {
    for (final d in reg.defs) {
      if (d.hasCode) {
        expect(screenBuilders.containsKey(d.featureId), isTrue, reason: d.featureId);
      } else {
        expect(screenBuilders.containsKey(d.featureId), isFalse, reason: d.featureId);
      }
    }
  });

  test('sunucu bayrağı kodu olmayan özelliği açamaz; geçici kapatma çalışır', () {
    final r = FeatureRegistry(
      flags: const RemoteFlags(
        enabled: {'outfits_recreate', 'style_world'},
        disabled: {'shopping'},
      ),
    );
    expect(r.availabilityOf('outfits_recreate'), FeatureAvailability.comingSoon);
    expect(r.availabilityOf('style_world'), FeatureAvailability.comingSoon);
    expect(r.availabilityOf('shopping'),
        FeatureAvailability.temporarilyUnavailable);
  });

  test('rota eşleme: sabit alt yol, parametreli yoldan önce gelir', () {
    expect(reg.matchLocation('/outfits/create')!.featureId, 'outfits_create');
    expect(reg.matchLocation('/outfits/abc')!.featureId, 'outfit_detail');
    expect(reg.matchLocation('/outfits/abc/edit')!.featureId, 'outfit_edit');
    expect(reg.matchLocation('/calendar/day/2026-05-01')!.featureId, 'calendar_day');
    expect(reg.matchLocation('/style-world/post/1?x=1')!.featureId, 'style_world_post');
  });

  test('alt menü sekmeleri sabit sırada', () {
    expect(AppTab.values.map((t) => appTabIds[t]),
        ['home', 'wardrobe', 'outfits', 'style_world', 'profile']);
  });

  test('router tüm kayıtlı rotaları içerir', () {
    final routes = <String>{};
    void walk(List<RouteBase> list, String prefix) {
      for (final r in list) {
        if (r is GoRoute) {
          final full = r.path.startsWith('/') ? r.path : '$prefix/${r.path}';
          routes.add(full);
          walk(r.routes, full);
        } else if (r is StatefulShellRoute) {
          for (final b in r.branches) {
            walk(b.routes, '');
          }
        }
      }
    }

    walk(buildRoutes(reg), '');
    for (final d in reg.defs) {
      expect(routes, contains(d.route), reason: d.featureId);
    }
  });

  group('açılış akışı yönlendirmesi', () {
    AppSettings s({bool lang = true, bool onb = true, bool auth = true, bool style = true}) =>
        AppSettings(
          languageCode: 'tr',
          languageChosen: lang,
          themeMode: ThemeMode.light,
          look: LookProfile.neutral,
          density: LookDensity.detailed,
          reducedMotion: false,
          onboardingDone: onb,
          authChoiceDone: auth,
          stylePrefsDone: style,
          genderPref: null,
        );

    test('sıra: dil → onboarding → giriş seçimi → stil → ana sayfa', () {
      expect(onboardingRedirect(s(lang: false, onb: false, auth: false, style: false), '/home'), '/welcome/language');
      expect(onboardingRedirect(s(onb: false, auth: false, style: false), '/home'), '/onboarding');
      expect(onboardingRedirect(s(auth: false, style: false), '/home'), '/welcome/auth');
      expect(onboardingRedirect(s(style: false), '/wardrobe'), '/onboarding/style');
      expect(onboardingRedirect(s(), '/wardrobe'), isNull);
      expect(onboardingRedirect(s(), '/onboarding'), '/home');
    });

    test('marka ekranı ve giriş ekranları her zaman açılabilir', () {
      expect(onboardingRedirect(s(lang: false), '/splash'), isNull);
      expect(onboardingRedirect(s(auth: false), '/auth/sign-in'), isNull);
    });
  });
}
