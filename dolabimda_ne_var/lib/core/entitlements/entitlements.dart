import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../persistence/database.dart';

/// Abonelik durumu: YALNIZ sunucu doğrulamasından gelir (Play Developer API →
/// Cloud Functions → `users/{uid}/entitlements`). İstemci satın alma
/// sonucuna bakarak Premium açmaz.
enum EntitlementStatus { active, grace, onHold, paused, pending, expired, refunded, unknown }

EntitlementStatus parseEntitlementStatus(String s) => switch (s) {
      'active' => EntitlementStatus.active,
      'grace' || 'in_grace_period' => EntitlementStatus.grace,
      'on_hold' => EntitlementStatus.onHold,
      'paused' => EntitlementStatus.paused,
      'pending' => EntitlementStatus.pending,
      'expired' || 'canceled_expired' => EntitlementStatus.expired,
      'refunded' || 'revoked' => EntitlementStatus.refunded,
      _ => EntitlementStatus.unknown,
    };

class EntitlementSnapshot {
  const EntitlementSnapshot({
    required this.productId,
    required this.status,
    this.expiresAt,
    this.verifiedAt,
  });
  final String productId;
  final EntitlementStatus status;
  final DateTime? expiresAt;
  final DateTime? verifiedAt;

  /// Premium hakkı: aktif veya ödeme hatası tolerans süresinde (grace) ve
  /// süresi dolmamış. Beklemede/askıda/iade/sona ermiş → hak yok.
  bool grantsPremium(DateTime nowUtc) {
    final okStatus =
        status == EntitlementStatus.active || status == EntitlementStatus.grace;
    if (!okStatus) return false;
    return expiresAt == null || expiresAt!.isAfter(nowUtc);
  }
}

/// Premium kapanınca kayıtlar silinmez; yalnız yeni ücretli işlem durur.
bool hasPremium(Iterable<EntitlementSnapshot> all, DateTime nowUtc) =>
    all.any((e) => e.grantsPremium(nowUtc));

/// Kota durumu (yetkili kaynak sunucu; burada yalnız gösterim önbelleği).
class QuotaStatus {
  const QuotaStatus({
    required this.feature,
    required this.used,
    required this.quota,
    this.resetsAt,
  });
  final String feature;
  final int used;
  final int quota;
  final DateTime? resetsAt;
  int get remaining => (quota - used).clamp(0, quota);
  bool get exhausted => remaining == 0;
}

class EntitlementRepository {
  EntitlementRepository(this.db, this.ownerId);
  final AppDatabase db;
  final String ownerId;

  Stream<List<EntitlementSnapshot>> watch() =>
      (db.select(db.subscriptionEntitlements)
            ..where((e) => e.ownerId.equals(ownerId) & e.deletedAt.isNull()))
          .watch()
          .map((rows) => [
                for (final r in rows)
                  EntitlementSnapshot(
                    productId: r.productId,
                    status: parseEntitlementStatus(r.status),
                    expiresAt: r.expiresAt,
                    verifiedAt: r.verifiedAt,
                  ),
              ]);

  /// Sunucudan okunan doğrulanmış durumu yerel önbelleğe yazar.
  Future<void> cacheServerState(EntitlementSnapshot s, DateTime nowUtc) async {
    final id = '$ownerId:${s.productId}';
    await db.into(db.subscriptionEntitlements).insertOnConflictUpdate(
          SubscriptionEntitlementsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: nowUtc,
            updatedAt: nowUtc,
            productId: s.productId,
            status: s.status.name,
            expiresAt: Value(s.expiresAt),
            verifiedAt: Value(s.verifiedAt ?? nowUtc),
          ),
        );
  }

  Stream<List<QuotaStatus>> watchQuotas() => (db.select(db.aiUsages)
        ..where((u) => u.ownerId.equals(ownerId) & u.deletedAt.isNull()))
      .watch()
      .map((rows) => [
            for (final r in rows)
              QuotaStatus(
                  feature: r.feature,
                  used: r.used,
                  quota: r.quota,
                  resetsAt: r.resetsAt),
          ]);
}

final entitlementRepositoryProvider = Provider<EntitlementRepository>((ref) =>
    EntitlementRepository(
        ref.watch(databaseProvider), ref.watch(ownerIdProvider)));

final hasPremiumProvider = StreamProvider<bool>((ref) {
  final now = ref.watch(clockProvider);
  return ref
      .watch(entitlementRepositoryProvider)
      .watch()
      .map((all) => hasPremium(all, now().toUtc()));
});
