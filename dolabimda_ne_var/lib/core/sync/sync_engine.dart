import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../persistence/database.dart';
import '../util/ids_and_dates.dart';

/// Yerel tablo → bulut koleksiyonu (docs/v2-cloud-model.md ile aynı liste;
/// Firestore kuralları bu koleksiyonlar dışını reddeder).
const syncedTables = <String, String>{
  'user_prefs': 'prefs',
  'wardrobes': 'wardrobes',
  'garments': 'garments',
  'outfits': 'outfits',
  'outfit_items': 'outfitItems',
  'calendar_plans': 'plans',
  'wear_events': 'wearEvents',
  'care_events': 'careEvents',
  'shopping_items': 'shopping',
  'trips': 'trips',
  'packing_items': 'packingItems',
  'inspirations': 'inspirations',
  'journal_entries': 'journal',
  'body_sizes': 'bodySizes',
  'challenges': 'challenges',
  'disposal_records': 'disposals',
  'capsules': 'capsules',
  'capsule_items': 'capsuleItems',
  'suggestion_feedbacks': 'feedback',
};

/// Cihaza özgü alanlar buluta gitmez ve buluttan gelen veriyle ezilmez
/// (yerel dosya yolları). Fotoğraflar ayrı, onaylı Storage akışıyla taşınır.
bool isDeviceLocalField(String column) =>
    column.endsWith('_path') || column == 'local_only';

/// Senkron zarfı alanları: birleştirmede içerik alanı sayılmaz.
const _envelope = {'id', 'owner_id', 'revision', 'updated_at', 'created_at'};

/// Bulut belgesi (alan adları yerel sütun adlarıyla aynıdır; adaptör
/// `owner_id → ownerId` gibi zarf dönüşümlerini kendisi yapar).
class RemoteDoc {
  const RemoteDoc(this.data, {this.serverTime});
  final Map<String, Object?> data;

  /// Sunucu yazım zamanı (Firestore `updatedAt`); çekme damgası cihaz saatine
  /// değil buna dayanır, böylece saati kaymış cihazda değişiklik kaçmaz.
  final DateTime? serverTime;
  String get id => data['id']! as String;
  int get revision => (data['revision'] as num?)?.toInt() ?? 0;
  bool get deleted => data['deleted_at'] != null;
}

/// Bulut tarafı revizyon ön koşulu tutmadığında fırlatılır.
class RevisionConflict implements Exception {
  RevisionConflict(this.remote);
  final RemoteDoc remote;
}

/// Geçici hata (ağ, kota, sunucu): tekrar denenir.
class TransientSyncError implements Exception {
  TransientSyncError(this.code);
  final String code;
  @override
  String toString() => 'TransientSyncError($code)';
}

/// Bulut deposu sözleşmesi. Firestore uygulaması `put` işlemini transaction
/// içinde yapar: mevcut revizyon [expectedRevision] değilse
/// [RevisionConflict] fırlatır. Aynı [opId] ikinci kez gelirse yazım
/// tekrarlanmaz (idempotent).
abstract class RemoteSyncStore {
  Future<RemoteDoc?> get(String collection, String id);
  Future<void> put(
    String collection,
    String id,
    Map<String, Object?> data, {
    required int expectedRevision,
    required String opId,
  });

  /// [since] sonrasında güncellenmiş belgeler (tombstone dahil).
  Future<List<RemoteDoc>> changedSince(String collection, DateTime? since);
}

/// Senkron durum anahtarları (son tarama/çekme zamanı) için küçük depo.
abstract class SyncStateStore {
  String? read(String key);
  Future<void> write(String key, String value);
}

class MemorySyncStateStore implements SyncStateStore {
  final _m = <String, String>{};
  @override
  String? read(String key) => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
}

/// Bir senkron turunun özeti (Profil > Senkron ekranında gösterilir).
class SyncReport {
  int pushed = 0;
  int pulled = 0;
  int merged = 0;
  int conflicts = 0;
  int failed = 0;
  int bytesUp = 0;
  bool cancelled = false;
  @override
  String toString() =>
      'pushed=$pushed pulled=$pulled merged=$merged conflicts=$conflicts failed=$failed';
}

