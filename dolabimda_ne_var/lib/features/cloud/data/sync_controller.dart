import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleListener;

import '../../../core/app_providers.dart';
import '../../../core/cloud/capabilities_loader.dart';
import '../../../core/cloud/cloud_backend.dart';
import '../../../core/flags/capabilities.dart';
import '../../../core/persistence/database.dart';
import '../../../core/privacy/consents.dart';
import '../../../core/sync/firestore_sync_store.dart';
import '../../../core/sync/sync_engine.dart';
import 'cloud_common.dart';

/// Senkronun neden çalışıp çalışamayacağı (ekranda dürüstçe gösterilir).
enum SyncGate { notConfigured, guest, noCapability, noConsent, wifiRequired, ready }

/// Wi-Fi (veya kablolu) bağlantı var mı? Testlerde override edilir.
final unmeteredNetworkProvider = Provider<Future<bool> Function()>((ref) => () async {
      final r = await Connectivity().checkConnectivity();
      return r.contains(ConnectivityResult.wifi) || r.contains(ConnectivityResult.ethernet);
    });

/// Uzak depo fabrikası: Firestore varsa gerçek depo; testlerde sahte verilir.
final remoteSyncStoreFactoryProvider =
    Provider<RemoteSyncStore? Function(String uid)>((ref) {
  final fs = ref.watch(cloudBackendProvider).firestore;
  final db = ref.watch(databaseProvider);
  return (uid) => fs == null ? null : FirestoreSyncStore(fs, uid, columnKindsOf(db));
});

class SyncUiState {
  const SyncUiState({
    this.running = false,
    this.lastSyncAt,
    this.lastReport,
    this.totalBytesUp = 0,
    this.lastErrorKey,
    this.wifiOnly = true,
    this.gate = SyncGate.notConfigured,
  });
  final bool running;
  final DateTime? lastSyncAt;
  final SyncReport? lastReport;
  final int totalBytesUp;
  final String? lastErrorKey;
  final bool wifiOnly;
  final SyncGate gate;

  SyncUiState copyWith({
    bool? running,
    DateTime? lastSyncAt,
    SyncReport? lastReport,
    int? totalBytesUp,
    String? lastErrorKey,
    bool clearError = false,
    bool? wifiOnly,
    SyncGate? gate,
  }) =>
      SyncUiState(
        running: running ?? this.running,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
        lastReport: lastReport ?? this.lastReport,
        totalBytesUp: totalBytesUp ?? this.totalBytesUp,
        lastErrorKey: clearError ? null : (lastErrorKey ?? this.lastErrorKey),
        wifiOnly: wifiOnly ?? this.wifiOnly,
        gate: gate ?? this.gate,
      );
}

/// Bulut yedekleme/senkron denetleyicisi. Yalnızca: arka uç yapılandırılmış,
/// hesapla oturum açık, sunucuda `cloudSync` yeteneği var, kullanıcı AÇIK
/// yedekleme onayı vermiş ve (seçildiyse) Wi-Fi bağlantısı varsa çalışır.
/// Onay geri alınınca yeni senkron başlamaz; yerel veri asla silinmez.
class SyncController extends Notifier<SyncUiState> {
  SyncEngine? _engine;
  static const autoInterval = Duration(minutes: 15);

  String _k(String uid, String k) => 'cloud.$uid.sync.$k';

  @override
  SyncUiState build() {
    final uid = ref.watch(cloudAccountUidProvider);
    final caps = ref.watch(capabilitiesProvider);
    final consents = ref.watch(consentsProvider).value ?? const {};
    final prefs = ref.watch(cloudPrefsProvider).value;
    final listener = AppLifecycleListener(onResume: () => unawaited(runIfDue()));
    ref.onDispose(listener.dispose);
    ref.onDispose(() => _engine?.cancel());

    final backend = ref.watch(cloudBackendProvider);
    SyncGate gate;
    if (!backend.available) {
      gate = SyncGate.notConfigured;
    } else if (uid == null) {
      gate = SyncGate.guest;
    } else if (!caps.contains(Capability.cloudSync)) {
      gate = SyncGate.noCapability;
    } else if (consents[ConsentKind.cloudBackup] != true) {
      gate = SyncGate.noConsent;
    } else {
      gate = SyncGate.ready;
    }
    if (uid == null || prefs == null) return SyncUiState(gate: gate);
    final last = prefs.getString(_k(uid, 'last'));
    return SyncUiState(
      gate: gate,
      wifiOnly: prefs.getBool(_k(uid, 'wifi_only')) ?? true,
      lastSyncAt: last == null ? null : DateTime.tryParse(last),
      totalBytesUp: prefs.getInt(_k(uid, 'bytes')) ?? 0,
    );
  }

  Future<void> setWifiOnly(bool v) async {
    final uid = ref.read(cloudAccountUidProvider);
    final prefs = await ref.read(cloudPrefsProvider.future);
    if (uid != null) await prefs.setBool(_k(uid, 'wifi_only'), v);
    state = state.copyWith(wifiOnly: v);
  }

