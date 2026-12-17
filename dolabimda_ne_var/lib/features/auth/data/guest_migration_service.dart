import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../profile/data/local_data_service.dart';

class MigrationResult {
  const MigrationResult({
    this.movedGarments = 0,
    this.mergedDuplicateGarments = 0,
    this.mergedCategories = 0,
  });
  final int movedGarments;
  final int mergedDuplicateGarments;
  final int mergedCategories;
  bool get nothingToDo =>
      movedGarments == 0 && mergedDuplicateGarments == 0 && mergedCategories == 0;
}

/// Misafir (cihaz) verisini oturum açılan hesaba güvenli şekilde aktarır.
///
/// - Tek transaction: ya hepsi ya hiçbiri.
/// - İdempotent: ikinci çalıştırmada misafir sahipli satır kalmadığından
///   hiçbir şey değişmez.
/// - Aynı fotoğraf (contentHash) hesapta zaten varsa ikinci kıyafet
///   oluşturulmaz; kombin/giyilme/bakım kayıtları hesabın kıyafetine bağlanır.
/// - Aynı adlı özel kategoriler birleştirilir.
/// - Misafirin varsayılan dolabı, hesabın varsayılan dolabına katılır.
/// Fotoğraf dosyaları kopyalanmaz (göreli yollar geçerli kalır).
class GuestMigrationService {
  GuestMigrationService(this.db, this.local);
  final AppDatabase db;
  final LocalDataService local;

  Future<bool> hasGuestData(String guestId) => local.hasData(guestId);

  Future<List<Map<String, Object?>>> _rows(String sql, List<Object> args) async {
    final r = await db
        .customSelect(sql, variables: [for (final a in args) _v(a)])
        .get();
    return r.map((e) => e.data).toList();
  }

  Variable<Object> _v(Object a) =>
      a is int ? Variable.withInt(a) : Variable.withString('$a');

  Future<void> _x(String sql, List<Object?> args) =>
      db.customStatement(sql, args);

