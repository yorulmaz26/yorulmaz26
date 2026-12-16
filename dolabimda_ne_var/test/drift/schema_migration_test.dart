import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Şema sözleşmesi: kod şeması, drift_schemas/ altındaki kayıtlı dökümle aynı
/// olmalı. Şema değiştiğinde schemaVersion artırılır, `dart run drift_dev
/// make-migrations` ile yeni döküm ve adım adım migration testleri üretilir
/// (bkz. docs/v2-interfaces-and-migration.md).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Map<String, dynamic> latestDump() {
    final files = Directory('drift_schemas/app')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    return jsonDecode(files.last.readAsStringSync()) as Map<String, dynamic>;
  }

  int dumpVersionCount() => Directory('drift_schemas/app')
      .listSync()
      .where((f) => f.path.endsWith('.json'))
      .length;

  test('schemaVersion, kayıtlı şema dökümü sayısıyla eşleşir', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, dumpVersionCount());
  });

  test('V1 temel tabloları ve indeksler oluşur', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = await db
        .customSelect("SELECT name, type FROM sqlite_master WHERE type IN ('table','index')")
        .get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    for (final t in [
      'user_prefs', 'wardrobes', 'categories', 'garments', 'garment_photos',
      'outfits', 'outfit_items', 'calendar_plans', 'wear_events',
      'shopping_items', 'care_events', 'notification_preferences',
    ]) {
      expect(names, contains(t));
    }
    expect(names, contains('idx_garments_owner'));
    expect(names, contains('idx_plans_owner_date'));

    final dumped = (latestDump()['entities'] as List)
        .where((e) => e['type'] == 'table')
        .map((e) => e['data']['name'] as String)
        .toSet();
    final codeTables = db.allTables.map((t) => t.actualTableName).toSet();
    expect(codeTables, dumped,
        reason: 'Şema değişti: schemaVersion artırın ve make-migrations çalıştırın');
  });

  test('giyilme kaydı dedupeKey benzersizdir (idempotency)', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.utc(2026, 1, 1);
    WearEventsCompanion ev(String id) => WearEventsCompanion.insert(
          id: id,
          ownerId: 'o',
          createdAt: now,
          updatedAt: now,
          garmentId: 'g',
          localDate: '2026-01-01',
          wornAtUtc: now,
          dedupeKey: 'plan:p:g',
        );
    await db.into(db.wearEvents).insert(ev('a'));
    await db.into(db.wearEvents).insert(ev('b'), mode: InsertMode.insertOrIgnore);
    expect(await db.select(db.wearEvents).get(), hasLength(1));
  });

  test('dosya veritabanı kapatılıp açılınca veri korunur (çevrimdışı yeniden açma)', () async {
    final dir = Directory.systemTemp.createTempSync('dnv_db_');
    final file = File('${dir.path}/t.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    final now = DateTime.utc(2026, 1, 1);
    await db.into(db.wardrobes).insert(WardrobesCompanion.insert(
        id: 'w1', ownerId: 'o', createdAt: now, updatedAt: now, name: 'default'));
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.wardrobes).get()).single.id, 'w1');
  });
}
