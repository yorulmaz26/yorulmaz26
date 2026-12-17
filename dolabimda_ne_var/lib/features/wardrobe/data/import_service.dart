import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import 'wardrobe_repository.dart';

/// Uygulamanın kendi dışa aktarım dosyasından (format
/// `dolabimda-ne-var.export`) içe aktarma. Üçüncü taraf siteler/uygulamalar
/// okunmaz. Kayıtlar etkin sahibe yazılır; aynı kimlikli kayıt zaten varsa
/// atlanır (tekrar içe aktarmak çift kayıt üretmez).
///
/// Fotoğraf dosyaları dışa aktarım JSON'una dahil değildir: göreli yoldaki
/// dosya bu cihazda yoksa fotoğraf kaydı atlanır ve kıyafet "görselsiz"
/// olarak eklenir. Hatırlatmalar yeniden kurulmaz; rızalar, abonelik ve
/// sunucu durumları içe aktarılmaz.
class ImportService {
  ImportService(this.db, this.ownerId, this.filesDir, this.base);

  final AppDatabase db;
  final String ownerId;
  final String filesDir;
  final WardrobeRepository base;

  static const exportFormat = 'dolabimda-ne-var.export';

  /// İçe aktarılan tablolar (bağımlılık sırasıyla).
  static const tables = [
    'user_prefs',
    'wardrobes',
    'categories',
    'garments',
    'garment_photos',
    'outfits',
    'outfit_items',
    'calendar_plans',
    'wear_events',
    'shopping_items',
    'care_events',
    'suggestion_feedbacks',
    'trips',
    'packing_items',
    'inspirations',
    'journal_entries',
    'body_sizes',
    'challenges',
    'disposal_records',
    'capsules',
    'capsule_items',
  ];

  /// Dosyayı doğrular ve ne ekleneceğini gösterir (kullanıcı verisi yazmaz).
  Future<ImportPlan> preview(String text) async {
    final parsed = _parse(text);
    if (parsed.error != null) return ImportPlan.invalid(parsed.error!);
    // Yerleşik kategoriler ve varsayılan dolap (idempotent) — önizleme ile
    // içe aktarma aynı sonucu versin.
    await base.ensureSeed();
    return _plan(parsed.tables!, parsed.schemaVersion!, write: false);
  }

  /// İçe aktarır (tek transaction). Sonuç önizlemeyle aynı yapıdadır.
  Future<ImportPlan> apply(String text) async {
    final parsed = _parse(text);
    if (parsed.error != null) return ImportPlan.invalid(parsed.error!);
    await base.ensureSeed();
    return db.transaction(
        () => _plan(parsed.tables!, parsed.schemaVersion!, write: true));
  }

  _Parsed _parse(String text) {
    Object? data;
    try {
      data = jsonDecode(text);
    } catch (_) {
      return const _Parsed.error('import.error.not_json');
    }
    if (data is! Map || data['format'] != exportFormat) {
      return const _Parsed.error('import.error.format');
    }
    final sv = data['schemaVersion'];
    if (sv is! int || sv < 1) return const _Parsed.error('import.error.format');
    if (sv > db.schemaVersion) return const _Parsed.error('import.error.newer');
    final t = data['tables'];
    if (t is! Map) return const _Parsed.error('import.error.format');
    final tables = <String, List<Map<String, Object?>>>{};
    for (final name in ImportService.tables) {
      final rows = t[name];
      if (rows is! List) continue;
      tables[name] = [
        for (final r in rows)
          if (r is Map && r['id'] is String) r.cast<String, Object?>(),
      ];
    }
    return _Parsed(tables, sv);
  }

  Future<Set<String>> _columns(String table) async {
    final r = await db.customSelect('PRAGMA table_info($table)').get();
    return {for (final x in r) x.data['name']! as String};
  }

  Future<bool> _exists(String table, String id) async {
    final r = await db.customSelect('SELECT 1 FROM $table WHERE id = ? LIMIT 1',
        variables: [Variable.withString(id)]).get();
    return r.isNotEmpty;
  }

  bool _fileExists(Object? rel) {
    if (rel is! String || rel.isEmpty) return false;
    return File(p.isAbsolute(rel) ? rel : p.join(filesDir, rel)).existsSync();
  }

