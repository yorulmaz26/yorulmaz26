import 'package:dolabimda_ne_var/features/notifications/data/inbox_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../profile/feature_test_utils.dart';

void main() {
  testWidgets('boş merkez: sahte bildirim yok, ayarlara yönlendirir', (t) async {
    await pumpFeatureApp(t);
    await tapKey(t, 'home_bell');
    expect(find.byKey(const Key('notif_empty')), findsOneWidget);
    expect(find.text('Bildirim yok'), findsOneWidget);
  });

  testWidgets('okunmamış sayaç ve okundu işaretleme', (t) async {
    final env = await pumpFeatureApp(t);
    final repo = InboxRepository(env.db, 'guest-test', DateTime.now);
    final id = (await t.runAsync(() => repo.add(
        kind: 'plan',
        titleKey: 'notif.empty.title',
        bodyKey: 'notif.empty.body')))!;
    await settleDb(t);
    expect(find.text('1'), findsWidgets); // zil rozeti
    await tapKey(t, 'home_bell');
    expect(find.byKey(Key('notif_$id')), findsOneWidget);
    await t.tap(find.byKey(Key('notif_$id')));
    await settleDb(t);
    final rows = await t.runAsync(() => repo.watchAll().first);
    expect(rows!.single.readAt, isNotNull);
  });

}
