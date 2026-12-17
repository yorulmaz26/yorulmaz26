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
  // ── V2 (şema 2) ──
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
  'family_members',
  'invitations',
  'polls',
  'votes',
  'subscription_entitlements',
  'ai_usages',
  'sync_queue',
  'sync_conflicts',
  'consent_records',
  'try_on_jobs',
  'ai_chat_messages',
  'weather_cache',
];

/// Kullanıcı dosyası (fotoğraf) yolu tutan tablolar ve sütunlar.
const ownerFileColumns = <String, List<String>>{
  'garment_photos': ['file_path', 'thumb_path'],
  'inspirations': ['photo_path', 'thumb_path'],
  'journal_entries': ['photo_path', 'thumb_path'],
  'try_on_jobs': ['user_photo_path', 'result_path'],
};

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
    final out = <File>[];
    for (final e in ownerFileColumns.entries) {
      final rows = await db
          .customSelect(
              'SELECT ${e.value.join(', ')} FROM ${e.key} WHERE owner_id = ?',
              variables: [Variable.withString(ownerId)])
          .get();
      for (final r in rows) {
        for (final k in e.value) {
          final rel = r.data[k] as String?;
          if (rel == null || rel.isEmpty) continue;
          final f = File(p.isAbsolute(rel) ? rel : p.join(filesDir, rel));
          if (f.existsSync()) out.add(f);
        }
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
    final shared = await _referencedByOthers(ownerId);
    for (final f in files) {
      if (shared.contains(p.normalize(f.absolute.path))) continue;
      try {
        await f.delete();
      } catch (_) {}
    }
    // Sahibin fotoğraf klasörü (ham ve dosya adına uygun hâli). Misafir
    // aktarımından sonra hesaba geçen satırlar hâlâ bu klasördeki dosyaları
    // gösterebilir: başka bir sahibin kaydının işaret ettiği dosya silinmez.
    final keep = shared;
    final sanitized = ownerId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    for (final name in {ownerId, sanitized}) {
      final dir = Directory(p.join(filesDir, 'photos', name));
      if (!dir.existsSync()) continue;
      try {
        for (final e in dir.listSync(recursive: true).whereType<File>()) {
          if (!keep.contains(p.normalize(e.absolute.path))) await e.delete();
        }
        final left = dir.listSync(recursive: true).whereType<File>();
        if (left.isEmpty) await dir.delete(recursive: true);
      } catch (_) {}
    }
  }

  Future<Set<String>> _referencedByOthers(String ownerId) async {
    final out = <String>{};
    for (final e in ownerFileColumns.entries) {
      final rows = await db
          .customSelect(
              'SELECT ${e.value.join(', ')} FROM ${e.key} WHERE owner_id <> ?',
              variables: [Variable.withString(ownerId)])
          .get();
      for (final r in rows) {
        for (final k in e.value) {
          final rel = r.data[k] as String?;
          if (rel == null || rel.isEmpty) continue;
          out.add(p.normalize(
              File(p.isAbsolute(rel) ? rel : p.join(filesDir, rel)).absolute.path));
        }
      }
    }
    return out;
  }

  /// Sahibe ait kayıt var mı (misafir aktarımı sorusu için)?
  Future<bool> hasData(String ownerId) async {
    for (final t in const [
      'garments',
      'outfits',
      'calendar_plans',
      'shopping_items',
      'trips',
      'inspirations',
      'journal_entries',
      'capsules',
      'body_sizes',
      'disposal_records',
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
