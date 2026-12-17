import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../domain/advanced_engine.dart' show pieceHash;
import '../domain/outfit_models.dart';

/// Kombin verileri. Tüm sorgular [ownerId] ile sınırlıdır.
class OutfitRepository {
  OutfitRepository(this.db, this.ownerId, this.now);

  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  DateTime get _utc => now().toUtc();

  WardrobeRepository get _wardrobe => WardrobeRepository(db, ownerId, now);

  /// Kombin, parça, kıyafet veya fotoğraf tablosu değiştiğinde tetiklenir.
  Stream<void> _changes() => db
      .customSelect('SELECT 1',
          readsFrom: {db.outfits, db.outfitItems, db.garments, db.garmentPhotos, db.wearEvents})
      .watch()
      .map((_) {});

  /// Bu sayının üstünde referans varsa tek tek sorgu yerine tüm dolap
  /// okunur (IN listesi büyümez; çoğu kıyafet zaten gerekir).
  static const _targetedLimit = 400;

  Future<List<OutfitView>> _load({String? onlyId, Iterable<String>? onlyIds}) async {
    final ids0 = onlyIds?.toSet();
    if (ids0 != null && ids0.isEmpty) return const [];
    final outfits = await (db.select(db.outfits)
          ..where((o) =>
              o.ownerId.equals(ownerId) &
              o.deletedAt.isNull() &
              (onlyId != null
                  ? o.id.equals(onlyId)
                  : ids0 != null
                      ? o.id.isIn(ids0)
                      : const Constant(true)))
          ..orderBy([(o) => OrderingTerm.desc(o.updatedAt)]))
        .get();
    if (outfits.isEmpty) return const [];
    final ids = outfits.map((o) => o.id).toList();
    final items = await (db.select(db.outfitItems)
          ..where((i) =>
              i.outfitId.isIn(ids) &
              i.ownerId.equals(ownerId) &
              i.deletedAt.isNull())
          ..orderBy([(i) => OrderingTerm.asc(i.position)]))
        .get();
    final refs = {for (final i in items) ?i.garmentId};
    final garments = {
      for (final g in refs.length > _targetedLimit
          ? await _wardrobe.all(includeArchived: true)
          : await _wardrobe.byIds(refs))
        g.id: g
    };
    final byOutfit = <String, List<OutfitItemView>>{};
    for (final i in items) {
      byOutfit.putIfAbsent(i.outfitId, () => []).add(OutfitItemView(
            id: i.id,
            garmentId: i.garmentId,
            slot: OutfitSlot.parse(i.slot),
            position: i.position,
            snapshot: OutfitSnapshot.decode(i.snapshot),
            live: i.garmentId == null ? null : garments[i.garmentId],
          ));
    }
    return [
      for (final o in outfits)
        OutfitView(
          id: o.id,
          name: o.name,
          favorite: o.favorite,
          note: o.note,
          source: o.source,
          items: byOutfit[o.id] ?? const [],
          createdAt: o.createdAt,
        )
    ];
  }

  Stream<List<OutfitView>> watchAll() => _changes().asyncMap((_) => _load());

  Stream<OutfitView?> watchById(String id) =>
      _changes().asyncMap((_) async => (await _load(onlyId: id)).firstOrNull);

  Future<List<OutfitView>> all() => _load();

  /// Yalnız verilen kombinler (takvim gibi ekranlar tüm listeyi yüklemez).
  Future<List<OutfitView>> byIds(Iterable<String> ids) => _load(onlyIds: ids);

  Future<OutfitView?> byId(String id) async =>
      (await _load(onlyId: id)).firstOrNull;

  Future<Map<String, GarmentModel>> _garmentMap() async =>
      {for (final g in await _wardrobe.all(includeArchived: true)) g.id: g};

  Future<void> _insertItems(String outfitId, List<DraftPiece> pieces,
      Map<String, GarmentModel> garments) async {
    var pos = 0;
    for (final p in pieces) {
      final g = garments[p.garmentId];
      if (g == null) {
        throw StateError('Kıyafet bulunamadı: ${p.garmentId}');
      }
      await db.into(db.outfitItems).insert(OutfitItemsCompanion.insert(
            id: newId(),
            ownerId: ownerId,
            createdAt: _utc,
            updatedAt: _utc,
            outfitId: outfitId,
            garmentId: Value(g.id),
            slot: p.slot.name,
            position: Value(pos++),
            snapshot: Value(jsonEncode(OutfitSnapshot.fromGarment(g, p.slot).toJson())),
          ));
    }
  }

