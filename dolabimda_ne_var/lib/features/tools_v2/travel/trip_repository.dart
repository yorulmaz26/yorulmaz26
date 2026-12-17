import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../shopping/data/shopping_repository.dart';
import '../../shopping/domain/shopping_models.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import 'packing_planner.dart';

/// Paketleme kalemi türü. `outfit` satırları gün planıdır (kontrol listesinde
/// gösterilmez); `garment` satırları valize girecek dolap parçalarıdır.
enum PackingKind {
  garment,
  essential,
  manual,
  outfit;

  static PackingKind parse(String? s) =>
      PackingKind.values.asNameMap()[s] ?? PackingKind.manual;
}

enum TripStatus {
  planned,
  returned;

  static TripStatus parse(String? s) =>
      TripStatus.values.asNameMap()[s] ?? TripStatus.planned;
}

class TripModel {
  const TripModel({
    this.id = '',
    required this.name,
    this.destination = '',
    required this.startDate,
    required this.endDate,
    this.kind = TripKind.city,
    this.laundry = false,
    this.events = const {},
    this.conditions = const TripConditions(),
    this.luggageLimitGrams,
    this.status = TripStatus.planned,
    this.preferFewPieces = true,
  });

  final String id;
  final String name;
  final String destination;
  final String startDate; // yyyy-MM-dd (yerel gün)
  final String endDate;
  final TripKind kind;
  final bool laundry;

  /// Seyahatteki etkinlikler (kullanım alanları).
  final Set<Occasion> events;
  final TripConditions conditions;
  final int? luggageLimitGrams;
  final TripStatus status;
  final bool preferFewPieces;

  DateTime get start => parseLocalDateKey(startDate);
  DateTime get end => parseLocalDateKey(endDate);
  int get days => tripDays(start, end);

  bool isPast(String todayKey) =>
      status == TripStatus.returned || endDate.compareTo(todayKey) < 0;

  TripModel copyWith({TripStatus? status}) => TripModel(
        id: id,
        name: name,
        destination: destination,
        startDate: startDate,
        endDate: endDate,
        kind: kind,
        laundry: laundry,
        events: events,
        conditions: conditions,
        luggageLimitGrams: luggageLimitGrams,
        status: status ?? this.status,
        preferFewPieces: preferFewPieces,
      );
}

class PackingEntry {
  const PackingEntry({
    required this.id,
    required this.tripId,
    required this.kind,
    this.garmentId,
    this.label = '',
    this.quantity = 1,
    this.dayDate,
    this.packed = false,
    this.weightGrams,
    this.usedOnTrip = false,
  });
  final String id;
  final String tripId;
  final PackingKind kind;
  final String? garmentId;

  /// essential: i18n anahtarı; manual: kullanıcının metni; outfit: yuva adı.
  final String label;
  final int quantity;
  final String? dayDate;
  final bool packed;
  final int? weightGrams;
  final bool usedOnTrip;

  bool get onChecklist => kind != PackingKind.outfit;
}

class TripRepository {
  TripRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  DateTime get _utc => now().toUtc();

  static TripModel mapTrip(Trip r) {
    final c = decodeMap(r.conditions);
    final acts = decodeStringList(r.activities);
    return TripModel(
      id: r.id,
      name: r.name,
      destination: r.destination,
      startDate: r.startDate,
      endDate: r.endDate,
      kind: TripKind.parse(r.kind),
      laundry: r.laundryAvailable,
      events: {for (final a in acts) ?Occasion.parse(a)},
      conditions: TripConditions.fromJson(c),
      luggageLimitGrams: r.luggageLimitGrams,
      status: TripStatus.parse(r.status),
      preferFewPieces: c['preferFew'] != false,
    );
  }

  static PackingEntry mapItem(PackingItem r) => PackingEntry(
        id: r.id,
        tripId: r.tripId,
        kind: PackingKind.parse(r.kind),
        garmentId: r.garmentId,
        label: r.label,
        quantity: r.quantity,
        dayDate: r.dayDate,
        packed: r.packed,
        weightGrams: r.weightGrams,
        usedOnTrip: r.usedOnTrip,
      );

  TripsCompanion _c(TripModel t) {
    if (t.name.trim().isEmpty) throw ArgumentError('Ad zorunludur');
    if (!isValidLocalDateKey(t.startDate) || !isValidLocalDateKey(t.endDate)) {
      throw ArgumentError('Geçersiz tarih');
    }
    if (t.endDate.compareTo(t.startDate) < 0) {
      throw ArgumentError('Bitiş başlangıçtan önce olamaz');
    }
    return TripsCompanion(
      name: Value(t.name.trim()),
      destination: Value(t.destination.trim()),
      startDate: Value(t.startDate),
      endDate: Value(t.endDate),
      kind: Value(t.kind.name),
      laundryAvailable: Value(t.laundry),
      activities: Value(encodeStringList(t.events.map((e) => e.name))),
      conditions: Value(jsonEncode({
        ...t.conditions.toJson(),
        'preferFew': t.preferFewPieces,
      })),
      luggageLimitGrams: Value(t.luggageLimitGrams),
      status: Value(t.status.name),
    );
  }

