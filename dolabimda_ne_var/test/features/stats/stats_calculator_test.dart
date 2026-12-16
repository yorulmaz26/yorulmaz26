import 'package:dolabimda_ne_var/features/stats/domain/stats_calculator.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

GarmentModel g(String id,
        {String cat = 'cat.tops',
        int wears = 0,
        int? price,
        String? cur,
        bool fav = false,
        bool archived = false,
        GarmentStatus status = GarmentStatus.clean}) =>
    GarmentModel(
      id: id,
      wardrobeId: 'w',
      categoryId: cat,
      noPhoto: true,
      wearCount: wears,
      priceMinor: price,
      currency: cur,
      favorite: fav,
      archived: archived,
      status: status,
    );

void main() {
  test('boş dolap: hiçbir şey hesaplanamaz', () {
    final s = StatsCalculator.compute(const []);
    expect(s.isEmpty, isTrue);
    expect(s.hasWearData, isFalse);
    expect(s.costPerWearCalculable, isFalse);
    expect(s.leastWorn, isEmpty);
    expect(s.mostWorn, isEmpty);
  });

  test('sayımlar, kategori dağılımı ve arşiv hariç tutma', () {
    final s = StatsCalculator.compute([
      g('a', wears: 3, fav: true),
      g('b', cat: 'cat.shoes', status: GarmentStatus.dirty),
      g('c', cat: 'cat.tops', wears: 1),
      g('x', archived: true, wears: 50),
    ]);
    expect(s.totalItems, 3);
    expect(s.byCategory, {'cat.tops': 2, 'cat.shoes': 1});
    expect(s.byCategory.keys.first, 'cat.tops');
    expect(s.byStatus[GarmentStatus.dirty], 1);
    expect(s.favorites, 1);
    expect(s.totalWears, 4);
    expect(s.wornItems, 2);
    expect(s.neverWorn, 1);
    expect(s.mostWorn.first.id, 'a');
    expect(s.leastWorn.first.id, 'b');
  });

  test('giyim başı maliyet: yalnız fiyatı ve giyimi olanlar; para birimi ayrı',
      () {
    final s = StatsCalculator.compute([
      g('a', wears: 4, price: 100000, cur: 'TRY'), // 250,00 / giyim
      g('b', wears: 0, price: 50000, cur: 'TRY'), // giyilmedi → hesaplanmaz
      g('c', wears: 2, price: 3000, cur: 'EUR'), // 15,00 / giyim
      g('d', wears: 5), // fiyat yok
    ]);
    expect(s.knownCostByCurrency, {'TRY': 150000, 'EUR': 3000});
    expect(s.pricedItems, 3);
    expect(s.costPerWearCalculable, isTrue);
    final byId = {for (final c in s.costPerWear) c.garmentId: c};
    expect(byId.keys.toSet(), {'a', 'c'});
    expect(byId['a']!.minorPerWear, 25000);
    expect(byId['c']!.minorPerWear, 1500);
    expect(byId['c']!.currency, 'EUR');
    expect(s.avgCostPerWearByCurrency['TRY'], 25000);
  });

  test('fiyat var ama hiç giyilmemiş: giyim başı maliyet hesaplanamaz', () {
    final s = StatsCalculator.compute([g('a', price: 1000, cur: 'TRY')]);
    expect(s.costPerWearCalculable, isFalse);
    expect(s.hasWearData, isFalse);
    expect(s.knownCostByCurrency, {'TRY': 1000});
  });
}