  /// Açık yedekleme onayı; sunucudaki hesap belgesine de yansıtılır
  /// (yalnız izinli alanlar). Kapatmak yerel veriye dokunmaz.
  Future<void> setBackupConsent(bool granted) async {
    await ref.read(consentRepositoryProvider).set(ConsentKind.cloudBackup, granted);
    if (!granted) _engine?.cancel();
    final uid = ref.read(cloudAccountUidProvider);
    final fs = ref.read(cloudBackendProvider).firestore;
    if (uid != null && fs != null) {
      try {
        await fs.doc('users/$uid').set({
          'consents': {'cloudBackup': granted},
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {
        // Yansıtma başarısızsa yerel onay geçerli kalır; sonraki açılışta tekrar.
      }
    }
  }

  /// Zamanı geldiyse (son senkrondan 15 dk) sessizce çalıştırır.
  Future<void> runIfDue() async {
    final last = state.lastSyncAt;
    final now = ref.read(clockProvider)().toUtc();
    if (last != null && now.difference(last) < autoInterval) return;
    await syncNow(manual: false);
  }

  void cancel() => _engine?.cancel();

  /// Elle veya otomatik tur. Kapı kapalıysa hiçbir ağ çağrısı yapılmaz.
  Future<SyncReport?> syncNow({bool manual = true}) async {
    if (state.running || state.gate != SyncGate.ready) return null;
    final uid = ref.read(cloudAccountUidProvider);
    if (uid == null) return null;
    if (state.wifiOnly && !await ref.read(unmeteredNetworkProvider)()) {
      if (manual) state = state.copyWith(lastErrorKey: 'sync.error.wifi_required');
      return null;
    }
    final remote = ref.read(remoteSyncStoreFactoryProvider)(uid);
    if (remote == null) return null;
    final prefs = await ref.read(cloudPrefsProvider.future);
    final engine = SyncEngine(
      db: ref.read(databaseProvider),
      remote: remote,
      state: PrefsSyncStateStore(prefs),
      ownerId: uid,
      clock: ref.read(clockProvider),
    );
    _engine = engine;
    state = state.copyWith(running: true, clearError: true);
    try {
      final rep = await engine.run();
      final now = ref.read(clockProvider)().toUtc();
      final total = state.totalBytesUp + rep.bytesUp;
      await prefs.setString(_k(uid, 'last'), now.toIso8601String());
      await prefs.setInt(_k(uid, 'bytes'), total);
      state = state.copyWith(
          running: false, lastSyncAt: now, lastReport: rep, totalBytesUp: total);
      return rep;
    } catch (e) {
      state = state.copyWith(running: false, lastErrorKey: cloudErrorKey(e));
      return null;
    } finally {
      _engine = null;
    }
  }

  Future<void> resolve(String conflictId, Map<String, String> choice) async {
    final uid = ref.read(cloudAccountUidProvider);
    final prefs = await ref.read(cloudPrefsProvider.future);
    final remote = uid == null ? null : ref.read(remoteSyncStoreFactoryProvider)(uid);
    if (uid == null || remote == null) return;
    await SyncEngine(
      db: ref.read(databaseProvider),
      remote: remote,
      state: PrefsSyncStateStore(prefs),
      ownerId: uid,
      clock: ref.read(clockProvider),
    ).resolveConflict(conflictId, choice);
  }
}

final syncControllerProvider =
    NotifierProvider<SyncController, SyncUiState>(SyncController.new);

/// Uygulama kökünden izlenir: denetleyiciyi canlı tutar (öne gelişte tur).
final syncAutoRunProvider = Provider<void>((ref) {
  ref.watch(syncControllerProvider.select((s) => s.gate));
});

/// Kuyruk sayıları (bekleyen, başarısız, kalıcı başarısız).
class QueueCounts {
  const QueueCounts(this.pending, this.failed, this.dead);
  final int pending;
  final int failed;
  final int dead;
}

final syncQueueCountsProvider = StreamProvider<QueueCounts>((ref) {
  final db = ref.watch(databaseProvider);
  final owner = ref.watch(ownerIdProvider);
  return (db.select(db.syncQueue)
        ..where((q) => q.ownerId.equals(owner) & q.status.isIn(['pending', 'failed', 'dead'])))
      .watch()
      .map((rows) => QueueCounts(
            rows.where((r) => r.status == 'pending').length,
            rows.where((r) => r.status == 'failed').length,
            rows.where((r) => r.status == 'dead').length,
          ));
});

final openConflictsProvider = StreamProvider<List<SyncConflict>>((ref) {
  final db = ref.watch(databaseProvider);
  final owner = ref.watch(ownerIdProvider);
  return (db.select(db.syncConflicts)
        ..where((c) => c.ownerId.equals(owner) & c.status.equals('open'))
        ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
      .watch();
});
