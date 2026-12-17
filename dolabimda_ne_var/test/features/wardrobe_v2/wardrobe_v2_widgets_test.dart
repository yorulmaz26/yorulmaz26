import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/app_providers.dart';
import 'package:dolabimda_ne_var/features/profile/data/local_data_service.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../helpers/test_app.dart';
import '../profile/feature_test_utils.dart';

Future<String> seedGarment(WidgetTester t, TestEnv env,
    {String cat = 'cat.tops',
    String name = '',
    GarmentStatus status = GarmentStatus.clean,
    String color = '#1B1B1B'}) async {
  late String id;
  await t.runAsync(() async {
    final r = containerOf(t).read(wardrobeRepositoryProvider);
    await r.ensureSeed();
    id = await r.create(GarmentModel(
      id: '',
      wardrobeId: '',
      categoryId: cat,
      name: name,
      noPhoto: true,
      colors: [color],
      status: status,
    ));
  });
  await settleDb(t);
  return id;
}

void main() {
  testWidgets('konumlar: ekle ve dolap seçicisinde görün', (t) async {
    await pumpFeatureApp(t, location: '/wardrobe/locations');
    expect(find.byKey(const Key('locations_list')), findsOneWidget);
    await tapKey(t, 'location_add');
    await t.enterText(find.byKey(const Key('location_name')), 'Yazlık ev');
    await tapKey(t, 'location_kind_home');
    await tapAndWait(t, 'location_save', settle: true);
    expect(find.text('Yazlık ev'), findsOneWidget);
    await goTo(t, '/wardrobe');
    expect(find.textContaining('Yakında'), findsNothing);
    await tapKey(t, 'wardrobe_selector');
    expect(find.text('Yazlık ev'), findsOneWidget);
  });

  testWidgets('gelişmiş bakım: kirli kıyafeti yıkamaya gönder', (t) async {
    final env = await pumpFeatureApp(t);
    final id = await seedGarment(t, env, name: 'Kazak', status: GarmentStatus.dirty);
    await goTo(t, '/wardrobe/care/advanced');
    expect(find.byKey(Key('care2_row_$id')), findsOneWidget);
    // OCR yok: dürüst bilgi notu görünür.
    expect(find.textContaining('otomatik okunmaz'), findsWidgets);
    await tapAndWait(t, 'care2_wash_$id', settle: true);
    final g = await t.runAsync(
        () => containerOf(t).read(wardrobeRepositoryProvider).byId(id));
    expect(g!.status, GarmentStatus.laundry);
  });

  testWidgets('arşiv, optimize, kapsül ve görev ekranları çalışır', (t) async {
    final env = await pumpFeatureApp(t);
    await seedGarment(t, env);
    await goTo(t, '/wardrobe/archive');
    expect(find.byKey(const Key('archive_list')), findsOneWidget);
    await goTo(t, '/wardrobe/optimize');
    expect(find.byKey(const Key('optimize_summary')), findsOneWidget);
    // Yeni eklenen parça: geçmiş yetersiz uyarısı.
    expect(find.textContaining('henüz yeterli değil'), findsOneWidget);
    await goTo(t, '/wardrobe/capsule');
    expect(find.byKey(const Key('capsule_list')), findsOneWidget);
    await goTo(t, '/wardrobe/challenges');
    await tapAndWait(t, 'challenge_start_seven_days', settle: true);
    expect(find.byKey(const Key('challenge_seven_days')), findsOneWidget);
    expect(find.byKey(const Key('challenge_progress_seven_days')), findsOneWidget);
    expect(find.byKey(const Key('coming_soon_screen')), findsNothing);
  });

  testWidgets('içe aktarma: cihazdaki dışa aktarımdan önizleme ve sonuç', (t) async {
    final env = await pumpFeatureApp(t);
    await seedGarment(t, env, name: 'Ceket');
    await t.runAsync(() async {
      final c = containerOf(t);
      final svc = c.read(localDataServiceProvider);
      final owner = c.read(ownerIdProvider);
      final data = await svc.exportData(owner);
      await svc.deleteLocalData(owner);
      final dir = Directory(p.join(env.filesDir, 'exports'))..createSync(recursive: true);
      File(p.join(dir.path, 'yedek.json')).writeAsStringSync(jsonEncode(data));
    });
    await settleDb(t);
    await goTo(t, '/wardrobe/import');
    await tapAndWait(t, 'import_local_yedek.json', settle: true);
    expect(find.byKey(const Key('import_preview')), findsOneWidget);
    await tapAndWait(t, 'import_apply', settle: true);
    expect(find.byKey(const Key('import_result')), findsOneWidget);
    final all = await t.runAsync(
        () => containerOf(t).read(wardrobeRepositoryProvider).all());
    expect(all!.single.name, 'Ceket');
  });

  testWidgets('beden rehberi: ölçü ekle', (t) async {
    await pumpFeatureApp(t, location: '/profile/sizes');
    expect(find.textContaining('garanti'), findsWidgets);
    await tapKey(t, 'measure_waist');
    await t.enterText(find.byKey(const Key('measure_value')), '72');
    await tapAndWait(t, 'measure_save', settle: true);
    expect(find.text('72 cm'), findsOneWidget);
  });

  testWidgets('renk paleti: elle renk ekle/çıkar', (t) async {
    await pumpFeatureApp(t, location: '/profile/color-analysis');
    expect(find.byKey(const Key('coloran_list')), findsOneWidget);
    await tapAndWait(t, 'swatch_emerald', settle: true);
    expect(find.byKey(const Key('palette_emerald')), findsOneWidget);
    await tapAndWait(t, 'swatch_emerald', settle: true);
    expect(find.byKey(const Key('palette_emerald')), findsNothing);
  });

  testWidgets('dar ekran ve büyük yazıda V2 ekranlarında taşma yok', (t) async {
    final env = await pumpFeatureApp(t, size: const Size(320, 640), textScale: 1.3);
    await seedGarment(t, env, name: 'Çok uzun adlı bir kıyafet örneği', status: GarmentStatus.dirty);
    for (final route in [
      '/wardrobe/locations', '/wardrobe/care/advanced', '/wardrobe/archive',
      '/wardrobe/optimize', '/wardrobe/capsule', '/wardrobe/challenges',
      '/wardrobe/import', '/profile/stats/advanced', '/profile/sizes',
      '/profile/color-analysis',
    ]) {
      await goTo(t, route);
      await settleDb(t);
      expect(t.takeException(), isNull, reason: route);
      expect(find.byKey(const Key('coming_soon_screen')), findsNothing, reason: route);
    }
  });
}
