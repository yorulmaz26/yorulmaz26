import 'package:dolabimda_ne_var/core/flags/feature_registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('uygulama açılır ve Stil Dünyası Yakında gösterir', (t) async {
    await pumpApp(t);
    expect(find.byKey(const Key('bottom_nav')), findsOneWidget);
    await t.tap(find.byKey(const Key('tab_style_world')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('coming_soon_screen')), findsOneWidget);
    expect(find.text('Bu özellik gelecek güncellemede kullanıma açılacak.'), findsOneWidget);
  });

  testWidgets('tüm V2/V3 rotaları ComingSoon gösterir', (t) async {
    await pumpApp(t);
    final reg = FeatureRegistry();
    for (final d in reg.defs.where((d) => !d.hasCode)) {
      final loc = d.route.replaceAll(':id', 'x1').replaceAll(':date', '2026-01-01');
      await goTo(t, loc);
      expect(find.byKey(const Key('coming_soon_screen')), findsOneWidget, reason: loc);
    }
  });
}
