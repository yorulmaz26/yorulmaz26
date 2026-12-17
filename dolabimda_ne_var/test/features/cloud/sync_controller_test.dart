import 'package:dolabimda_ne_var/core/cloud/capabilities_loader.dart';
import 'package:dolabimda_ne_var/core/cloud/cloud_backend.dart';
import 'package:dolabimda_ne_var/core/flags/capabilities.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/core/privacy/consents.dart';
import 'package:dolabimda_ne_var/core/sync/firestore_sync_store.dart';
import 'package:dolabimda_ne_var/features/cloud/data/cloud_common.dart';
import 'package:dolabimda_ne_var/features/cloud/data/sync_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import 'fake_cloud.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.utc(2026, 12, 1, 9);

  late TestEnv env;
  late FakeCloudBackend backend;
  late bool wifi;

  Future<ProviderContainer> make({
    bool available = true,
    String? uid = 'u1',
    bool cap = true,
    bool consent = false,
  }) async {
    env = await createTestEnv(clock: () => now);
    backend = FakeCloudBackend();
    wifi = true;
    final c = ProviderContainer(overrides: [
      ...env.overrides,
      cloudBackendProvider.overrideWithValue(
          available ? backend : const UnavailableCloudBackend()),
      cloudAccountUidProvider.overrideWithValue(available ? uid : null),
      unmeteredNetworkProvider.overrideWithValue(() async => wifi),
      remoteSyncStoreFactoryProvider.overrideWithValue(
          (u) => FirestoreSyncStore(backend.fs, u, columnKindsOf(env.db))),
    ]);
    addTearDown(() async {
      c.dispose();
      await env.db.close();
    });
    c.listen(syncControllerProvider, (_, _) {});
    if (cap) c.read(capabilitiesProvider.notifier).set({Capability.cloudSync});
    if (consent) await c.read(consentRepositoryProvider).set(ConsentKind.cloudBackup, true);
    await c.read(cloudPrefsProvider.future);
    await c.read(consentsProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return c;
  }

  Future<void> addGarment(String id) => env.db.into(env.db.garments).insert(
        GarmentsCompanion.insert(
          id: id,
          ownerId: 'u1',
          createdAt: now,
          updatedAt: now,
          wardrobeId: 'w1',
          categoryId: 'cat.tops',
        ),
      );

  test('arka uç yoksa notConfigured, çağrı yok', () async {
    final c = await make(available: false, consent: true);
    expect(c.read(syncControllerProvider).gate, SyncGate.notConfigured);
    expect(await c.read(syncControllerProvider.notifier).syncNow(), isNull);
  });

  test('misafirde guest', () async {
    final c = await make(uid: null, consent: true);
    expect(c.read(syncControllerProvider).gate, SyncGate.guest);
  });

  test('yetenek yoksa noCapability', () async {
    final c = await make(cap: false, consent: true);
    expect(c.read(syncControllerProvider).gate, SyncGate.noCapability);
  });

  test('onay yoksa hiçbir şey gönderilmez', () async {
    final c = await make();
    await addGarment('g1');
    expect(c.read(syncControllerProvider).gate, SyncGate.noConsent);
    expect(await c.read(syncControllerProvider.notifier).syncNow(), isNull);
    expect((await backend.fs.collection('users/u1/garments').get()).docs, isEmpty);
  });

  test('yalnız Wi-Fi seçiliyken Wi-Fi yoksa dürüst hata, yazım yok', () async {
    final c = await make(consent: true);
    await addGarment('g1');
    wifi = false;
    expect(c.read(syncControllerProvider).gate, SyncGate.ready);
    expect(await c.read(syncControllerProvider.notifier).syncNow(), isNull);
    expect(c.read(syncControllerProvider).lastErrorKey, 'sync.error.wifi_required');
    expect((await backend.fs.collection('users/u1/garments').get()).docs, isEmpty);
  });

  test('hazırsa gönderir, son zaman ve hacmi saklar', () async {
    final c = await make(consent: true);
    await addGarment('g1');
    final rep = await c.read(syncControllerProvider.notifier).syncNow();
    expect(rep, isNotNull);
    expect(rep!.pushed, 1);
    final doc = (await backend.fs.doc('users/u1/garments/g1').get()).data()!;
    expect(doc['ownerId'], 'u1');
    final s = c.read(syncControllerProvider);
    expect(s.lastSyncAt, now);
    expect(s.totalBytesUp, greaterThan(0));
    expect(env.prefs.getString('cloud.u1.sync.last'), now.toIso8601String());
  });

  test('onay hesap belgesine yansıtılır; kapatmak yerel veriyi silmez', () async {
    final c = await make(consent: true);
    await addGarment('g1');
    await c.read(syncControllerProvider.notifier).setBackupConsent(false);
    final u = (await backend.fs.doc('users/u1').get()).data()!;
    expect(u['consents'], {'cloudBackup': false});
    expect(u.keys.toSet(), {'consents', 'updatedAt'});
    expect(await env.db.select(env.db.garments).get(), hasLength(1));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c.read(syncControllerProvider).gate, SyncGate.noConsent);
  });
}
