import 'dart:io';

import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/auth/data/guest_migration_service.dart';
import 'package:dolabimda_ne_var/features/profile/data/local_data_service.dart';
import 'package:dolabimda_ne_var/features/profile/data/user_prefs_repository.dart';
import 'package:dolabimda_ne_var/features/shopping/data/shopping_repository.dart';
import 'package:dolabimda_ne_var/features/shopping/domain/shopping_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

DateTime now() => DateTime(2026, 6, 1, 10);

const base =
    GarmentModel(id: '', wardrobeId: '', categoryId: 'cat.tops', noPhoto: true);

NewPhoto photo(String hash) => NewPhoto(
    filePath: 'photos/x/$hash.jpg',
    thumbPath: 'photos/x/${hash}_t.jpg',
    width: 10,
    height: 10,
    bytes: 100,
    contentHash: hash);

void main() {
  late AppDatabase db;
  late GuestMigrationService svc;
  late String dir;
  setUp(() {
    db = memoryDb();
    dir = Directory.systemTemp.createTempSync('dnv_mig_').path;
    svc = GuestMigrationService(
        db, LocalDataService(db, dir, NoopLocalNotifications(), now));
  });
  tearDown(() => db.close());

  WardrobeRepository w(String o) => WardrobeRepository(db, o, now);

  test('misafir verisi hesaba taşınır; ikinci çalıştırma etkisizdir', () async {
    final guest = w('guest-1');
    await guest.ensureSeed();
    await guest.create(base.copyWith(name: 'Gömlek'));
    await guest.create(base.copyWith(name: 'Etek'));
    await ShoppingRepository(db, 'guest-1', now)
        .add(const ShoppingEntry(id: '', name: 'Bot'));
    expect(await svc.hasGuestData('guest-1'), isTrue);

    final r1 = await svc.migrate(from: 'guest-1', to: 'uid-a');
    expect(r1.movedGarments, 2);
    expect((await w('uid-a').all()).length, 2);
    expect(await w('guest-1').all(), isEmpty);
    expect(await svc.hasGuestData('guest-1'), isFalse);
    expect(
        (await ShoppingRepository(db, 'uid-a', now).watchAll().first).length, 1);

    final r2 = await svc.migrate(from: 'guest-1', to: 'uid-a');
    expect(r2.movedGarments, 0);
    expect((await w('uid-a').all()).length, 2);
  });

  test('aynı fotoğraf (içerik özeti) tek kıyafete indirgenir', () async {
    final acc = w('uid-a');
    await acc.ensureSeed();
    final accId = await acc.create(
        base.copyWith(name: 'Hesap ceketi', noPhoto: false),
        photo: photo('h1'));
    final guest = w('guest-1');
    await guest.ensureSeed();
    await guest.create(base.copyWith(name: 'Misafir ceketi', noPhoto: false),
        photo: photo('h1'));
    await guest.create(base.copyWith(name: 'Başka', noPhoto: false),
        photo: photo('h2'));

    final r = await svc.migrate(from: 'guest-1', to: 'uid-a');
    expect(r.mergedDuplicateGarments, 1);
    final all = await acc.all();
    expect(all.length, 2);
    expect(all.map((g) => g.name).toSet(), {'Hesap ceketi', 'Başka'});
    expect(all.any((g) => g.id == accId), isTrue);
    // Tek varsayılan dolap kalır.
    final wardrobes = await acc.watchWardrobes().first;
    expect(wardrobes.length, 1);
  });

  test('aynı adlı özel kategoriler birleşir', () async {
    final acc = w('uid-a');
    await acc.ensureSeed();
    final accCat = await acc.addCustomCategory('Kimono', slot: OutfitSlot.outer);
    final guest = w('guest-1');
    await guest.ensureSeed();
    final gCat = await guest.addCustomCategory(' kimono', slot: OutfitSlot.outer);
    await guest.create(base.copyWith(categoryId: gCat));
    final r = await svc.migrate(from: 'guest-1', to: 'uid-a');
    expect(r.mergedCategories, 1);
    expect((await acc.all()).single.categoryId, accCat);
    final customs = (await acc.categories()).where((c) => c.id == gCat);
    expect(customs, isEmpty);
  });

  test('tercihler: hesabınki korunur, boş alanlar misafirden dolar', () async {
    await UserPrefsRepository(db, 'uid-a', now)
        .save(const StylePrefs(topSize: 'M'));
    await UserPrefsRepository(db, 'guest-1', now).save(
        const StylePrefs(topSize: 'S', shoeSize: '38', styleTags: ['casual']));
    await svc.migrate(from: 'guest-1', to: 'uid-a');
    final p = await UserPrefsRepository(db, 'uid-a', now).get();
    expect(p.topSize, 'M');
    expect(p.shoeSize, '38');
    expect(p.styleTags, ['casual']);
    final rows = await db.select(db.userPrefs).get();
    expect(rows.length, 1);
  });

  test('hesaplar arası sızıntı yok: B hesabının verisine dokunulmaz', () async {
    final b = w('uid-b');
    await b.ensureSeed();
    await b.create(base.copyWith(name: 'B gömleği', noPhoto: false),
        photo: photo('h1'));
    final guest = w('guest-1');
    await guest.ensureSeed();
    await guest.create(base.copyWith(name: 'Misafir', noPhoto: false),
        photo: photo('h1'));
    final r = await svc.migrate(from: 'guest-1', to: 'uid-a');
    // Aynı özet başka hesapta olsa da birleştirme yapılmaz.
    expect(r.mergedDuplicateGarments, 0);
    expect((await w('uid-a').all()).single.name, 'Misafir');
    expect((await b.all()).single.name, 'B gömleği');
  });

  test('yerel veri silme yalnız aktif sahibi etkiler', () async {
    final a = w('uid-a'), b = w('uid-b');
    await a.ensureSeed();
    await b.ensureSeed();
    await a.create(base);
    await b.create(base);
    final local = LocalDataService(db, dir, NoopLocalNotifications(), now);
    final export = await local.exportData('uid-a');
    expect(export['format'], 'dolabimda-ne-var.export');
    await local.deleteLocalData('uid-a');
    expect(await a.all(), isEmpty);
    expect((await b.all()).length, 1);
  });
}