  Future<ImportPlan> _plan(
    Map<String, List<Map<String, Object?>>> data,
    int schemaVersion, {
    required bool write,
  }) async {
    final added = <String, int>{};
    final skipped = <String, int>{};
    var missingPhotos = 0;
    final idMap = <String, String>{}; // birleştirilen kimlikler
    final noPhotoGarments = <String>{};
    final photoGarments = <String>{};

    // Sahibin mevcut varsayılan dolabı ve özel kategori adları.
    final defRow = await db.customSelect(
        'SELECT id FROM wardrobes WHERE owner_id = ? AND is_default = 1 AND deleted_at IS NULL LIMIT 1',
        variables: [Variable.withString(ownerId)]).get();
    final defaultWardrobe =
        defRow.isEmpty ? null : defRow.first.data['id'] as String;
    final catRows = await db.customSelect(
        'SELECT id, name FROM categories WHERE owner_id = ? AND name IS NOT NULL AND deleted_at IS NULL',
        variables: [Variable.withString(ownerId)]).get();
    final catByName = {
      for (final r in catRows)
        (r.data['name'] as String).trim().toLowerCase(): r.data['id'] as String,
    };
    final hasPrefs = (await db.customSelect(
            'SELECT 1 FROM user_prefs WHERE owner_id = ? LIMIT 1',
            variables: [Variable.withString(ownerId)]).get())
        .isNotEmpty;

    // Fotoğrafı bu cihazda bulunan kıyafetler.
    for (final ph in data['garment_photos'] ?? const <Map<String, Object?>>[]) {
      if (ph['deleted_at'] == null && _fileExists(ph['file_path'])) {
        photoGarments.add('${ph['garment_id']}');
      }
    }

    String? mapId(Object? v) => v is String ? (idMap[v] ?? v) : null;

    for (final table in tables) {
      final rows = data[table];
      if (rows == null || rows.isEmpty) continue;
      final cols = await _columns(table);
      for (final src in rows) {
        final row = Map<String, Object?>.from(src);
        final id = row['id']! as String;
        void skip() => skipped[table] = (skipped[table] ?? 0) + 1;

        // Tabloya özel kurallar.
        switch (table) {
          case 'user_prefs':
            if (hasPrefs) {
              skip();
              continue;
            }
          case 'wardrobes':
            if (row['is_default'] == 1 && defaultWardrobe != null) {
              if (id != defaultWardrobe) idMap[id] = defaultWardrobe;
              skip();
              continue;
            }
          case 'categories':
            final n = row['name'];
            if (n is String) {
              final m = catByName[n.trim().toLowerCase()];
              if (m != null) {
                if (m != id) idMap[id] = m;
                skip();
                continue;
              }
            }
            row['parent_id'] = mapId(row['parent_id']);
          case 'garments':
            row['wardrobe_id'] = mapId(row['wardrobe_id']) ?? defaultWardrobe;
            row['category_id'] = mapId(row['category_id']);
            row['subcategory_id'] = mapId(row['subcategory_id']);
            if (row['no_photo'] != 1 && !photoGarments.contains(id)) {
              row['no_photo'] = 1;
              noPhotoGarments.add(id);
            }
          case 'garment_photos':
            if (!_fileExists(row['file_path'])) {
              missingPhotos++;
              skip();
              continue;
            }
          case 'shopping_items':
            row['category_id'] = mapId(row['category_id']);
          case 'calendar_plans':
            // Hatırlatmalar bu cihazda yeniden kurulmaz.
            row['notification_id'] = null;
            row['remind_at_utc'] = null;
          case 'inspirations' || 'journal_entries':
            for (final k in ['photo_path', 'thumb_path']) {
              if (row[k] != null && !_fileExists(row[k])) {
                row[k] = null;
                if (k == 'photo_path') missingPhotos++;
              }
            }
        }

        if (await _exists(table, id)) {
          skip();
          continue;
        }
        if (table == 'wear_events') {
          final dk = row['dedupe_key'];
          if (dk is String &&
              (await db.customSelect(
                      'SELECT 1 FROM wear_events WHERE dedupe_key = ? LIMIT 1',
                      variables: [Variable.withString(dk)]).get())
                  .isNotEmpty) {
            skip();
            continue;
          }
        }
        row['owner_id'] = ownerId;
        final keys = [
          for (final k in row.keys)
            if (cols.contains(k)) k,
        ];
        if (write) {
          await db.customStatement(
            'INSERT OR IGNORE INTO $table (${keys.join(', ')}) '
            'VALUES (${List.filled(keys.length, '?').join(', ')})',
            [for (final k in keys) _sqlValue(row[k])],
          );
        }
        added[table] = (added[table] ?? 0) + 1;
      }
    }
    return ImportPlan(
      added: added,
      skipped: skipped,
      missingPhotos: missingPhotos,
      noPhotoGarments: noPhotoGarments.length,
      schemaVersion: schemaVersion,
    );
  }

  static Object? _sqlValue(Object? v) => switch (v) {
        bool b => b ? 1 : 0,
        Map() || List() => jsonEncode(v),
        _ => v,
      };
}

class _Parsed {
  const _Parsed(this.tables, this.schemaVersion) : error = null;
  const _Parsed.error(this.error)
      : tables = null,
        schemaVersion = null;
  final Map<String, List<Map<String, Object?>>>? tables;
  final int? schemaVersion;
  final String? error;
}

/// İçe aktarma önizlemesi / sonucu.
class ImportPlan {
  const ImportPlan({
    required this.added,
    required this.skipped,
    required this.missingPhotos,
    required this.noPhotoGarments,
    required this.schemaVersion,
  }) : errorKey = null;

  const ImportPlan.invalid(this.errorKey)
      : added = const {},
        skipped = const {},
        missingPhotos = 0,
        noPhotoGarments = 0,
        schemaVersion = 0;

  /// Tablo → eklenecek/eklenen satır.
  final Map<String, int> added;

  /// Tablo → zaten var olduğu için atlanan satır.
  final Map<String, int> skipped;
  final int missingPhotos;
  final int noPhotoGarments;
  final int schemaVersion;
  final String? errorKey;

  bool get valid => errorKey == null;
  int get totalAdded => added.values.fold(0, (a, b) => a + b);
  int get totalSkipped => skipped.values.fold(0, (a, b) => a + b);
}

final importServiceProvider = Provider<ImportService>((ref) => ImportService(
      ref.watch(databaseProvider),
      ref.watch(ownerIdProvider),
      ref.watch(appFilesDirProvider),
      ref.watch(wardrobeRepositoryProvider),
    ));
