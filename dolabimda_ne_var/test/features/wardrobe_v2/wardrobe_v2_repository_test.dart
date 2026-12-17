import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/auth/data/guest_migration_service.dart';
import 'package:dolabimda_ne_var/features/profile/data/local_data_service.dart';
import 'package:dolabimda_ne_var/features/sizes/data/body_sizes_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/import_service.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_v2_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_v2_models.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../helpers/test_app.dart';

const owner = 'owner-a';

class Env {
  Env(this.db, this.dir) {
    base = WardrobeRepository(db, owner, () => now);
    v2 = WardrobeV2Repository(db, owner, () => now, base);
  }
  final AppDatabase db;
  final String dir;
  DateTime now = DateTime(2026, 12, 17, 10);
  late final WardrobeRepository base;
  late final WardrobeV2Repository v2;

  Future<String> garment(String cat, {String name = '', String? color}) =>
      base.create(GarmentModel(
        id: '',
        wardrobeId: '',
        categoryId: cat,
        name: name,
        noPhoto: true,
        colors: color == null ? const [] : [color],
      ));

  Future<void> wear(String garmentId, String day) => db.customStatement(
        'INSERT INTO wear_events (id, owner_id, created_at, updated_at, revision, garment_id, local_date, worn_at_utc, dedupe_key) '
        "VALUES (?, ?, '2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z', 1, ?, ?, '2026-01-01T00:00:00.000Z', ?)",
        ['w-$garmentId-$day', owner, garmentId, day, 'dk-$garmentId-$day'],
      );

  Future<int> count(String table, [String o = owner]) async =>
      (await db.customSelect('SELECT COUNT(*) AS c FROM $table WHERE owner_id = ?',
              variables: [Variable.withString(o)]).getSingle())
          .data['c'] as int;
}

Future<Env> setup() async {
  final db = memoryDb();
  addTearDown(db.close);
  final e = Env(db, Directory.systemTemp.createTempSync('dnv_v2_').path);
  await e.base.ensureSeed();
  return e;
}

