import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../profile/feature_test_utils.dart';

void main() {
  testWidgets('az parça: sağlık puanı üretilmez, formül görünür', (t) async {
    await pumpFeatureApp(t, location: '/profile/stats/advanced');
    expect(find.byKey(const Key('health_insufficient')), findsOneWidget);
    expect(find.byKey(const Key('health_score')), findsNothing);
    expect(find.byKey(const Key('health_formula')), findsOneWidget);
  });

  testWidgets('yeterli parça: puan ve kısmi uyarı (kullanım verisi yok)', (t) async {
    await pumpFeatureApp(t);
    await t.runAsync(() async {
      final r = containerOf(t).read(wardrobeRepositoryProvider);
      await r.ensureSeed();
      for (final (cat, color) in [
        ('cat.tops', '#F5F5F2'),
        ('cat.tops', '#1F2A44'),
        ('cat.bottoms', '#1B1B1B'),
        ('cat.shoes', '#6B4A2F'),
        ('cat.outerwear', '#B98A54'),
      ]) {
        await r.create(GarmentModel(
            id: '', wardrobeId: '', categoryId: cat, colors: [color], noPhoto: true));
      }
    });
    await settleDb(t);
    await goTo(t, '/profile/stats/advanced');
    expect(find.byKey(const Key('health_score')), findsOneWidget);
    expect(find.byKey(const Key('health_c_usage')), findsOneWidget);
    expect(find.text('—'), findsOneWidget); // kullanım: yetersiz veri
  });
}
