import 'package:dolabimda_ne_var/app/app.dart';
import 'package:dolabimda_ne_var/core/design_system/app_theme.dart';
import 'package:dolabimda_ne_var/core/design_system/app_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  test('azaltılmış harekette sayfa geçişleri animasyonsuz', () {
    final on = AppTheme.build(
        profile: LookProfile.neutral,
        brightness: Brightness.light,
        density: LookDensity.simple,
        reducedMotion: true);
    final off = AppTheme.build(
        profile: LookProfile.neutral,
        brightness: Brightness.light,
        density: LookDensity.simple);
    expect(on.extension<AppTokens>()!.reducedMotion, isTrue);
    expect(on.pageTransitionsTheme, isNot(equals(off.pageTransitionsTheme)));
  });

  Future<int> splashMs(WidgetTester t, bool reduced) async {
    final env = await createTestEnv(
        prefs: {...onboardedPrefs(), 'reduced_motion': reduced});
    addTearDown(() async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(() => env.db.close());
    });
    await t.pumpWidget(ProviderScope(
        overrides: env.overrides, child: const DolabimdaNeVarApp()));
    await t.pump();
    var ms = 0;
    while (ms < 5000 &&
        find.byKey(const Key('splash_screen')).evaluate().isNotEmpty) {
      await t.pump(const Duration(milliseconds: 20));
      ms += 20;
    }
    return ms;
  }

  // Normal modda marka ekranı ~2,5 sn görünür (animasyon + kısa bekleme); azaltılmış harekette bu
  // bekleme yoktur (kalan süre ilk veri yüklemesidir).
  testWidgets('azaltılmış harekette açılış beklemesi yok', (t) async {
    expect(await splashMs(t, true), lessThan(600));
  });
  testWidgets('normal modda açılış kısa marka gösterimi', (t) async {
    expect(await splashMs(t, false), greaterThanOrEqualTo(2200));
  });
}
