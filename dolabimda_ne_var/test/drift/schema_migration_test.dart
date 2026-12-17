import 'dart:io';

import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Şema sözleşmesi: her yayınlanmış şema sürümü drift_schemas/app/ altında
/// kayıtlıdır (v1: drift_dev JSON dökümü, v2+: SQLite şema SQL'i). Kod şeması
/// en son kayıtla aynı olmalıdır. Şema değiştiğinde schemaVersion artırılır,
/// bir geçiş adımı ve geçiş testi eklenir, ardından yeni kayıt şöyle üretilir:
///
///   UPDATE_SCHEMA=1 flutter test test/drift/schema_migration_test.dart
///
/// (bkz. docs/v2-interfaces-and-migration.md, test/drift/v1_to_v2_migration_test.dart,
/// test/drift/v3_migration_test.dart)
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  int recordedVersions() => Directory('drift_schemas/app')
      .listSync()
      .whereType<File>()
      .where((f) => RegExp(r'(drift_schema_v\d+\.json|schema_v\d+\.sql)$')
          .hasMatch(f.path))
      .length;

  Future<String> liveSchemaSql() async {
    final db = AppDatabase(NativeDatabase.memory());
    try {
      final rows = await db
          .customSelect("SELECT type, name, sql FROM sqlite_master "
              "WHERE sql IS NOT NULL AND name NOT LIKE 'sqlite_%' "
              "ORDER BY type DESC, name")
          .get();
      return '${rows.map((r) => '${r.read<String>('sql')};').join('\n')}\n';
    } finally {
      await db.close();
    }
  }

  test('schemaVersion, kayıtlı şema sürümü sayısıyla eşleşir', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, recordedVersions());
  });

  test('kod şeması, kayıtlı en son şemayla birebir aynı', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = db.schemaVersion;
    await db.close();
    final file = File('drift_schemas/app/schema_v$v.sql');
    final live = await liveSchemaSql();
    if (Platform.environment['UPDATE_SCHEMA'] == '1') {
      file.writeAsStringSync(live);
    }
    expect(file.existsSync(), isTrue,
        reason: 'UPDATE_SCHEMA=1 ile schema_v$v.sql üretin');
    expect(live, file.readAsStringSync(),
        reason: 'Şema değişti: schemaVersion artırın, geçiş ve test ekleyin');
  });

  test('V1 temel ve V2 tabloları ile indeksler oluşur', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type IN ('table','index')")
        .get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    for (final t in [
      'user_prefs', 'wardrobes', 'categories', 'garments', 'garment_photos',
      'outfits', 'outfit_items', 'calendar_plans', 'wear_events',
      'shopping_items', 'care_events', 'notification_preferences',
      // V2
      'suggestion_feedbacks', 'trips', 'packing_items', 'inspirations',
      'journal_entries', 'body_sizes', 'challenges', 'disposal_records',
      'capsules', 'capsule_items', 'family_members', 'invitations', 'polls',
      'votes', 'subscription_entitlements', 'ai_usages', 'sync_queue',
      'sync_conflicts', 'consent_records', 'try_on_jobs', 'ai_chat_messages',
      'weather_cache',
    ]) {
      expect(names, contains(t));
    }
    expect(names, containsAll(['idx_garments_owner', 'idx_plans_owner_date',
        'uq_vote_once', 'idx_sync_status',
        // V3
        'idx_garments_owner_created', 'idx_wear_owner_garment',
        'idx_outfits_owner_updated', 'idx_sync_entity', 'idx_garments_sync',
        'idx_wear_sync', 'idx_outfit_items_sync', 'idx_plans_sync']));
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
