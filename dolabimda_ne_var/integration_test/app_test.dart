// Cihaz/emülatör üzerinde çalışan uçtan uca senaryolar.
//
//   flutter test integration_test -d <cihaz>
//
// Gerçek Firebase'e bağlanmaz: kimlik doğrulama sahte servisle simüle edilir,
// veritabanı cihazdaki gerçek bir SQLite dosyasıdır. Firebase akışlarının
// (e-posta doğrulama, Google) gerçek projeyle elle doğrulanması
// docs/v1-acceptance.md'deki kontrol listesindedir.
import 'dart:io';
import 'dart:typed_data';

import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/auth/data/guest_migration_service.dart';
import 'package:dolabimda_ne_var/features/profile/data/local_data_service.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/photo_pipeline.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:drift/native.dart';
import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import '../test/helpers/fake_auth.dart';
import '../test/helpers/test_app.dart';

DateTime _now() => DateTime(2026, 3, 11, 9, 30);

GarmentModel _garment(String name, {String cat = 'cat.tops'}) => GarmentModel(
  id: '',
  wardrobeId: '',
  categoryId: cat,
  name: name,
  colors: const ['#1F2A44'],
  noPhoto: true,
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  setUp(() async {
    final base = await getTemporaryDirectory();
    dir = await base.createTemp('dnv_it_');
  });
  tearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  AppDatabase fileDb() =>
      AppDatabase(NativeDatabase(File('${dir.path}/app.sqlite')));

  testWidgets('Uygulama açılır, sekmeler arasında gezilir', (t) async {
    await pumpApp(t, auth: FakeAuthService());
    for (final tab in [
      'wardrobe',
      'outfits',
      'style_world',
      'profile',
      'home',
    ]) {
      await t.tap(find.byKey(Key('tab_$tab')));
      await settle(t);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('Misafir → hesap aktarımı güvenli ve idempotent', (t) async {
    await t.runAsync(() async {
      final db = fileDb();
      final local = LocalDataService(
        db,
        dir.path,
        NoopLocalNotifications(),
        _now,
      );
      final guest = WardrobeRepository(db, 'guest-1', _now);
      await guest.ensureSeed();
      await guest.create(_garment('Lacivert ceket', cat: 'cat.outerwear'));
      await guest.create(_garment('Beyaz tişört'));

      final mig = GuestMigrationService(db, local);
      expect(await mig.hasGuestData('guest-1'), isTrue);
      final r1 = await mig.migrate(from: 'guest-1', to: 'uid-A');
      expect(r1.movedGarments, 2);
      final r2 = await mig.migrate(from: 'guest-1', to: 'uid-A');
      expect(r2.nothingToDo, isTrue);

      final acc = WardrobeRepository(db, 'uid-A', _now);
      expect((await acc.all()).length, 2);
      expect((await guest.all()), isEmpty);
      await db.close();
    });
  });

  testWidgets('Hesap değişince veriler karışmaz', (t) async {
    await t.runAsync(() async {
      final db = fileDb();
      final a = WardrobeRepository(db, 'uid-A', _now);
      final b = WardrobeRepository(db, 'uid-B', _now);
      await a.ensureSeed();
      await b.ensureSeed();
      await a.create(_garment('A parçası'));
      expect((await b.all()), isEmpty);
      expect((await a.all()).single.name, 'A parçası');
      await db.close();
    });
  });

  testWidgets('Yerel veri silme fotoğraflarla birlikte temizler', (t) async {
    await t.runAsync(() async {
      final db = fileDb();
      final local = LocalDataService(
        db,
        dir.path,
        NoopLocalNotifications(),
        _now,
      );
      final repo = WardrobeRepository(db, 'uid-A', _now);
      await repo.ensureSeed();
      final store = PhotoStore(
        filesDir: dir.path,
        ownerId: 'uid-A',
        processor: (r) async => processPhoto(r),
      );
      final staged = await store.stageBytes(_jpeg(800, 600));
      await repo.create(_garment('Fotoğraflı'), photo: staged.photo);
      expect(await local.hasData('uid-A'), isTrue);

      await local.deleteLocalData('uid-A');
      expect(await local.hasData('uid-A'), isFalse);
      expect(await local.photoFiles('uid-A'), isEmpty);
      await db.close();
    });
  });

  testWidgets('Çevrimdışı yeniden açılışta veriler kalır', (t) async {
    await t.runAsync(() async {
      var db = fileDb();
      final repo = WardrobeRepository(db, 'uid-A', _now);
      await repo.ensureSeed();
      await repo.create(_garment('Kalıcı parça'));
      await db.close();

      db = fileDb();
      final again = WardrobeRepository(db, 'uid-A', _now);
      expect((await again.all()).single.name, 'Kalıcı parça');
      await db.close();
    });
  });

  testWidgets('Büyük fotoğraf küçültülür, EXIF temizlenir', (t) async {
    await t.runAsync(() async {
      final res = processPhoto(ProcessRequest(_jpeg(6000, 4000)));
      expect(res.width, lessThanOrEqualTo(PhotoSpec.maxDimension));
      expect(res.height, lessThanOrEqualTo(PhotoSpec.maxDimension));
      final decoded = img.decodeJpg(res.jpeg)!;
      expect(decoded.exif.isEmpty, isTrue);
    });
  });

  testWidgets('Şema geçişi: mevcut dosya yeni sürümle açılır', (t) async {
    await t.runAsync(() async {
      var db = fileDb();
      await WardrobeRepository(db, 'uid-A', _now).ensureSeed();
      final v = db.schemaVersion;
      await db.close();
      db = fileDb();
      final rows = await db.customSelect('PRAGMA user_version').getSingle();
      expect(rows.data.values.first, v);
      await db.close();
    });
  });
}

Uint8List _jpeg(int w, int h) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(30, 42, 68));
  return Uint8List.fromList(img.encodeJpg(image, quality: 70));
}
