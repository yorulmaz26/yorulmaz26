import 'dart:io';

import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/batch_queue.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/image_services.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/photo_pipeline.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/shopping_transfer.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../helpers/test_app.dart';
import 'wardrobe_test_utils.dart';

DateTime fixedNow() => DateTime(2026, 6, 1, 10);

void main() {
  late AppDatabase db;
  late String filesDir;
  setUp(() {
    db = memoryDb();
    filesDir = Directory.systemTemp.createTempSync('dnv_repo_').path;
  });
  tearDown(() => db.close());

  WardrobeRepository repo(String owner) =>
      WardrobeRepository(db, owner, fixedNow);

  const base = GarmentModel(
    id: '',
    wardrobeId: '',
    categoryId: 'cat.tops',
    noPhoto: true,
  );

  test(
    'sahip izolasyonu: B, A\'nın kıyafetlerini göremez/değiştiremez',
    () async {
      final a = repo('owner-a'), b = repo('owner-b');
      await a.ensureSeed();
      await b.ensureSeed();
      final id = await a.create(base.copyWith(name: 'A gömleği'));
      expect((await a.all()).map((g) => g.id), [id]);
      expect(await b.all(), isEmpty);
      expect(await b.byId(id), isNull);
      await b.setFavorite(id, true);
      expect((await a.byId(id))!.favorite, isFalse);
      final aItem = (await a.byId(id))!;
      expect(() => b.update(aItem), throwsStateError);
      await b.delete(id);
      expect(await a.byId(id), isNotNull);
      // Yerleşik kategoriler herkese görünür, özel kategori yalnız sahibine.
      final custom = await a.addCustomCategory(
        'Kimono',
        slot: OutfitSlot.outer,
      );
      expect((await a.categories()).any((c) => c.id == custom), isTrue);
      expect((await b.categories()).any((c) => c.id == custom), isFalse);
      expect((await b.categories()).any((c) => c.id == 'cat.dresses'), isTrue);
    },
  );

  test('ensureSeed idempotent ve özel kategori adı tekrarlanmaz', () async {
    final a = repo('o');
    final w1 = await a.ensureSeed();
    final w2 = await a.ensureSeed();
    expect(w1, w2);
    final c1 = await a.addCustomCategory('Kimono', slot: OutfitSlot.outer);
    final c2 = await a.addCustomCategory(' kimono ', slot: OutfitSlot.outer);
    expect(c1, c2);
  });

  test('kategori ve fotoğraf/görselsiz tercih zorunlu', () async {
    final a = repo('o');
    await a.ensureSeed();
    expect(() => a.create(base.copyWith(categoryId: '')), throwsArgumentError);
    expect(
      () => a.create(
        const GarmentModel(id: '', wardrobeId: '', categoryId: 'cat.tops'),
      ),
      throwsArgumentError,
    );
  });

  test(
    'durum geçişleri bakım kaydı üretir; geçersiz geçiş reddedilir',
    () async {
      final a = repo('o');
      await a.ensureSeed();
      final id = await a.create(base);
      await expectLater(
        a.setStatus(id, GarmentStatus.laundry),
        throwsStateError,
      );
      await a.setStatus(id, GarmentStatus.dirty);
      await a.setStatus(id, GarmentStatus.laundry);
      expect((await a.byId(id))!.status, GarmentStatus.laundry);
      final events = await a.watchCareEvents().first;
      expect(events.length, 2);
    },
  );

  test('silme kombin anlık görüntüsünü ve küçük resmini korur', () async {
    final a = repo('o');
    await a.ensureSeed();
    final store = PhotoStore(
      filesDir: filesDir,
      ownerId: 'o',
      processor: syncProcessor,
    );
    final staged = await store.stageFile(writeTemp(syntheticJpeg()));
    final id = await a.create(
      base.copyWith(noPhoto: false),
      photo: staged.photo,
    );
    final t = fixedNow().toUtc();
    await db
        .into(db.outfitItems)
        .insert(
          OutfitItemsCompanion.insert(
            id: 'oi1',
            ownerId: 'o',
            createdAt: t,
            updatedAt: t,
            outfitId: 'outfit1',
            garmentId: Value(id),
            slot: 'top',
            snapshot: Value(
              '{"name":"Gömlek","thumbPath":"${staged.photo.thumbPath}"}',
            ),
          ),
        );
    expect(await a.outfitUsageCount(id), 1);
    final removed = await a.delete(id);
    expect(removed, contains(staged.photo.filePath));
    expect(removed, isNot(contains(staged.photo.thumbPath)));
    expect(await a.byId(id), isNull);
    final item = await (db.select(db.outfitItems)).getSingle();
    expect(item.snapshot, contains('Gömlek'));
  });

  test('giyilme sayısı WearEvent üzerinden', () async {
    final a = repo('o');
    await a.ensureSeed();
    final id = await a.create(base);
    final t = fixedNow().toUtc();
    for (final d in ['2026-05-01', '2026-05-02']) {
      await db
          .into(db.wearEvents)
          .insert(
            WearEventsCompanion.insert(
              id: 'w$d',
              ownerId: 'o',
              createdAt: t,
              updatedAt: t,
              garmentId: id,
              localDate: d,
              wornAtUtc: t,
              dedupeKey: 'k$d',
            ),
          );
    }
    expect((await a.byId(id))!.wearCount, 2);
  });

  test('alışverişten aktarım: ön bilgi ve alındı işareti', () async {
    final t = fixedNow().toUtc();
    await db
        .into(db.shoppingItems)
        .insert(
          ShoppingItemsCompanion.insert(
            id: 's1',
            ownerId: 'o',
            createdAt: t,
            updatedAt: t,
            name: 'Trençkot',
            categoryId: const Value('cat.outerwear.trench'),
            estPriceMinor: const Value(150000),
            currency: const Value('TRY'),
          ),
        );
    final tr = ShoppingTransfer(db, 'o', fixedNow);
    expect((await tr.item('s1'))!.name, 'Trençkot');
    expect(await ShoppingTransfer(db, 'other', fixedNow).item('s1'), isNull);
    await tr.markTransferred('s1', 'g1');
    final row = await tr.item('s1');
    expect(row!.bought, isTrue);
    expect(row.transferredGarmentId, 'g1');
    expect(await tr.defaultCurrency(), 'TRY');
  });

  group('toplu ekleme kuyruğu', () {
    BatchQueue queue(String owner, {ImageAnalysisService? analysis}) {
      final r = repo(owner);
      return BatchQueue(
        db: db,
        ownerId: owner,
        filesDir: filesDir,
        now: fixedNow,
        photos: PhotoStore(
          filesDir: filesDir,
          ownerId: owner,
          processor: syncProcessor,
        ),
        repo: r,
        analysis: analysis ?? NoopImageAnalysisService(),
      );
    }

    test('aynı fotoğraf iki kez parça oluşturmaz; kayıt idempotent', () async {
      await repo('o').ensureSeed();
      final red = writeTemp(syntheticJpeg(), name: 'a.jpg');
      final red2 = writeTemp(syntheticJpeg(), name: 'b.jpg'); // aynı içerik
      final blue = writeTemp(
        syntheticJpeg(garment: img.ColorRgb8(30, 60, 200)),
        name: 'c.jpg',
      );
      final q = queue(
        'o',
        analysis: FakeAnalysis(const [
          CategorySuggestion('cat.bottoms.jeans', 0.9, 'Jeans'),
        ]),
      );
      await q.enqueue([red, red2, blue]);
      while (await q.processNext()) {}
      var items = await q.items();
      expect(items.where((i) => i.status == QueueStatus.ready).length, 2);
      final dup = items.firstWhere((i) => i.status == QueueStatus.skipped);
      expect(dup.error, 'duplicate');
      // Güçlü öneri alt kategoriyi önceden seçer (kullanıcı değiştirebilir).
      final ready = items.firstWhere((i) => i.status == QueueStatus.ready);
      expect(ready.draft.categoryId, 'cat.bottoms');
      expect(ready.draft.subcategoryId, 'cat.bottoms.jeans');
      await q.save(ready);
      await q.save(ready); // tekrar: yeni kayıt yok
      expect((await repo('o').all()).length, 1);
      expect((await repo('o').all()).single.id, ready.id);
      // Aynı fotoğraf yeni bir toplu işte tekrar seçilirse atlanır.
      final before = items.map((i) => i.id).toSet();
      await q.enqueue([writeTemp(syntheticJpeg(), name: 'd.jpg')]);
      while (await q.processNext()) {}
      items = await q.items();
      final again = items.firstWhere((i) => !before.contains(i.id));
      expect(again.status, QueueStatus.skipped);
      expect(again.draft.duplicateOf, ready.id);
      expect((await repo('o').all()).length, 1);
    });

    test(
      'kategorisiz öğe kaydedilemez; uygulama yeniden açılınca devam',
      () async {
        await repo('o').ensureSeed();
        final q1 = queue('o');
        await q1.enqueue([writeTemp(syntheticJpeg(), name: 'x.jpg')]);
        // "Yeniden başlatma": yeni kuyruk nesnesi, aynı veritabanı.
        final q2 = queue('o');
        expect((await q2.items()).single.status, QueueStatus.pending);
        while (await q2.processNext()) {}
        final it = (await q2.items()).single;
        expect(it.status, QueueStatus.ready);
        expect(it.draft.categoryId, isNull);
        expect(() => q2.save(it), throwsStateError);
        await q2.updateDraft(it.id, it.draft.copyWith(categoryId: 'cat.tops'));
        await q2.save((await q2.items()).single);
        expect((await q2.items()).single.status, QueueStatus.saved);
        // Başka sahip bu kuyruğu görmez.
        expect(await queue('other').items(), isEmpty);
      },
    );

    test(
      'bozuk dosya başarısız olur, yeniden denenebilir, iptal edilebilir',
      () async {
        await repo('o').ensureSeed();
        final q = queue('o');
        final bad = File(
          '${Directory.systemTemp.createTempSync().path}/bad.jpg',
        )..writeAsStringSync('not an image');
        await q.enqueue([bad.path]);
        while (await q.processNext()) {}
        var it = (await q.items()).single;
        expect(it.status, QueueStatus.failed);
        await q.retry(it);
        expect((await q.items()).single.status, QueueStatus.pending);
        await q.cancelAll();
        it = (await q.items()).single;
        expect(it.status, QueueStatus.skipped);
        await q.clearFinished();
        expect(await q.items(), isEmpty);
      },
    );
  });
}
