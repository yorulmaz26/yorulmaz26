import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/shopping/data/shopping_repository.dart';
import 'package:dolabimda_ne_var/features/tools_v2/common/garment_match.dart';
import 'package:dolabimda_ne_var/features/tools_v2/inspiration/inspiration_repository.dart';
import 'package:dolabimda_ne_var/features/tools_v2/travel/packing_planner.dart';
import 'package:dolabimda_ne_var/features/tools_v2/travel/trip_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/color_rules.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

const owner = 'owner-a';

Future<String> addGarment(WardrobeRepository w, String cat,
        {String color = 'black', GarmentStatus status = GarmentStatus.clean}) async {
  final id = await w.create(GarmentModel(
    id: '',
    wardrobeId: '',
    categoryId: cat,
    colors: [namedColors[color]!],
    noPhoto: true,
  ));
  if (status != GarmentStatus.clean) await w.setStatus(id, status);
  return id;
}

void main() {
  late AppDatabase db;
  late WardrobeRepository wardrobe;
  late TripRepository trips;
  late ShoppingRepository shopping;
  final now = DateTime(2027, 6, 1, 10);

  setUp(() async {
    db = memoryDb();
    wardrobe = WardrobeRepository(db, owner, () => now);
    await wardrobe.ensureSeed();
    trips = TripRepository(db, owner, () => now);
    shopping = ShoppingRepository(db, owner, () => now);
  });
  tearDown(() => db.close());

  Future<(String, TripModel)> tripWithPlan() async {
    for (var i = 0; i < 3; i++) {
      await addGarment(wardrobe, 'cat.tops', color: 'white');
    }
    await addGarment(wardrobe, 'cat.bottoms', color: 'black');
    await addGarment(wardrobe, 'cat.bottoms', color: 'denim');
    await addGarment(wardrobe, 'cat.shoes', color: 'white');
    final id = await trips.createTrip(const TripModel(
      name: 'Roma',
      startDate: '2027-07-01',
      endDate: '2027-07-04',
      conditions: TripConditions(maxTempC: 30),
    ));
    final t = (await trips.trip(id))!;
    final plan = const TripPlanner().plan(
      garments: await wardrobe.all(),
      slotOfCategory: {for (final c in builtinCategories) c.id: c.slot},
      kind: t.kind,
      conditions: t.conditions,
      start: t.start,
      end: t.end,
      laundry: t.laundry,
    );
    await trips.savePlan(id, plan,
        essentials: suggestEssentials(
            days: t.days, laundry: false, kind: t.kind, conditions: t.conditions));
    return (id, t);
  }

  test('seyahat: kaydet/oku, geçersiz tarih reddi', () async {
    expect(
      () => trips.createTrip(const TripModel(
          name: 'X', startDate: '2027-07-05', endDate: '2027-07-01')),
      throwsArgumentError,
    );
    final (id, t) = await tripWithPlan();
    expect(t.days, 4);
    expect(t.conditions.maxTempC, 30);
    final items = await trips.items(id);
    final outfitDays = items
        .where((e) => e.kind == PackingKind.outfit)
        .map((e) => e.dayDate)
        .toSet();
    expect(outfitDays, {'2027-07-01', '2027-07-02', '2027-07-03', '2027-07-04'});
    expect(items.where((e) => e.kind == PackingKind.essential), isNotEmpty);
    expect(items.where((e) => e.kind == PackingKind.garment), isNotEmpty);
    // Başka sahibin verisi görünmez.
    final other = TripRepository(db, 'owner-b', () => now);
    expect(await other.trip(id), isNull);
    expect(await other.items(id), isEmpty);
  });

  test('yeniden plan: manuel kalem, düzenlenmiş miktar ve ağırlık korunur', () async {
    final (id, t) = await tripWithPlan();
    final manual = await trips.addManual(id, 'Pasaport', weightGrams: 50);
    final ess = (await trips.items(id)).firstWhere((e) => e.kind == PackingKind.essential);
    await trips.setQuantity(ess.id, 9);
    final garment = (await trips.items(id)).firstWhere((e) => e.kind == PackingKind.garment);
    await trips.setWeight(garment.id, 400);
    await trips.setPacked(garment.id, true);
    final essBefore =
        (await trips.items(id)).where((e) => e.kind == PackingKind.essential).length;

    final plan = const TripPlanner().plan(
      garments: await wardrobe.all(),
      slotOfCategory: {for (final c in builtinCategories) c.id: c.slot},
      kind: t.kind,
      conditions: t.conditions,
      start: t.start,
      end: t.end,
      laundry: false,
    );
    await trips.savePlan(id, plan,
        essentials: suggestEssentials(
            days: 4, laundry: false, kind: t.kind, conditions: t.conditions));
    final after = await trips.items(id);
    expect(after.any((e) => e.id == manual), isTrue);
    expect(after.firstWhere((e) => e.id == ess.id).quantity, 9);
    expect(after.where((e) => e.kind == PackingKind.essential).length, essBefore);
    final g2 = after.firstWhere((e) => e.id == garment.id);
    expect(g2.weightGrams, 400);
    expect(g2.packed, isTrue);
    // Gün planı yinelenmez.
    final day1 = after
        .where((e) => e.kind == PackingKind.outfit && e.dayDate == '2027-07-01')
        .length;
    expect(day1, inInclusiveRange(3, 4));
    expect(() => trips.setWeight(garment.id, -5), throwsArgumentError);
  });

  test('dönüş: yalnızca seçilen parçalar kirli olur', () async {
    final (id, _) = await tripWithPlan();
    final packed = (await trips.items(id))
        .where((e) => e.kind == PackingKind.garment)
        .map((e) => e.garmentId!)
        .toList();
    expect(packed.length, greaterThanOrEqualTo(3));
    final worn = {packed.first};
    final marked = await trips.completeReturn(id, worn, wardrobe);
    expect(marked, 1);
    for (final gid in packed) {
      final g = (await wardrobe.byId(gid))!;
      expect(g.status, gid == packed.first ? GarmentStatus.dirty : GarmentStatus.clean);
    }
    final t = (await trips.trip(id))!;
    expect(t.status, TripStatus.returned);
    expect(t.isPast('2027-06-01'), isTrue);
    final used = (await trips.items(id))
        .where((e) => e.kind == PackingKind.garment && e.usedOnTrip)
        .map((e) => e.garmentId)
        .toList();
    expect(used, [packed.first]);
    // Zaten kirli parça yeniden işaretlenmez, hata da vermez.
    expect(await trips.completeReturn(id, worn, wardrobe), 0);
  });

  test('eksikler alışveriş listesine bir kez aktarılır', () async {
    await tripWithPlan();
    final missing = [
      (name: 'Ayakkabı', categoryId: 'cat.shoes'),
      (name: 'Mont', categoryId: 'cat.outerwear'),
    ];
    expect(await trips.transferToShopping(shopping, missing), 2);
    expect(await trips.transferToShopping(shopping, missing), 0);
    final list = await shopping.watchAll().first;
    expect(list.map((e) => e.name), containsAll(['Ayakkabı', 'Mont']));
    expect(list.firstWhere((e) => e.name == 'Mont').categoryId, 'cat.outerwear');
  });

  test('seyahat silme kalemleri de siler', () async {
    final (id, _) = await tripWithPlan();
    await trips.deleteTrip(id);
    expect(await trips.trip(id), isNull);
    expect(await trips.items(id), isEmpty);
  });

  test('ilham: kaydet, parça JSON, güvensiz bağlantı reddi, silme', () async {
    final repo = InspirationRepository(db, owner, () => now);
    expect(() => repo.add(const InspirationModel()), throwsArgumentError);
    expect(
      () => repo.add(const InspirationModel(note: 'x', sourceUrl: 'http://a.com')),
      throwsArgumentError,
    );
    final id = await repo.add(InspirationModel(
      note: '  Yaz kombini ',
      sourceUrl: 'https://example.com/look',
      photoPath: 'photos/a.jpg',
      thumbPath: 'photos/a_t.jpg',
      pieces: [PieceSpec(categoryId: 'cat.tops', color: namedColors['white'])],
    ));
    final m = (await repo.watchById(id).first)!;
    expect(m.note, 'Yaz kombini');
    expect(m.pieces.single.categoryId, 'cat.tops');
    expect(m.pieces.single.color, namedColors['white']);
    final files = await repo.delete(id);
    expect(files, ['photos/a.jpg', 'photos/a_t.jpg']);
    expect(await repo.watchById(id).first, isNull);
    expect(await repo.watchAll().first, isEmpty);
  });
}