void main() {
  test('konum silinince kıyafetler varsayılan dolaba taşınır; varsayılan silinemez',
      () async {
    final e = await setup();
    final home = await e.v2.addLocation('Yazlık', kind: LocationKind.home);
    final g = await e.garment('cat.tops');
    await e.v2.moveGarments([g], home);
    var locs = await e.v2.locations();
    expect(locs.length, 2);
    expect(locs.firstWhere((l) => l.id == home).itemCount, 1);
    final moved = await e.v2.deleteLocation(home);
    expect(moved, 1);
    locs = await e.v2.locations();
    expect(locs.length, 1);
    expect((await e.base.byId(g))!.wardrobeId, locs.single.id);
    expect(() => e.v2.deleteLocation(locs.single.id), throwsStateError);
  });

  test('bakım: ütü durum değiştirmez ama kaydedilir; yıkama durum makinesine uyar',
      () async {
    final e = await setup();
    final g = await e.garment('cat.tops');
    await e.v2.applyCare(g, CareAction.iron);
    expect((await e.base.byId(g))!.status, GarmentStatus.clean);
    expect(() => e.v2.applyCare(g, CareAction.wash), throwsStateError);
    await e.base.setStatus(g, GarmentStatus.dirty);
    await e.v2.applyCare(g, CareAction.dryClean);
    expect((await e.base.byId(g))!.status, GarmentStatus.laundry);
    final log = await e.base.watchCareEvents(garmentId: g).first;
    expect(log.map((c) => CareAction.fromNote(c.note)).whereType<CareAction>(),
        containsAll([CareAction.iron, CareAction.dryClean]));
    await e.v2.setCareLabel(g, symbols: ['wash_30', 'no_wash', 'no_iron'], careNote: ' ters yıka ');
    final saved = (await e.base.byId(g))!;
    expect(saved.careSymbols, ['no_wash', 'no_iron']);
    expect(saved.careNote, 'ters yıka');
  });

  test('arşiv nedeni kaydedilir, geri yüklemede temizlenir', () async {
    final e = await setup();
    final g = await e.garment('cat.tops');
    await e.v2.archive([g], ArchiveReason.season);
    var m = (await e.base.byId(g))!;
    expect(m.archived, isTrue);
    expect(m.archiveReason, 'season');
    await e.v2.restore([g]);
    m = (await e.base.byId(g))!;
    expect(m.archived, isFalse);
    expect(m.archiveReason, isNull);
  });

  test('elden çıkarma: tekrar listelenmez; tamamlanınca arşivlenir', () async {
    final e = await setup();
    final g = await e.garment('cat.tops', name: 'Eski kazak');
    final id1 = await e.v2.addDisposal(g, DisposalKind.donate);
    final id2 = await e.v2.addDisposal(g, DisposalKind.donate);
    expect(id1, id2);
    await e.v2.completeDisposal(id1);
    final m = (await e.base.byId(g))!;
    expect(m.archived, isTrue);
    expect(m.archiveReason, 'disposal');
    final list = await e.v2.watchDisposals().first;
    expect(list.single.status, DisposalStatus.done);
    expect(list.single.snapshotName, 'Eski kazak');

    // Tamir: tamamlanınca temiz olur, arşivlenmez.
    final r = await e.garment('cat.tops');
    await e.base.setStatus(r, GarmentStatus.repair);
    final rid = await e.v2.addDisposal(r, DisposalKind.repair);
    await e.v2.completeDisposal(rid);
    final rm = (await e.base.byId(r))!;
    expect(rm.status, GarmentStatus.clean);
    expect(rm.archived, isFalse);
  });

  test('kapsül parçaları idempotent eşitlenir', () async {
    final e = await setup();
    final a = await e.garment('cat.tops');
    final b = await e.garment('cat.bottoms');
    final c = await e.v2.createCapsule('Ofis', targetOutfits: 5);
    await e.v2.setCapsuleItems(c, {a, b});
    await e.v2.setCapsuleItems(c, {a, b});
    expect(await e.count('capsule_items'), 2);
    await e.v2.setCapsuleItems(c, {a});
    expect(await e.v2.watchCapsuleItems(c).first, [a]);
    await e.v2.deleteCapsule(c);
    expect(await e.v2.watchCapsules().first, isEmpty);
  });

  test('görev ilerlemesi gerçek giyilme kaydından güncellenir', () async {
    final e = await setup();
    final a = await e.garment('cat.tops');
    final b = await e.garment('cat.bottoms');
    await e.v2.startChallenge(ChallengeTemplate.sevenDays);
    // Aynı şablon ikinci kez başlatılmaz.
    await e.v2.startChallenge(ChallengeTemplate.sevenDays);
    expect(await e.count('challenges'), 1);
    await e.wear(a, '2026-12-17');
    e.now = DateTime(2026, 12, 18, 10);
    await e.wear(b, '2026-12-18');
    await e.v2.refreshChallenges();
    final ch = (await e.v2.watchChallenges().first).single;
    expect(ch.progress, 2);
    expect(ch.status, 'active');
    expect(ch.endDate, '2026-12-30');
  });

  test('beden rehberi: ölçü geçmişi, geçersiz değer reddi, genel beden özeti', () async {
    final e = await setup();
    final r = BodySizesRepository(e.db, owner, () => e.now);
    await r.setMeasurement('waist', 70, 'cm');
    await r.setMeasurement('waist', 72, 'cm');
    expect((await r.watchMeasurements().first)['waist']!.value, 72);
    expect(() => r.setMeasurement('waist', -1, 'cm'), throwsArgumentError);
    await r.clearMeasurement('waist');
    expect(await r.watchMeasurements().first, isEmpty);
    await r.addBrandSize(size: 'M', categoryId: 'cat.tops', fit: SizeFit.good);
    await r.addBrandSize(size: 'M', categoryId: 'cat.tops', brand: 'X');
    await r.addBrandSize(size: 'L', categoryId: 'cat.tops', fit: SizeFit.large);
    final list = await r.watchBrandSizes().first;
    expect(usualSize(list, categoryId: 'cat.tops'), 'M');
    expect(usualSize(list, categoryId: 'cat.shoes'), isNull);
    expect(convertLength(2.54, 'cm', 'in'), closeTo(1, 1e-9));
  });

  group('dışa aktarma / içe aktarma / silme', () {
    test('V2 tabloları dışa aktarımda ve yerel silmede yer alır', () async {
      final e = await setup();
      final svc = LocalDataService(e.db, e.dir, NoopLocalNotifications(), () => e.now);
      await BodySizesRepository(e.db, owner, () => e.now).setMeasurement('chest', 90, 'cm');
      final c = await e.v2.createCapsule('K');
      await e.v2.setCapsuleItems(c, {await e.garment('cat.tops')});
      final out = await svc.exportData(owner);
      final tables = out['tables']! as Map;
      expect((tables['body_sizes'] as List).length, 1);
      expect((tables['capsules'] as List).length, 1);
      expect((tables['capsule_items'] as List).length, 1);
      for (final t in ['trips', 'journal_entries', 'disposal_records', 'challenges']) {
        expect(tables.containsKey(t), isTrue, reason: t);
      }
      await svc.deleteLocalData(owner);
      for (final t in ownerScopedTables) {
        expect(await e.count(t), 0, reason: t);
      }
    });

    test('kendi dışa aktarımını içe aktarma: önizleme, ekleme, tekrar ekleme yok', () async {
      final e = await setup();
      final svc = LocalDataService(e.db, e.dir, NoopLocalNotifications(), () => e.now);
      final g = await e.garment('cat.tops', name: 'Gömlek');
      await e.base.addCustomCategory('Kimono', slot: OutfitSlot.outer);
      final loc = await e.v2.addLocation('Depo', kind: LocationKind.storage);
      await e.v2.moveGarments([g], loc);
      await e.wear(g, '2026-12-01');
      final json = jsonEncode(await svc.exportData(owner));

      // Başka bir cihaz/sahip: aynı veritabanında farklı sahip.
      final other = ImportService(e.db, 'owner-b', e.dir,
          WardrobeRepository(e.db, 'owner-b', () => e.now));
      // Aynı kimlikler zaten (owner-a'da) var → hepsi atlanır (sızıntı yok).
      final p0 = await other.preview(json);
      expect(p0.valid, isTrue);
      expect(p0.added['garments'] ?? 0, 0);

      // Yerel veriyi sil, sonra geri yükle.
      await svc.deleteLocalData(owner);
      final imp = ImportService(e.db, owner, e.dir, e.base);
      final p = await imp.preview(json);
      expect(p.added['garments'], 1);
      expect(p.added['wear_events'], 1);
      expect(await e.count('garments'), 0, reason: 'önizleme yazmaz');
      final r = await imp.apply(json);
      expect(r.totalAdded, p.totalAdded);
      expect(await e.count('garments'), 1);
      expect(await e.count('wear_events'), 1);
      final back = (await e.base.byId(g))!;
      expect(back.name, 'Gömlek');
      expect(back.noPhoto, isTrue);
      // Konum korunur.
      expect((await e.v2.locations()).any((l) => l.id == back.wardrobeId && l.name == 'Depo'),
          isTrue);
      // İkinci kez: yeni kayıt yok.
      final again = await imp.apply(json);
      expect(again.totalAdded, 0);
      expect(again.totalSkipped, greaterThan(0));
      expect(await e.count('garments'), 1);
      expect(await e.count('categories'), 1);
    });

    test('geçersiz dosyalar reddedilir', () async {
      final e = await setup();
      final imp = ImportService(e.db, owner, e.dir, e.base);
      expect((await imp.preview('nope')).errorKey, 'import.error.not_json');
      expect((await imp.preview('{"format":"x"}')).errorKey, 'import.error.format');
      expect(
          (await imp.preview(jsonEncode({
            'format': ImportService.exportFormat,
            'schemaVersion': 99,
            'tables': {},
          })))
              .errorKey,
          'import.error.newer');
    });
  });

  test('misafir aktarımı: ek konumlar ve V2 kayıtları hesaba geçer', () async {
    final e = await setup();
    final loc = await e.v2.addLocation('Ev 2');
    final g = await e.garment('cat.tops');
    await e.v2.moveGarments([g], loc);
    final c = await e.v2.createCapsule('K');
    await e.v2.setCapsuleItems(c, {g});
    final acc = WardrobeRepository(e.db, 'acc', () => e.now);
    await acc.ensureSeed();
    final svc = LocalDataService(e.db, e.dir, NoopLocalNotifications(), () => e.now);
    await GuestMigrationService(e.db, svc).migrate(from: owner, to: 'acc');
    expect(await e.count('capsules'), 0);
    expect(await e.count('capsules', 'acc'), 1);
    expect(await e.count('capsule_items', 'acc'), 1);
    final accLocs = await WardrobeV2Repository(e.db, 'acc', () => e.now, acc).locations();
    expect(accLocs.length, 2, reason: 'varsayılan birleşir, ek konum korunur');
    expect((await acc.byId(g))!.wardrobeId, loc);
  });

  test('misafir aktarımı: valiz, ilham (+fotoğraf), günlük, geri bildirim; '
      'misafir silinince taşınan fotoğraf korunur', () async {
    final e = await setup();
    const ts = "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z', 1";
    final g = await e.garment('cat.tops');
    final rel = p.join('photos', owner, 'insp.jpg');
    File(p.join(e.dir, rel))
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    final orphan = File(p.join(e.dir, 'photos', owner, 'tmp.jpg'))..writeAsBytesSync([9]);
    await e.db.customStatement(
        "INSERT INTO trips (id, owner_id, created_at, updated_at, revision, name, start_date, end_date, kind) VALUES ('t1', ?, $ts, 'Tatil', '2026-07-01', '2026-07-05', 'beach')",
        [owner]);
    await e.db.customStatement(
        "INSERT INTO packing_items (id, owner_id, created_at, updated_at, revision, trip_id, garment_id, kind) VALUES ('pk1', ?, $ts, 't1', ?, 'garment')",
        [owner, g]);
    await e.db.customStatement(
        "INSERT INTO inspirations (id, owner_id, created_at, updated_at, revision, photo_path) VALUES ('i1', ?, $ts, ?)",
        [owner, rel]);
    await e.db.customStatement(
        "INSERT INTO journal_entries (id, owner_id, created_at, updated_at, revision, local_date, photo_path) VALUES ('j1', ?, $ts, '2026-12-01', ?)",
        [owner, rel]);
    await e.db.customStatement(
        "INSERT INTO suggestion_feedbacks (id, owner_id, created_at, updated_at, revision, piece_hash, verdict) VALUES ('f1', ?, $ts, 'h', 'like')",
        [owner]);
    final svc = LocalDataService(e.db, e.dir, NoopLocalNotifications(), () => e.now);
    expect(await svc.hasData(owner), isTrue);
    final exported = await svc.exportData(owner);
    final tables = exported['tables'] as Map;
    for (final t in ['trips', 'packing_items', 'inspirations', 'journal_entries', 'suggestion_feedbacks']) {
      expect((tables[t] as List).length, 1, reason: t);
    }
    expect((await svc.photoFiles(owner)).map((f) => f.path), contains(endsWith('insp.jpg')));

    final acc = WardrobeRepository(e.db, 'acc', () => e.now);
    await acc.ensureSeed();
    await GuestMigrationService(e.db, svc).migrate(from: owner, to: 'acc');
    for (final t in ['trips', 'packing_items', 'inspirations', 'journal_entries', 'suggestion_feedbacks']) {
      expect(await e.count(t), 0, reason: t);
      expect(await e.count(t, 'acc'), 1, reason: t);
    }
    // Misafirin yerel verisi silinir: hesaba geçen fotoğraf korunur.
    await svc.deleteLocalData(owner);
    expect(File(p.join(e.dir, rel)).existsSync(), isTrue);
    expect(orphan.existsSync(), isFalse);
    // Hesap silinince fotoğraf da gider.
    await svc.deleteLocalData('acc');
    expect(File(p.join(e.dir, rel)).existsSync(), isFalse);
  });
}
