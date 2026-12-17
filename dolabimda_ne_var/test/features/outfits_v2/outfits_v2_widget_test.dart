import 'package:dolabimda_ne_var/core/network/weather/weather_provider.dart';
import 'package:dolabimda_ne_var/features/calendar/data/calendar_repository.dart';
import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:dolabimda_ne_var/features/outfits/data/advanced_context.dart';
import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/profile/data/user_prefs_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:dolabimda_ne_var/core/util/ids_and_dates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../outfits/app_harness.dart';

const owner = 'guest-test';

Future<Map<String, String>> seedWardrobe(TestEnv env) async {
  final w = WardrobeRepository(env.db, owner, DateTime.now);
  await w.ensureSeed();
  final items = <String, (String, String?, String)>{
    'Beyaz tişört': ('cat.tops', 'cat.tops.tshirt', '#F5F5F2'),
    'Mavi gömlek': ('cat.tops', 'cat.tops.shirt', '#2F6DB5'),
    'Kot': ('cat.bottoms', 'cat.bottoms.jeans', '#1F2A44'),
    'Siyah pantolon': ('cat.bottoms', 'cat.bottoms.trousers', '#1B1B1B'),
    'Spor ayakkabı': ('cat.shoes', 'cat.shoes.sneakers', '#F5F5F2'),
    'Loafer': ('cat.shoes', 'cat.shoes.loafers', '#1B1B1B'),
    'Kaban': ('cat.outerwear', 'cat.outerwear.coat', '#D8C3A5'),
    'Kemer': ('cat.belts', null, '#1B1B1B'),
  };
  final out = <String, String>{};
  for (final e in items.entries) {
    out[e.key] = await w.create(GarmentModel(
      id: '',
      wardrobeId: '',
      categoryId: e.value.$1,
      subcategoryId: e.value.$2,
      name: e.key,
      colors: [e.value.$3],
      noPhoto: true,
    ));
  }
  return out;
}

