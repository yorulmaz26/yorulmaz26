import 'package:dolabimda_ne_var/core/entitlements/entitlements.dart';
import 'package:dolabimda_ne_var/core/flags/capabilities.dart';
import 'package:dolabimda_ne_var/core/flags/feature_registry.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/core/privacy/consents.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  group('rızalar', () {
    late AppDatabase db;
    var t = DateTime.utc(2026, 12, 1);
    setUp(() => db = memoryDb());
    tearDown(() => db.close());

    test('varsayılan kapalı; bulut ve AI ayrı; geri alma son kayıttır', () async {
      final repo = ConsentRepository(db, 'u1', () => t);
      expect(await repo.isGranted(ConsentKind.cloudBackup), isFalse);
      await repo.set(ConsentKind.cloudBackup, true);
      expect(await repo.isGranted(ConsentKind.cloudBackup), isTrue);
      expect(await repo.isGranted(ConsentKind.ai), isFalse);
      t = t.add(const Duration(minutes: 1));
      await repo.set(ConsentKind.cloudBackup, false);
      expect(await repo.isGranted(ConsentKind.cloudBackup), isFalse);
      expect(await db.select(db.consentRecords).get(), hasLength(2)); // denetim izi
      // Başka sahibin rızası etkilemez.
      expect(await ConsentRepository(db, 'u2', () => t).isGranted(ConsentKind.cloudBackup), isFalse);
    });

    test('eski metin sürümüyle verilen onay geçersiz', () async {
      await db.into(db.consentRecords).insert(ConsentRecordsCompanion.insert(
          id: 'c1', ownerId: 'u1', createdAt: t, updatedAt: t, kind: 'ai',
          granted: true, atUtc: t, version: const Value('1')));
      expect(await ConsentRepository(db, 'u1', () => t).isGranted(ConsentKind.ai), isFalse);
    });
  });

  group('hak doğrulama', () {
    final now = DateTime.utc(2026, 12, 1);
    EntitlementSnapshot e(String s, {DateTime? exp}) => EntitlementSnapshot(
        productId: 'premium_monthly', status: parseEntitlementStatus(s), expiresAt: exp);

    test('yalnız aktif/grace ve süresi dolmamış hak Premium verir', () {
      expect(hasPremium([e('active', exp: now.add(const Duration(days: 3)))], now), isTrue);
      expect(hasPremium([e('in_grace_period', exp: now.add(const Duration(days: 1)))], now), isTrue);
      expect(hasPremium([e('active', exp: now.subtract(const Duration(seconds: 1)))], now), isFalse);
      for (final s in ['pending', 'on_hold', 'paused', 'expired', 'refunded', 'bogus']) {
        expect(hasPremium([e(s, exp: now.add(const Duration(days: 3)))], now), isFalse, reason: s);
      }
      expect(hasPremium(const [], now), isFalse);
    });

    test('önbellek sahibine göre ayrılır', () async {
      final db = memoryDb();
      addTearDown(db.close);
      await EntitlementRepository(db, 'u1')
          .cacheServerState(e('active', exp: now.add(const Duration(days: 30))), now);
      expect(hasPremium(await EntitlementRepository(db, 'u1').watch().first, now), isTrue);
      expect(hasPremium(await EntitlementRepository(db, 'u2').watch().first, now), isFalse);
    });

    test('kota kalan hak', () {
      expect(const QuotaStatus(feature: 'chat', used: 3, quota: 5).remaining, 2);
      expect(const QuotaStatus(feature: 'chat', used: 9, quota: 5).exhausted, isTrue);
    });
  });

  group('yetenekler', () {
    test('sağlayıcısı olmayan bulut özelliği geçici olarak kullanılamaz', () {
      final reg = FeatureRegistry();
      for (final d in reg.defs.where((d) => d.requires != null && d.hasCode)) {
        expect(reg.availabilityOf(d.featureId),
            FeatureAvailability.temporarilyUnavailable, reason: d.featureId);
      }
    });

    test('yetenek belgesi yalnız bilinen anahtarları ve true değerleri alır', () {
      expect(Capability.fromDoc({'ai': true, 'tryOn': false, 'hack': true, 'billing': 'yes'}), {'ai'});
      expect(Capability.fromDoc(null), isEmpty);
    });
  });
}
