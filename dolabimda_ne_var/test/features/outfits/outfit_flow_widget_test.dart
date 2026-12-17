import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import 'app_harness.dart';

Future<Map<String, String>> seed(TestEnv env, Map<String, String> items) async {
  final w = WardrobeRepository(env.db, 'guest-test', DateTime.now);
  await w.ensureSeed();
  final out = <String, String>{};
  for (final e in items.entries) {
    out[e.key] = await w.create(GarmentModel(
        id: '', wardrobeId: '', categoryId: e.value, name: e.key, noPhoto: true));
  }
  return out;
}

void main() {
  testWidgets('manuel kombin oluşturma: doğrulama ve kaydetme', (t) async {
    final env = await startApp(t);
    final ids = await seed(env, {
      'Beyaz tişört': 'cat.tops',
      'Kot pantolon': 'cat.bottoms',
      'Spor ayakkabı': 'cat.shoes',
    });
    await navigate(t, '/outfits/create');
    expect(find.byKey(const Key('outfit_editor')), findsOneWidget);

    // Yalnızca üst → doğrulama hatası
    await t.tap(find.byKey(const Key('slot_top')));
    await settle(t);
    await t.tap(find.byKey(Key('pick_${ids['Beyaz tişört']}')));
    await settle(t);
    await t.ensureVisible(find.byKey(const Key('outfit_save')));
    await t.tap(find.byKey(const Key('outfit_save')));
    await settle(t);
    expect(find.byKey(const Key('editor_errors')), findsOneWidget);

    await t.tap(find.byKey(const Key('slot_bottom')));
    await settle(t);
    await t.tap(find.byKey(Key('pick_${ids['Kot pantolon']}')));
    await settle(t);
    await t.enterText(find.byKey(const Key('outfit_name')), 'Hafta sonu');
    await t.ensureVisible(find.byKey(const Key('outfit_save')));
    await t.tap(find.byKey(const Key('outfit_save')));
    await settle(t);

    expect(find.byKey(const Key('outfit_detail')), findsOneWidget);
    final all = await OutfitRepository(env.db, 'guest-test', DateTime.now).all();
    expect(all.single.name, 'Hafta sonu');
    expect(all.single.garmentIds, {ids['Beyaz tişört'], ids['Kot pantolon']});

    // Bugün giydim → idempotent
    await t.tap(find.byKey(const Key('detail_worn_today')));
    await settle(t);
    expect(find.byKey(const Key('detail_undo_worn')), findsOneWidget);
    expect((await env.db.select(env.db.wearEvents).get()).length, 2);
    await stopApp(t, env);
  });

  testWidgets('kombinler ekranı: Yakında kartları ve boş durum', (t) async {
    final env = await startApp(t, location: '/outfits');
    expect(find.byKey(const Key('outfits_empty')), findsOneWidget);
    // V2: Hissiyat çalışan ekran; Sanal Deneme sağlayıcı olmadan geçici kapalı.
    // Liste tembel kurulur; kart ekranın altındaysa önce oraya kaydır.
    await t.scrollUntilVisible(
        find.byKey(const Key('feature_card_outfits_mood')), 200,
        scrollable: find.descendant(
            of: find.byKey(const Key('outfits_list')),
            matching: find.byType(Scrollable)).first);
    await t.ensureVisible(find.byKey(const Key('feature_card_outfits_mood')));
    await settle(t);
    await t.tap(find.byKey(const Key('feature_card_outfits_mood')));
    await settle(t);
    expect(find.byKey(const Key('mood_list')), findsOneWidget);
    await navigate(t, '/outfits/try-on');
    expect(find.byKey(const Key('temporarily_unavailable')), findsOneWidget);
    await stopApp(t, env);
  });

  testWidgets('öneri ekranı: boş dolap ve yetersiz parça', (t) async {
    final env = await startApp(t, location: '/outfits/suggest/basic');
    expect(find.byKey(const Key('suggest_empty_wardrobe')), findsOneWidget);
    await seed(env, {'Tişört': 'cat.tops'});
    await settle(t);
    expect(find.byKey(const Key('suggest_insufficient')), findsOneWidget);
    await stopApp(t, env);
  });

  testWidgets('öneri ekranı: aday kaydedilir', (t) async {
    final env = await startApp(t);
    await seed(env, {'T': 'cat.tops', 'B': 'cat.bottoms', 'S': 'cat.shoes'});
    await navigate(t, '/outfits/suggest/basic');
    expect(find.byKey(const Key('candidate_0')), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('candidate_save_0')));
    await t.tap(find.byKey(const Key('candidate_save_0')));
    await settle(t);
    final all = await OutfitRepository(env.db, 'guest-test', DateTime.now).all();
    expect(all.single.source, 'suggested');
    await stopApp(t, env);
  });

  testWidgets('dar ekran ve 2x yazı ölçeğinde taşma yok', (t) async {
    final env = await startApp(t, size: const Size(320, 640), textScale: 2.0);
    t.takeException(); // açılış/ana sayfa bu testin kapsamı dışında
    final ids = await seed(env, {'T': 'cat.tops', 'B': 'cat.bottoms', 'S': 'cat.shoes'});
    final o = await OutfitRepository(env.db, 'guest-test', DateTime.now).create(
        OutfitDraft(name: 'Uzun bir kombin adı deneme', pieces: [
      DraftPiece(OutfitSlot.top, ids['T']!),
      DraftPiece(OutfitSlot.bottom, ids['B']!),
    ]));
    for (final loc in ['/outfits', '/outfits/create', '/outfits/$o', '/outfits/suggest/basic', '/calendar', '/calendar/day/2026-03-10']) {
      await navigate(t, loc);
      expect(t.takeException(), isNull, reason: loc);
    }
    await stopApp(t, env);
  });
}
