import 'package:dolabimda_ne_var/core/util/ids_and_dates.dart';
import 'package:dolabimda_ne_var/features/shopping/data/shopping_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../profile/feature_test_utils.dart';

Future<void> enter(WidgetTester t, String key, String text) async {
  await revealKey(t, key);
  await t.enterText(find.byKey(Key(key)), text);
  await t.pump();
}

void main() {
  testWidgets('boş liste, ekleme, bütçe ve bilinmeyen fiyat', (t) async {
    final env = await pumpFeatureApp(t, location: '/shopping');
    expect(find.byKey(const Key('shop_empty')), findsOneWidget);

    await tapKey(t, 'shop_add');
    await enter(t, 'shop_name', 'Kışlık bot');
    await enter(t, 'shop_price', '1.250,50');
    await tapAndWait(t, 'shop_save', settle: true);
    expect(find.byKey(const Key('shop_empty')), findsNothing);
    expect(find.text('Kışlık bot'), findsOneWidget);

    await t.pump(const Duration(seconds: 6)); // kaydedildi bildirimi kapansın
    await t.pumpAndSettle();
    await tapKey(t, 'shop_add');
    await enter(t, 'shop_name', 'Kemer');
    await tapAndWait(t, 'shop_save', settle: true);

    final repo = ShoppingRepository(env.db, 'guest-test', DateTime.now);
    final items = (await t.runAsync(() => repo.watchAll().first))!;
    final bot = items.firstWhere((e) => e.name == 'Kışlık bot');
    expect(bot.estPriceMinor, 125050);
    expect(bot.currency, 'TRY');
    expect(items.firstWhere((e) => e.name == 'Kemer').estPriceMinor, isNull);

    expect(find.byKey(const Key('shop_total_TRY')), findsOneWidget);
    expect(find.text(const Money(125050, 'TRY').format('tr')), findsWidgets);
    expect(find.byKey(const Key('shop_unknown_count')), findsOneWidget);

    // Düzenle.
    await t.pump(const Duration(seconds: 6));
    await t.pumpAndSettle();
    await tapKey(t, 'shop_item_${bot.id}');
    await enter(t, 'shop_name', 'Su geçirmez bot');
    await tapAndWait(t, 'shop_save', settle: true);
    expect(find.text('Su geçirmez bot'), findsOneWidget);

    // Alındı: bütçeden düşer.
    await t.pump(const Duration(seconds: 6));
    await t.pumpAndSettle();
    await tapAndWait(t, 'shop_bought_${bot.id}', settle: true);
    expect(find.byKey(const Key('shop_total_TRY')), findsNothing);
    final after = (await t.runAsync(() => repo.byId(bot.id)))!;
    expect(after.bought, isTrue);
  });

  testWidgets('ad zorunlu', (t) async {
    await pumpFeatureApp(t, location: '/shopping/add');
    await tapKey(t, 'shop_save');
    expect(find.byKey(const Key('shop_save')), findsOneWidget);
  });

  testWidgets('analiz kartı çalışan analiz ekranını açar (V2)', (t) async {
    await pumpFeatureApp(t, location: '/shopping');
    await tapKey(t, 'shop_analyze_card');
    expect(find.byKey(const Key('coming_soon_screen')), findsNothing);
    expect(find.byKey(const Key('analyze_list')), findsOneWidget);
    await revealKey(t, 'analyze_need_category');
    expect(find.byKey(const Key('analyze_need_category')), findsOneWidget);
  });
}
