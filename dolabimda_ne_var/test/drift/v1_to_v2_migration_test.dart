import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// V1 (şema 1) → V2 (şema 2) geçişi: yayınlanmış V1 şemasıyla oluşturulmuş
/// gerçek bir veritabanı dosyası, V1 verisiyle doldurulup yeni kodla açılır.
///
/// Doğrulananlar:
/// - V1 kayıtları (kıyafet, fotoğraf yolu, kombin, plan, giyilme, tercih)
///   değişmeden kalır;
/// - yeni sütunlar varsayılan değerlerini alır;
/// - geçirilmiş şema, sıfırdan oluşturulan güncel şemayla birebir aynıdır;
/// - geçiş ikinci açılışta tekrar çalışmaz (idempotent).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('dnv_mig_'));
  tearDown(() => dir.deleteSync(recursive: true));

  List<String> v1Sql() {
    final dump = jsonDecode(
            File('drift_schemas/app/drift_schema_v1.json').readAsStringSync())
        as Map<String, dynamic>;
    return [
      for (final e in dump['fixed_sql'] as List)
        for (final s in (e['sql'] as List))
          if (s['dialect'] == 'sqlite') s['sql'] as String,
    ];
  }

  /// Yayınlanmış V1 şemasıyla dosya oluşturur ve örnek V1 verisi yazar.
  File createV1(String name) {
    final f = File('${dir.path}/$name.sqlite');
    final db = sql.sqlite3.open(f.path);
    for (final s in v1Sql()) {
      db.execute(s);
    }
    const now = '2026-03-01T10:00:00.000Z';
    db
      ..execute(
          "INSERT INTO user_prefs (id, owner_id, created_at, updated_at, favorite_colors, top_size) "
          "VALUES ('p1','uid-A','$now','$now','[\"navy\"]','M')")
      ..execute(
          "INSERT INTO wardrobes (id, owner_id, created_at, updated_at, name) "
          "VALUES ('w1','uid-A','$now','$now','Ana dolabım')")
      ..execute(
          "INSERT INTO garments (id, owner_id, created_at, updated_at, wardrobe_id, category_id, name, colors, price_minor, currency, status, favorite) "
          "VALUES ('g1','uid-A','$now','$now','w1','cat.tops','Beyaz gömlek','[\"#F5F5F2\"]',79990,'TRY','dirty',1)")
      ..execute(
          "INSERT INTO garment_photos (id, owner_id, created_at, updated_at, garment_id, file_path, thumb_path, width, height, bytes, content_hash) "
          "VALUES ('ph1','uid-A','$now','$now','g1','photos/uid-A/x.jpg','photos/uid-A/x_t.jpg',1536,2048,300000,'abc')")
      ..execute(
          "INSERT INTO outfits (id, owner_id, created_at, updated_at, name) "
          "VALUES ('o1','uid-A','$now','$now','Ofis')")
      ..execute(
          "INSERT INTO outfit_items (id, owner_id, created_at, updated_at, outfit_id, garment_id, slot) "
          "VALUES ('oi1','uid-A','$now','$now','o1','g1','top')")
      ..execute(
          "INSERT INTO calendar_plans (id, owner_id, created_at, updated_at, outfit_id, local_date, status) "
          "VALUES ('c1','uid-A','$now','$now','o1','2026-03-02','worn')")
      ..execute(
          "INSERT INTO wear_events (id, owner_id, created_at, updated_at, garment_id, outfit_id, plan_id, local_date, worn_at_utc, dedupe_key) "
          "VALUES ('we1','uid-A','$now','$now','g1','o1','c1','2026-03-02','$now','c1:g1')")
      ..execute('PRAGMA user_version = 1');
    db.close();
    return f;
  }

  Map<String, List<String>> schemaOf(String path) {
    final db = sql.sqlite3.open(path);
    try {
      final tables = db
          .select("SELECT name FROM sqlite_master WHERE type='table' "
              "AND name NOT LIKE 'sqlite_%' ORDER BY name")
          .map((r) => r['name'] as String);
      return {
        for (final t in tables)
          t: [
            for (final c in db.select('PRAGMA table_info("$t")'))
              '${c['name']}|${c['type']}|${c['notnull']}|${c['dflt_value']}|${c['pk']}'
          ]..sort(),
        '_indexes': db
            .select("SELECT name FROM sqlite_master WHERE type='index' "
                "AND name NOT LIKE 'sqlite_%' ORDER BY name")
            .map((r) => r['name'] as String)
            .toList(),
      };
    } finally {
      db.close();
    }
  }

  test('V1 verisi korunur, yeni alanlar varsayılanla gelir', () async {
    final f = createV1('upgrade');
    final db = AppDatabase(NativeDatabase(f));
    expect(db.schemaVersion, greaterThanOrEqualTo(2));

    final g = await (db.select(db.garments)..where((t) => t.id.equals('g1')))
        .getSingle();
    expect(g.name, 'Beyaz gömlek');
    expect(g.priceMinor, 79990);
    expect(g.currency, 'TRY');
    expect(g.status, 'dirty');
    expect(g.favorite, isTrue);
    expect(g.careSymbols, '[]');
    expect(g.material, isNull);

    final ph = await db.select(db.garmentPhotos).getSingle();
    expect(ph.filePath, 'photos/uid-A/x.jpg');
    expect(ph.contentHash, 'abc');

    final p = await db.select(db.userPrefs).getSingle();
    expect(p.favoriteColors, '["navy"]');
    expect(p.topSize, 'M');
    expect(p.temperatureUnit, 'c');
    expect(p.learningEnabled, isTrue);
    expect(p.ruleStrictness, 'strict');

    final w = await db.select(db.wardrobes).getSingle();
    expect(w.kind, 'closet');

    expect((await db.select(db.outfitItems).get()).single.garmentId, 'g1');
    final plan = await db.select(db.calendarPlans).getSingle();
    expect(plan.status, 'worn');
    expect(plan.weatherSnapshot, isNull);
    expect((await db.select(db.wearEvents).get()).single.dedupeKey, 'c1:g1');

    // Yeni tablolar kullanılabilir.
    expect(await db.select(db.trips).get(), isEmpty);
    expect(await db.select(db.syncQueue).get(), isEmpty);
    await db.close();
  });

  test('geçirilmiş şema = sıfırdan güncel şema', () async {
    final upgraded = createV1('a');
    final db1 = AppDatabase(NativeDatabase(upgraded));
    await db1.customSelect('SELECT 1').get(); // açılışı tetikle
    await db1.close();

    final fresh = File('${dir.path}/fresh.sqlite');
    final db2 = AppDatabase(NativeDatabase(fresh));
    await db2.customSelect('SELECT 1').get();
    await db2.close();

    expect(schemaOf(upgraded.path), schemaOf(fresh.path));
  });

  test('ikinci açılışta geçiş tekrar çalışmaz, oy tekilliği korunur', () async {
    final f = createV1('twice');
    var db = AppDatabase(NativeDatabase(f));
    await db.customSelect('SELECT 1').get();
    await db.close();
    db = AppDatabase(NativeDatabase(f));
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, db.schemaVersion);
    expect((await db.select(db.garments).get()).length, 1);

    final now = DateTime.utc(2026, 3, 1);
    Future<void> vote(String id) => db.into(db.votes).insert(VotesCompanion.insert(
          id: id,
          ownerId: 'uid-A',
          createdAt: now,
          updatedAt: now,
          pollId: 'poll1',
          optionId: 'opt1',
          voterKey: 'voter1',
        ));
    await vote('v1');
    await expectLater(vote('v2'), throwsA(anything));
    await db.close();
  });
}
