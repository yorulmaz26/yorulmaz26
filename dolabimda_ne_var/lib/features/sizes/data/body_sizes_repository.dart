import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../profile/data/user_prefs_repository.dart' show sizeSystems;
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';

/// İsteğe bağlı vücut ölçüleri.
const measurementKeys = [
  'height',
  'chest',
  'waist',
  'hips',
  'inseam',
  'shoulder',
  'foot',
];

/// Marka bedeni sistemleri: profildeki sistemler + harf bedenleri (S/M/L).
const brandSizeSystems = [...sizeSystems, 'INT'];

enum SizeFit {
  small,
  good,
  large;

  static SizeFit? parse(String? s) =>
      s == null ? null : SizeFit.values.asNameMap()[s];
  String get labelKey => 'sizes.fit.$name';
}

class MeasurementEntry {
  const MeasurementEntry(this.id, this.key, this.value, this.unit, this.at);
  final String id;
  final String key;
  final double value;
  final String unit; // cm/in
  final DateTime at;
}

class BrandSizeEntry {
  const BrandSizeEntry({
    required this.id,
    required this.size,
    required this.at,
    this.brand,
    this.categoryId,
    this.system,
    this.fit,
    this.note,
  });
  final String id;
  final String size;
  final String? brand;
  final String? categoryId;
  final String? system;
  final SizeFit? fit;
  final String? note;
  final DateTime at;
}

/// Beden rehberi verisi. Satın alınacak ürünün bedeni GARANTİ EDİLMEZ;
/// yalnızca kullanıcının kendi geçmişi gösterilir.
class BodySizesRepository {
  BodySizesRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  DateTime get _utc => now().toUtc();

  SimpleSelectStatement<$BodySizesTable, BodySize> _q(String kind) =>
      db.select(db.bodySizes)
        ..where((b) =>
            b.ownerId.equals(ownerId) &
            b.kind.equals(kind) &
            b.memberId.isNull() &
            b.deletedAt.isNull())
        ..orderBy([
          (b) => OrderingTerm.desc(b.createdAt),
          // Aynı zaman damgasında en son eklenen önce.
          (b) => OrderingTerm.desc(const CustomExpression<int>('rowid')),
        ]);

  /// Her ölçünün en güncel değeri.
  Stream<Map<String, MeasurementEntry>> watchMeasurements() =>
      _q('measurement').watch().map((rows) {
        final out = <String, MeasurementEntry>{};
        for (final r in rows) {
          if (out.containsKey(r.key)) continue;
          final v = double.tryParse(r.value);
          if (v == null) continue;
          out[r.key] =
              MeasurementEntry(r.id, r.key, v, r.unit ?? 'cm', r.createdAt);
        }
        return out;
      });

  /// Ölçüyü kaydeder (eski değer geçmiş olarak kalır). Geçersiz değer
  /// reddedilir.
  Future<void> setMeasurement(String key, double value, String unit) async {
    if (!measurementKeys.contains(key)) throw ArgumentError('key');
    if (value <= 0 || value > 400) throw ArgumentError('value');
    if (unit != 'cm' && unit != 'in') throw ArgumentError('unit');
    await db.into(db.bodySizes).insert(BodySizesCompanion.insert(
          id: newId(),
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          kind: 'measurement',
          key: key,
          value: _fmt(value),
          unit: Value(unit),
        ));
  }

  /// Ölçünün tüm geçmişini siler.
  Future<void> clearMeasurement(String key) =>
      (db.update(db.bodySizes)
            ..where((b) =>
                b.ownerId.equals(ownerId) &
                b.kind.equals('measurement') &
                b.key.equals(key)))
          .write(BodySizesCompanion(deletedAt: Value(_utc)));

  Stream<List<BrandSizeEntry>> watchBrandSizes() =>
      _q('brandSize').watch().map((rows) => [
            for (final r in rows)
              BrandSizeEntry(
                id: r.id,
                size: r.value,
                brand: r.brand,
                categoryId: r.categoryId,
                system: r.system,
                fit: SizeFit.parse(r.fit),
                note: r.note,
                at: r.createdAt,
              ),
          ]);

  Future<String> addBrandSize({
    required String size,
    String? brand,
    String? categoryId,
    String? system,
    SizeFit? fit,
    String? note,
  }) async {
    if (size.trim().isEmpty) throw ArgumentError('size');
    String? nb(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
    final id = newId();
    await db.into(db.bodySizes).insert(BodySizesCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          kind: 'brandSize',
          key: categoryId ?? 'any',
          value: size.trim(),
          brand: Value(nb(brand)),
          categoryId: Value(categoryId),
          system: Value(nb(system)),
          fit: Value(fit?.name),
          note: Value(nb(note)),
        ));
    return id;
  }

  Future<void> deleteBrandSize(String id) =>
      (db.update(db.bodySizes)
            ..where((b) => b.id.equals(id) & b.ownerId.equals(ownerId)))
          .write(BodySizesCompanion(deletedAt: Value(_utc)));

  /// Kullanıcı tercihi uzunluk birimi (stil profilinde yoksa cm).
  Future<String> lengthUnit() async {
    final r = await (db.select(db.userPrefs)
          ..where((u) => u.ownerId.equals(ownerId) & u.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
    return r?.lengthUnit ?? 'cm';
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}

/// cm ↔ inç dönüşümü (gösterim için).
double convertLength(double v, String from, String to) {
  if (from == to) return v;
  return from == 'cm' ? v / 2.54 : v * 2.54;
}

/// Marka/kategori geçmişinden "genelde aldığın beden" özeti: en sık iyi
/// oturan beden. Veri yoksa null (tahmin üretilmez).
String? usualSize(List<BrandSizeEntry> entries,
    {String? brand, String? categoryId}) {
  final rel = entries.where((e) =>
      e.fit != SizeFit.small &&
      e.fit != SizeFit.large &&
      (brand == null || (e.brand ?? '').toLowerCase() == brand.toLowerCase()) &&
      (categoryId == null || e.categoryId == categoryId));
  final counts = <String, int>{};
  for (final e in rel) {
    counts[e.size] = (counts[e.size] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  final best = counts.entries.toList()
    ..sort((a, b) {
      final c = b.value.compareTo(a.value);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
  return best.first.key;
}

final bodySizesRepositoryProvider = Provider<BodySizesRepository>((ref) =>
    BodySizesRepository(
      ref.watch(databaseProvider),
      ref.watch(ownerIdProvider),
      ref.watch(clockProvider),
    ));

final measurementsProvider = StreamProvider<Map<String, MeasurementEntry>>(
    (ref) => ref.watch(bodySizesRepositoryProvider).watchMeasurements());

final brandSizesProvider = StreamProvider<List<BrandSizeEntry>>(
    (ref) => ref.watch(bodySizesRepositoryProvider).watchBrandSizes());