/// Alan bazlı üç yollu birleştirme sonucu.
class MergeResult {
  MergeResult(this.merged, this.conflictFields);
  final Map<String, Object?> merged;
  final List<String> conflictFields;
  bool get clean => conflictFields.isEmpty;
}

/// base = son eşitlenen hâl. Yalnız bir tarafın değiştirdiği alan alınır;
/// iki tarafın farklı değere çektiği alan ve silme/düzenleme çakışması
/// kullanıcıya bırakılır. Sessiz veri kaybı yoktur.
MergeResult threeWayMerge(
  Map<String, Object?>? base,
  Map<String, Object?> local,
  Map<String, Object?> remote,
) {
  final merged = <String, Object?>{...remote};
  final conflicts = <String>[];
  final keys = {...local.keys, ...remote.keys}
    ..removeAll(_envelope)
    ..removeWhere(isDeviceLocalField);
  for (final k in keys) {
    final l = local[k];
    final r = remote[k];
    if (_eq(l, r)) continue;
    final b = base?[k];
    if (base != null && _eq(l, b)) {
      merged[k] = r; // yalnız bulut değiştirdi
    } else if (base != null && _eq(r, b)) {
      merged[k] = l; // yalnız cihaz değiştirdi
    } else {
      conflicts.add(k);
    }
  }
  // Silme ile düzenleme çakışması: bir taraf sildi, diğeri içerik değiştirdi.
  final lDel = local['deleted_at'] != null;
  final rDel = remote['deleted_at'] != null;
  if (lDel != rDel) {
    final otherChanged = keys.where((k) => k != 'deleted_at').any((k) {
      final b = base?[k];
      return lDel ? !_eq(remote[k], b) : !_eq(local[k], b);
    });
    if (otherChanged && !conflicts.contains('deleted_at')) {
      conflicts.add('deleted_at');
    } else if (!otherChanged) {
      conflicts.remove('deleted_at');
      merged['deleted_at'] = lDel ? local['deleted_at'] : remote['deleted_at'];
    }
  }
  conflicts.sort();
  return MergeResult(merged, conflicts);
}

bool _eq(Object? a, Object? b) => jsonEncode(a) == jsonEncode(b);

