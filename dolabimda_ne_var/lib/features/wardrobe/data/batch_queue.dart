import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../domain/wardrobe_models.dart';
import 'image_services.dart';
import 'photo_pipeline.dart';
import 'wardrobe_repository.dart';

enum QueueStatus {
  pending,
  ready,
  saved,
  skipped,
  failed;

  static QueueStatus parse(String s) =>
      QueueStatus.values.asNameMap()[s] ?? QueueStatus.pending;
}

/// Kuyruk öğesinin taslağı (JSON olarak saklanır).
class BatchDraft {
  const BatchDraft({
    this.categoryId,
    this.subcategoryId,
    this.name = '',
    this.colors = const [],
    this.suggestedColors = const [],
    this.suggestedCategoryId,
    this.photo,
    this.duplicateOf,
  });

  final String? categoryId;
  final String? subcategoryId;
  final String name;
  final List<String> colors;
  final List<String> suggestedColors;
  final String? suggestedCategoryId;
  final NewPhoto? photo;
  final String? duplicateOf;

  bool get canSave => categoryId != null && photo != null;

  BatchDraft copyWith({
    String? categoryId,
    String? subcategoryId,
    bool clearSub = false,
    String? name,
    List<String>? colors,
  }) => BatchDraft(
    categoryId: categoryId ?? this.categoryId,
    subcategoryId: clearSub ? null : (subcategoryId ?? this.subcategoryId),
    name: name ?? this.name,
    colors: colors ?? this.colors,
    suggestedColors: suggestedColors,
    suggestedCategoryId: suggestedCategoryId,
    photo: photo,
    duplicateOf: duplicateOf,
  );

  Map<String, dynamic> toJson() => {
    'categoryId': categoryId,
    'subcategoryId': subcategoryId,
    'name': name,
    'colors': colors,
    'suggestedColors': suggestedColors,
    'suggestedCategoryId': suggestedCategoryId,
    'duplicateOf': duplicateOf,
    if (photo != null)
      'photo': {
        'filePath': photo!.filePath,
        'thumbPath': photo!.thumbPath,
        'width': photo!.width,
        'height': photo!.height,
        'bytes': photo!.bytes,
        'bg': photo!.backgroundRemoved,
        'hash': photo!.contentHash,
      },
  };

  static BatchDraft fromJson(Map<String, dynamic> j) {
    final ph = j['photo'] as Map<String, dynamic>?;
    List<String> l(Object? v) =>
        v is List ? v.map((e) => '$e').toList() : const [];
    return BatchDraft(
      categoryId: j['categoryId'] as String?,
      subcategoryId: j['subcategoryId'] as String?,
      name: (j['name'] as String?) ?? '',
      colors: l(j['colors']),
      suggestedColors: l(j['suggestedColors']),
      suggestedCategoryId: j['suggestedCategoryId'] as String?,
      duplicateOf: j['duplicateOf'] as String?,
      photo: ph == null
          ? null
          : NewPhoto(
              filePath: ph['filePath'] as String,
              thumbPath: ph['thumbPath'] as String,
              width: ph['width'] as int,
              height: ph['height'] as int,
              bytes: ph['bytes'] as int,
              backgroundRemoved: (ph['bg'] as bool?) ?? false,
              contentHash: ph['hash'] as String?,
            ),
    );
  }
}

class QueueItem {
  const QueueItem({
    required this.id,
    required this.batchId,
    required this.sourcePath,
    required this.status,
    required this.draft,
    required this.position,
    this.error,
  });
  final String id;
  final String batchId;
  final String sourcePath;
  final QueueStatus status;
  final BatchDraft draft;
  final int position;
  final String? error;
}

/// Toplu ekleme kuyruğu. Her öğe veritabanında saklanır; uygulama kapansa
/// bile bekleyen öğeler kaldığı yerden işlenir. Öğe kimliği aynı zamanda
/// oluşturulacak kıyafetin kimliğidir (idempotency).
class BatchQueue {
  BatchQueue({
    required this.db,
    required this.ownerId,
    required this.filesDir,
    required this.now,
    required this.photos,
    required this.repo,
    required this.analysis,
  });

