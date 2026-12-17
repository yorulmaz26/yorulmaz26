import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// V3 (şema 3) doğrudan yükseltmeleri: yayınlanmış V1 (şema 1) ve V2
/// (şema 2) şemalarıyla oluşturulmuş gerçek dosyalar, kullanıcı verisiyle
/// doldurulup güncel kodla açılır.
///
/// Doğrulananlar: kullanıcı verisi (kıyafet, fotoğraf yolu, kombin, plan,
/// giyilme, dil bağımsız tercihler) değişmez; V3 indeksleri oluşur; geçirilmiş
/// şema sıfırdan oluşturulan şemayla aynıdır; geçiş ikinci açılışta tekrar
/// çalışmaz.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const v3Indexes = [
    'idx_garments_owner_created',
    'idx_wear_owner_garment',
    'idx_outfits_owner_updated',
    'idx_sync_entity',
    'idx_garments_sync',
    'idx_wear_sync',
    'idx_outfit_items_sync',
    'idx_plans_sync',
  ];
  const now = '2026-03-01T10:00:00.000Z';

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('dnv_v3_'));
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

  List<String> v2Sql() => File('drift_schemas/app/schema_v2.sql')
      .readAsStringSync()
      .split(';\n')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  /// Her iki şemada da bulunan V1 temel verisi.
  void insertCore(sql.Database db) {
    db
      ..execute(
          "INSERT INTO wardrobes (id, owner_id, created_at, updated_at, name) "
          "VALUES ('w1','uid-A','$now','$now','Ana dolabım')")
      ..execute(
          "INSERT INTO garments (id, owner_id, created_at, updated_at, wardrobe_id, category_id, name, colors, price_minor, currency, status, favorite) "
          "VALUES ('g1','uid-A','$now','$now','w1','cat.tops','Şık İpek gömlek','[\"#F5F5F2\"]',79990,'EUR','dirty',1)")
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
          "VALUES ('we1','uid-A','$now','$now','g1','o1','c1','2026-03-02','$now','c1:g1')");
  }

  File createV1() {
    final f = File('${dir.path}/v1.sqlite');
    final db = sql.sqlite3.open(f.path);
    for (final s in v1Sql()) {
      db.execute(s);
    }
    insertCore(db);
    db
      ..execute(
          "INSERT INTO user_prefs (id, owner_id, created_at, updated_at, favorite_colors, top_size, currency) "
          "VALUES ('p1','uid-A','$now','$now','[\"navy\"]','M','EUR')")
      ..execute('PRAGMA user_version = 1');
    db.close();
    return f;
  }

  File createV2() {
    final f = File('${dir.path}/v2.sqlite');
    final db = sql.sqlite3.open(f.path);
    for (final s in v2Sql()) {
      db.execute(s);
    }
    insertCore(db);
    db
      ..execute(
          "INSERT INTO user_prefs (id, owner_id, created_at, updated_at, favorite_colors, top_size, currency, "
          "size_system, length_unit, weight_unit, temperature_unit, country, learning_enabled) "
          "VALUES ('p1','uid-A','$now','$now','[\"navy\"]','M','EUR','EU','in','lb','f','DE',0)")
      ..execute("UPDATE garments SET material='silk', care_symbols='[\"wash30\"]' WHERE id='g1'")
      ..execute(
          "INSERT INTO trips (id, owner_id, created_at, updated_at, name, start_date, end_date, kind) "
          "VALUES ('t1','uid-A','$now','$now','Roma','2026-04-01','2026-04-05','city')")
      ..execute(
          "INSERT INTO sync_queue (id, owner_id, created_at, updated_at, entity_table, entity_id, op, op_id, status) "
          "VALUES ('q1','uid-A','$now','$now','garments','g1','upsert','q1','pending')")
      ..execute('PRAGMA user_version = 2');
    db.close();
    return f;
  }

  Map<String, Object?> schemaOf(String path) {
    final db = sql.sqlite3.open(path);
    try {
      return {
        for (final r in db.select(
            "SELECT type, name, sql FROM sqlite_master WHERE sql IS NOT NULL "
            "AND name NOT LIKE 'sqlite_%' ORDER BY type, name"))
          '${r['type']}:${r['name']}': r['sql'],
      };
    } finally {
      db.close();
    }
  }

  Future<String> freshSchemaPath() async {
    final f = File('${dir.path}/fresh.sqlite');
    final db = AppDatabase(NativeDatabase(f));
    await db.customSelect('SELECT 1').get();
    await db.close();
    return f.path;
  }

  Future<void> expectCoreData(AppDatabase db) async {
    final g = await (db.select(db.garments)..where((t) => t.id.equals('g1')))
        .getSingle();
    expect(g.name, 'Şık İpek gömlek');
    expect(g.priceMinor, 79990);
    expect(g.currency, 'EUR');
    expect(g.status, 'dirty');
    expect(g.favorite, isTrue);
    final ph = await db.select(db.garmentPhotos).getSingle();
    expect(ph.filePath, 'photos/uid-A/x.jpg');
    expect(ph.thumbPath, 'photos/uid-A/x_t.jpg');
    expect((await db.select(db.outfitItems).get()).single.garmentId, 'g1');
    expect((await db.select(db.calendarPlans).getSingle()).status, 'worn');
    expect((await db.select(db.wearEvents).get()).single.dedupeKey, 'c1:g1');
  }

  Future<void> expectV3Indexes(AppDatabase db) async {
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type='index'")
        .get();
    expect(rows.map((r) => r.read<String>('name')), containsAll(v3Indexes));
  }

  test('V1 → V3 doğrudan: veri korunur, V3 indeksleri oluşur', () async {
    final f = createV1();
    final db = AppDatabase(NativeDatabase(f));
    expect(db.schemaVersion, 3);
    await expectCoreData(db);
    final p = await db.select(db.userPrefs).getSingle();
    expect(p.favoriteColors, '["navy"]');
    expect(p.topSize, 'M');
    expect(p.currency, 'EUR');
    expect(p.temperatureUnit, 'c'); // V2 varsayılanı
    await expectV3Indexes(db);
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, 3);
    await db.close();
    expect(schemaOf(f.path), schemaOf(await freshSchemaPath()));
  });

  test('V2 → V3 doğrudan: V2 verisi ve tercihleri korunur', () async {
    final f = createV2();
    var db = AppDatabase(NativeDatabase(f));
    await expectCoreData(db);
    final g = await db.select(db.garments).getSingle();
    expect(g.material, 'silk');
    expect(g.careSymbols, '["wash30"]');
    final p = await db.select(db.userPrefs).getSingle();
    // Dil bağımsız bölgesel tercihler (dil değişince değişmez).
    expect(p.currency, 'EUR');
    expect(p.sizeSystem, 'EU');
    expect(p.lengthUnit, 'in');
    expect(p.weightUnit, 'lb');
    expect(p.temperatureUnit, 'f');
    expect(p.country, 'DE');
    expect(p.learningEnabled, isFalse);
    expect((await db.select(db.trips).getSingle()).name, 'Roma');
    expect((await db.select(db.syncQueue).getSingle()).status, 'pending');
    await expectV3Indexes(db);
    await db.close();

    // İkinci açılış: geçiş tekrar çalışmaz, veri tek kopya.
    db = AppDatabase(NativeDatabase(f));
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, 3);
    expect(await db.select(db.garments).get(), hasLength(1));
    await db.close();
    expect(schemaOf(f.path), schemaOf(await freshSchemaPath()));
  });

  test('geri alma: V3 → V2 uygulaması → tekrar V3, veri kaybı yok', () async {
    final f = createV2();
    var db = AppDatabase(NativeDatabase(f));
    await expectCoreData(db);
    await db.close();
    // V2 uygulaması V3 dosyasını açtığında yalnızca user_version 2 olur
    // (V2'nin geçişinde from>=2 için adım yok); V3 indeksleri kalır ve V2
    // sorgularını etkilemez. Bu sırada V2 yeni kayıt yazar.
    final raw = sql.sqlite3.open(f.path);
    raw.execute('PRAGMA user_version = 2');
    raw.execute(
        "INSERT INTO wardrobes (id, owner_id, created_at, updated_at, name) "
        "VALUES ('w2','uid-A','$now','$now','Yazlık')");
    raw.close();
    // Tekrar V3: indeks adımı IF NOT EXISTS ile güvenle yeniden çalışır.
    db = AppDatabase(NativeDatabase(f));
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, 3);
    expect(await db.select(db.wardrobes).get(), hasLength(2));
    await expectCoreData(db);
    await expectV3Indexes(db);
    await db.close();
    expect(schemaOf(f.path), schemaOf(await freshSchemaPath()));
  });

  test('V3 indeksleri sıcak sorgularda kullanılır (sorgu planı)', () async {
    final db = AppDatabase(NativeDatabase(File('${dir.path}/plan.sqlite')));
    addTearDown(db.close);
    Future<String> plan(String q) async => (await db
            .customSelect('EXPLAIN QUERY PLAN $q')
            .get())
        .map((r) => r.read<String>('detail'))
        .join(' | ');
    expect(
        await plan("SELECT * FROM sync_queue WHERE entity_table='garments' "
            "AND entity_id='g1' AND status IN ('pending','failed')"),
        contains('idx_sync_entity'));
    expect(
        await plan("SELECT garment_id, COUNT(id) FROM wear_events "
            "WHERE owner_id='o' AND deleted_at IS NULL GROUP BY garment_id"),
        contains('idx_wear_owner_garment'));
    expect(
        await plan("SELECT * FROM garments WHERE owner_id='o' "
            "AND updated_at > '2026-01-01'"),
        contains('idx_garments_sync'));
  });
}
