import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/shopping/data/shopping_repository.dart';
import 'package:dolabimda_ne_var/features/shopping/domain/shopping_models.dart';
import 'package:dolabimda_ne_var/features/tools_v2/common/garment_match.dart';
import 'package:dolabimda_ne_var/features/tools_v2/inspiration/inspiration_repository.dart';
import 'package:dolabimda_ne_var/features/tools_v2/travel/trip_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/color_rules.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../profile/feature_test_utils.dart';

const owner = 'guest-test';

Future<String> seedGarment(AppDatabase db, String cat, String color,
    {String name = ''}) async {
  final r = WardrobeRepository(db, owner, DateTime.now);
  await r.ensureSeed();
  return r.create(GarmentModel(
    id: '',
    wardrobeId: '',
    categoryId: cat,
    name: name,
    colors: [namedColors[color]!],
    noPhoto: true,
  ));
}

Future<void> enter(WidgetTester t, String key, String text) async {
  await revealKey(t, key);
  await t.ensureVisible(find.byKey(Key(key)));
  await t.enterText(find.byKey(Key(key)), text);
  await t.pump();
}

void main() {
  testWidgets('alışveriş analizi: gerçek kombin sayısı, renk, bütçe aşımı, bağlantı',
      (t) async {
    late String itemId;
    final env = await pumpApp(
      t,
      initialLocation: '/shopping',
      seed: (env) async {
        await seedGarment(env.db, 'cat.bottoms', 'black');
        await seedGarment(env.db, 'cat.shoes', 'white');
        final shop = ShoppingRepository(env.db, owner, DateTime.now);
        itemId = await shop.add(const ShoppingEntry(
            id: '',
            name: 'Kırmızı gömlek',
            categoryId: 'cat.tops',
            estPriceMinor: 50000,
            currency: 'TRY'));
        await shop.add(const ShoppingEntry(
            id: '', name: 'Bot', estPriceMinor: 80000, currency: 'TRY'));
      },
    );
    await settleDb(t);
    await tapKey(t, 'shop_menu_$itemId');
    await tapKey(t, 'shop_analyze_$itemId');
    await settleDb(t);
    expect(find.byKey(const Key('analyze_list')), findsOneWidget);
    expect(find.byKey(const Key('analyze_name')), findsOneWidget);

    await tapKey(t, 'analyze_color_red');
    await enter(t, 'analyze_budget', '1000');
    await enter(t, 'analyze_link', 'http://shop.example.com');
    expect(find.byKey(const Key('analyze_link_invalid')), findsOneWidget);
    await enter(t, 'analyze_link', 'https://shop.example.com/p/1');
    expect(find.byKey(const Key('analyze_link_invalid')), findsNothing);

    await revealKey(t, 'analyze_outfit_count');
    final count = t.widget<Text>(find.byKey(const Key('analyze_outfit_count')));
    expect(count.data, contains('1'));
    expect(t.widget<Text>(find.byKey(const Key('analyze_color_result'))).data,
        contains('2'));
    await revealKey(t, 'analyze_budget_over');
    expect(find.byKey(const Key('analyze_budget_over')), findsOneWidget);
    await revealKey(t, 'analyze_preview');
    expect(find.byKey(const Key('analyze_preview')), findsOneWidget);

    await tapAndWait(t, 'analyze_save', settle: true);
    final saved = (await t.runAsync(
        () => ShoppingRepository(env.db, owner, DateTime.now).byId(itemId)))!;
    expect(saved.note, 'https://shop.example.com/p/1');
    expect(saved.estPriceMinor, 50000);
  });

  testWidgets('seyahat: oluştur, gün planı, valiz, dönüşte yalnız seçilen kirli',
      (t) async {
    final ids = <String>[];
    final env = await pumpApp(
      t,
      initialLocation: '/travel',
      seed: (env) async {
        ids.add(await seedGarment(env.db, 'cat.tops', 'white', name: 'Beyaz tişört'));
        ids.add(await seedGarment(env.db, 'cat.tops', 'grey', name: 'Gri tişört'));
        ids.add(await seedGarment(env.db, 'cat.bottoms', 'black', name: 'Siyah pantolon'));
        ids.add(await seedGarment(env.db, 'cat.shoes', 'white', name: 'Beyaz ayakkabı'));
        ids.add(await seedGarment(env.db, 'cat.outerwear', 'black', name: 'Siyah mont'));
      },
    );
    await settleDb(t);
    expect(find.byKey(const Key('travel_empty')), findsOneWidget);
    await tapKey(t, 'travel_new');
    await enter(t, 'trip_name', 'Roma');
    await enter(t, 'trip_max_temp', '28');
    await tapAndWait(t, 'trip_save', settle: true);
    await settleDb(t);
    expect(find.byKey(const Key('trip_detail')), findsOneWidget);
    expect(find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('trip_day_')), findsWidgets);
    await revealKey(t, 'trip_weight_known');
    expect(find.byKey(const Key('trip_weight_missing')), findsOneWidget);

    // Paylaşım önizlemesi yalnız metin.
    await tapKey(t, 'trip_share');
    expect(find.byKey(const Key('trip_share_preview')), findsOneWidget);
    final text = t.widget<SelectableText>(find.byKey(const Key('trip_share_text'))).data!;
    expect(text, contains('Roma'));
    await t.tapAt(const Offset(5, 5));
    await t.pumpAndSettle();

    await tapKey(t, 'trip_return');
    await tapKey(t, 'worn_${ids[2]}');
    await tapAndWait(t, 'trip_return_confirm', settle: true);
    await settleDb(t);
    final w = WardrobeRepository(env.db, owner, DateTime.now);
    final all = (await t.runAsync(() => w.all()))!;
    for (final g in all) {
      expect(g.status, g.id == ids[2] ? GarmentStatus.dirty : GarmentStatus.clean,
          reason: g.name);
    }
    final trips = (await t.runAsync(
        () => TripRepository(env.db, owner, DateTime.now).watchTrips().first))!;
    expect(trips.single.status, TripStatus.returned);
  });

  testWidgets('ilham panosu: eşleşme, eksikler alışverişe, yeni not kaydı', (t) async {
    late String inspoId;
    final env = await pumpApp(
      t,
      initialLocation: '/inspiration',
      seed: (env) async {
        await seedGarment(env.db, 'cat.tops', 'white');
        inspoId = await InspirationRepository(env.db, owner, DateTime.now).add(
          InspirationModel(note: 'Yaz', pieces: [
            PieceSpec(categoryId: 'cat.tops', color: namedColors['white']),
            PieceSpec(categoryId: 'cat.shoes', color: namedColors['red']),
          ]),
        );
      },
    );
    await settleDb(t);
    expect(find.byKey(Key('inspo_$inspoId')), findsOneWidget);
    await tapKey(t, 'inspo_$inspoId');
    await settleDb(t);
    expect(find.byKey(const Key('inspo_result')), findsOneWidget);
    expect(find.byKey(const Key('inspo_match_0')), findsOneWidget);
    expect(find.byKey(const Key('inspo_missing_0')), findsOneWidget);
    await tapAndWait(t, 'inspo_missing_to_shop', settle: true);
    final shop = (await t.runAsync(
        () => ShoppingRepository(env.db, owner, DateTime.now).watchAll().first))!;
    expect(shop.single.kind, ShoppingKind.want);
    expect(shop.single.categoryId, 'cat.shoes');

    Navigator.of(t.element(find.byKey(const Key('inspo_detail')))).pop();
    await t.pump(const Duration(seconds: 6)); // bildirim kapansın
    await t.pumpAndSettle();
    await tapKey(t, 'inspo_new');
    await tapAndWait(t, 'inspo_save', settle: true); // boş → kaydedilmez
    expect(find.byKey(const Key('inspo_form')), findsOneWidget);
    await enter(t, 'inspo_note', 'Kış fikri');
    await tapAndWait(t, 'inspo_save', settle: true);
    await settleDb(t);
    final all = (await t.runAsync(() =>
        InspirationRepository(env.db, owner, DateTime.now).watchAll().first))!;
    expect(all, hasLength(2));
  });
}
