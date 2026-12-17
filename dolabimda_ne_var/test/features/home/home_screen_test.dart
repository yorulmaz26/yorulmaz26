import 'package:dolabimda_ne_var/core/flags/feature_registry.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../profile/feature_test_utils.dart';

void main() {
  testWidgets('boş dolap: başlangıç rehberi üç adım gösterir', (t) async {
    await pumpFeatureApp(t);
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
    expect(find.byKey(const Key('home_starter_guide')), findsOneWidget);
    for (final i in [1, 2, 3]) {
      expect(find.byKey(Key('guide_step_$i')), findsOneWidget);
    }
    expect(find.text('Başlangıç rehberi'), findsOneWidget);
  });

  testWidgets('kıyafet varsa rehber gizlenir', (t) async {
    final env = await pumpFeatureApp(t);
    await t.runAsync(() async {
      final r = WardrobeRepository(env.db, 'guest-test', DateTime.now);
      await r.ensureSeed();
      await r.create(const GarmentModel(
          id: '', wardrobeId: '', categoryId: 'cat.tops', noPhoto: true));
    });
    await settleDb(t);
    expect(find.byKey(const Key('home_starter_guide')), findsNothing);
  });

  testWidgets('araç kartları sözleşmedeki sırada', (t) async {
    await pumpFeatureApp(t);
    await revealKey(t, 'tool_inspiration');
    final keys = find
        .byWidgetPredicate((w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('tool_'))
        .evaluate()
        .map((e) => (e.widget.key! as ValueKey<String>).value.substring(5))
        .toList();
    expect(keys, homeToolOrder);
  });

  testWidgets('sağlayıcısı olmayan araç geçici kapalı durumunu açar (sanal deneme)', (t) async {
    await pumpFeatureApp(t);
    await tapKey(t, 'tool_outfits_try_on');
    expect(find.byKey(const Key('temporarily_unavailable')), findsOneWidget);
  });

  testWidgets('V2 aracı gerçek ekranı açar (valiz)', (t) async {
    await pumpFeatureApp(t);
    await tapKey(t, 'tool_travel');
    expect(find.byKey(const Key('coming_soon_screen')), findsNothing);
  });

  testWidgets('V1 aracı gerçek ekranı açar (alışveriş)', (t) async {
    await pumpFeatureApp(t);
    await tapKey(t, 'tool_shopping');
    expect(find.byKey(const Key('coming_soon_screen')), findsNothing);
    expect(find.byKey(const Key('shop_add')), findsOneWidget);
  });

  testWidgets('büyük yazı ölçeğinde taşma yok', (t) async {
    await pumpFeatureApp(t, textScale: 2.0);
    await revealKey(t, 'tool_inspiration');
    expect(t.takeException(), isNull);
  });
}
