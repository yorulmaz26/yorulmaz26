import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../persistence/database.dart';
import '../util/ids_and_dates.dart';

/// Ayrı ayrı verilen ve geri alınabilen rızalar. Bulut ve AI izinleri
/// ayrıdır; birinin verilmesi diğerini kapsamaz. Geri alınan rızadan sonra
/// yeni işlem başlatılmaz.
enum ConsentKind {
  cloudBackup('cloud_backup'),
  ai('ai'),
  tryOn('try_on'),
  voice('voice'),
  location('location'),
  learning('learning'),
  bodyMeasurements('body_measurements');

  const ConsentKind(this.key);
  final String key;
}

/// Rıza metninin sürümü; metin değişince yeniden onay istenir.
const consentTextVersion = '2';

class ConsentRepository {
  ConsentRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  /// Her rıza için son kayıt geçerlidir (denetim izi korunur).
  Stream<Map<ConsentKind, bool>> watch() => (db.select(db.consentRecords)
        ..where((c) => c.ownerId.equals(ownerId) & c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.atUtc)]))
      .watch()
      .map(_fold);

  Future<Map<ConsentKind, bool>> current() async => _fold(await (db
          .select(db.consentRecords)
        ..where((c) => c.ownerId.equals(ownerId) & c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.atUtc)]))
      .get());

  Future<bool> isGranted(ConsentKind k) async => (await current())[k] ?? false;

  Map<ConsentKind, bool> _fold(List<ConsentRecord> rows) {
    final out = <ConsentKind, bool>{};
    for (final r in rows) {
      final k = ConsentKind.values.where((e) => e.key == r.kind).firstOrNull;
      if (k == null) continue;
      // Eski metin sürümüyle verilmiş onay geçersizdir; ret her sürümde geçerli.
      out[k] = r.granted && r.version == consentTextVersion;
    }
    return out;
  }

  Future<void> set(ConsentKind k, bool granted) async {
    final t = now().toUtc();
    await db.into(db.consentRecords).insert(ConsentRecordsCompanion.insert(
          id: newId(),
          ownerId: ownerId,
          createdAt: t,
          updatedAt: t,
          kind: k.key,
          granted: granted,
          atUtc: t,
          version: const Value(consentTextVersion),
        ));
  }
}

final consentRepositoryProvider = Provider<ConsentRepository>((ref) =>
    ConsentRepository(ref.watch(databaseProvider), ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final consentsProvider = StreamProvider<Map<ConsentKind, bool>>(
    (ref) => ref.watch(consentRepositoryProvider).watch());
