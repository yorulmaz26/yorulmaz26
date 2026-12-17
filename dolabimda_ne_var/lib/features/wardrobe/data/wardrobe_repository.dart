import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/util/text_fold.dart';
import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../domain/color_rules.dart';
import '../domain/wardrobe_models.dart';

/// Dolap verilerinin tek erişim noktası. Tüm sorgular [ownerId] ile
/// sınırlandırılır; başka sahibin kaydı asla döndürülmez.
class WardrobeRepository {
  WardrobeRepository(this.db, this.ownerId, this.now);

  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  DateTime get _utc => now().toUtc();

  // ───────────────────────── Kurulum ─────────────────────────

  /// Yerleşik kategorileri (sistem sahipli) ve varsayılan dolabı idempotent
  /// olarak oluşturur. Defalarca çağrılabilir.
  Future<String> ensureSeed() async {
    return db.transaction(() async {
      var order = 0;
      for (final c in builtinCategories) {
        await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                id: c.id,
                ownerId: systemOwnerId,
                createdAt: _utc,
                updatedAt: _utc,
                parentId: Value(c.parent),
                builtinKey: Value(c.id),
                slot: c.slot.name,
                sortOrder: Value(order++),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      return defaultWardrobeId();
    });
  }

  Future<String> defaultWardrobeId() async {
    final existing =
        await (db.select(db.wardrobes)..where(
              (w) =>
                  w.ownerId.equals(ownerId) &
                  w.isDefault.equals(true) &
                  w.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    final id = newId();
    await db
        .into(db.wardrobes)
        .insert(
          WardrobesCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: _utc,
            updatedAt: _utc,
            name: 'default',
          ),
        );
    return id;
  }

  Stream<List<Wardrobe>> watchWardrobes() => (db.select(
    db.wardrobes,
  )..where((w) => w.ownerId.equals(ownerId) & w.deletedAt.isNull())).watch();

  // ───────────────────────── Kategoriler ─────────────────────────

  CategoryInfo _cat(Category c) => CategoryInfo(
    id: c.id,
    slot: OutfitSlot.parse(c.slot),
    parentId: c.parentId,
    builtinKey: c.builtinKey,
    customName: c.name,
    emphasis: c.builtinKey == null
        ? null
        : builtinById(c.builtinKey!)?.emphasis,
    sortOrder: c.sortOrder,
  );

  Stream<List<CategoryInfo>> watchCategories() =>
      (db.select(db.categories)
            ..where(
              (c) =>
                  (c.ownerId.equals(systemOwnerId) |
                      c.ownerId.equals(ownerId)) &
                  c.deletedAt.isNull(),
            )
            ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
          .watch()
          .map((rows) => rows.map(_cat).toList());

  Future<List<CategoryInfo>> categories() async =>
      (await (db.select(db.categories)
                ..where(
                  (c) =>
                      (c.ownerId.equals(systemOwnerId) |
                          c.ownerId.equals(ownerId)) &
                      c.deletedAt.isNull(),
                )
                ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
              .get())
          .map(_cat)
          .toList();

  /// Kullanıcı tanımlı kategori. Aynı adlı kategori varsa onu döndürür.
  Future<String> addCustomCategory(
    String name, {
    required OutfitSlot slot,
    String? parentId,
  }) async {
    final trimmed = name.trim();
    final dup =
        await (db.select(db.categories)..where(
              (c) =>
                  c.ownerId.equals(ownerId) &
                  c.name.lower().equals(trimmed.toLowerCase()) &
                  c.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (dup != null) return dup.id;
    final id = newId();
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: _utc,
            updatedAt: _utc,
            parentId: Value(parentId),
            name: Value(trimmed),
            slot: slot.name,
            sortOrder: const Value(1000),
          ),
        );
    return id;
  }

  // ───────────────────────── Kıyafetler ─────────────────────────

  Future<Map<String, int>> _wearCounts([Set<String>? garmentIds]) async {
    final cnt = db.wearEvents.id.count();
    final q = db.selectOnly(db.wearEvents)
      ..addColumns([db.wearEvents.garmentId, cnt])
      ..where(
        db.wearEvents.ownerId.equals(ownerId) &
            db.wearEvents.deletedAt.isNull() &
            (garmentIds == null
                ? const Constant(true)
                : db.wearEvents.garmentId.isIn(garmentIds)),
      )
      ..groupBy([db.wearEvents.garmentId]);
    final rows = await q.get();
    return {
      for (final r in rows) r.read(db.wearEvents.garmentId)!: r.read(cnt) ?? 0,
    };
  }

  GarmentModel _map(Garment g, GarmentPhoto? p, int wear) => GarmentModel(
    id: g.id,
    wardrobeId: g.wardrobeId,
    categoryId: g.categoryId,
    subcategoryId: g.subcategoryId,
    name: g.name,
    colors: decodeStringList(g.colors),
    pattern: GarmentPattern.parse(g.pattern),
    brand: g.brand,
    size: g.size,
    seasons: decodeStringList(g.seasons)
        .map(Season.parse)
        .whereType<Season>()
        .toSet(),
    occasions: decodeStringList(g.occasions)
        .map(Occasion.parse)
        .whereType<Occasion>()
        .toSet(),
    priceMinor: g.priceMinor,
    currency: g.currency,
    purchaseDate: g.purchaseDate,
    status: GarmentStatus.parse(g.status),
    location: g.location,
    favorite: g.favorite,
    note: g.note,
    archived: g.archived,
    noPhoto: g.noPhoto,
    photo: p == null
        ? null
        : GarmentPhotoInfo(
            id: p.id,
            filePath: p.filePath,
            thumbPath: p.thumbPath,
            width: p.width,
            height: p.height,
            backgroundRemoved: p.backgroundRemoved,
          ),
    wearCount: wear,
    createdAt: g.createdAt,
    updatedAt: g.updatedAt,
    material: g.material,
    careSymbols: decodeStringList(g.careSymbols),
    careNote: g.careNote,
    archiveReason: g.archiveReason,
    sizeSystem: g.sizeSystem,
  );

  /// Kıyafet + birincil fotoğraf sorgusu. [ids] verilirse yalnız o kayıtlar
  /// (detay/kombin ekranları tüm dolabı yüklemez).
  JoinedSelectStatement<HasResultSet, dynamic> _garmentQuery(
      [Iterable<String>? ids]) {
    final idList = ids?.toList();
    return db.select(db.garments).join([
      leftOuterJoin(
        db.garmentPhotos,
        db.garmentPhotos.garmentId.equalsExp(db.garments.id) &
            db.garmentPhotos.isPrimary.equals(true) &
            db.garmentPhotos.deletedAt.isNull(),
      ),
    ])
      ..where(
        db.garments.ownerId.equals(ownerId) &
            db.garments.deletedAt.isNull() &
            (idList == null
                ? const Constant(true)
                : db.garments.id.isIn(idList)),
      )
      // Aynı anda eklenenlerde ekleme sırası korunur (indeks seçiminden
      // bağımsız, belirlenimci sıra).
      ..orderBy([
        OrderingTerm.desc(db.garments.createdAt),
        OrderingTerm.asc(const CustomExpression<int>('"garments"."rowid"')),
      ]);
  }

  List<GarmentModel> _mapRows(List<TypedResult> rows, Map<String, int> wear) =>
      rows
          .map(
            (r) => _map(
              r.readTable(db.garments),
              r.readTableOrNull(db.garmentPhotos),
              wear[r.readTable(db.garments).id] ?? 0,
            ),
          )
          .toList();

  /// Değişiklikte yeniden yayınlanan akış (kıyafet, fotoğraf, giyilme).
  Stream<T> _watch<T>(Future<T> Function() load) {
    final changes = db.tableUpdates(TableUpdateQuery.onAllTables(
        [db.garments, db.garmentPhotos, db.wearEvents]));
    return (() async* {
      yield await load();
      await for (final _ in changes) {
        yield await load();
      }
    })();
  }

  Future<List<GarmentModel>> _loadAll() async {
    final rows = await _garmentQuery().get();
    return _mapRows(rows, await _wearCounts());
  }

  /// Yalnız istenen kıyafetler (silinmemiş; arşivliler dahil).
  Future<List<GarmentModel>> byIds(Iterable<String> ids) async {
    final list = ids.toSet();
    if (list.isEmpty) return const [];
    final rows = await _garmentQuery(list).get();
    return _mapRows(rows, await _wearCounts(list));
  }

  /// Sahibin silinmemiş tüm kıyafetleri (fotoğraf + giyilme sayısı ile).
  Stream<List<GarmentModel>> watchAll() => _watch(_loadAll);

  Future<List<GarmentModel>> all({bool includeArchived = false}) async {
    final list = await _loadAll();
    return includeArchived ? list : list.where((g) => !g.archived).toList();
  }

  Stream<GarmentModel?> watchById(String id) =>
      _watch(() async => (await byIds([id])).firstOrNull);

  Future<GarmentModel?> byId(String id) async =>
      (await byIds([id])).firstOrNull;

  /// Filtre uygulaması (saf fonksiyon; testlerde doğrudan kullanılır).
  static List<GarmentModel> applyFilter(
    List<GarmentModel> items,
    GarmentFilter f, {
    Map<String, String> categoryNames = const {},
    Map<String, String?> parentOf = const {},
  }) {
    final q = foldForSearch(f.query.trim());
    final out = items.where((g) {
      if (!f.includeArchived && g.archived) return false;
      if (f.favoritesOnly && !g.favorite) return false;
      if (f.categoryId != null &&
          g.categoryId != f.categoryId &&
          g.subcategoryId != f.categoryId) {
        return false;
      }
      if (f.statuses.isNotEmpty && !f.statuses.contains(g.status)) return false;
      if (f.seasons.isNotEmpty &&
          g.seasons.isNotEmpty &&
          !g.seasons.any(f.seasons.contains)) {
        return false;
      }
      if (f.colors.isNotEmpty &&
          !g.colors.any((h) => f.colors.contains(familyOf(h).name))) {
        return false;
      }
      if (q.isNotEmpty) {
        final hay = [
          g.name,
          g.brand ?? '',
          g.note ?? '',
          g.size ?? '',
          categoryNames[g.categoryId] ?? '',
          categoryNames[g.subcategoryId] ?? '',
        ].join(' ');
        if (!foldForSearch(hay).contains(q)) return false;
      }
      return true;
    }).toList();
    int byDate(GarmentModel a, GarmentModel b) =>
        (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0));
    switch (f.sort) {
      case GarmentSort.newest:
        out.sort((a, b) => byDate(b, a));
      case GarmentSort.oldest:
        out.sort(byDate);
      case GarmentSort.name:
        out.sort((a, b) => compareFolded(a.name, b.name));
      case GarmentSort.mostWorn:
        out.sort((a, b) => b.wearCount.compareTo(a.wearCount));
      case GarmentSort.leastWorn:
        out.sort((a, b) => a.wearCount.compareTo(b.wearCount));
    }
    return out;
  }

  GarmentsCompanion _companion(GarmentModel g) => GarmentsCompanion(
    categoryId: Value(g.categoryId),
    subcategoryId: Value(g.subcategoryId),
    name: Value(g.name.trim()),
    colors: Value(encodeStringList(g.colors)),
    pattern: Value(g.pattern?.name),
    brand: Value(_nullIfBlank(g.brand)),
    size: Value(_nullIfBlank(g.size)),
    seasons: Value(encodeStringList(g.seasons.map((s) => s.name))),
    occasions: Value(encodeStringList(g.occasions.map((s) => s.name))),
    priceMinor: Value(g.priceMinor),
    currency: Value(g.priceMinor == null ? null : g.currency),
    purchaseDate: Value(g.purchaseDate),
    status: Value(g.status.name),
    location: Value(_nullIfBlank(g.location)),
    favorite: Value(g.favorite),
    note: Value(_nullIfBlank(g.note)),
    archived: Value(g.archived),
    noPhoto: Value(g.noPhoto),
    material: Value(_nullIfBlank(g.material)),
    careSymbols: Value(encodeStringList(g.careSymbols)),
    careNote: Value(_nullIfBlank(g.careNote)),
    archiveReason: Value(g.archived ? g.archiveReason : null),
    sizeSystem: Value(_nullIfBlank(g.sizeSystem)),
    wardrobeId: g.wardrobeId.isEmpty ? const Value.absent() : Value(g.wardrobeId),
  );

  static String? _nullIfBlank(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();

  /// Yeni kıyafet. Tür (kategori) zorunlu; fotoğraf veya "görselsiz kayıt"
  /// tercihi zorunlu. [photo] verilirse birincil fotoğraf olarak bağlanır.
  /// [id] verilirse (ör. toplu kuyruk) aynı id ikinci kez eklenmez.
  Future<String> create(GarmentModel g, {NewPhoto? photo}) async {
    if (g.categoryId.isEmpty) {
      throw ArgumentError('Kategori zorunludur');
    }
    if (photo == null && !g.noPhoto) {
      throw ArgumentError('Fotoğraf veya görselsiz kayıt tercihi zorunludur');
    }
    final id = g.id.isEmpty ? newId() : g.id;
    final wardrobeId = g.wardrobeId.isEmpty
        ? await defaultWardrobeId()
        : g.wardrobeId;
    await db.transaction(() async {
      final exists = await (db.select(
        db.garments,
      )..where((x) => x.id.equals(id))).getSingleOrNull();
      if (exists != null) return; // idempotent
      await db
          .into(db.garments)
          .insert(
            _companion(g).copyWith(
              id: Value(id),
              ownerId: Value(ownerId),
              wardrobeId: Value(wardrobeId),
              createdAt: Value(_utc),
              updatedAt: Value(_utc),
            ),
          );
      if (photo != null) {
        await db
            .into(db.garmentPhotos)
            .insert(
              GarmentPhotosCompanion.insert(
                id: newId(),
                ownerId: ownerId,
                createdAt: _utc,
                updatedAt: _utc,
                garmentId: id,
                filePath: photo.filePath,
                thumbPath: photo.thumbPath,
                width: photo.width,
                height: photo.height,
                bytes: photo.bytes,
                backgroundRemoved: Value(photo.backgroundRemoved),
                contentHash: Value(photo.contentHash),
              ),
            );
      }
    });
    return id;
  }

  /// Aynı içerik özetine sahip fotoğraf bu sahipte zaten var mı?
  /// (Misafir aktarımı ve toplu eklemede mükerrer önleme.)
  Future<String?> garmentIdWithPhotoHash(String hash) async {
    final p =
        await (db.select(db.garmentPhotos)
              ..where(
                (x) =>
                    x.ownerId.equals(ownerId) &
                    x.contentHash.equals(hash) &
                    x.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    return p?.garmentId;
  }

  Future<void> update(GarmentModel g) async {
    final current =
        await (db.select(db.garments)
              ..where((x) => x.id.equals(g.id) & x.ownerId.equals(ownerId)))
            .getSingleOrNull();
    if (current == null) throw StateError('Kayıt bulunamadı');
    await (db.update(
      db.garments,
    )..where((x) => x.id.equals(g.id) & x.ownerId.equals(ownerId))).write(
      _companion(
        g,
      ).copyWith(updatedAt: Value(_utc), revision: Value(current.revision + 1)),
    );
  }

  /// Birincil fotoğrafı değiştirir (eski fotoğraf yumuşak silinir).
  /// Silinen fotoğrafın dosya yolları döndürülür (çağıran temizler).
  Future<List<String>> replacePhoto(String garmentId, NewPhoto photo) async {
    final removed = <String>[];
    await db.transaction(() async {
      final old =
          await (db.select(db.garmentPhotos)..where(
                (x) =>
                    x.garmentId.equals(garmentId) &
                    x.ownerId.equals(ownerId) &
                    x.deletedAt.isNull(),
              ))
              .get();
      for (final p in old) {
        removed
          ..add(p.filePath)
          ..add(p.thumbPath);
      }
      await (db.update(db.garmentPhotos)..where(
            (x) => x.garmentId.equals(garmentId) & x.ownerId.equals(ownerId),
          ))
          .write(GarmentPhotosCompanion(deletedAt: Value(_utc)));
      await db
          .into(db.garmentPhotos)
          .insert(
            GarmentPhotosCompanion.insert(
              id: newId(),
              ownerId: ownerId,
              createdAt: _utc,
              updatedAt: _utc,
              garmentId: garmentId,
              filePath: photo.filePath,
              thumbPath: photo.thumbPath,
              width: photo.width,
              height: photo.height,
              bytes: photo.bytes,
              backgroundRemoved: Value(photo.backgroundRemoved),
              contentHash: Value(photo.contentHash),
            ),
          );
      await (db.update(db.garments)
            ..where((x) => x.id.equals(garmentId) & x.ownerId.equals(ownerId)))
          .write(
            GarmentsCompanion(
              noPhoto: const Value(false),
              updatedAt: Value(_utc),
            ),
          );
    });
    return removed;
  }

  Future<void> setFavorite(String id, bool fav) =>
      (db.update(
        db.garments,
      )..where((x) => x.id.equals(id) & x.ownerId.equals(ownerId))).write(
        GarmentsCompanion(favorite: Value(fav), updatedAt: Value(_utc)),
      );

  Future<void> setArchived(String id, bool archived, {String? reason}) =>
      (db.update(
        db.garments,
      )..where((x) => x.id.equals(id) & x.ownerId.equals(ownerId))).write(
        GarmentsCompanion(
          archived: Value(archived),
          archiveReason: Value(archived ? (reason ?? 'inactive') : null),
          updatedAt: Value(_utc),
        ),
      );

  /// Durum geçişi (durum makinesine göre) + bakım kaydı.
  Future<void> setStatus(String id, GarmentStatus next, {String? note}) async {
    await db.transaction(() async {
      final g = await (db.select(
        db.garments,
      )..where((x) => x.id.equals(id) & x.ownerId.equals(ownerId))).getSingle();
      final cur = GarmentStatus.parse(g.status);
      if (cur == next) return;
      if (!cur.canMoveTo(next)) {
        throw StateError('Geçersiz durum geçişi: $cur → $next');
      }
      await (db.update(db.garments)..where((x) => x.id.equals(id))).write(
        GarmentsCompanion(status: Value(next.name), updatedAt: Value(_utc)),
      );
      await db
          .into(db.careEvents)
          .insert(
            CareEventsCompanion.insert(
              id: newId(),
              ownerId: ownerId,
              createdAt: _utc,
              updatedAt: _utc,
              garmentId: id,
              fromStatus: cur.name,
              toStatus: next.name,
              atUtc: _utc,
              note: Value(note),
            ),
          );
    });
  }

  Stream<List<CareEvent>> watchCareEvents({String? garmentId}) {
    final q = db.select(db.careEvents)
      ..where(
        (c) =>
            c.ownerId.equals(ownerId) &
            c.deletedAt.isNull() &
            (garmentId == null
                ? const Constant(true)
                : c.garmentId.equals(garmentId)),
      )
      ..orderBy([(c) => OrderingTerm.desc(c.atUtc)]);
    return q.watch();
  }

  /// Yumuşak silme. Eski kombinler anlık görüntü (snapshot) taşıdığından
  /// geçmiş bozulmaz. Kombinlerde kullanılan kıyafetin küçük resmi korunur;
  /// yalnızca büyük fotoğraf dosyası silinmek üzere döndürülür.
  Future<List<String>> delete(String id) async {
    final toRemove = <String>[];
    await db.transaction(() async {
      final used =
          await (db.select(db.outfitItems)
                ..where((i) => i.garmentId.equals(id) & i.deletedAt.isNull())
                ..limit(1))
              .getSingleOrNull();
      final photos =
          await (db.select(db.garmentPhotos)..where(
                (p) => p.garmentId.equals(id) & p.ownerId.equals(ownerId),
              ))
              .get();
      for (final p in photos) {
        toRemove.add(p.filePath);
        if (used == null) toRemove.add(p.thumbPath);
      }
      await (db.update(
        db.garments,
      )..where((x) => x.id.equals(id) & x.ownerId.equals(ownerId))).write(
        GarmentsCompanion(deletedAt: Value(_utc), updatedAt: Value(_utc)),
      );
      await (db.update(db.garmentPhotos)
            ..where((p) => p.garmentId.equals(id) & p.ownerId.equals(ownerId)))
          .write(GarmentPhotosCompanion(deletedAt: Value(_utc)));
    });
    return toRemove;
  }

  /// Kaç kombinde kullanıldığı (silme onayı metni için).
  Future<int> outfitUsageCount(String garmentId) async {
    final rows =
        await (db.select(db.outfitItems)..where(
              (i) =>
                  i.garmentId.equals(garmentId) &
                  i.ownerId.equals(ownerId) &
                  i.deletedAt.isNull(),
            ))
            .get();
    return rows.map((r) => r.outfitId).toSet().length;
  }

  Stream<List<WearEvent>> watchWearHistory(String garmentId) =>
      (db.select(db.wearEvents)
            ..where(
              (w) =>
                  w.garmentId.equals(garmentId) &
                  w.ownerId.equals(ownerId) &
                  w.deletedAt.isNull(),
            )
            ..orderBy([(w) => OrderingTerm.desc(w.localDate)]))
          .watch();
}

/// Fotoğraf işleme hattından çıkan, DB'ye bağlanacak fotoğraf.
class NewPhoto {
  const NewPhoto({
    required this.filePath,
    required this.thumbPath,
    required this.width,
    required this.height,
    required this.bytes,
    this.backgroundRemoved = false,
    this.contentHash,
  });
  final String filePath;
  final String thumbPath;
  final int width;
  final int height;
  final int bytes;
  final bool backgroundRemoved;
  final String? contentHash;
}

final wardrobeRepositoryProvider = Provider<WardrobeRepository>((ref) {
  return WardrobeRepository(
    ref.watch(databaseProvider),
    ref.watch(ownerIdProvider),
    ref.watch(clockProvider),
  );
});

/// Sahip değiştiğinde (giriş/çıkış) yeniden kurulur.
final wardrobeSeedProvider = FutureProvider<String>((ref) {
  return ref.watch(wardrobeRepositoryProvider).ensureSeed();
});

final categoriesProvider = StreamProvider<List<CategoryInfo>>((ref) {
  ref.watch(wardrobeSeedProvider);
  return ref.watch(wardrobeRepositoryProvider).watchCategories();
});

final garmentsProvider = StreamProvider<List<GarmentModel>>((ref) {
  return ref.watch(wardrobeRepositoryProvider).watchAll();
});

final garmentProvider = StreamProvider.family<GarmentModel?, String>((ref, id) {
  return ref.watch(wardrobeRepositoryProvider).watchById(id);
});