  final AppDatabase db;
  final String ownerId;
  final String filesDir;
  final DateTime Function() now;
  final PhotoStore photos;
  final WardrobeRepository repo;
  final ImageAnalysisService analysis;

  DateTime get _utc => now().toUtc();

  QueueItem _map(ImportQueueItem r) => QueueItem(
    id: r.id,
    batchId: r.batchId,
    sourcePath: r.sourcePath,
    status: QueueStatus.parse(r.status),
    draft: BatchDraft.fromJson(decodeMap(r.draft)),
    position: r.position,
    error: r.error,
  );

  Stream<List<QueueItem>> watch() =>
      (db.select(db.importQueueItems)
            ..where((q) => q.ownerId.equals(ownerId) & q.deletedAt.isNull())
            ..orderBy([
              (q) => OrderingTerm.asc(q.createdAt),
              (q) => OrderingTerm.asc(q.position),
            ]))
          .watch()
          .map((rows) => rows.map(_map).toList());

  Future<List<QueueItem>> items() => watch().first;

  /// Seçilen dosyaları uygulama dizinine kopyalar ve kuyruğa ekler.
  Future<String> enqueue(List<String> paths) async {
    final batchId = newId();
    final rel = p.join('import', batchId);
    await Directory(p.join(filesDir, rel)).create(recursive: true);
    var i = 0;
    for (final src in paths) {
      final id = newId();
      final ext = p.extension(src).isEmpty ? '.img' : p.extension(src);
      final destRel = p.join(rel, '$id$ext');
      await File(src).copy(p.join(filesDir, destRel));
      await db
          .into(db.importQueueItems)
          .insert(
            ImportQueueItemsCompanion.insert(
              id: id,
              ownerId: ownerId,
              createdAt: _utc,
              updatedAt: _utc,
              batchId: batchId,
              sourcePath: destRel,
              position: Value(i++),
            ),
          );
    }
    return batchId;
  }

  Future<void> _write(
    String id, {
    QueueStatus? status,
    BatchDraft? draft,
    String? error,
    bool clearError = false,
  }) {
    return (db.update(
      db.importQueueItems,
    )..where((q) => q.id.equals(id) & q.ownerId.equals(ownerId))).write(
      ImportQueueItemsCompanion(
        status: status == null ? const Value.absent() : Value(status.name),
        draft: draft == null
            ? const Value.absent()
            : Value(jsonEncode(draft.toJson())),
        error: clearError
            ? const Value(null)
            : (error == null ? const Value.absent() : Value(error)),
        updatedAt: Value(_utc),
      ),
    );
  }

  /// Bekleyen bir sonraki öğeyi işler (tek seferde bir öğe — düşük bellek).
  /// İşlenecek öğe yoksa false döner.
  Future<bool> processNext() async {
    final pending = (await items())
        .where((q) => q.status == QueueStatus.pending)
        .toList();
    if (pending.isEmpty) return false;
    await processItem(pending.first);
    return true;
  }

  Future<void> processItem(QueueItem item) async {
    try {
      final abs = p.join(filesDir, item.sourcePath);
      final staged = await photos.stageFile(abs);
      final hash = staged.photo.contentHash;
      final dup = hash == null ? null : await repo.garmentIdWithPhotoHash(hash);
      if (dup != null && dup != item.id) {
        await photos.deleteRelative(staged.relativePaths);
        await _write(
          item.id,
          status: QueueStatus.skipped,
          draft: BatchDraft(duplicateOf: dup),
          error: 'duplicate',
        );
        await _deleteSource(item);
        return;
      }
      // Aynı toplu işte aynı fotoğraf ikinci kez seçildiyse.
      final sameBatch = (await items()).where(
        (q) =>
            q.id != item.id &&
            q.status == QueueStatus.ready &&
            q.draft.photo?.contentHash == hash,
      );
      if (hash != null && sameBatch.isNotEmpty) {
        await photos.deleteRelative(staged.relativePaths);
        await _write(
          item.id,
          status: QueueStatus.skipped,
          draft: BatchDraft(duplicateOf: sameBatch.first.id),
          error: 'duplicate',
        );
        await _deleteSource(item);
        return;
      }
      final sugg = await analysis.suggestCategories(
        photos.absolute(staged.photo.filePath),
      );
      final strong = sugg.where((s) => s.strong).firstOrNull;
      String? cat, sub;
      if (strong != null) {
        final b = builtinById(strong.categoryId);
        if (b?.parent != null) {
          cat = b!.parent;
          sub = b.id;
        } else {
          cat = strong.categoryId;
        }
      }
      await _write(
        item.id,
        status: QueueStatus.ready,
        clearError: true,
        draft: BatchDraft(
          categoryId: cat,
          subcategoryId: sub,
          suggestedCategoryId: sugg.firstOrNull?.categoryId,
          suggestedColors: staged.suggestedColors,
          colors: staged.suggestedColors.take(1).toList(),
          photo: staged.photo,
        ),
      );
    } catch (e) {
      await _write(
        item.id,
        status: QueueStatus.failed,
        error: '${e.runtimeType}',
      );
    }
  }

