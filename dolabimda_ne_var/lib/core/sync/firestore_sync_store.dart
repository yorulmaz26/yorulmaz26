import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show DriftSqlType;

import '../persistence/database.dart';
import 'sync_engine.dart';
import 'wire_format.dart';

/// Bir koleksiyondaki tür dönüşümü gereken sütunlar (yerel snake_case adlarla).
class ColumnKinds {
  const ColumnKinds({this.bools = const {}, this.dates = const {}});
  final Set<String> bools;
  final Set<String> dates;
}

/// Drift şemasından koleksiyon → bool/tarih sütunları (elle liste tutulmaz).
Map<String, ColumnKinds> columnKindsOf(AppDatabase db) {
  final out = <String, ColumnKinds>{};
  for (final e in syncedTables.entries) {
    final t = db.allTables.where((t) => t.actualTableName == e.key).firstOrNull;
    if (t == null) continue;
    out[e.value] = ColumnKinds(
      bools: {for (final c in t.$columns) if (c.type == DriftSqlType.bool) c.name},
      dates: {for (final c in t.$columns) if (c.type == DriftSqlType.dateTime) c.name},
    );
  }
  return out;
}

/// Yerel satır (SQLite değerleri) → Firestore belgesi. SQLite'ta 0/1 olan
/// bool'lar gerçek bool, metin tarihler Timestamp olur (kurallar `deletedAt`
/// için timestamp ister). `updatedAt` burada eklenmez: sunucu zamanıdır.
Map<String, Object?> encodeForFirestore(
    Map<String, Object?> local, ColumnKinds kinds, String opId) {
  final converted = <String, Object?>{
    for (final e in local.entries)
      e.key: kinds.bools.contains(e.key)
          ? _toBool(e.value)
          : kinds.dates.contains(e.key)
              ? _toTimestamp(e.value)
              : e.value,
  };
  return toWire(converted, opId: opId);
}

/// Firestore belgesi → yerel satır biçimi (Timestamp → ISO UTC metin).
Map<String, Object?> decodeFromFirestore(Map<String, Object?> wire) => fromWire({
      for (final e in wire.entries)
        e.key: e.value is Timestamp
            ? (e.value! as Timestamp).toDate().toUtc().toIso8601String()
            : e.value,
    });

bool? _toBool(Object? v) => switch (v) {
      null => null,
      final bool b => b,
      final num n => n != 0,
      final String s => s == '1' || s == 'true',
      _ => null,
    };

Timestamp? _toTimestamp(Object? v) {
  if (v == null) return null;
  if (v is Timestamp) return v;
  if (v is DateTime) return Timestamp.fromDate(v.toUtc());
  if (v is int) return Timestamp.fromMillisecondsSinceEpoch(v * 1000);
  final parsed = DateTime.tryParse(v.toString());
  return parsed == null ? null : Timestamp.fromDate(parsed.toUtc());
}

/// Firestore hata kodları: hepsi geçici kabul edilir ve geri çekilmeli
/// tekrar denenir (izin hatası da kurallar/yetki düzelene kadar tekrar eder;
/// motor [SyncEngine.maxAttempts] sonra işi "dead" yapar).
TransientSyncError _transient(FirebaseException e) => TransientSyncError(e.code);

/// [RemoteSyncStore] Firestore uygulaması: `users/{uid}/{koleksiyon}/{id}`.
class FirestoreSyncStore implements RemoteSyncStore {
  FirestoreSyncStore(this.fs, this.uid, this.kinds, {this.pageSize = 300});

  final FirebaseFirestore fs;
  final String uid;
  final Map<String, ColumnKinds> kinds;
  final int pageSize;

  DocumentReference<Map<String, dynamic>> _ref(String col, String id) =>
      fs.doc('users/$uid/$col/$id');

  RemoteDoc _doc(Map<String, dynamic> data) {
    final ts = data['updatedAt'];
    return RemoteDoc(decodeFromFirestore(data.cast<String, Object?>()),
        serverTime: ts is Timestamp ? ts.toDate().toUtc() : null);
  }

  @override
  Future<RemoteDoc?> get(String collection, String id) async {
    try {
      final s = await _ref(collection, id).get();
      final d = s.data();
      return d == null ? null : _doc(d);
    } on FirebaseException catch (e) {
      throw _transient(e);
    }
  }

  @override
  Future<void> put(String collection, String id, Map<String, Object?> data,
      {required int expectedRevision, required String opId}) async {
    final ref = _ref(collection, id);
    final body = {
      ...encodeForFirestore(data, kinds[collection] ?? const ColumnKinds(), opId),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      await fs.runTransaction<void>((tx) async {
        final snap = await tx.get(ref);
        final cur = snap.data();
        if (cur != null && cur['opId'] == opId) return; // aynı işlem tekrarı
        final curRev = (cur?['revision'] as num?)?.toInt() ?? 0;
        if (cur != null && curRev != expectedRevision) {
          throw RevisionConflict(_doc(cur));
        }
        tx.set(ref, body);
      });
    } on FirebaseException catch (e) {
      throw _transient(e);
    }
  }

  @override
  Future<List<RemoteDoc>> changedSince(String collection, DateTime? since) async {
    final out = <RemoteDoc>[];
    try {
      Query<Map<String, dynamic>> q = fs
          .collection('users/$uid/$collection')
          .orderBy('updatedAt');
      if (since != null) {
        q = q.where('updatedAt', isGreaterThan: Timestamp.fromDate(since.toUtc()));
      }
      // Tek alanlı indeksle sayfalama: her sayfa son zamandan (dahil) başlar,
      // görülen belgeler kimlikle ayıklanır; böylece aynı sunucu zamanlı
      // belgeler sayfa sınırında atlanmaz. Bir sayfa hiç yeni belge
      // getirmezse (hepsi aynı zamanlı) sayfa büyütülür.
      final seen = <String>{};
      Object? at;
      var limit = pageSize;
      while (true) {
        final page = await (at == null ? q : q.startAt([at])).limit(limit).get();
        var fresh = 0;
        for (final d in page.docs) {
          if (seen.add(d.id)) {
            out.add(_doc(d.data()));
            fresh++;
          }
        }
        if (page.docs.length < limit) break;
        if (fresh == 0) {
          limit *= 2;
          continue;
        }
        at = page.docs.last.data()['updatedAt'];
      }
    } on FirebaseException catch (e) {
      throw _transient(e);
    }
    return out;
  }
}
