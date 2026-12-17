import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../domain/wardrobe_models.dart';
import '../domain/wardrobe_v2_models.dart';
import 'wardrobe_repository.dart';

/// V2 gardırop yönetimi verisi. Tüm sorgular [ownerId] ile sınırlıdır.
class WardrobeV2Repository {
  WardrobeV2Repository(this.db, this.ownerId, this.now, this.base);

  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;
  final WardrobeRepository base;

  DateTime get _utc => now().toUtc();

  // ───────────────────────── Konumlar ─────────────────────────

  Stream<List<LocationInfo>> watchLocations() {
    final changes = db.tableUpdates(
        TableUpdateQuery.onAllTables([db.wardrobes, db.garments]));
    return (() async* {
      await base.defaultWardrobeId();
      yield await locations();
      await for (final _ in changes) {
        yield await locations();
      }
    })();
  }

  Future<List<LocationInfo>> locations() async {
    final rows = await (db.select(db.wardrobes)
          ..where((w) => w.ownerId.equals(ownerId) & w.deletedAt.isNull())
          ..orderBy([
            (w) => OrderingTerm.desc(w.isDefault),
            (w) => OrderingTerm.asc(w.sortOrder),
            (w) => OrderingTerm.asc(w.createdAt),
          ]))
        .get();
    final cnt = db.garments.id.count();
    final q = db.selectOnly(db.garments)
      ..addColumns([db.garments.wardrobeId, cnt])
      ..where(db.garments.ownerId.equals(ownerId) &
          db.garments.deletedAt.isNull() &
          db.garments.archived.equals(false))
      ..groupBy([db.garments.wardrobeId]);
    final counts = {
      for (final r in await q.get())
        r.read(db.garments.wardrobeId)!: r.read(cnt) ?? 0,
    };
    return [
      for (final w in rows)
        LocationInfo(
          id: w.id,
          name: w.name,
          kind: LocationKind.parse(w.kind),
          isDefault: w.isDefault,
          sortOrder: w.sortOrder,
          note: w.note,
          itemCount: counts[w.id] ?? 0,
        ),
    ];
  }

