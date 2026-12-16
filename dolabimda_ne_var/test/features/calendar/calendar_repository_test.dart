import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/core/util/ids_and_dates.dart';
import 'package:dolabimda_ne_var/features/calendar/data/calendar_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../outfits/db_helper.dart';

DateTime fixedNow() => DateTime(2026, 3, 10, 9, 0);

Future<(String, String, String)> seedOutfit(
    WardrobeRepository w, OutfitRepository o) async {
  await w.ensureSeed();
  Future<String> add(String cat, String name) => w.create(GarmentModel(
      id: '', wardrobeId: '', categoryId: cat, name: name, noPhoto: true));
  final t = await add('cat.tops', 'Beyaz tişört');
  final b = await add('cat.bottoms', 'Kot');
  final outfitId = await o.create(OutfitDraft(name: 'Gündelik', pieces: [
    DraftPiece(OutfitSlot.top, t),
    DraftPiece(OutfitSlot.bottom, b),
  ]));
  return (outfitId, t, b);
}

void main() {
  late AppDatabase db;
  late WardrobeRepository w;
  late OutfitRepository o;
  late CalendarRepository c;
  late NoopLocalNotifications n;

  setUp(() {
    db = memoryDb();
    n = NoopLocalNotifications();
    w = WardrobeRepository(db, 'owner-a', fixedNow);
    o = OutfitRepository(db, 'owner-a', fixedNow);
    c = CalendarRepository(db, 'owner-a', fixedNow, n);
  });
  tearDown(() => db.close());

  Future<int> activeWear() async =>
      (await (db.select(db.wearEvents)..where((x) => x.deletedAt.isNull())).get())
          .length;

  test('giyildi onayı tekrarlansa da kıyafet başına tek kayıt', () async {
    final (outfitId, t, _) = await seedOutfit(w, o);
    final plan = await c.planOutfit('2026-03-10', outfitId);
    await c.confirmWorn(plan);
    await c.confirmWorn(plan);
    await c.confirmWorn(plan);
    expect(await activeWear(), 2);
    expect((await w.byId(t))!.wearCount, 1);
    expect((await c.planById(plan))!.worn, isTrue);

    await c.undoWorn(plan);
    expect(await activeWear(), 0);
    expect((await c.planById(plan))!.worn, isFalse);
    // Yeniden onay yine tek kayıt üretir.
    await c.confirmWorn(plan);
    expect(await activeWear(), 2);
    expect((await db.select(db.wearEvents).get()).length, 2);
  });

  test('plansız "bugün giydim" aynı gün planı varsa çift saymaz', () async {
    final (outfitId, _, _) = await seedOutfit(w, o);
    await c.planOutfit('2026-03-10', outfitId);
    await c.markOutfitWorn(outfitId, '2026-03-10');
    await c.markOutfitWorn(outfitId, '2026-03-10');
    expect(await activeWear(), 2);
    await c.markOutfitWorn(outfitId, '2026-03-11');
    await c.markOutfitWorn(outfitId, '2026-03-11');
    expect(await activeWear(), 4);
    await c.unmarkOutfitWorn(outfitId, '2026-03-11');
    expect(await activeWear(), 2);
  });

  test('giyilmiş plan değiştirilemez; kaldırınca kayıtlar geri alınır', () async {
    final (outfitId, _, _) = await seedOutfit(w, o);
    final plan = await c.planOutfit('2026-03-12', outfitId);
    await c.confirmWorn(plan);
    expect(() => c.changeOutfit(plan, outfitId), throwsA(isA<PlanWornException>()));
    await c.removePlan(plan);
    expect(await activeWear(), 0);
    expect(await c.planById(plan), isNull);
  });

  test('gün başına tek plan; ikinci planlama değiştirir', () async {
    final (outfitId, _, _) = await seedOutfit(w, o);
    final copy = await o.copy(outfitId, name: 'Kopya');
    final p1 = await c.planOutfit('2026-03-13', outfitId);
    final p2 = await c.planOutfit('2026-03-13', copy);
    expect(p1, p2);
    final day = await c.range('2026-03-13', '2026-03-13');
    expect(day.single.outfitId, copy);
  });

  test('gün anahtarı saat dilimiyle kaymaz', () {
    final local = DateTime(2026, 3, 29, 23, 30);
    expect(localDateKey(local), '2026-03-29');
    final utcLate = DateTime.utc(2026, 3, 29, 23, 30);
    expect(localDateKey(utcLate), '2026-03-29');
    expect(isValidLocalDateKey('2026-02-30'), isFalse);
    expect(isValidLocalDateKey('2026-02-28'), isTrue);
    expect(localDateKey(parseLocalDateKey('2026-10-25')), '2026-10-25');
  });

  test('kombin silinse de plan anlık görüntüyle görünür', () async {
    final (outfitId, _, _) = await seedOutfit(w, o);
    await c.planOutfit('2026-03-14', outfitId);
    await o.delete(outfitId);
    final plan = (await c.range('2026-03-14', '2026-03-14')).single;
    expect(plan.outfitRemoved, isTrue);
    expect(plan.displayName, 'Gündelik');
    expect(plan.snapshotItems.length, 2);
  });

  test('hatırlatma izin yoksa kurulmaz, izinle kurulur, kaldırınca iptal', () async {
    final (outfitId, _, _) = await seedOutfit(w, o);
    final plan = await c.planOutfit('2026-03-15', outfitId);
    final when = DateTime(2026, 3, 15, 8);
    expect(await c.setReminder(plan, localTime: when, title: 't', body: 'b'),
        ReminderResult.permissionDenied);
    n.permitted = true;
    expect(await c.setReminder(plan, localTime: when, title: 't', body: 'b'),
        ReminderResult.scheduled);
    expect(n.scheduled.values.single, when);
    expect(await c.setReminder(plan, localTime: DateTime(2026, 3, 1), title: 't', body: 'b'),
        ReminderResult.inPast);
    await c.removePlan(plan);
    expect(n.scheduled, isEmpty);
  });

  test('son 7 günün giyilen setleri', () async {
    final (outfitId, t, b) = await seedOutfit(w, o);
    final plan = await c.planOutfit('2026-03-08', outfitId);
    await c.confirmWorn(plan);
    final sets = await c.recentlyWornSets(fixedNow());
    expect(sets.single, {t, b});
  });

  test('sahip izolasyonu: başka sahibin planı ve kombini görünmez', () async {
    final (outfitId, _, _) = await seedOutfit(w, o);
    await c.planOutfit('2026-03-10', outfitId);
    final ob = OutfitRepository(db, 'owner-b', fixedNow);
    final cb = CalendarRepository(db, 'owner-b', fixedNow, n);
    expect(await ob.all(), isEmpty);
    expect(await cb.range('2026-01-01', '2026-12-31'), isEmpty);
    expect(await ob.byId(outfitId), isNull);
  });
}
