import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/app_providers.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/persistence/database.dart';

/// Sahiplik kimliği (owner_id) taşıyan tüm yerel tablolar.
const ownerScopedTables = [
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
  'notification_preferences',
  'inbox_notifications',
  'import_queue_items',
];

/// Yerel verinin dışa aktarımı ve silinmesi (yalnızca aktif sahip için).
class LocalDataService {
  LocalDataService(this.db, this.filesDir, this.notifications, this.now);
  final AppDatabase db;
  final String filesDir;
  final LocalNotifications notifications;
  final DateTime Function() now;

  /// Tüm sahip verisini JSON'a çevirir. Fotoğrafların göreli yolları listelenir.
  Future<Map<String, Object?>> exportData(String ownerId) async {
    final tables = <String, Object?>{};
    for (final t in ownerScopedTables) {
      final rows = await db
          .customSelect('SELECT * FROM $t WHERE owner_id = ?',
              variables: [Variable.withString(ownerId)])
          .get();
      tables[t] = rows.map((r) => r.data).toList();
    }
    return {
      'format': 'dolabimda-ne-var.export',
      'formatVersion': 1,
      'schemaVersion': db.schemaVersion,
      'exportedAtUtc': now().toUtc().toIso8601String(),
      'ownerId': ownerId,
      'tables': tables,
    };
  }

  /// Dışa aktarım dosyasını uygulama dizininde oluşturur ve yolunu döndürür.
  Future<File> writeExportFile(String ownerId) async {
    final data = await exportData(ownerId);
    final dir = Directory(p.join(filesDir, 'exports'));
    await dir.create(recursive: true);
    final stamp = now().toUtc().toIso8601String().replaceAll(':', '-').split('.').first;
    final file = File(p.join(dir.path, 'dolabimda-ne-var-$stamp.json'));
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return file;
  }

  /// Sahibin fotoğraf dosyalarının mutlak yolları (var olanlar).
  Future<List<File>> photoFiles(String ownerId) async {
    final rows = await db
        .customSelect(
            'SELECT file_path, thumb_path FROM garment_photos WHERE owner_id = ?',
            variables: [Variable.withString(ownerId)])
        .get();
    final out = <File>[];
    for (final r in rows) {
      for (final k in ['file_path', 'thumb_path']) {
        final rel = r.data[k] as String?;
        if (rel == null || rel.isEmpty) continue;
        final f = File(p.isAbsolute(rel) ? rel : p.join(filesDir, rel));
        if (f.existsSync()) out.add(f);
      }
    }
    return out;
  }

  /// Sahibin tüm yerel verisini siler: satırlar, fotoğraf dosyaları ve
  /// kurulmuş plan hatırlatmaları. Diğer sahiplerin verisine dokunmaz.
  Future<void> deleteLocalData(String ownerId) async {
    final files = await photoFiles(ownerId);
    final reminders = await db
        .customSelect(
            'SELECT notification_id FROM calendar_plans WHERE owner_id = ? AND notification_id IS NOT NULL',
            variables: [Variable.withString(ownerId)])
        .get();
    await db.transaction(() async {
      for (final t in ownerScopedTables) {
        await db.customStatement('DELETE FROM $t WHERE owner_id = ?', [ownerId]);
      }
    });
    for (final r in reminders) {
      final id = r.data['notification_id'];
      if (id is int) {
        try {
          await notifications.cancel(id);
        } catch (_) {}
      }
    }
    for (final f in files) {
      try {
        await f.delete();
      } catch (_) {}
    }
    final ownerDir = Directory(p.join(filesDir, 'photos', ownerId));
    if (ownerDir.existsSync()) {
      try {
        await ownerDir.delete(recursive: true);
      } catch (_) {}
    }
  }

  /// Sahibe ait kayıt var mı (misafir aktarımı sorusu için)?
  Future<bool> hasData(String ownerId) async {
    for (final t in const [
      'garments',
      'outfits',
      'calendar_plans',
      'shopping_items',
    ]) {
      final r = await db
          .customSelect('SELECT COUNT(*) AS c FROM $t WHERE owner_id = ? AND deleted_at IS NULL',
              variables: [Variable.withString(ownerId)])
          .getSingle();
      if ((r.data['c'] as int) > 0) return true;
    }
    return false;
  }
}

final localDataServiceProvider = Provider<LocalDataService>((ref) =>
    LocalDataService(
      ref.watch(databaseProvider),
      ref.watch(appFilesDirProvider),
      ref.watch(localNotificationsProvider),
      ref.watch(clockProvider),
    ));