  Future<String> addLocation(String name,
      {LocationKind kind = LocationKind.closet, String? note}) async {
    final n = name.trim();
    if (n.isEmpty) throw ArgumentError('Ad zorunludur');
    await base.defaultWardrobeId();
    final existing = await locations();
    final id = newId();
    await db.into(db.wardrobes).insert(WardrobesCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          name: n,
          isDefault: const Value(false),
          kind: Value(kind.name),
          note: Value(note?.trim().isEmpty ?? true ? null : note!.trim()),
          sortOrder: Value(existing.length),
        ));
    return id;
  }

  Future<void> updateLocation(String id,
      {String? name, LocationKind? kind, String? note}) async {
    if (name != null && name.trim().isEmpty) {
      throw ArgumentError('Ad zorunludur');
    }
    await (db.update(db.wardrobes)
          ..where((w) => w.id.equals(id) & w.ownerId.equals(ownerId)))
        .write(WardrobesCompanion(
      name: name == null ? const Value.absent() : Value(name.trim()),
      kind: kind == null ? const Value.absent() : Value(kind.name),
      note: note == null
          ? const Value.absent()
          : Value(note.trim().isEmpty ? null : note.trim()),
      updatedAt: Value(_utc),
    ));
  }

  /// Sıralamayı verilen kimlik listesine göre yazar (varsayılan hep başta).
  Future<void> reorder(List<String> ids) async {
    await db.transaction(() async {
      for (var i = 0; i < ids.length; i++) {
        await (db.update(db.wardrobes)
              ..where((w) => w.id.equals(ids[i]) & w.ownerId.equals(ownerId)))
            .write(WardrobesCompanion(sortOrder: Value(i)));
      }
    });
  }

  /// Konumu siler; içindeki kıyafetler (arşivdekiler dahil) [moveTo]
  /// konumuna (varsayılan: varsayılan dolap) taşınır. Varsayılan dolap
  /// silinemez. Taşınan kıyafet sayısını döndürür.
  Future<int> deleteLocation(String id, {String? moveTo}) async {
    final defId = await base.defaultWardrobeId();
    if (id == defId) throw StateError('Varsayılan dolap silinemez');
    final target = moveTo ?? defId;
    if (target == id) throw ArgumentError('Hedef aynı konum olamaz');
    return db.transaction(() async {
      final moved = await (db.update(db.garments)
            ..where((g) => g.wardrobeId.equals(id) & g.ownerId.equals(ownerId)))
          .write(GarmentsCompanion(
              wardrobeId: Value(target), updatedAt: Value(_utc)));
      await (db.update(db.wardrobes)
            ..where((w) => w.id.equals(id) & w.ownerId.equals(ownerId)))
          .write(WardrobesCompanion(
              deletedAt: Value(_utc), updatedAt: Value(_utc)));
      return moved;
    });
  }

  Future<void> moveGarments(Iterable<String> garmentIds, String wardrobeId) async {
    final loc = await (db.select(db.wardrobes)
          ..where((w) =>
              w.id.equals(wardrobeId) &
              w.ownerId.equals(ownerId) &
              w.deletedAt.isNull()))
        .getSingleOrNull();
    if (loc == null) throw StateError('Konum bulunamadı');
    await (db.update(db.garments)
          ..where((g) => g.id.isIn(garmentIds) & g.ownerId.equals(ownerId)))
        .write(GarmentsCompanion(
            wardrobeId: Value(wardrobeId), updatedAt: Value(_utc)));
  }

  // ───────────────────────── Bakım ─────────────────────────

  /// Gelişmiş bakım işlemi: durum geçişi (V1 durum makinesiyle) ve kayıt.
  Future<void> applyCare(String garmentId, CareAction action,
      {String? note}) async {
    final g = await (db.select(db.garments)
          ..where((x) => x.id.equals(garmentId) & x.ownerId.equals(ownerId)))
        .getSingle();
    final from = GarmentStatus.parse(g.status);
    if (!action.allowedFrom(from)) {
      throw StateError('Bu işlem şu durumda uygulanamaz: $from');
    }
    final tag = note == null || note.trim().isEmpty
        ? action.noteTag
        : '${action.noteTag} ${note.trim()}';
    final to = action.target(from);
    if (to == null) {
      await db.into(db.careEvents).insert(CareEventsCompanion.insert(
            id: newId(),
            ownerId: ownerId,
            createdAt: _utc,
            updatedAt: _utc,
            garmentId: garmentId,
            fromStatus: from.name,
            toStatus: from.name,
            atUtc: _utc,
            note: Value(tag),
          ));
    } else {
      await base.setStatus(garmentId, to, note: tag);
    }
  }

  Future<void> setCareLabel(String garmentId,
      {required List<String> symbols, String? careNote}) async {
    await (db.update(db.garments)
          ..where((x) => x.id.equals(garmentId) & x.ownerId.equals(ownerId)))
        .write(GarmentsCompanion(
      careSymbols: Value(encodeStringList(normalizeCareSymbols(symbols))),
      careNote: Value(careNote == null || careNote.trim().isEmpty
          ? null
          : careNote.trim()),
      updatedAt: Value(_utc),
    ));
  }

  // ───────────────────────── Arşiv ─────────────────────────

  Future<void> archive(Iterable<String> ids, ArchiveReason reason) async {
    await db.transaction(() async {
      for (final id in ids) {
        await base.setArchived(id, true, reason: reason.name);
      }
    });
  }

  Future<void> restore(Iterable<String> ids) async {
    await db.transaction(() async {
      for (final id in ids) {
        await base.setArchived(id, false);
      }
    });
  }

  // ───────────────────────── Elden çıkarma ─────────────────────────

  Stream<List<DisposalInfo>> watchDisposals() =>
      (db.select(db.disposalRecords)
            ..where((d) => d.ownerId.equals(ownerId) & d.deletedAt.isNull())
            ..orderBy([(d) => OrderingTerm.desc(d.createdAt)]))
          .watch()
          .map((rows) => [
                for (final r in rows)
                  DisposalInfo(
                    id: r.id,
                    garmentId: r.garmentId,
                    kind: DisposalKind.parse(r.kind),
                    status: DisposalStatus.parse(r.status),
                    createdAt: r.createdAt,
                    note: r.note,
                    doneAt: r.doneAt,
                    snapshotName:
                        decodeMap(r.garmentSnapshot)['name'] as String?,
                  ),
              ]);

  /// Listeye ekler. Aynı kıyafet aynı türde zaten listedeyse yenisi açılmaz.
  Future<String> addDisposal(String garmentId, DisposalKind kind,
      {String? note}) async {
    final g = await base.byId(garmentId);
    if (g == null) throw StateError('Kayıt bulunamadı');
    final dup = await (db.select(db.disposalRecords)
          ..where((d) =>
              d.ownerId.equals(ownerId) &
              d.garmentId.equals(garmentId) &
              d.kind.equals(kind.name) &
              d.status.equals('listed') &
              d.deletedAt.isNull()))
        .getSingleOrNull();
    if (dup != null) return dup.id;
    final id = newId();
    await db.into(db.disposalRecords).insert(DisposalRecordsCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          garmentId: garmentId,
          kind: kind.name,
          note: Value(note?.trim().isEmpty ?? true ? null : note!.trim()),
          garmentSnapshot: Value(jsonEncode({
            'name': g.name,
            'categoryId': g.categoryId,
            'colors': g.colors,
            'brand': g.brand,
          })),
        ));
    return id;
  }

  /// Tamamlandı: bağış/satış/atma → kıyafet "elden çıkarıldı" nedeniyle
  /// arşivlenir (geçmiş bozulmaz). Tamir tamamlanınca kıyafet temizlenir
  /// ve listeden çıkar.
  Future<void> completeDisposal(String id) async {
    await db.transaction(() async {
      final r = await (db.select(db.disposalRecords)
            ..where((d) => d.id.equals(id) & d.ownerId.equals(ownerId)))
          .getSingle();
      await (db.update(db.disposalRecords)..where((d) => d.id.equals(id)))
          .write(DisposalRecordsCompanion(
        status: const Value('done'),
        doneAt: Value(_utc),
        updatedAt: Value(_utc),
      ));
      final kind = DisposalKind.parse(r.kind);
      if (kind == DisposalKind.repair) {
        final g = await (db.select(db.garments)
              ..where((x) => x.id.equals(r.garmentId)))
            .getSingleOrNull();
        if (g != null && GarmentStatus.parse(g.status) == GarmentStatus.repair) {
          await base.setStatus(r.garmentId, GarmentStatus.clean,
              note: CareAction.repaired.noteTag);
        }
      } else {
        await base.setArchived(r.garmentId, true,
            reason: ArchiveReason.disposal.name);
      }
    });
  }

  Future<void> cancelDisposal(String id) =>
      (db.update(db.disposalRecords)
            ..where((d) => d.id.equals(id) & d.ownerId.equals(ownerId)))
          .write(DisposalRecordsCompanion(
        status: const Value('cancelled'),
        updatedAt: Value(_utc),
      ));

  // ───────────────────────── Giyilme kayıtları ─────────────────────────

  Future<List<WearRecord>> wears() async {
    final rows = await (db.select(db.wearEvents)
          ..where((w) => w.ownerId.equals(ownerId) & w.deletedAt.isNull()))
        .get();
    return [
      for (final r in rows)
        WearRecord(r.garmentId, r.localDate, outfitId: r.outfitId),
    ];
  }

  Stream<List<WearRecord>> watchWears() => (db.select(db.wearEvents)
        ..where((w) => w.ownerId.equals(ownerId) & w.deletedAt.isNull()))
      .watch()
      .map((rows) => [
            for (final r in rows)
              WearRecord(r.garmentId, r.localDate, outfitId: r.outfitId),
          ]);

  /// Satın alma günleri: kıyafetin alış tarihi ve alışveriş listesinde
  /// "alındı" işaretlenen kalemler (yerel gün).
  Future<List<String>> purchaseDates() async {
    final g = await (db.select(db.garments)
          ..where((x) =>
              x.ownerId.equals(ownerId) &
              x.deletedAt.isNull() &
              x.purchaseDate.isNotNull()))
        .get();
    final s = await (db.select(db.shoppingItems)
          ..where((x) =>
              x.ownerId.equals(ownerId) &
              x.deletedAt.isNull() &
              x.boughtAt.isNotNull()))
        .get();
    return [
      for (final r in g) r.purchaseDate!,
      for (final r in s) localDateKey(r.boughtAt!.toLocal()),
    ];
  }

  // ───────────────────────── Kapsül ─────────────────────────

  Stream<List<Capsule>> watchCapsules() => (db.select(db.capsules)
        ..where((c) => c.ownerId.equals(ownerId) & c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
      .watch();

  Stream<List<String>> watchCapsuleItems(String capsuleId) =>
      (db.select(db.capsuleItems)
            ..where((c) =>
                c.ownerId.equals(ownerId) &
                c.capsuleId.equals(capsuleId) &
                c.deletedAt.isNull()))
          .watch()
          .map((rows) => rows.map((r) => r.garmentId).toList());

  Future<String> createCapsule(String name,
      {int targetOutfits = 10, String? note}) async {
    if (name.trim().isEmpty) throw ArgumentError('Ad zorunludur');
    final id = newId();
    await db.into(db.capsules).insert(CapsulesCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          name: name.trim(),
          targetOutfits: Value(targetOutfits.clamp(1, 999)),
          note: Value(note),
        ));
    return id;
  }

  Future<void> updateCapsule(String id, {String? name, int? targetOutfits}) =>
      (db.update(db.capsules)
            ..where((c) => c.id.equals(id) & c.ownerId.equals(ownerId)))
          .write(CapsulesCompanion(
        name: name == null || name.trim().isEmpty
            ? const Value.absent()
            : Value(name.trim()),
        targetOutfits: targetOutfits == null
            ? const Value.absent()
            : Value(targetOutfits.clamp(1, 999)),
        updatedAt: Value(_utc),
      ));

  /// Kapsül parçalarını verilen kümeyle eşitler (idempotent).
  Future<void> setCapsuleItems(String capsuleId, Set<String> garmentIds) async {
    await db.transaction(() async {
      final cur = await (db.select(db.capsuleItems)
            ..where((c) =>
                c.ownerId.equals(ownerId) &
                c.capsuleId.equals(capsuleId) &
                c.deletedAt.isNull()))
          .get();
      final have = {for (final r in cur) r.garmentId: r.id};
      for (final e in have.entries) {
        if (!garmentIds.contains(e.key)) {
          await (db.delete(db.capsuleItems)..where((c) => c.id.equals(e.value)))
              .go();
        }
      }
      for (final g in garmentIds) {
        if (have.containsKey(g)) continue;
        await db.into(db.capsuleItems).insert(CapsuleItemsCompanion.insert(
              id: newId(),
              ownerId: ownerId,
              createdAt: _utc,
              updatedAt: _utc,
              capsuleId: capsuleId,
              garmentId: g,
            ));
      }
    });
  }

  Future<void> deleteCapsule(String id) async {
    await db.transaction(() async {
      await (db.delete(db.capsuleItems)
            ..where((c) => c.capsuleId.equals(id) & c.ownerId.equals(ownerId)))
          .go();
      await (db.update(db.capsules)
            ..where((c) => c.id.equals(id) & c.ownerId.equals(ownerId)))
          .write(CapsulesCompanion(deletedAt: Value(_utc)));
    });
  }

  // ───────────────────────── Görevler ─────────────────────────

  Stream<List<Challenge>> watchChallenges() => (db.select(db.challenges)
        ..where((c) => c.ownerId.equals(ownerId) & c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
      .watch();

  /// Görev başlatır. Aynı şablondan aktif görev varsa onu döndürür.
  Future<String> startChallenge(ChallengeTemplate t,
      {List<String> candidateIds = const []}) async {
    final active = await (db.select(db.challenges)
          ..where((c) =>
              c.ownerId.equals(ownerId) &
              c.templateKey.equals(t.key) &
              c.status.equals('active') &
              c.deletedAt.isNull()))
        .getSingleOrNull();
    if (active != null) return active.id;
    final today = now();
    final start = localDateKey(today);
    final end = localDateKey(
        DateTime(today.year, today.month, today.day + t.days - 1));
    final id = newId();
    await db.into(db.challenges).insert(ChallengesCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          templateKey: t.key,
          startDate: start,
          endDate: end,
          target: t.target,
          data: Value(jsonEncode({'candidates': candidateIds})),
        ));
    return id;
  }

  /// Aktif görevlerin ilerlemesini gerçek kayıtlardan yeniden hesaplar ve
  /// tamamlananları kaydeder. Güncellenen görev sayısını döndürür.
  Future<int> refreshChallenges() async {
    final list = await (db.select(db.challenges)
          ..where((c) =>
              c.ownerId.equals(ownerId) &
              c.status.equals('active') &
              c.deletedAt.isNull()))
        .get();
    if (list.isEmpty) return 0;
    final w = await wears();
    final p = await purchaseDates();
    var n = 0;
    for (final c in list) {
      final t = ChallengeTemplate.parse(c.templateKey);
      if (t == null) continue;
      final cand =
          (decodeMap(c.data)['candidates'] as List?)?.cast<String>() ??
              const <String>[];
      final ev = evaluateChallenge(
        template: t,
        startDate: c.startDate,
        endDate: c.endDate,
        today: now(),
        wears: w,
        candidateIds: cand,
        purchaseDates: p,
      );
      if (ev.progress == c.progress && ev.state == ChallengeState.active) {
        continue;
      }
      await (db.update(db.challenges)..where((x) => x.id.equals(c.id)))
          .write(ChallengesCompanion(
        progress: Value(ev.progress),
        status: Value(ev.state.name),
        completedAt: Value(ev.state == ChallengeState.completed ? _utc : null),
        updatedAt: Value(_utc),
      ));
      n++;
    }
    return n;
  }

  Future<void> abandonChallenge(String id) =>
      (db.update(db.challenges)
            ..where((c) => c.id.equals(id) & c.ownerId.equals(ownerId)))
          .write(ChallengesCompanion(
        status: Value(ChallengeState.abandoned.name),
        updatedAt: Value(_utc),
      ));
}

final wardrobeV2RepositoryProvider = Provider<WardrobeV2Repository>((ref) =>
    WardrobeV2Repository(
      ref.watch(databaseProvider),
      ref.watch(ownerIdProvider),
      ref.watch(clockProvider),
      ref.watch(wardrobeRepositoryProvider),
    ));

final locationsProvider = StreamProvider<List<LocationInfo>>(
    (ref) => ref.watch(wardrobeV2RepositoryProvider).watchLocations());

final wearRecordsProvider = StreamProvider<List<WearRecord>>(
    (ref) => ref.watch(wardrobeV2RepositoryProvider).watchWears());

final disposalsProvider = StreamProvider<List<DisposalInfo>>(
    (ref) => ref.watch(wardrobeV2RepositoryProvider).watchDisposals());

final capsulesProvider = StreamProvider<List<Capsule>>(
    (ref) => ref.watch(wardrobeV2RepositoryProvider).watchCapsules());

final capsuleItemsProvider = StreamProvider.family<List<String>, String>(
    (ref, id) => ref.watch(wardrobeV2RepositoryProvider).watchCapsuleItems(id));

final challengesProvider = StreamProvider<List<Challenge>>(
    (ref) => ref.watch(wardrobeV2RepositoryProvider).watchChallenges());
