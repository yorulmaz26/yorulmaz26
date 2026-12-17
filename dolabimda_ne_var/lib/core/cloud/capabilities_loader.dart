import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../entitlements/entitlements.dart';
import '../flags/capabilities.dart';
import 'cloud_backend.dart';

/// Buluta bağlı hesap: arka uç yapılandırılmış VE misafir olmayan oturum.
/// Misafirde hiçbir bulut çağrısı yapılmaz.
final cloudAccountUidProvider = Provider<String?>((ref) {
  final backend = ref.watch(cloudBackendProvider);
  final session = ref.watch(sessionProvider);
  if (!backend.available || session.isGuest) return null;
  return session.user!.uid;
});

/// `config/capabilities` belgesinden etkin yetenekler. Okunamazsa (dağıtım
/// yok, ağ yok, izin yok) boş küme: bulut özellikleri dürüstçe kapalı kalır.
final serverCapabilitiesProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(cloudAccountUidProvider);
  if (uid == null) return Stream.value(const {});
  return ref
      .watch(cloudBackendProvider)
      .watchDoc('config/capabilities')
      .map(Capability.fromDoc)
      .handleError((Object _) {});
});

/// Sunucunun yazdığı hak belgesi → istemci önbellek durumu. Sunucu
/// `active` alanını kendisi hesaplar (iptal edilmiş ama dönemi bitmemiş
/// abonelik de aktiftir); istemci bu kararı yeniden yorumlamaz.
EntitlementSnapshot entitlementFromServer(String productId, Map<String, Object?> d) {
  final active = d['active'] == true;
  final state = (d['state'] as String?) ?? 'unknown';
  final status = active
      ? (state == 'grace' ? EntitlementStatus.grace : EntitlementStatus.active)
      : switch (parseEntitlementStatus(state)) {
          // Sunucu aktif demiyorsa aktif/grace olarak önbelleğe alınmaz.
          EntitlementStatus.active || EntitlementStatus.grace => EntitlementStatus.expired,
          final s => s,
        };
  DateTime? exp;
  final e = d['expiresAt'];
  if (e is Timestamp) exp = e.toDate().toUtc();
  if (e is String) exp = DateTime.tryParse(e)?.toUtc();
  if (e is DateTime) exp = e.toUtc();
  return EntitlementSnapshot(
      productId: productId, status: status, expiresAt: exp, verifiedAt: DateTime.now().toUtc());
}

/// `users/{uid}/entitlements` → yerel önbellek (yetkili kaynak sunucu).
final serverEntitlementsProvider = StreamProvider<List<EntitlementSnapshot>>((ref) {
  final uid = ref.watch(cloudAccountUidProvider);
  final fs = ref.watch(cloudBackendProvider).firestore;
  if (uid == null || fs == null) return Stream.value(const []);
  return fs
      .collection('users/$uid/entitlements')
      .snapshots()
      .map((s) => [for (final d in s.docs) entitlementFromServer(d.id, d.data())])
      .handleError((Object _) {});
});

/// Uygulama kökünden bir kez çağrılır: yetenekleri ve hakları bağlar.
void bindCloudState(WidgetRef ref) {
  ref.listen<AsyncValue<Set<String>>>(serverCapabilitiesProvider, (_, next) {
    ref.read(capabilitiesProvider.notifier).set(next.value ?? const {});
  });
  ref.listen<AsyncValue<List<EntitlementSnapshot>>>(serverEntitlementsProvider,
      (_, next) async {
    final list = next.value;
    if (list == null || list.isEmpty) return;
    final repo = ref.read(entitlementRepositoryProvider);
    final now = ref.read(clockProvider)().toUtc();
    for (final e in list) {
      await repo.cacheServerState(e, now);
    }
  });
}
