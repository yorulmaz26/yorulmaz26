// ClosetNexa onaylı görsel paketinin uygulama içi kullanımı: açılış görseli
// (oran korunur, esnetilmez) ve Destek ekranındaki yatay logo; varsayılan
// (nötr: krem/antrasit/altın) palet açık ve koyu temada.
// Güncelleme: flutter test test/goldens --update-goldens
import 'package:dolabimda_ne_var/app/app.dart';
import 'package:dolabimda_ne_var/core/design_system/brand.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth.dart';
import '../helpers/test_app.dart';

void main() {
  for (final theme in ['light', 'dark']) {
    testWidgets('açılış – nötr $theme', (t) async {
      final env = await createTestEnv(prefs: onboardedPrefs(theme: theme));
      t.view.physicalSize = const Size(412, 915) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      addTearDown(() async {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
        await t.runAsync(() => env.db.close());
      });
      await t.pumpWidget(ProviderScope(
          overrides: env.overrides, child: const DolabimdaNeVarApp()));
      await t.pump();
      expect(find.byKey(const Key('splash_screen')), findsOneWidget);
      await decodeImages(t);
      // Giriş animasyonu (görsel bekleme ≤0,4 sn + 1,8 sn) bittikten sonraki son hâl.
      await t.pump(const Duration(milliseconds: 2400));
      final img = t.widget<Image>(find.byKey(const Key('brand_logo')));
      expect(img.fit, BoxFit.contain);
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('brand/splash__$theme.png'));
      // Marka ekranı ~2,5 sn gösterilir, sonra ana ekrana geçer.
      await t.pump(const Duration(seconds: 2));
      await settle(t);
      expect(find.byKey(const Key('splash_screen')), findsNothing);
    });

    testWidgets('destek logosu – nötr $theme', (t) async {
      await pumpApp(t,
          prefs: onboardedPrefs(theme: theme),
          auth: FakeAuthService(),
          initialLocation: '/profile/support');
      await decodeImages(t);
      final logo = find.byKey(const Key('support_brand_logo'));
      expect(logo, findsOneWidget);
      final box = t.getSize(logo);
      expect(box.width / box.height,
          moreOrLessEquals(BrandAssets.logoAspectRatio, epsilon: 0.01));
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('brand/support__$theme.png'));
    });
  }
}
