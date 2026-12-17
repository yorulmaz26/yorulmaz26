import 'package:dolabimda_ne_var/app/app.dart';
import 'package:dolabimda_ne_var/core/cloud/capabilities_loader.dart';
import 'package:dolabimda_ne_var/core/cloud/cloud_backend.dart';
import 'package:dolabimda_ne_var/core/privacy/consents.dart';
import 'package:dolabimda_ne_var/features/cloud/data/sync_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import 'fake_cloud.dart';

/// Uygulamayı sahte bulut arka ucuyla açar (hesap: u1).
Future<(TestEnv, FakeCloudBackend, ProviderContainer)> pumpCloud(
  WidgetTester tester,
  String location, {
  Map<String, Object?> caps = const {'cloudSync': true, 'family': true, 'polls': true},
  void Function(FakeCloudBackend b)? seed,
}) async {
  final env = await createTestEnv();
  final backend = FakeCloudBackend();
  await tester.runAsync(() => backend.fs.doc('config/capabilities').set(caps));
  seed?.call(backend);
  tester.view.physicalSize = const Size(412, 915) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => env.db.close());
  });
  await tester.pumpWidget(ProviderScope(
    overrides: [
      ...env.overrides,
      cloudBackendProvider.overrideWithValue(backend),
      cloudAccountUidProvider.overrideWithValue('u1'),
      unmeteredNetworkProvider.overrideWithValue(() async => true),
    ],
    child: const DolabimdaNeVarApp(),
  ));
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
  await passSplash(tester);
  await settle(tester);
  await goTo(tester, location);
  final c = ProviderScope.containerOf(tester.element(find.byType(Navigator).first));
  return (env, backend, c);
}

Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  await t.ensureVisible(f);
  await t.tap(f);
  await settle(t);
}

void main() {
  testWidgets('arka uç yokken bulut ekranları açılmaz (dürüst kullanılamaz)', (t) async {
    await pumpApp(t, initialLocation: '/profile/sync');
    expect(find.byKey(const ValueKey('sync_list')), findsNothing);
    await goTo(t, '/profile/family');
    expect(find.byKey(const ValueKey('family_list')), findsNothing);
    await goTo(t, '/outfits/poll');
    expect(find.byKey(const ValueKey('poll_list')), findsNothing);
    await goTo(t, '/outfits/couple');
    expect(find.byKey(const ValueKey('couple_list')), findsNothing);
  });

  testWidgets('senkron: onay verilmeden "şimdi eşitle" kapalı; onayla açılır', (t) async {
    final (env, _, c) = await pumpCloud(t, '/profile/sync');
    expect(find.byKey(const ValueKey('sync_list')), findsOneWidget);
    expect(find.byKey(const ValueKey('sync_consent')), findsOneWidget);
    expect(c.read(syncControllerProvider).gate, SyncGate.noConsent);
    await tapKey(t, 'sync_consent');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(t);
    final consents = await t.runAsync(() => c.read(consentRepositoryProvider).watch().first);
    expect(consents![ConsentKind.cloudBackup], isTrue);
    expect(c.read(syncControllerProvider).gate, SyncGate.ready);
    expect(find.byKey(const ValueKey('sync_now')), findsOneWidget);
    expect(env.prefs, isNotNull);
  });

  testWidgets('aile: oluştur callable’ı çağrılır, kart görünür', (t) async {
    final (_, backend, _) = await pumpCloud(t, '/profile/family', seed: (b) {
      b.handlers['createFamily'] = (d) async {
        await b.fs.doc('families/f1').set({
          'kind': d['kind'],
          'ownerId': 'u1',
          'members': {'u1': 'owner'},
          'consents': <String, Object?>{},
        });
        return {'familyId': 'f1'};
      };
    });
    expect(find.byKey(const ValueKey('family_list')), findsOneWidget);
    await tapKey(t, 'family_create');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await settle(t);
    expect(backend.calls.map((c) => c.$1), contains('createFamily'));
    expect(backend.calls.firstWhere((c) => c.$1 == 'createFamily').$2['kind'], 'family');
    expect(find.byKey(const ValueKey('family_f1')), findsOneWidget);
  });

  testWidgets('aile: sunucu yapılandırılmamışsa dürüst hata, sahte başarı yok', (t) async {
    final (_, backend, _) = await pumpCloud(t, '/profile/family');
    await tapKey(t, 'family_create');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(t);
    expect(backend.calls.first.$1, 'listMyFamilies'); // cihazlar arası keşif
    expect(backend.calls.where((c) => c.$1 == 'createFamily'), hasLength(1));
    expect(find.byKey(const ValueKey('family_f1')), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('çift ve anket ekranları açılır', (t) async {
    await pumpCloud(t, '/outfits/couple');
    expect(find.byKey(const ValueKey('couple_list')), findsOneWidget);
    expect(find.byKey(const ValueKey('couple_create')), findsOneWidget);
    await goTo(t, '/outfits/poll');
    expect(find.byKey(const ValueKey('poll_list')), findsOneWidget);
  });
}