  Future<void> updateDraft(String id, BatchDraft draft) =>
      _write(id, draft: draft);

  /// Öğeyi kıyafet olarak kaydeder (idempotent: öğe kimliği = kıyafet kimliği).
  Future<void> save(QueueItem item) async {
    final d = item.draft;
    if (!d.canSave) throw StateError('category_required');
    final hash = d.photo!.contentHash;
    if (hash != null) {
      final dup = await repo.garmentIdWithPhotoHash(hash);
      if (dup != null && dup != item.id) {
        await photos.deleteRelative([d.photo!.filePath, d.photo!.thumbPath]);
        await _write(item.id, status: QueueStatus.skipped, error: 'duplicate');
        await _deleteSource(item);
        return;
      }
    }
    await repo.create(
      GarmentModel(
        id: item.id,
        wardrobeId: '',
        categoryId: d.categoryId!,
        subcategoryId: d.subcategoryId,
        name: d.name,
        colors: d.colors,
      ),
      photo: d.photo,
    );
    await _write(item.id, status: QueueStatus.saved);
    await _deleteSource(item);
  }

  Future<void> skip(QueueItem item) async {
    if (item.status == QueueStatus.saved) return;
    final ph = item.draft.photo;
    if (ph != null) await photos.deleteRelative([ph.filePath, ph.thumbPath]);
    await _write(item.id, status: QueueStatus.skipped);
    await _deleteSource(item);
  }

  Future<void> retry(QueueItem item) =>
      _write(item.id, status: QueueStatus.pending, clearError: true);

  /// Kaydedilmemiş tüm öğeleri iptal eder.
  Future<void> cancelAll() async {
    for (final q in await items()) {
      if (q.status == QueueStatus.pending ||
          q.status == QueueStatus.ready ||
          q.status == QueueStatus.failed) {
        await skip(q);
      }
    }
  }

  /// Tamamlanmış (kaydedilmiş/atlanmış) öğeleri listeden temizler.
  Future<void> clearFinished() async {
    await (db.update(db.importQueueItems)..where(
          (q) =>
              q.ownerId.equals(ownerId) &
              q.status.isIn([QueueStatus.saved.name, QueueStatus.skipped.name]),
        ))
        .write(ImportQueueItemsCompanion(deletedAt: Value(_utc)));
  }

  Future<void> _deleteSource(QueueItem item) async {
    try {
      final f = File(p.join(filesDir, item.sourcePath));
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}

final batchQueueProvider = Provider<BatchQueue>(
  (ref) => BatchQueue(
    db: ref.watch(databaseProvider),
    ownerId: ref.watch(ownerIdProvider),
    filesDir: ref.watch(appFilesDirProvider),
    now: ref.watch(clockProvider),
    photos: ref.watch(photoStoreProvider),
    repo: ref.watch(wardrobeRepositoryProvider),
    analysis: ref.watch(imageAnalysisServiceProvider),
  ),
);

final batchQueueItemsProvider = StreamProvider<List<QueueItem>>(
  (ref) => ref.watch(batchQueueProvider).watch(),
);
