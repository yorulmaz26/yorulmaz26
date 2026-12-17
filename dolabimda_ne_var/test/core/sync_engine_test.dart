import 'dart:convert';

import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/core/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

/// Yalnız testte: Firestore transaction semantiğini taklit eden bulut deposu
/// (revizyon ön koşulu, opId idempotency, sahiplik kontrolü).
class FakeRemote implements RemoteSyncStore {
  final docs = <String, Map<String, Map<String, Object?>>>{};
  final seenOps = <String>{};
  int puts = 0;
  int failNext = 0;
  DateTime clock = DateTime.utc(2026, 12, 1);

  Map<String, Map<String, Object?>> col(String c) => docs.putIfAbsent(c, () => {});

  @override
  Future<RemoteDoc?> get(String c, String id) async {
    final d = col(c)[id];
    return d == null ? null : _doc(d);
  }

  @override
  Future<void> put(String c, String id, Map<String, Object?> data,
      {required int expectedRevision, required String opId}) async {
    if (failNext > 0) {
      failNext--;
      throw TransientSyncError('unavailable');
    }
    if (seenOps.contains(opId)) return; // idempotent tekrar
    final cur = col(c)[id];
    final curRev = (cur?['revision'] as num?)?.toInt() ?? 0;
    if (curRev != expectedRevision) throw RevisionConflict(_doc(cur!));
    if ((data['revision'] as int) <= curRev) throw StateError('revision must grow');
    seenOps.add(opId);
    puts++;
    clock = clock.add(const Duration(seconds: 1));
    col(c)[id] = {...data, '_serverTime': clock.toIso8601String()};
  }

  @override
  Future<List<RemoteDoc>> changedSince(String c, DateTime? since) async => [
        for (final d in col(c).values)
          if (since == null || DateTime.parse(d['_serverTime']! as String).isAfter(since))
            _doc(d),
      ];

  RemoteDoc _doc(Map<String, Object?> d) => RemoteDoc(
        {...d}..remove('_serverTime'),
        serverTime: DateTime.parse(d['_serverTime']! as String),
      );