  Stream<List<TripModel>> watchTrips() => (db.select(db.trips)
        ..where((t) => t.ownerId.equals(ownerId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.startDate)]))
      .watch()
      .map((rows) => rows.map(mapTrip).toList());

  Stream<TripModel?> watchTrip(String id) => (db.select(db.trips)
        ..where((t) =>
            t.id.equals(id) & t.ownerId.equals(ownerId) & t.deletedAt.isNull()))
      .watchSingleOrNull()
      .map((r) => r == null ? null : mapTrip(r));

  Future<TripModel?> trip(String id) => watchTrip(id).first;

  Stream<List<PackingEntry>> watchItems(String tripId) =>
      (db.select(db.packingItems)
            ..where((p) =>
                p.tripId.equals(tripId) &
                p.ownerId.equals(ownerId) &
                p.deletedAt.isNull())
            ..orderBy([
              (p) => OrderingTerm.asc(p.dayDate),
              (p) => OrderingTerm.asc(p.createdAt),
            ]))
          .watch()
          .map((rows) => rows.map(mapItem).toList());

  Future<List<PackingEntry>> items(String tripId) => watchItems(tripId).first;

  Future<String> createTrip(TripModel t) async {
    final id = newId();
    await db.into(db.trips).insert(_c(t).copyWith(
          id: Value(id),
          ownerId: Value(ownerId),
          createdAt: Value(_utc),
          updatedAt: Value(_utc),
        ));
    return id;
  }

  Future<void> updateTrip(TripModel t) async {
    final cur = await (db.select(db.trips)
          ..where((x) => x.id.equals(t.id) & x.ownerId.equals(ownerId)))
        .getSingle();
    await (db.update(db.trips)
          ..where((x) => x.id.equals(t.id) & x.ownerId.equals(ownerId)))
        .write(_c(t).copyWith(
      updatedAt: Value(_utc),
      revision: Value(cur.revision + 1),
    ));
  }

  Future<void> deleteTrip(String id) => db.transaction(() async {
        await (db.update(db.trips)
              ..where((x) => x.id.equals(id) & x.ownerId.equals(ownerId)))
            .write(TripsCompanion(deletedAt: Value(_utc), updatedAt: Value(_utc)));
        await (db.update(db.packingItems)
              ..where((x) => x.tripId.equals(id) & x.ownerId.equals(ownerId)))
            .write(PackingItemsCompanion(
                deletedAt: Value(_utc), updatedAt: Value(_utc)));
      });

  PackingItemsCompanion _new(String tripId, PackingKind kind,
          {String? garmentId,
          String label = '',
          int quantity = 1,
          String? dayDate,
          int? weightGrams}) =>
      PackingItemsCompanion.insert(
        id: newId(),
        ownerId: ownerId,
        createdAt: _utc,
        updatedAt: _utc,
        tripId: tripId,
        garmentId: Value(garmentId),
        label: Value(label),
        kind: Value(kind.name),
        quantity: Value(quantity),
        dayDate: Value(dayDate),
        weightGrams: Value(weightGrams),
      );

  /// Gün planını ve valizdeki dolap parçalarını yeniden yazar. Kullanıcının
  /// eklediği manuel kalemler, düzenlenmiş temel kalemler ve kalan parçaların
  /// paketlendi/ağırlık bilgisi korunur. Temel kalemler yalnızca ilk kez eklenir.
  Future<void> savePlan(
    String tripId,
    TripPlan plan, {
    required List<EssentialSuggestion> essentials,
  }) async {
    final t = await trip(tripId);
    if (t == null) throw StateError('Seyahat bulunamadı');
    await db.transaction(() async {
      final existing = await items(tripId);
      final keepGarments = {for (final g in plan.distinctGarments) g.id};
      for (final e in existing) {
        final drop = e.kind == PackingKind.outfit ||
            (e.kind == PackingKind.garment && !keepGarments.contains(e.garmentId));
        if (drop) {
          await (db.update(db.packingItems)..where((x) => x.id.equals(e.id)))
              .write(PackingItemsCompanion(
                  deletedAt: Value(_utc), updatedAt: Value(_utc)));
        }
      }
      final present = {
        for (final e in existing)
          if (e.kind == PackingKind.garment) e.garmentId
      };
      for (final g in plan.distinctGarments) {
        if (present.contains(g.id)) continue;
        await db.into(db.packingItems).insert(_new(tripId, PackingKind.garment,
            garmentId: g.id, label: g.name));
      }
      for (final d in plan.outfits) {
        final day = localDateKey(t.start.add(Duration(days: d.dayIndex)));
        for (final p in d.pieces) {
          await db.into(db.packingItems).insert(_new(tripId, PackingKind.outfit,
              garmentId: p.garment.id, label: p.slot.name, dayDate: day));
        }
      }
      if (!existing.any((e) => e.kind == PackingKind.essential)) {
        for (final e in essentials) {
          await db.into(db.packingItems).insert(_new(
              tripId, PackingKind.essential,
              label: e.labelKey, quantity: e.quantity));
        }
      }
    });
  }

  Future<void> _write(String itemId, PackingItemsCompanion c) =>
      (db.update(db.packingItems)
            ..where((x) => x.id.equals(itemId) & x.ownerId.equals(ownerId)))
          .write(c.copyWith(updatedAt: Value(_utc)));

  Future<void> setPacked(String itemId, bool packed) =>
      _write(itemId, PackingItemsCompanion(packed: Value(packed)));

  Future<void> setQuantity(String itemId, int quantity) {
    if (quantity < 0 || quantity > 99) throw ArgumentError('Geçersiz miktar');
    return _write(itemId, PackingItemsCompanion(quantity: Value(quantity)));
  }

  /// Yalnızca kullanıcının girdiği ağırlık (gram). null → bilinmiyor.
  Future<void> setWeight(String itemId, int? grams) {
    if (grams != null && (grams <= 0 || grams > 50000)) {
      throw ArgumentError('Geçersiz ağırlık');
    }
    return _write(itemId, PackingItemsCompanion(weightGrams: Value(grams)));
  }

  Future<String> addManual(String tripId, String label,
      {int quantity = 1, int? weightGrams}) async {
    if (label.trim().isEmpty) throw ArgumentError('Ad zorunludur');
    final c = _new(tripId, PackingKind.manual,
        label: label.trim(), quantity: quantity, weightGrams: weightGrams);
    await db.into(db.packingItems).insert(c);
    return c.id.value;
  }

  Future<void> removeItem(String itemId) => _write(
      itemId, PackingItemsCompanion(deletedAt: Value(_utc)));

  /// Eksik eşyaları alışveriş listesine ekler (ihtiyaç olarak). Aynı adla
  /// açık bir öğe varsa tekrar eklenmez. Eklenen sayı döner.
  Future<int> transferToShopping(
    ShoppingRepository shopping,
    List<({String name, String? categoryId})> missing, {
    String? note,
  }) async {
    final open = (await shopping.watchAll().first)
        .where((e) => !e.bought)
        .map((e) => e.name.trim().toLowerCase())
        .toSet();
    var added = 0;
    for (final m in missing) {
      final key = m.name.trim().toLowerCase();
      if (key.isEmpty || open.contains(key)) continue;
      await shopping.add(ShoppingEntry(
        id: '',
        name: m.name,
        categoryId: m.categoryId,
        note: note,
      ));
      open.add(key);
      added++;
    }
    return added;
  }

  /// Dönüş: YALNIZCA kullanıcının seçtiği parçalar kirli işaretlenir; diğer
  /// valiz içeriği değişmez. Zaten temiz olmayan parçanın durumu korunur.
  /// Kirli işaretlenen parça sayısı döner.
  Future<int> completeReturn(
    String tripId,
    Set<String> wornGarmentIds,
    WardrobeRepository wardrobe,
  ) async {
    final list = await items(tripId);
    var marked = 0;
    for (final id in wornGarmentIds) {
      final g = await wardrobe.byId(id);
      if (g == null) continue;
      if (g.status == GarmentStatus.clean) {
        await wardrobe.setStatus(id, GarmentStatus.dirty);
        marked++;
      }
    }
    for (final e in list.where((e) => e.kind == PackingKind.garment)) {
      await _write(e.id,
          PackingItemsCompanion(usedOnTrip: Value(wornGarmentIds.contains(e.garmentId))));
    }
    final t = await trip(tripId);
    if (t != null) await updateTrip(t.copyWith(status: TripStatus.returned));
    return marked;
  }
}

final tripRepositoryProvider = Provider<TripRepository>((ref) => TripRepository(
    ref.watch(databaseProvider), ref.watch(ownerIdProvider), ref.watch(clockProvider)));

final tripsProvider = StreamProvider<List<TripModel>>(
    (ref) => ref.watch(tripRepositoryProvider).watchTrips());

final tripProvider = StreamProvider.family<TripModel?, String>(
    (ref, id) => ref.watch(tripRepositoryProvider).watchTrip(id));

final packingItemsProvider = StreamProvider.family<List<PackingEntry>, String>(
    (ref, id) => ref.watch(tripRepositoryProvider).watchItems(id));
