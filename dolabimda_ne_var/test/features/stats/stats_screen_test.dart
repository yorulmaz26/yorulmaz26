import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../profile/feature_test_utils.dart';

void main() {
  testWidgets('boş dolap: sahte değer yok, "Henüz hesaplanamaz"', (t) async {
    await pumpFeatureApp(t, location: '/profile/stats/basic');
    expect(find.byKey(const Key('stats_empty')), findsOneWidget);
    expect(find.text('Henüz hesaplanamaz'), findsWidgets);
    await revealKey(t, 'stats_cpw_nc');
    expect(find.byKey(const Key('stats_cpw_nc')), findsOneWidget);
  });

  testWidgets('kıyafet var ama giyim yok: kullanım hesaplanamaz', (t) async {
    final env = await pumpFeatureApp(t);
    await t.runAsync(() async {
      final r = WardrobeRepository(env.db, 'guest-test', DateTime.now);
      await r.ensureSeed();
      await r.create(const GarmentModel(
          id: '',
          wardrobeId: '',
          categoryId: 'cat.tops',
          noPhoto: true,
          priceMinor: 10000,
          currency: 'TRY'));
    });
    await settleDb(t);
    await tapAndWait(t, 'tool_profile_stats_basic', settle: true);
    expect(find.byKey(const Key('stats_empty')), findsNothing);
    expect(find.byKey(const Key('stat_total')), findsOneWidget);
    await revealKey(t, 'stats_usage_nc');
    expect(find.byKey(const Key('stats_usage_nc')), findsOneWidget);
    await revealKey(t, 'stats_cpw_nc');
    expect(find.byKey(const Key('stats_cpw_nc')), findsOneWidget);
  });
}
