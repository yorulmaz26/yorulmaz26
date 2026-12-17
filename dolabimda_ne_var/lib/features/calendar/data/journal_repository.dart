import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/domain/outfit_models.dart';
import '../../wardrobe/data/photo_pipeline.dart';

/// Stil günlüğü kaydı. Varsayılan olarak ÖZELDİR: yalnızca bu cihazda tutulur,
/// paylaşılmaz ve analize gönderilmez.
class JournalEntryView {
  const JournalEntryView({
    required this.id,
    required this.dateKey,
    this.outfitId,
    this.photoPath,
    this.thumbPath,
    this.note,
    this.mood,
    this.outfitName = '',
    this.items = const [],
  });

  final String id;
  final String dateKey;
  final String? outfitId;
  final String? photoPath;
  final String? thumbPath;
  final String? note;
  final String? mood;

  /// Kayıt anındaki kombin görüntüsü (kombin sonradan silinse de kalır).
  final String outfitName;
  final List<OutfitSnapshot> items;

  bool get hasPhoto => photoPath != null;
}

class JournalFilter {
  const JournalFilter({this.month, this.withPhoto = false, this.mood});

  /// yyyy-MM
  final String? month;
  final bool withPhoto;
  final String? mood;

  bool matches(JournalEntryView e) =>
      (month == null || e.dateKey.startsWith(month!)) &&
      (!withPhoto || e.hasPhoto) &&
      (mood == null || e.mood == mood);
}

class JournalRepository {
  JournalRepository(this.db, this.ownerId, this.now, this.photos);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;
  final PhotoStore photos;

  DateTime get _utc => now().toUtc();

  static JournalEntryView map(JournalEntry r) {
    final snap = decodeMap(r.outfitSnapshot);
    return JournalEntryView(
      id: r.id,
      dateKey: r.localDate,
      outfitId: r.outfitId,
      photoPath: r.photoPath,
      thumbPath: r.thumbPath,
      note: r.note,
      mood: r.mood,
      outfitName: (snap['name'] as String?) ?? '',
      items: [
        for (final i in (snap['items'] as List?) ?? const [])
          OutfitSnapshot.fromJson(Map<String, dynamic>.from(i as Map))
      ],
    );
  }

  SimpleSelectStatement<$JournalEntriesTable, JournalEntry> _all() =>
      db.select(db.journalEntries)
        ..where((j) => j.ownerId.equals(ownerId) & j.deletedAt.isNull())
        ..orderBy([
          (j) => OrderingTerm.desc(j.localDate),
          (j) => OrderingTerm.desc(j.createdAt),
        ]);

  Stream<List<JournalEntryView>> watchAll() =>
      _all().watch().map((l) => l.map(map).toList());

  Future<List<JournalEntryView>> all() async =>
      (await _all().get()).map(map).toList();

  Future<String> _snapshot(String? outfitId) async {
    if (outfitId == null) return '{}';
    final o = await OutfitRepository(db, ownerId, now).byId(outfitId);
    if (o == null) return '{}';
    return jsonEncode({
      'name': o.name,
      'items': [
        for (final i in o.ordered)
          OutfitSnapshot(
            name: i.name,
            categoryId: i.categoryId,
            slot: i.slot,
            colors: i.colors,
            thumbPath: i.thumbPath,
          ).toJson()
      ],
    });
  }

  /// Yeni kayıt. Fotoğraf, kullanıcı önizlemeyi onayladıktan sonra verilir.
  Future<String> add({
    required String dateKey,
    String? outfitId,
    StagedPhoto? photo,
    String? note,
    String? mood,
  }) async {
    if (!isValidLocalDateKey(dateKey)) throw ArgumentError('Geçersiz gün');
    final n = note?.trim();
    if (outfitId == null && photo == null && (n == null || n.isEmpty)) {
      throw ArgumentError('Boş günlük kaydı');
    }
    final id = newId();
    await db.into(db.journalEntries).insert(JournalEntriesCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          localDate: dateKey,
          outfitId: Value(outfitId),
          photoPath: Value(photo?.photo.filePath),
          thumbPath: Value(photo?.photo.thumbPath),
          note: Value(n == null || n.isEmpty ? null : n),
          mood: Value(mood),
          outfitSnapshot: Value(await _snapshot(outfitId)),
        ));
    return id;
  }

  Future<void> updateNote(String id, {String? note, String? mood}) async {
    final n = note?.trim();
    await (db.update(db.journalEntries)
          ..where((j) => j.id.equals(id) & j.ownerId.equals(ownerId)))
        .write(JournalEntriesCompanion(
      note: Value(n == null || n.isEmpty ? null : n),
      mood: Value(mood),
      updatedAt: Value(_utc),
    ));
  }

  /// Kaydı siler; fotoğraf dosyaları da cihazdan silinir.
  Future<void> delete(String id) async {
    final r = await (db.select(db.journalEntries)
          ..where((j) => j.id.equals(id) & j.ownerId.equals(ownerId)))
        .getSingleOrNull();
    if (r == null) return;
    await (db.update(db.journalEntries)..where((j) => j.id.equals(id))).write(
        JournalEntriesCompanion(
            deletedAt: Value(_utc),
            updatedAt: Value(_utc),
            photoPath: const Value(null),
            thumbPath: const Value(null)));
    await photos.deleteRelative([
      if (r.photoPath != null) r.photoPath!,
      if (r.thumbPath != null) r.thumbPath!,
    ]);
  }
}

final journalRepositoryProvider = Provider<JournalRepository>((ref) =>
    JournalRepository(ref.watch(databaseProvider), ref.watch(ownerIdProvider),
        ref.watch(clockProvider), ref.watch(photoStoreProvider)));

final journalEntriesProvider = StreamProvider<List<JournalEntryView>>(
    (ref) => ref.watch(journalRepositoryProvider).watchAll());
