import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../common/garment_match.dart';

/// İlham kartı. Parçalar kullanıcı tarafından işaretlenir ve doğrulanır;
/// uygulamada görsel tanıma modeli yoktur.
class InspirationModel {
  const InspirationModel({
    this.id = '',
    this.photoPath,
    this.thumbPath,
    this.sourceUrl,
    this.note,
    this.pieces = const [],
    this.createdAt,
  });
  final String id;
  final String? photoPath; // göreli
  final String? thumbPath; // göreli
  final String? sourceUrl;
  final String? note;
  final List<PieceSpec> pieces;
  final DateTime? createdAt;

  bool get isEmpty =>
      photoPath == null && (note ?? '').trim().isEmpty && pieces.isEmpty;
}

/// "Gardırobumda bu kombin var mı?" sonucu.
class LookMatch {
  const LookMatch(this.matches);

  /// Parça sırasıyla eşleşmeler (boş liste → eksik).
  final List<({PieceSpec piece, List<GarmentMatch> matches})> matches;

  List<PieceSpec> get missing =>
      [for (final m in matches) if (m.matches.isEmpty) m.piece];
  int get haveCount => matches.where((m) => m.matches.isNotEmpty).length;

  /// Tüm parçalar için en az bir benzer parça varsa true. Parça yoksa false.
  bool get complete => matches.isNotEmpty && missing.isEmpty;
}

LookMatch matchLook(
  List<PieceSpec> pieces,
  List<GarmentModel> garments, {
  required Map<String, OutfitSlot> slotOfCategory,
  required TopLevelOf topLevelOf,
}) =>
    LookMatch([
      for (final p in pieces)
        (
          piece: p,
          matches: similarPieces(p, garments,
              slotOfCategory: slotOfCategory, topLevelOf: topLevelOf),
        ),
    ]);

class InspirationRepository {
  InspirationRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  DateTime get _utc => now().toUtc();

  static InspirationModel map(Inspiration r) {
    List<PieceSpec> pieces = const [];
    try {
      final j = jsonDecode(r.items);
      if (j is List) pieces = [for (final x in j) ?PieceSpec.fromJson(x)];
    } catch (_) {}
    return InspirationModel(
      id: r.id,
      photoPath: r.photoPath,
      thumbPath: r.thumbPath,
      sourceUrl: r.sourceUrl,
      note: r.note,
      pieces: pieces,
      createdAt: r.createdAt,
    );
  }

  InspirationsCompanion _c(InspirationModel m) {
    if (m.isEmpty) throw ArgumentError('Boş ilham kaydedilemez');
    final url = m.sourceUrl?.trim();
    if (url != null && url.isNotEmpty && !isSafeProductUrl(url)) {
      throw ArgumentError('Geçersiz bağlantı');
    }
    final note = m.note?.trim();
    return InspirationsCompanion(
      photoPath: Value(m.photoPath),
      thumbPath: Value(m.thumbPath),
      sourceUrl: Value(url == null || url.isEmpty ? null : url),
      note: Value(note == null || note.isEmpty ? null : note),
      items: Value(jsonEncode([for (final p in m.pieces) p.toJson()])),
    );
  }

  Stream<List<InspirationModel>> watchAll() => (db.select(db.inspirations)
        ..where((x) => x.ownerId.equals(ownerId) & x.deletedAt.isNull())
        ..orderBy([(x) => OrderingTerm.desc(x.createdAt)]))
      .watch()
      .map((rows) => rows.map(map).toList());

  Stream<InspirationModel?> watchById(String id) => (db.select(db.inspirations)
        ..where((x) =>
            x.id.equals(id) & x.ownerId.equals(ownerId) & x.deletedAt.isNull()))
      .watchSingleOrNull()
      .map((r) => r == null ? null : map(r));

  Future<String> add(InspirationModel m) async {
    final id = newId();
    await db.into(db.inspirations).insert(_c(m).copyWith(
          id: Value(id),
          ownerId: Value(ownerId),
          createdAt: Value(_utc),
          updatedAt: Value(_utc),
        ));
    return id;
  }

  Future<void> update(InspirationModel m) async {
    final cur = await (db.select(db.inspirations)
          ..where((x) => x.id.equals(m.id) & x.ownerId.equals(ownerId)))
        .getSingle();
    await (db.update(db.inspirations)
          ..where((x) => x.id.equals(m.id) & x.ownerId.equals(ownerId)))
        .write(_c(m).copyWith(
      updatedAt: Value(_utc),
      revision: Value(cur.revision + 1),
    ));
  }

  /// Yumuşak siler; fotoğraf dosyalarının yolları döner (çağıran siler).
  Future<List<String>> delete(String id) async {
    final r = await (db.select(db.inspirations)
          ..where((x) => x.id.equals(id) & x.ownerId.equals(ownerId)))
        .getSingleOrNull();
    if (r == null) return const [];
    await (db.update(db.inspirations)..where((x) => x.id.equals(id))).write(
        InspirationsCompanion(
            deletedAt: Value(_utc),
            updatedAt: Value(_utc),
            photoPath: const Value(null),
            thumbPath: const Value(null)));
    return [?r.photoPath, ?r.thumbPath];
  }
}

final inspirationRepositoryProvider = Provider<InspirationRepository>((ref) =>
    InspirationRepository(ref.watch(databaseProvider), ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final inspirationsProvider = StreamProvider<List<InspirationModel>>(
    (ref) => ref.watch(inspirationRepositoryProvider).watchAll());

final inspirationProvider = StreamProvider.family<InspirationModel?, String>(
    (ref, id) => ref.watch(inspirationRepositoryProvider).watchById(id));