/// Drift yerel kaynak + bulut kuyruğu. Bulut yalnızca kullanıcı açık
/// yedekleme onayı verdiğinde ve hesapla oturum açıkken çalıştırılır (çağıran
/// denetler: [SyncController]).
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.remote,
    required this.state,
    required this.ownerId,
    DateTime Function()? clock,
    this.maxAttempts = 8,
  }) : now = clock ?? DateTime.now;

  final AppDatabase db;
  final RemoteSyncStore remote;
  final SyncStateStore state;
  final String ownerId;
  final DateTime Function() now;
  final int maxAttempts;
  bool _cancel = false;

  void cancel() => _cancel = true;

  /// Üstel geri çekilme: 30 sn × 2^n, en fazla 6 saat; kimliğe bağlı
  /// deterministik sapma ile cihazlar aynı anda yüklenmez.
  static Duration backoff(int attempts, String opId) {
    final int base = 30 * pow(2, min(attempts, 10)).toInt();
    final int capped = min(base, 6 * 3600);
    final int jitter = opId.hashCode.abs() % max(1, capped ~/ 10);
    return Duration(seconds: capped + jitter);
  }

  String _wm(String table) => 'sync.$ownerId.$table.scan';
  String _pullKey(String table) => 'sync.$ownerId.$table.pull';
  static String _baseOpId(String table, String id) => 'base:$table:$id';

  Future<Map<String, Object?>?> _localRow(String table, String id) async {
    final rows = await db
        .customSelect('SELECT * FROM "$table" WHERE id = ? AND owner_id = ?',
            variables: [Variable(id), Variable(ownerId)])
        .get();
    return rows.isEmpty ? null : Map<String, Object?>.from(rows.first.data);
  }

  Future<Map<String, Object?>?> _base(String table, String id) async {
    final r = await (db.select(db.syncQueue)
          ..where((q) => q.opId.equals(_baseOpId(table, id))))
        .getSingleOrNull();
    return r == null ? null : (jsonDecode(r.payload) as Map).cast<String, Object?>();
  }

  Future<void> _saveBase(String table, String id, Map<String, Object?> data) async {
    final t = now().toUtc();
    await db.into(db.syncQueue).insertOnConflictUpdate(SyncQueueCompanion.insert(
          id: _baseOpId(table, id),
          ownerId: ownerId,
          createdAt: t,
          updatedAt: t,
          entityTable: table,
          entityId: id,
          op: 'base',
          opId: _baseOpId(table, id),
          payload: Value(jsonEncode(data)),
          status: const Value('base'),
        ));
  }

  /// Yerelde değişen satırları kuyruğa alır (aynı varlık için bekleyen tek iş).
  Future<int> scanLocalChanges() async {
    var n = 0;
    for (final table in syncedTables.keys) {
      final since = state.read(_wm(table));
      final scanStart = now().toUtc();
      final rows = await db.customSelect(
        'SELECT * FROM "$table" WHERE owner_id = ?'
        '${since == null ? '' : ' AND updated_at > ?'}',
        variables: [Variable(ownerId), if (since != null) Variable(since)],
      ).get();
      // Tablo başına tek işlem: binlerce kuyruk yazımı tek diske yazmada
      // tamamlanır. Kesinti olursa damga yazılmadığından tarama tekrarlanır
      // (enqueue idempotent).
      await db.transaction(() async {
        for (final r in rows) {
          final id = r.data['id'] as String;
          final base = await _base(table, id);
          if (base != null && _eq(_content(base), _content(r.data))) continue;
          await enqueue(table, id);
          n++;
        }
      });
      await state.write(_wm(table), _sqlTime(scanStart));
    }
    return n;
  }

  /// Bir varlık için bekleyen işi oluşturur/yeniler. İşlem kimliği her
  /// yeni içerik için yeni, tekrar denemelerde aynıdır (idempotent).
  Future<void> enqueue(String table, String id) async {
    final t = now().toUtc();
    final existing = await (db.select(db.syncQueue)
          ..where((q) =>
              q.entityTable.equals(table) &
              q.entityId.equals(id) &
              q.status.isIn(['pending', 'failed'])))
        .getSingleOrNull();
    if (existing != null) {
      await (db.update(db.syncQueue)..where((q) => q.id.equals(existing.id)))
          .write(SyncQueueCompanion(
        status: const Value('pending'),
        nextAttemptAt: const Value(null),
        updatedAt: Value(t),
      ));
      return;
    }
    final opId = newId();
    await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
          id: opId,
          ownerId: ownerId,
          createdAt: t,
          updatedAt: t,
          entityTable: table,
          entityId: id,
          op: 'upsert',
          opId: opId,
        ));
  }

  Map<String, Object?> _content(Map<String, Object?> row) => {
        for (final e in row.entries)
          if (!_envelope.contains(e.key) && !isDeviceLocalField(e.key))
            e.key: e.value,
      };

  Map<String, Object?> _toRemote(Map<String, Object?> row) => {
        for (final e in row.entries)
          if (!isDeviceLocalField(e.key)) e.key: e.value,
      };

  /// Kuyruktaki zamanı gelmiş işleri gönderir.
  Future<SyncReport> push({SyncReport? report}) async {
    final rep = report ?? SyncReport();
    final t = now().toUtc();
    final jobs = await (db.select(db.syncQueue)
          ..where((q) =>
              q.ownerId.equals(ownerId) &
              q.status.isIn(['pending', 'failed']) &
              (q.nextAttemptAt.isNull() |
                  q.nextAttemptAt.isSmallerOrEqualValue(t)))
          ..orderBy([(q) => OrderingTerm.asc(q.createdAt)]))
        .get();
    for (final job in jobs) {
      if (_cancel) {
        rep.cancelled = true;
        break;
      }
      final table = job.entityTable;
      final col = syncedTables[table];
      final local = await _localRow(table, job.entityId);
      if (col == null || local == null) {
        await _finish(job.id);
        continue;
      }
      final base = await _base(table, job.entityId);
      final baseRev = (base?['revision'] as num?)?.toInt() ?? 0;
      final rev = max((local['revision'] as num?)?.toInt() ?? 1, baseRev + 1);
      final payload = {..._toRemote(local), 'revision': rev};
      try {
        await remote.put(col, job.entityId, payload,
            expectedRevision: baseRev, opId: job.opId);
        rep.bytesUp += utf8.encode(jsonEncode(payload)).length;
        await _setLocalRevision(table, job.entityId, rev);
        await _saveBase(table, job.entityId, payload);
        await _finish(job.id);
        rep.pushed++;
      } on RevisionConflict catch (c) {
        final m = threeWayMerge(base, local, c.remote.data);
        if (m.clean) {
          final mergedRev = c.remote.revision + 1;
          final merged = {...m.merged, 'revision': mergedRev};
          try {
            await remote.put(col, job.entityId, merged,
                expectedRevision: c.remote.revision, opId: '${job.opId}:m');
            await _writeLocal(table, merged);
            await _saveBase(table, job.entityId, merged);
            await _finish(job.id);
            rep.merged++;
          } on RevisionConflict {
            await _retry(job, 'revision_race');
            rep.failed++;
          }
        } else {
          await _openConflict(table, job.entityId, local, c.remote.data,
              m.conflictFields);
          await (db.update(db.syncQueue)..where((q) => q.id.equals(job.id)))
              .write(const SyncQueueCompanion(status: Value('conflict')));
          rep.conflicts++;
        }
      } on TransientSyncError catch (e) {
        await _retry(job, e.code);
        rep.failed++;
      }
    }
    return rep;
  }

  /// Buluttaki değişiklikleri alır. Bekleyen yerel işi olan kayıt ezilmez
  /// (gönderimde birleştirilir); tombstone'lu kayıt diriltilmez.
  Future<SyncReport> pull({SyncReport? report}) async {
    final rep = report ?? SyncReport();
    for (final e in syncedTables.entries) {
      if (_cancel) {
        rep.cancelled = true;
        break;
      }
      final since = state.read(_pullKey(e.key));
      DateTime? newest = since == null ? null : DateTime.parse(since);
      final docs = await remote.changedSince(
          e.value, since == null ? null : DateTime.parse(since));
      for (final d in docs) {
        final st = d.serverTime;
        if (st != null && (newest == null || st.isAfter(newest))) newest = st;
        if (d.data['owner_id'] != ownerId) continue; // savunma: sahiplik
        final pending = await (db.select(db.syncQueue)
              ..where((q) =>
                  q.entityTable.equals(e.key) &
                  q.entityId.equals(d.id) &
                  q.status.isIn(['pending', 'failed', 'conflict'])))
            .get();
        if (pending.isNotEmpty) continue;
        final local = await _localRow(e.key, d.id);
        final localRev = (local?['revision'] as num?)?.toInt() ?? 0;
        if (local != null && localRev >= d.revision) continue;
        if (local != null && local['deleted_at'] != null && !d.deleted) {
          continue; // yerelde silinmiş kayıt geri gelmez
        }
        await _writeLocal(e.key, d.data);
        await _saveBase(e.key, d.id, d.data);
        rep.pulled++;
      }
      if (newest != null) {
        await state.write(_pullKey(e.key), newest.toUtc().toIso8601String());
      }
    }
    return rep;
  }

  /// Tam tur: tara → gönder → al.
  Future<SyncReport> run() async {
    _cancel = false;
    final rep = SyncReport();
    await scanLocalChanges();
    await push(report: rep);
    if (!rep.cancelled) await pull(report: rep);
    // Çekilen kayıtlar bir sonraki taramada içerik = taban olduğu için atlanır.
    return rep;
  }

  /// Kullanıcı çakışmayı alan alan çözer: `choice[field] = 'local'|'remote'`.
  Future<void> resolveConflict(String conflictId, Map<String, String> choice) async {
    final c = await (db.select(db.syncConflicts)
          ..where((x) => x.id.equals(conflictId)))
        .getSingle();
    final local = (jsonDecode(c.localJson) as Map).cast<String, Object?>();
    final remoteData = (jsonDecode(c.remoteJson) as Map).cast<String, Object?>();
    final fields = (jsonDecode(c.fields) as List).cast<String>();
    final base = await _base(c.entityTable, c.entityId);
    final m = threeWayMerge(base, local, remoteData);
    final merged = {...m.merged};
    for (final f in fields) {
      final pick = choice[f];
      if (pick == null) throw ArgumentError('Seçim eksik: $f');
      merged[f] = pick == 'local' ? local[f] : remoteData[f];
    }
    final remoteRev = (remoteData['revision'] as num?)?.toInt() ?? 0;
    merged['revision'] = remoteRev + 1;
    await _writeLocal(c.entityTable, merged);
    // Yeni taban = bulut hâli; birleşik içerik yeni işle gönderilir.
    await _saveBase(c.entityTable, c.entityId, remoteData);
    await (db.update(db.syncQueue)
          ..where((q) =>
              q.entityTable.equals(c.entityTable) &
              q.entityId.equals(c.entityId) &
              q.status.equals('conflict')))
        .write(const SyncQueueCompanion(status: Value('done')));
    await (db.update(db.syncConflicts)..where((x) => x.id.equals(conflictId)))
        .write(SyncConflictsCompanion(
      status: const Value('resolved'),
      resolvedAt: Value(now().toUtc()),
    ));
    await enqueue(c.entityTable, c.entityId);
  }

  Future<void> _openConflict(String table, String id, Map<String, Object?> local,
      Map<String, Object?> remoteData, List<String> fields) async {
    final t = now().toUtc();
    await (db.update(db.syncConflicts)
          ..where((x) =>
              x.entityTable.equals(table) &
              x.entityId.equals(id) &
              x.status.equals('open')))
        .write(const SyncConflictsCompanion(status: Value('superseded')));
    await db.into(db.syncConflicts).insert(SyncConflictsCompanion.insert(
          id: newId(),
          ownerId: ownerId,
          createdAt: t,
          updatedAt: t,
          entityTable: table,
          entityId: id,
          localJson: jsonEncode(local),
          remoteJson: jsonEncode(remoteData),
          fields: Value(jsonEncode(fields)),
        ));
  }

  Future<void> _retry(SyncQueueData job, String code) async {
    final attempts = job.attempts + 1;
    await (db.update(db.syncQueue)..where((q) => q.id.equals(job.id))).write(
      SyncQueueCompanion(
        attempts: Value(attempts),
        status: Value(attempts >= maxAttempts ? 'dead' : 'failed'),
        lastError: Value(code),
        nextAttemptAt: Value(now().toUtc().add(backoff(attempts, job.opId))),
      ),
    );
  }

  Future<void> _finish(String jobId) =>
      (db.update(db.syncQueue)..where((q) => q.id.equals(jobId)))
          .write(const SyncQueueCompanion(status: Value('done')));

  Future<void> _setLocalRevision(String table, String id, int rev) =>
      db.customUpdate('UPDATE "$table" SET revision = ? WHERE id = ?',
          variables: [Variable(rev), Variable(id)],
          updates: {_tableInfo(table)});

  TableInfo _tableInfo(String table) =>
      db.allTables.firstWhere((t) => t.actualTableName == table);

  /// Bulut verisini yerel satıra yazar; yerel cihaz alanlarını korur,
  /// bilinmeyen sütunları yok sayar.
  Future<void> _writeLocal(String table, Map<String, Object?> data) async {
    final info = _tableInfo(table);
    final cols = info.$columns.map((c) => c.name).toSet();
    final values = <String, Object?>{
      for (final e in data.entries)
        if (cols.contains(e.key) && !isDeviceLocalField(e.key)) e.key: e.value,
    };
    final id = values['id'] as String;
    final exists = await _localRow(table, id) != null;
    if (exists) {
      final sets = values.keys.where((k) => k != 'id').toList();
      await db.customUpdate(
        'UPDATE "$table" SET ${sets.map((k) => '"$k" = ?').join(', ')} WHERE id = ?',
        variables: [for (final k in sets) _var(values[k]), Variable(id)],
        updates: {info},
      );
    } else {
      final ks = values.keys.toList();
      await db.customInsert(
        'INSERT INTO "$table" (${ks.map((k) => '"$k"').join(', ')}) '
        'VALUES (${List.filled(ks.length, '?').join(', ')})',
        variables: [for (final k in ks) _var(values[k])],
        updates: {info},
      );
    }
  }

  static Variable _var(Object? v) => switch (v) {
        null => const Variable(null),
        bool b => Variable(b ? 1 : 0),
        final num n => Variable(n),
        _ => Variable(v.toString()),
      };

  /// Drift metin tarih biçimiyle karşılaştırılabilir damga.
  static String _sqlTime(DateTime t) => t.toIso8601String();
}