  Future<MigrationResult> migrate({required String from, required String to}) async {
    if (from == to) return const MigrationResult();
    var dupes = 0;
    var mergedCats = 0;
    var moved = 0;
    await db.transaction(() async {
      // 1) Dolaplar: misafirin VARSAYILAN dolabı hesabın varsayılanına
      //    katılır; diğer konumlar (ev, depo...) kendi kimlikleriyle taşınır.
      final accWardrobe = await _rows(
          'SELECT id FROM wardrobes WHERE owner_id = ? AND is_default = 1 AND deleted_at IS NULL LIMIT 1',
          [to]);
      final guestDefaults = await _rows(
          'SELECT id FROM wardrobes WHERE owner_id = ? AND is_default = 1',
          [from]);
      if (accWardrobe.isNotEmpty) {
        final accId = accWardrobe.first['id']! as String;
        for (final w in guestDefaults) {
          await _x('UPDATE garments SET wardrobe_id = ? WHERE wardrobe_id = ?',
              [accId, w['id']]);
          await _x('DELETE FROM wardrobes WHERE id = ?', [w['id']]);
        }
      }

      // 2) Özel kategoriler: aynı ad → birleştir.
      final guestCats = await _rows(
          'SELECT id, name FROM categories WHERE owner_id = ? AND name IS NOT NULL',
          [from]);
      for (final c in guestCats) {
        final name = (c['name'] as String).trim().toLowerCase();
        final match = await _rows(
            'SELECT id FROM categories WHERE owner_id = ? AND lower(trim(name)) = ? AND deleted_at IS NULL LIMIT 1',
            [to, name]);
        if (match.isEmpty) continue;
        final target = match.first['id']!;
        final src = c['id']!;
        await _x('UPDATE garments SET category_id = ? WHERE category_id = ?', [target, src]);
        await _x('UPDATE garments SET subcategory_id = ? WHERE subcategory_id = ?', [target, src]);
        await _x('UPDATE shopping_items SET category_id = ? WHERE category_id = ?', [target, src]);
        await _x('UPDATE categories SET parent_id = ? WHERE parent_id = ?', [target, src]);
        await _x('DELETE FROM categories WHERE id = ?', [src]);
        mergedCats++;
      }

      // 3) Aynı fotoğraf → tek kıyafet.
      final guestPhotos = await _rows(
          'SELECT garment_id, content_hash FROM garment_photos WHERE owner_id = ? AND content_hash IS NOT NULL AND deleted_at IS NULL',
          [from]);
      for (final ph in guestPhotos) {
        final match = await _rows(
            'SELECT garment_id FROM garment_photos WHERE owner_id = ? AND content_hash = ? AND deleted_at IS NULL LIMIT 1',
            [to, ph['content_hash']!]);
        if (match.isEmpty) continue;
        final g = ph['garment_id']!;
        final a = match.first['garment_id']!;
        if (g == a) continue;
        await _x('UPDATE outfit_items SET garment_id = ? WHERE garment_id = ?', [a, g]);
        await _x('UPDATE OR IGNORE wear_events SET garment_id = ? WHERE garment_id = ?', [a, g]);
        await _x('DELETE FROM wear_events WHERE garment_id = ?', [g]);
        await _x('UPDATE care_events SET garment_id = ? WHERE garment_id = ?', [a, g]);
        await _x('UPDATE shopping_items SET transferred_garment_id = ? WHERE transferred_garment_id = ?', [a, g]);
        await _x('UPDATE packing_items SET garment_id = ? WHERE garment_id = ?', [a, g]);
        await _x('UPDATE disposal_records SET garment_id = ? WHERE garment_id = ?', [a, g]);
        // Kapsülde aynı parça iki kez olmasın.
        await _x(
            'DELETE FROM capsule_items WHERE garment_id = ? AND capsule_id IN '
            '(SELECT capsule_id FROM capsule_items WHERE garment_id = ?)',
            [g, a]);
        await _x('UPDATE capsule_items SET garment_id = ? WHERE garment_id = ?', [a, g]);
        await _x('DELETE FROM garment_photos WHERE garment_id = ? AND owner_id = ?', [g, from]);
        await _x('DELETE FROM garments WHERE id = ? AND owner_id = ?', [g, from]);
        dupes++;
      }

      // 4) Kullanıcı tercihleri: hesabınki korunur, boş alanlar misafirden dolar.
      final accPrefs = await _rows('SELECT * FROM user_prefs WHERE owner_id = ? LIMIT 1', [to]);
      final guestPrefs = await _rows('SELECT * FROM user_prefs WHERE owner_id = ? LIMIT 1', [from]);
      if (accPrefs.isNotEmpty && guestPrefs.isNotEmpty) {
        final a = accPrefs.first, gp = guestPrefs.first;
        for (final col in const [
          'gender_pref',
          'look_profile',
          'look_density',
          'top_size',
          'bottom_size',
          'shoe_size',
          'size_system',
          'country',
          'home_city',
        ]) {
          if (a[col] == null && gp[col] != null) {
            await _x('UPDATE user_prefs SET $col = ? WHERE id = ?', [gp[col], a['id']]);
          }
        }
        for (final col in const [
          'style_tags',
          'favorite_colors',
          'avoided_colors',
          'favorite_materials',
          'avoided_materials',
        ]) {
          if ((a[col] == null || a[col] == '[]') && gp[col] != null) {
            await _x('UPDATE user_prefs SET $col = ? WHERE id = ?', [gp[col], a['id']]);
          }
        }
        await _x('DELETE FROM user_prefs WHERE owner_id = ?', [from]);
      }

      // 5) Bildirim tercihleri: aynı kanal hesapta varsa misafirinki atılır.
      await _x(
          'DELETE FROM notification_preferences WHERE owner_id = ? AND channel IN '
          '(SELECT channel FROM notification_preferences WHERE owner_id = ?)',
          [from, to]);

      final cnt = await _rows(
          'SELECT COUNT(*) AS c FROM garments WHERE owner_id = ? AND deleted_at IS NULL',
          [from]);
      moved = cnt.first['c']! as int;

      // 6) Kalan tüm sahipli satırlar hesaba geçer.
      for (final t in ownerScopedTables) {
        await _x('UPDATE $t SET owner_id = ? WHERE owner_id = ?', [to, from]);
      }
    });
    return MigrationResult(
      movedGarments: moved,
      mergedDuplicateGarments: dupes,
      mergedCategories: mergedCats,
    );
  }
}

final guestMigrationServiceProvider = Provider<GuestMigrationService>((ref) =>
    GuestMigrationService(
        ref.watch(databaseProvider), ref.watch(localDataServiceProvider)));
