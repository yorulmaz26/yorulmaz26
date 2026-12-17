// Açılış/tanıtım/hesap ekranlarındaki marka fotoğrafları (paket 01):
// 360dp küçük ekranda taşma olmadan, açık ve koyu temada.
// Güncelleme: flutter test test/goldens/photos_golden_test.dart --update-goldens
import 'package:dolabimda_ne_var/core/flags/capabilities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth.dart';
import '../helpers/test_app.dart';

Map<String, Object> _prefs(String theme, Map<String, Object> extra) =>
    {'lang': 'tr', ...extra, 'theme_mode': theme};

void main() {
  // (ad, tercihler, gidilecek rota, sonrası sayfa kaydırma sayısı)
  final screens = <String, (Map<String, Object>, String?, int)>{
    'language': (const {}, null, 0),
    'onboarding_1': (const {'lang_chosen': true}, null, 0),
    'onboarding_2': (const {'lang_chosen': true}, null, 1),
    'onboarding_3': (const {'lang_chosen': true}, null, 2),
    'auth_choice': (const {'lang_chosen': true, 'onboarding_done': true}, null, 0),
    'style_prefs': (
      const {'lang_chosen': true, 'onboarding_done': true, 'auth_choice_done': true},
      null,
      0
    ),
    'sign_up': (onboardedPrefs(), '/auth/sign-up', 0),
    'reset': (onboardedPrefs(), '/auth/reset', 0),
    // Paket 02 – ana sayfa araçları
    'home': (onboardedPrefs(), '/home', 0),
    'daily_style': (onboardedPrefs(), '/daily-style', 0),
    'shopping': (onboardedPrefs(), '/shopping', 0),
    'shopping_analyze': (onboardedPrefs(), '/shopping/analyze', 0),
    'travel': (onboardedPrefs(), '/travel', 0),
    'inspiration': (onboardedPrefs(), '/inspiration', 0),
    'special_events': (onboardedPrefs(), '/special-events', 0),
    'notifications': (onboardedPrefs(), '/notifications', 0),
    'style_chat': (onboardedPrefs(), '/style-chat', 0),
    // Paket 03 – kategori seçimi (menü açık)
    'category_menu': (onboardedPrefs(), '/wardrobe/add', 0),
    // Paket 05/07 – dolap/kombin/takvim kartları, profil
    'outfits': (onboardedPrefs(), '/outfits', 0),
    'calendar': (onboardedPrefs(), '/calendar', 0),
    'profile': (onboardedPrefs(), '/profile', 0),
    'stats': (onboardedPrefs(), '/profile/stats/basic', 0),
    'care_basic': (onboardedPrefs(), '/wardrobe/care/basic', 0),
    // Paket 08/09/10 – boş durumlar, durumlar, Premium, Stil Dünyası
    'empty_wardrobe': (onboardedPrefs(), '/wardrobe', 0),
    'empty_outfits_suggest': (onboardedPrefs(), '/outfits/suggest/basic', 0),
    'empty_calendar_day': (onboardedPrefs(), '/calendar/day/2026-12-17', 0),
    'premium': (onboardedPrefs(), '/profile/premium', 0),
    'permissions': (onboardedPrefs(), '/profile/permissions', 0),
    'style_world': (onboardedPrefs(), '/style-world', 0),
    'style_world_trends': (onboardedPrefs(), '/style-world/trends', 0),
    'unavailable': (onboardedPrefs(), '/outfits/try-on', 0),
    // Paket 04/06 – dolap araçları, kombin araçları, takvim
    'wardrobe_filter': (onboardedPrefs(), '/wardrobe/filter', 0),
    'wardrobe_locations': (onboardedPrefs(), '/wardrobe/locations', 0),
  };
  for (final theme in ['light', 'dark']) {
    for (final sc in screens.entries) {
      testWidgets('foto ${sc.key} – $theme', (t) async {
        final (extra, route, swipes) = sc.value;
        await pumpApp(t,
            prefs: _prefs(theme, extra),
            auth: FakeAuthService(),
            size: const Size(360, 740));
        await settle(t);
        if (sc.key == 'style_chat') {
          // Yalnızca yetenek açıkken (sunucu yapılandırılmışsa) ekran görünür.
          ProviderScope.containerOf(t.element(find.byType(Navigator).first))
              .read(capabilitiesProvider.notifier)
              .set(Capability.all.toSet());
        }
        if (route != null) await goTo(t, route);
        for (var i = 0; i < swipes; i++) {
          await t.tap(find.byKey(const Key('onb_next')));
          await settle(t);
        }
        if (sc.key == 'category_menu') {
          await t.ensureVisible(find.byKey(const Key('category_field')));
          await settle(t);
          await t.tap(find.byKey(const Key('category_field')));
          await settle(t);
        }
        await decodeImages(t);
        expect(t.takeException(), isNull);
        expect(
            find.byWidgetPredicate((w) =>
                w is Image &&
                w.image is ResizeImage &&
                '${(w.image as ResizeImage).imageProvider}'.contains('assets/photos/')),
            findsWidgets);
        await expectLater(find.byType(MaterialApp),
            matchesGoldenFile('photos/${sc.key}__$theme.png'));
      });
    }
  }
}
