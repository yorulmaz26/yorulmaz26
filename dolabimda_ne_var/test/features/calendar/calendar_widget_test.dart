import 'package:dolabimda_ne_var/core/util/ids_and_dates.dart';
import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../outfits/app_harness.dart';

void main() {
  testWidgets('ay görünümü → gün planı → giyildi onayı → geri al', (t) async {
    final env = await startApp(t);
    final w = WardrobeRepository(env.db, 'guest-test', DateTime.now);
    await w.ensureSeed();
    final top = await w.create(const GarmentModel(
        id: '', wardrobeId: '', categoryId: 'cat.tops', name: 'T', noPhoto: true));
    final bottom = await w.create(const GarmentModel(
        id: '', wardrobeId: '', categoryId: 'cat.bottoms', name: 'B', noPhoto: true));
    final outfitId = await OutfitRepository(env.db, 'guest-test', DateTime.now)
        .create(OutfitDraft(name: 'Plan kombini', pieces: [
      DraftPiece(OutfitSlot.top, top),
      DraftPiece(OutfitSlot.bottom, bottom),
    ]));

    await navigate(t, '/calendar');
    expect(find.byKey(const Key('calendar_month_grid')), findsOneWidget);
    final today = localDateKey(DateTime.now());
    await t.tap(find.byKey(Key('day_$today')));
    await settle(t);
    expect(find.byKey(const Key('day_empty')), findsOneWidget);

    await t.tap(find.byKey(const Key('day_choose_outfit')));
    await settle(t);
    await t.tap(find.byKey(Key('outfit_card_$outfitId')));
    await settle(t);
    expect(find.byKey(const Key('day_plan')), findsOneWidget);

    await t.tap(find.byKey(const Key('day_confirm_worn')));
    await settle(t);
    expect(find.byKey(const Key('day_undo_worn')), findsOneWidget);
    expect((await env.db.select(env.db.wearEvents).get()).length, 2);
    expect((await w.byId(top))!.wearCount, 1);

    await t.tap(find.byKey(const Key('day_undo_worn')));
    await settle(t);
    expect(find.byKey(const Key('day_confirm_worn')), findsOneWidget);
    await stopApp(t, env);
  });

  testWidgets('hafta görünümü ve Kombinler/Takvim anahtarı', (t) async {
    final env = await startApp(t, location: '/calendar');
    await t.tap(find.byKey(const Key('calendar_week_btn')));
    await settle(t);
    expect(find.byKey(const Key('calendar_week_list')), findsOneWidget);
    await t.tap(find.byKey(const Key('switch_outfits')));
    await settle(t);
    expect(find.byKey(const Key('outfits_list')), findsOneWidget);
    await t.tap(find.byKey(const Key('switch_calendar')));
    await settle(t);
    expect(find.byKey(const Key('calendar_list')), findsOneWidget);
    await stopApp(t, env);
  });

  testWidgets('geçersiz tarih bulunamadı durumu gösterir', (t) async {
    final env = await startApp(t, location: '/calendar/day/2026-02-31');
    expect(find.byKey(const Key('day_invalid')), findsOneWidget);
    await stopApp(t, env);
  });
}