void main() {
  testWidgets('gelişmiş öneri: adaylar, kilit, değiştir, beğenmeme gerekçesi', (t) async {
    final env = await startApp(t);
    final ids = await seedWardrobe(env);
    await navigate(t, '/outfits/suggest/advanced');
    expect(find.byKey(const Key('adv_list')), findsOneWidget);
    expect(find.byKey(const Key('weather_no_provider')), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('adv_candidate_0')), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('adv_candidate_0')), findsOneWidget);

    // Kilitle → kilit simgesi görünür ve aday listesi yeniden hesaplanır.
    final lockBtn = find.byKey(Key('adv_lock_0_${ids['Siyah pantolon']}'));
    final anyLock = lockBtn.evaluate().isNotEmpty
        ? lockBtn
        : find.byWidgetPredicate((w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('adv_lock_0_'));
    await t.ensureVisible(find.byKey(const Key('adv_candidate_0')));
    await settle(t);
    await t.tap(anyLock.first);
    await settle(t);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);

    // Beğenmeme → gerekçe → kayıt (öğrenme varsayılan açık).
    await t.ensureVisible(find.byKey(const Key('adv_candidate_0')));
    await t.drag(find.byKey(const Key('adv_list')), const Offset(0, -250));
    await settle(t);
    await t.tap(find.byKey(const Key('adv_dislike_0')));
    await settle(t);
    await t.tap(find.byKey(const Key('reason_color')));
    await settle(t);
    final fb = await env.db.select(env.db.suggestionFeedbacks).get();
    expect(fb.single.verdict, 'dislike');
    expect(fb.single.reason, 'color');
    await stopApp(t, env);
  });

  testWidgets('öğrenme kapalıyken geri bildirim kaydedilmez', (t) async {
    final env = await startApp(t);
    await seedWardrobe(env);
    final prefs = UserPrefsRepository(env.db, owner, DateTime.now);
    await prefs.save((await prefs.get()).copyWith(learningEnabled: false));
    final repo = SuggestionFeedbackRepository(env.db, owner, DateTime.now);
    final ok = await repo.record(garmentIds: {'a', 'b'}, like: true);
    expect(ok, isFalse);
    expect(await env.db.select(env.db.suggestionFeedbacks).get(), isEmpty);
    await prefs.save((await prefs.get()).copyWith(learningEnabled: true));
    expect(await repo.record(garmentIds: {'a', 'b'}, like: true), isTrue);
    // Aynı set için son geri bildirim öncekinin yerine geçer.
    await repo.record(garmentIds: {'b', 'a'}, like: false, reason: 'style');
    final stats = await repo.stats();
    expect(stats.likedHashes, isEmpty);
    expect(stats.dislikedHashes.length, 1);
    expect(await repo.clearAll(), 1);
    expect((await repo.stats()).isEmpty, isTrue);
    await stopApp(t, env);
  });

  testWidgets('1 parça → 5 kombin ekranı', (t) async {
    final env = await startApp(t);
    final ids = await seedWardrobe(env);
    await navigate(t, '/outfits/one-five?garment=${ids['Siyah pantolon']}');
    expect(find.byKey(const Key('one_five_count')), findsOneWidget);
    expect(find.byKey(const Key('one_five_0')), findsOneWidget);
    await stopApp(t, env);
  });

  testWidgets('tek parça değiştir: yeni kombin olarak kaydeder (kaynak bağlı)', (t) async {
    final env = await startApp(t);
    final ids = await seedWardrobe(env);
    final outfits = OutfitRepository(env.db, owner, DateTime.now);
    final oid = await outfits.create(OutfitDraft(name: 'Ofis', pieces: [
      DraftPiece(OutfitSlot.top, ids['Beyaz tişört']!),
      DraftPiece(OutfitSlot.bottom, ids['Siyah pantolon']!),
      DraftPiece(OutfitSlot.shoes, ids['Spor ayakkabı']!),
    ]));
    await navigate(t, '/outfits/replace?outfit=$oid');
    await t.tap(find.byKey(Key('replace_slot_shoes_${ids['Spor ayakkabı']}')));
    await settle(t);
    await t.scrollUntilVisible(find.byKey(const Key('replace_opt_0')), 200,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('replace_opt_0')));
    await settle(t);
    await t.scrollUntilVisible(find.byKey(const Key('replace_save_new')), 200,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('replace_save_new')));
    await settle(t);
    final rows = await env.db.select(env.db.outfits).get();
    expect(rows.length, 2);
    final child = rows.firstWhere((r) => r.id != oid);
    expect(child.parentOutfitId, oid);
    expect(child.pieceHash, isNotNull);
    final view = await outfits.byId(child.id);
    expect(view!.garmentIds.contains(ids['Loafer']), isTrue);
    expect(view.garmentIds.contains(ids['Spor ayakkabı']), isFalse);
    await stopApp(t, env);
  });

  testWidgets('aksesuar: dolaptaki ve öneri ayrımı', (t) async {
    final env = await startApp(t);
    final ids = await seedWardrobe(env);
    final oid = await OutfitRepository(env.db, owner, DateTime.now).create(OutfitDraft(pieces: [
      DraftPiece(OutfitSlot.top, ids['Beyaz tişört']!),
      DraftPiece(OutfitSlot.bottom, ids['Kot']!),
    ]));
    await navigate(t, '/outfits/accessories?outfit=$oid');
    expect(find.byKey(Key('acc_owned_${ids['Kemer']}')), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('acc_idea_bag')), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('acc_idea_bag')), findsOneWidget);
    expect(find.byKey(const Key('acc_idea_belt')), findsNothing);
    await stopApp(t, env);
  });

  testWidgets('ruh hali ve özel gün ekranları gelişmiş öneriye bağlanır', (t) async {
    final env = await startApp(t);
    await seedWardrobe(env);
    await navigate(t, '/outfits/mood');
    await t.tap(find.byKey(const Key('mood_classic')));
    await settle(t);
    expect(find.byKey(const Key('adv_list')), findsOneWidget);
    await navigate(t, '/special-events');
    expect(find.byKey(const Key('event_wedding')), findsOneWidget);
    await stopApp(t, env);
  });

  testWidgets('elle hava girişi kaydedilir ve veri zamanı gösterilir', (t) async {
    final env = await startApp(t);
    await seedWardrobe(env);
    await navigate(t, '/daily-style');
    final today = localDateKey(DateTime.now());
    await t.tap(find.byKey(Key('weather_edit_$today')));
    await settle(t);
    await t.enterText(find.byKey(const Key('weather_temp')), '4');
    await t.tap(find.byKey(const Key('weather_precip_rain')));
    await t.tap(find.byKey(const Key('weather_save')));
    await settle(t);
    final w = await ManualWeatherProvider(env.db, owner, DateTime.now).forDay(null, today);
    expect(w!.tempC, 4);
    expect(w.precip, 'rain');
    expect(w.isManual, isTrue);
    expect(find.byKey(const Key('daily_no_plan')), findsOneWidget);
    expect(find.byKey(const Key('daily_candidate_0')), findsOneWidget);
    await stopApp(t, env);
  });

  testWidgets('günlük asistan: planla, giydim ve seçili parçaları kirli işaretle', (t) async {
    final env = await startApp(t);
    await seedWardrobe(env);
    await navigate(t, '/daily-style');
    await t.scrollUntilVisible(find.byKey(const Key('adv_plan_0')), 200,
        scrollable: find.byType(Scrollable).first);
    // Alt gezinme çubuğunun altında kalmasın: tamamen görünür yap.
    await t.ensureVisible(find.byKey(const Key('adv_plan_0')));
    await settle(t);
    await t.tap(find.byKey(const Key('adv_plan_0')));
    await settle(t);
    final today = localDateKey(DateTime.now());
    final plan = await CalendarRepository(env.db, owner, DateTime.now, NoopLocalNotifications())
        .planForDay(today);
    expect(plan, isNotNull);
    await t.scrollUntilVisible(find.byKey(const Key('daily_wore_it')), -200,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('daily_wore_it')));
    await settle(t);
    final first = plan!.outfit!.items.first.garmentId!;
    await t.tap(find.byKey(Key('dirty_$first')));
    await t.tap(find.byKey(const Key('dirty_save')));
    await settle(t);
    final g = await (env.db.select(env.db.garments)..where((x) => x.id.equals(first))).getSingle();
    expect(g.status, 'dirty');
    final others = plan.outfit!.items.skip(1).map((i) => i.garmentId!).toSet();
    final rest = await (env.db.select(env.db.garments)..where((x) => x.id.isIn(others))).get();
    expect(rest.every((r) => r.status == 'clean'), isTrue);
    expect((await env.db.select(env.db.wearEvents).get()).length, plan.outfit!.items.length);
    await stopApp(t, env);
  });

  testWidgets('gelişmiş stil profili: kaçınılan renk, öğrenme, şehir', (t) async {
    final env = await startApp(t, location: '/profile/style/advanced');
    expect(find.byKey(const Key('style2_list')), findsOneWidget);
    await t.tap(find.byKey(const Key('color_red')));
    await settle(t);
    await t.scrollUntilVisible(find.byKey(const Key('strictness_relaxed')), 200,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('strictness_relaxed')));
    await settle(t);
    await t.scrollUntilVisible(find.byKey(const Key('style2_learning')), 200,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('style2_learning')));
    await settle(t);
    final p = await UserPrefsRepository(env.db, owner, DateTime.now).get();
    expect(p.avoidedColors, ['red']);
    expect(p.ruleStrictness, 'relaxed');
    expect(p.learningEnabled, isFalse);
    await stopApp(t, env);
  });
}
