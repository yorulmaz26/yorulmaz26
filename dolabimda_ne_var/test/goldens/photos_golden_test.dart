// Açılış/tanıtım/hesap ekranlarındaki marka fotoğrafları (paket 01):
// 360dp küçük ekranda taşma olmadan, açık ve koyu temada.
// Güncelleme: flutter test test/goldens/photos_golden_test.dart --update-goldens
import 'package:dolabimda_ne_var/core/design_system/brand.dart';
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
        if (route != null) await goTo(t, route);
        for (var i = 0; i < swipes; i++) {
          await t.tap(find.byKey(const Key('onb_next')));
          await settle(t);
        }
        await decodeImages(t);
        expect(t.takeException(), isNull);
        expect(find.byType(BrandPhoto), findsOneWidget);
        await expectLater(find.byType(MaterialApp),
            matchesGoldenFile('photos/${sc.key}__$theme.png'));
      });
    }
  }
}