  /// Yeni kombin. Geçersiz taslak [ArgumentError] fırlatır.
  Future<String> create(OutfitDraft d) async {
    final errors = validateDraft(d.pieces);
    if (errors.isNotEmpty) throw ArgumentError(errors.join(','));
    final id = newId();
    final garments = await _garmentMap();
    final seasons = _commonSeasons(d.pieces, garments);
    await db.transaction(() async {
      await db.into(db.outfits).insert(OutfitsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: _utc,
            updatedAt: _utc,
            name: Value(d.name.trim()),
            note: Value(_blank(d.note)),
            favorite: Value(d.favorite),
            source: Value(d.source),
            seasons: Value(encodeStringList(seasons)),
            occasion: Value(d.occasion),
            mood: Value(d.mood),
            parentOutfitId: Value(d.parentOutfitId),
            pieceHash: Value(pieceHash(d.pieces.map((p) => p.garmentId))),
          ));
      await _insertItems(id, d.pieces, garments);
    });
    return id;
  }

  Future<void> update(String id, OutfitDraft d) async {
    final errors = validateDraft(d.pieces);
    if (errors.isNotEmpty) throw ArgumentError(errors.join(','));
    final garments = await _garmentMap();
    final seasons = _commonSeasons(d.pieces, garments);
    await db.transaction(() async {
      final cur = await (db.select(db.outfits)
            ..where((o) => o.id.equals(id) & o.ownerId.equals(ownerId)))
          .getSingleOrNull();
      if (cur == null) throw StateError('Kombin bulunamadı');
      await (db.update(db.outfits)..where((o) => o.id.equals(id))).write(
        OutfitsCompanion(
          name: Value(d.name.trim()),
          note: Value(_blank(d.note)),
          favorite: Value(d.favorite),
          seasons: Value(encodeStringList(seasons)),
          pieceHash: Value(pieceHash(d.pieces.map((p) => p.garmentId))),
          updatedAt: Value(_utc),
          revision: Value(cur.revision + 1),
        ),
      );
      // Eski parçalar yumuşak silinir (V2 senkron için tombstone).
      await (db.update(db.outfitItems)
            ..where((i) => i.outfitId.equals(id) & i.deletedAt.isNull()))
          .write(OutfitItemsCompanion(deletedAt: Value(_utc), updatedAt: Value(_utc)));
      await _insertItems(id, d.pieces, garments);
    });
  }

  /// Var olan kombini kopyalar; silinmiş parçalar kopyalanmaz.
  Future<String> copy(String id, {String? name}) async {
    final o = await byId(id);
    if (o == null) throw StateError('Kombin bulunamadı');
    final pieces = [
      for (final i in o.ordered)
        if (!i.removed) DraftPiece(i.slot, i.garmentId!)
    ];
    return create(OutfitDraft(
      name: name ?? o.name,
      note: o.note,
      source: 'copy',
      pieces: pieces,
    ));
  }

  Future<void> setFavorite(String id, bool fav) =>
      (db.update(db.outfits)
            ..where((o) => o.id.equals(id) & o.ownerId.equals(ownerId)))
          .write(OutfitsCompanion(favorite: Value(fav), updatedAt: Value(_utc)));

  /// Yumuşak silme. Takvimdeki geçmiş planlar anlık görüntüyle korunur.
  Future<void> delete(String id) async {
    await db.transaction(() async {
      await (db.update(db.outfits)
            ..where((o) => o.id.equals(id) & o.ownerId.equals(ownerId)))
          .write(OutfitsCompanion(deletedAt: Value(_utc), updatedAt: Value(_utc)));
      await (db.update(db.outfitItems)
            ..where((i) => i.outfitId.equals(id) & i.ownerId.equals(ownerId)))
          .write(OutfitItemsCompanion(deletedAt: Value(_utc)));
    });
  }

  /// Son [days] gün içinde oluşturulan/güncellenen kombinlerin parça özetleri
  /// (gelişmiş motorda benzerlik cezası için).
  Future<Set<String>> recentHashes({int days = 14}) async {
    final from = _utc.subtract(Duration(days: days));
    final rows = await (db.select(db.outfits)
          ..where((o) =>
              o.ownerId.equals(ownerId) &
              o.deletedAt.isNull() &
              o.pieceHash.isNotNull() &
              o.updatedAt.isBiggerOrEqualValue(from)))
        .get();
    return {for (final r in rows) r.pieceHash!};
  }

  /// Kayıtlı kombinlerin parça setleri (öneri motoru için).
  Future<Map<String, Set<String>>> savedSets() async => {
        for (final o in await all())
          if (o.garmentIds.isNotEmpty) o.id: o.garmentIds
      };

  static List<String> _commonSeasons(
      List<DraftPiece> pieces, Map<String, GarmentModel> garments) {
    Set<Season>? common;
    for (final p in pieces) {
      final s = garments[p.garmentId]?.seasons;
      if (s == null || s.isEmpty) continue;
      common = common == null ? {...s} : common.intersection(s);
    }
    return (common ?? const <Season>{}).map((s) => s.name).toList();
  }

  static String? _blank(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}

final outfitRepositoryProvider = Provider<OutfitRepository>((ref) {
  return OutfitRepository(
    ref.watch(databaseProvider),
    ref.watch(ownerIdProvider),
    ref.watch(clockProvider),
  );
});

final outfitsProvider = StreamProvider<List<OutfitView>>((ref) {
  return ref.watch(outfitRepositoryProvider).watchAll();
});

final outfitProvider = StreamProvider.family<OutfitView?, String>((ref, id) {
  return ref.watch(outfitRepositoryProvider).watchById(id);
});

/// Kategori kimliği → kombin yuvası (yerleşik + kullanıcı tanımlı).
final slotMapProvider = Provider<Map<String, OutfitSlot>>((ref) {
  final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
  final map = <String, OutfitSlot>{
    for (final c in builtinCategories) c.id: c.slot,
  };
  for (final c in cats) {
    map[c.id] = c.slot;
  }
  return map;
});