  /// Başka bir cihazın yazımı.
  void remoteEdit(String c, String id, Map<String, Object?> changes) {
    final cur = col(c)[id]!;
    clock = clock.add(const Duration(seconds: 1));
    col(c)[id] = {
      ...cur,
      ...changes,
      'revision': (cur['revision'] as int) + 1,
      '_serverTime': clock.toIso8601String(),
    };
  }
}

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late SyncEngine engine;
  var t = DateTime.utc(2026, 12, 1, 9);
  DateTime clock() => t;

  Future<void> addGarment(String id, {String name = 'Gömlek'}) =>
      db.into(db.garments).insert(GarmentsCompanion.insert(
            id: id,
            ownerId: 'u1',
            createdAt: t,
            updatedAt: t,
            wardrobeId: 'w1',
            categoryId: 'cat.tops',
            name: Value(name),
          ));

  Future<void> editGarment(String id, GarmentsCompanion c) {
    t = t.add(const Duration(minutes: 1));
    return (db.update(db.garments)..where((g) => g.id.equals(id)))
        .write(c.copyWith(updatedAt: Value(t)));
  }

  Future<Garment> garment(String id) =>
      (db.select(db.garments)..where((g) => g.id.equals(id))).getSingle();

  setUp(() {
    db = memoryDb();
    remote = FakeRemote();
    t = DateTime.utc(2026, 12, 1, 9);
    engine = SyncEngine(
        db: db, remote: remote, state: MemorySyncStateStore(), ownerId: 'u1', clock: clock);
  });
  tearDown(() => db.close());

  test('yeni kayıt gönderilir; tekrar turda değişiklik yoksa yazım yok', () async {
    await addGarment('g1');
    final r1 = await engine.run();
    expect(r1.pushed, 1);
    expect(remote.col('garments')['g1']!['owner_id'], 'u1');
    expect(remote.col('garments')['g1']!['revision'], 1);
    t = t.add(const Duration(minutes: 5));
    final r2 = await engine.run();
    expect(r2.pushed, 0);
    expect(remote.puts, 1);
  });

  test('düzenleme revizyonu artırır; başka sahibin satırı gönderilmez', () async {
    await addGarment('g1');
    await db.into(db.garments).insert(GarmentsCompanion.insert(
        id: 'x', ownerId: 'u2', createdAt: t, updatedAt: t, wardrobeId: 'w', categoryId: 'c'));
    await engine.run();
    await editGarment('g1', const GarmentsCompanion(name: Value('Mavi gömlek')));
    await engine.run();
    expect(remote.col('garments')['g1']!['revision'], 2);
    expect(remote.col('garments')['g1']!['name'], 'Mavi gömlek');
    expect(remote.col('garments').containsKey('x'), isFalse);
    expect((await garment('g1')).revision, 2);
  });

  test('farklı alanlar güvenle birleşir', () async {
    await addGarment('g1');
    await engine.run();
    remote.remoteEdit('garments', 'g1', {'brand': 'Marka'});
    await editGarment('g1', const GarmentsCompanion(note: Value('ütüle')));
    final r = await engine.run();
    expect(r.merged, 1);
    final doc = remote.col('garments')['g1']!;
    expect(doc['brand'], 'Marka');
    expect(doc['note'], 'ütüle');
    final local = await garment('g1');
    expect(local.brand, 'Marka');
    expect(local.note, 'ütüle');
  });

  test('aynı alan çakışması kullanıcıya bırakılır, sessiz kayıp yok', () async {
    await addGarment('g1');
    await engine.run();
    remote.remoteEdit('garments', 'g1', {'name': 'Bulut adı'});
    await editGarment('g1', const GarmentsCompanion(name: Value('Cihaz adı')));
    final r = await engine.run();
    expect(r.conflicts, 1);
    expect(remote.col('garments')['g1']!['name'], 'Bulut adı');
    expect((await garment('g1')).name, 'Cihaz adı');
    final c = await db.select(db.syncConflicts).getSingle();
    expect(jsonDecode(c.fields), ['name']);

    await engine.resolveConflict(c.id, {'name': 'local'});
    await engine.run();
    expect(remote.col('garments')['g1']!['name'], 'Cihaz adı');
    expect((await db.select(db.syncConflicts).getSingle()).status, 'resolved');
  });

  test('silme ile düzenleme çakışması kullanıcı seçimine düşer', () async {
    await addGarment('g1');
    await engine.run();
    remote.remoteEdit('garments', 'g1', {'name': 'Yeni ad'});
    await editGarment('g1', GarmentsCompanion(deletedAt: Value(t)));
    final r = await engine.run();
    expect(r.conflicts, 1);
    final c = await db.select(db.syncConflicts).getSingle();
    expect(jsonDecode(c.fields), contains('deleted_at'));
  });

  test('buluttan gelen değişiklik alınır; silinmiş yerel kayıt dirilmez', () async {
    await addGarment('g1');
    await addGarment('g2');
    await engine.run();
    remote.remoteEdit('garments', 'g1', {'name': 'Öteki cihaz'});
    final r = await engine.run();
    expect(r.pulled, 1);
    expect((await garment('g1')).name, 'Öteki cihaz');

    // Yerelde silinmiş kayıt, eski bulut kopyasıyla geri gelmez.
    await editGarment('g2', GarmentsCompanion(deletedAt: Value(t)));
    await engine.run();
    expect(remote.col('garments')['g2']!['deleted_at'], isNotNull);
    expect((await garment('g2')).deletedAt, isNotNull);
  });

  test('başka cihazdan gelen yeni kayıt yerelde oluşur, cihaz yolları korunur', () async {
    remote.col('garments')['g9'] = {
      'id': 'g9', 'owner_id': 'u1', 'revision': 3, 'wardrobe_id': 'w1',
      'category_id': 'cat.shoes', 'name': 'Bot', 'created_at': t.toIso8601String(),
      'updated_at': t.toIso8601String(), 'deleted_at': null,
      'photo_path': '/baska/cihaz/yolu.jpg',
      '_serverTime': DateTime.utc(2026, 12, 2).toIso8601String(),
    };
    await engine.run();
    final g = await garment('g9');
    expect(g.name, 'Bot');
    expect(g.revision, 3);
    // Başka kullanıcıya ait belge (savunma) yerelde oluşmaz.
    remote.col('garments')['evil'] = {
      'id': 'evil', 'owner_id': 'u2', 'revision': 1, 'wardrobe_id': 'w',
      'category_id': 'c', 'created_at': t.toIso8601String(),
      'updated_at': t.toIso8601String(),
      '_serverTime': DateTime.utc(2026, 12, 3).toIso8601String(),
    };
    await engine.run();
    expect(await (db.select(db.garments)..where((x) => x.id.equals('evil'))).get(), isEmpty);
  });

  test('geçici hata: geri çekilme ile tekrar, aynı opId ile idempotent', () async {
    await addGarment('g1');
    remote.failNext = 1;
    final r1 = await engine.run();
    expect(r1.failed, 1);
    final job = await (db.select(db.syncQueue)..where((q) => q.status.equals('failed'))).getSingle();
    expect(job.attempts, 1);
    expect(job.nextAttemptAt!.isAfter(t), isTrue);
    // Zamanı gelmeden tekrar denenmez.
    final r2 = await engine.push();
    expect(r2.pushed, 0);
    t = t.add(const Duration(hours: 1));
    final r3 = await engine.push();
    expect(r3.pushed, 1);
    expect(remote.puts, 1);
  });

  test('geri çekilme üstel ve 6 saatle sınırlı', () {
    expect(SyncEngine.backoff(1, 'a').inSeconds, greaterThanOrEqualTo(60));
    expect(SyncEngine.backoff(2, 'a') > SyncEngine.backoff(1, 'a'), isTrue);
    expect(SyncEngine.backoff(30, 'a').inHours, lessThanOrEqualTo(7));
  });

  test('iptal edilen tur yarıda durur', () async {
    for (var i = 0; i < 3; i++) {
      await addGarment('g$i');
    }
    await engine.scanLocalChanges();
    engine.cancel();
    final r = await engine.push();
    expect(r.cancelled, isTrue);
    expect(remote.puts, 0);
  });

  test('üç yollu birleştirme kuralları', () {
    final base = {'name': 'a', 'brand': 'x'};
    expect(threeWayMerge(base, {'name': 'b', 'brand': 'x'}, {'name': 'a', 'brand': 'y'}).merged,
        {'name': 'b', 'brand': 'y'});
    expect(threeWayMerge(base, {'name': 'b', 'brand': 'x'}, {'name': 'c', 'brand': 'x'})
        .conflictFields, ['name']);
    expect(threeWayMerge(null, {'name': 'b'}, {'name': 'c'}).conflictFields, ['name']);
    expect(threeWayMerge(base, {'name': 'a', 'brand': 'x', 'photo_path': '/p'},
        {'name': 'a', 'brand': 'x'}).clean, isTrue);
  });
}
