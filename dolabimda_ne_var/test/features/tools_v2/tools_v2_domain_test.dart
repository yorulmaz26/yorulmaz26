import 'package:dolabimda_ne_var/features/shopping/domain/shopping_models.dart';
import 'package:dolabimda_ne_var/features/tools_v2/analyze/purchase_analysis.dart';
import 'package:dolabimda_ne_var/features/tools_v2/common/garment_match.dart';
import 'package:dolabimda_ne_var/features/tools_v2/inspiration/inspiration_repository.dart';
import 'package:dolabimda_ne_var/features/tools_v2/travel/packing_planner.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/color_rules.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

final slotMap = {for (final c in builtinCategories) c.id: c.slot};
final topLevel = topLevelResolver(const []);
String hex(String k) => namedColors[k]!;

GarmentModel g(
  String id,
  String cat, {
  String color = 'black',
  GarmentStatus status = GarmentStatus.clean,
  Set<Season> seasons = const {},
  bool archived = false,
  GarmentPattern? pattern,
  String? sub,
}) =>
    GarmentModel(
      id: id,
      wardrobeId: 'w',
      categoryId: cat,
      subcategoryId: sub,
      colors: [hex(color)],
      status: status,
      seasons: seasons,
      archived: archived,
      pattern: pattern,
    );

void main() {
  group('alışveriş analizi', () {
    test('yeni kombin sayısı gerçek geçerli kombinleri sayar', () {
      // 2 alt × 2 ayakkabı = 4 aday kombin; kırmızı + yeşil ayakkabı çatışır.
      final wardrobe = [
        g('b1', 'cat.bottoms', color: 'black'),
        g('b2', 'cat.bottoms', color: 'denim'),
        g('s1', 'cat.shoes', color: 'white'),
        g('s2', 'cat.shoes', color: 'green'),
        g('b3', 'cat.bottoms', status: GarmentStatus.dirty), // sayılmaz
        g('b4', 'cat.bottoms', archived: true), // sayılmaz
      ];
      final a = const PurchaseAnalyzer().analyze(
        candidate: PurchaseCandidate(categoryId: 'cat.tops', colors: [hex('red')]),
        garments: wardrobe,
        slotOfCategory: slotMap,
        topLevelOf: topLevel,
        fallbackSeason: Season.summer,
      );
      var expected = 0;
      for (final b in ['black', 'denim']) {
        for (final s in ['white', 'green']) {
          if (assessColors([hex('red'), hex(b), hex(s)]).ok) expected++;
        }
      }
      expect(expected, greaterThan(0));
      expect(a.newOutfitCount, expected);
      expect(a.countCapped, isFalse);
      expect(a.cleanActiveCount, 4);
      expect(a.preview, isNotEmpty);
      expect(a.preview.first.garmentIds, contains(candidateGarmentId));
    });

    test('ayakkabı yoksa sıfır kombin ve eksik nedeni', () {
      final a = const PurchaseAnalyzer().analyze(
        candidate: const PurchaseCandidate(categoryId: 'cat.tops'),
        garments: [g('b1', 'cat.bottoms')],
        slotOfCategory: slotMap,
        topLevelOf: topLevel,
        fallbackSeason: Season.summer,
      );
      expect(a.newOutfitCount, 0);
      expect(a.preview, isEmpty);
      expect(a.missing, isNotEmpty);
    });

    test('birden çok mevsimde aynı set bir kez sayılır, mevsim dışı elenir', () {
      final wardrobe = [
        g('b1', 'cat.bottoms', seasons: {Season.summer, Season.winter}),
        g('b2', 'cat.bottoms', seasons: {Season.winter}),
        g('s1', 'cat.shoes'),
      ];
      final summerOnly = const PurchaseAnalyzer().analyze(
        candidate: const PurchaseCandidate(
            categoryId: 'cat.tops', seasons: {Season.summer}),
        garments: wardrobe,
        slotOfCategory: slotMap,
        topLevelOf: topLevel,
        fallbackSeason: Season.summer,
      );
      expect(summerOnly.newOutfitCount, 1);
      final both = const PurchaseAnalyzer().analyze(
        candidate: const PurchaseCandidate(
            categoryId: 'cat.tops', seasons: {Season.summer, Season.winter}),
        garments: wardrobe,
        slotOfCategory: slotMap,
        topLevelOf: topLevel,
        fallbackSeason: Season.summer,
      );
      expect(both.newOutfitCount, 2);
    });

    test('benzer parça: aynı ana kategori + yakın renk; farklı renk değil', () {
      final wardrobe = [
        g('t1', 'cat.tops', sub: 'cat.tops.tshirt', color: 'black'),
        g('t2', 'cat.tops', color: 'charcoal'),
        g('t3', 'cat.tops', color: 'white'),
        g('t4', 'cat.tops', color: 'red'),
        g('b1', 'cat.bottoms', color: 'black'),
        g('t5', 'cat.tops', color: 'black', pattern: GarmentPattern.striped),
      ];
      final a = const PurchaseAnalyzer().analyze(
        candidate: PurchaseCandidate(
            categoryId: 'cat.tops.tshirt',
            colors: [hex('black')],
            pattern: GarmentPattern.solid),
        garments: wardrobe,
        slotOfCategory: slotMap,
        topLevelOf: topLevel,
        fallbackSeason: Season.summer,
      );
      final ids = a.similar.map((m) => m.garment.id).toList();
      expect(ids.first, 't1'); // tam alt kategori önce
      expect(ids, containsAll(['t1', 't2']));
      expect(ids, isNot(contains('t3')));
      expect(ids, isNot(contains('t4')));
      expect(ids, isNot(contains('b1')));
      expect(ids, isNot(contains('t5')));
      expect(a.sameSlotInSeason, 5);
      expect(a.fillsGap, isFalse);
    });

    test('bütçe aşımı: açık liste + aday > sınır; aday listedeyse çift sayılmaz', () {
      final list = [
        const ShoppingEntry(id: 'x', name: 'A', estPriceMinor: 30000, currency: 'TRY'),
        const ShoppingEntry(id: 'y', name: 'B', estPriceMinor: 50000, currency: 'TRY'),
        const ShoppingEntry(id: 'z', name: 'C'),
        const ShoppingEntry(id: 'e', name: 'D', estPriceMinor: 99, currency: 'EUR'),
      ];
      PurchaseAnalysis run({String? itemId, int? limit}) =>
          const PurchaseAnalyzer().analyze(
            candidate: const PurchaseCandidate(
                categoryId: 'cat.tops', priceMinor: 50000, currency: 'TRY'),
            garments: const [],
            slotOfCategory: slotMap,
            topLevelOf: topLevel,
            fallbackSeason: Season.summer,
            shoppingList: list,
            shoppingItemId: itemId,
            budgetLimitMinor: limit,
          );
      final over = run(limit: 100000).budget!;
      expect(over.openTotalMinor, 80000);
      expect(over.projectedMinor, 130000);
      expect(over.overLimit, isTrue);
      expect(over.overByMinor, 30000);
      expect(over.unknownPriceCount, 1);
      final same = run(itemId: 'y', limit: 100000).budget!;
      expect(same.openTotalMinor, 30000);
      expect(same.overLimit, isFalse);
      expect(run().budget!.overLimit, isFalse); // sınır yoksa uyarı yok
    });

    test('güvenli bağlantı doğrulaması', () {
      expect(isSafeProductUrl('https://shop.example.com/p/1'), isTrue);
      expect(isSafeProductUrl('http://shop.example.com'), isFalse);
      expect(isSafeProductUrl('javascript:alert(1)'), isFalse);
      expect(isSafeProductUrl('https://user:pw@example.com'), isFalse);
      expect(isSafeProductUrl('https://localhost/x'), isFalse);
    });
  });

  group('seyahat', () {
    test('çamaşır imkânı miktarları sınırlar', () {
      int q(List<EssentialSuggestion> l, String k) =>
          l.firstWhere((e) => e.labelKey == k).quantity;
      final noLaundry = suggestEssentials(
          days: 10, laundry: false, kind: TripKind.city, conditions: const TripConditions());
      final laundry = suggestEssentials(
          days: 10, laundry: true, kind: TripKind.city, conditions: const TripConditions());
      expect(q(noLaundry, 'packing.ess.underwear'), 11);
      expect(q(laundry, 'packing.ess.underwear'), laundryCycleDays + 1);
      expect(q(laundry, 'packing.ess.socks'), laundryCycleDays + 1);
      final beach = suggestEssentials(
          days: 3, laundry: false, kind: TripKind.beach, conditions: const TripConditions());
      expect(q(beach, 'packing.ess.swimwear'), 2);
      expect(q(beach, 'packing.ess.socks'), 2);
      final ski = suggestEssentials(
          days: 2, laundry: false, kind: TripKind.ski, conditions: const TripConditions(rain: true));
      expect(ski.any((e) => e.labelKey == 'packing.ess.thermal'), isTrue);
      expect(ski.any((e) => e.labelKey == 'packing.ess.umbrella'), isTrue);
    });

    test('ağırlık yalnızca girilen değerlerden; eksikler ve belirsizlik', () {
      final w = estimateWeight([
        (quantity: 2, weightGrams: 300),
        (quantity: 1, weightGrams: null),
        (quantity: 1, weightGrams: 1000),
        (quantity: 0, weightGrams: 5000), // miktar 0 → valizde değil
      ], limitGrams: 2000);
      expect(w.knownGrams, 1600);
      expect(w.missingCount, 1);
      expect(w.totalCount, 3);
      expect(w.overLimit, isFalse);
      expect(w.uncertain, isTrue);
      final over = estimateWeight([(quantity: 3, weightGrams: 1000)], limitGrams: 2000);
      expect(over.overLimit, isTrue);
      expect(over.complete, isTrue);
      expect(estimateWeight(const []).uncertain, isFalse);
    });

    test('mevsim: sıcaklık > tür > ay', () {
      final jan = DateTime(2027, 1, 10);
      expect(tripSeason(kind: TripKind.city, conditions: const TripConditions(maxTempC: 30), start: jan),
          Season.summer);
      expect(tripSeason(kind: TripKind.beach, conditions: const TripConditions(), start: jan),
          Season.summer);
      expect(tripSeason(kind: TripKind.city, conditions: const TripConditions(), start: jan),
          Season.winter);
      expect(tripSeason(kind: TripKind.city, conditions: const TripConditions(minTempC: 2), start: DateTime(2027, 7)),
          Season.winter);
    });

    test('gün planı: her gün kombin, az parça tercihi daha az parça kullanır', () {
      final wardrobe = [
        for (var i = 0; i < 5; i++) g('t$i', 'cat.tops', color: i.isEven ? 'white' : 'grey'),
        for (var i = 0; i < 4; i++) g('b$i', 'cat.bottoms', color: 'black'),
        g('s0', 'cat.shoes', color: 'black'),
        g('s1', 'cat.shoes', color: 'white'),
        g('tx', 'cat.tops', status: GarmentStatus.dirty),
      ];
      TripPlan plan(bool few, {bool laundry = false}) => const TripPlanner().plan(
            garments: wardrobe,
            slotOfCategory: slotMap,
            kind: TripKind.city,
            conditions: const TripConditions(maxTempC: 28),
            start: DateTime(2027, 7, 1),
            end: DateTime(2027, 7, 6),
            laundry: laundry,
            preferFewPieces: few,
          );
      final few = plan(true);
      final varied = plan(false);
      expect(few.days, 6);
      expect(few.outfits, hasLength(6));
      expect(varied.outfits, hasLength(6));
      expect(few.distinctComboCount, 6); // tekrar yok
      expect(few.distinctGarments.length, lessThan(varied.distinctGarments.length));
      expect(few.distinctGarments.any((x) => x.id == 'tx'), isFalse); // kirli değil
      final laundryPlan = plan(true, laundry: true);
      expect(laundryPlan.distinctComboCount, laundryCycleDays);
      expect(laundryPlan.missingSlots, isEmpty);
    });

    test('eksik yuvalar: ayakkabı ve soğukta dış giyim', () {
      final p = const TripPlanner().plan(
        garments: [g('t', 'cat.tops'), g('b', 'cat.bottoms')],
        slotOfCategory: slotMap,
        kind: TripKind.ski,
        conditions: const TripConditions(),
        start: DateTime(2027, 1, 1),
        end: DateTime(2027, 1, 3),
        laundry: false,
      );
      expect(p.outfits, isEmpty);
      expect(p.missingSlots, containsAll([OutfitSlot.shoes, OutfitSlot.outer]));
    });
  });

  group('ilham panosu', () {
    test('eşleşenler ve eksikler ayrı', () {
      final wardrobe = [
        g('t1', 'cat.tops', color: 'white'),
        g('b1', 'cat.bottoms', sub: 'cat.bottoms.jeans', color: 'denim'),
      ];
      final m = matchLook([
        PieceSpec(categoryId: 'cat.tops.shirt', color: hex('white')),
        PieceSpec(categoryId: 'cat.bottoms.jeans', color: hex('denim')),
        PieceSpec(categoryId: 'cat.shoes', color: hex('red')),
        const PieceSpec(categoryId: 'cat.bags'),
      ], wardrobe, slotOfCategory: slotMap, topLevelOf: topLevel);
      expect(m.haveCount, 2);
      expect(m.missing.map((p) => p.categoryId), ['cat.shoes', 'cat.bags']);
      expect(m.complete, isFalse);
      final ok = matchLook([PieceSpec(categoryId: 'cat.tops', color: hex('white'))],
          wardrobe, slotOfCategory: slotMap, topLevelOf: topLevel);
      expect(ok.complete, isTrue);
      expect(matchLook(const [], wardrobe, slotOfCategory: slotMap, topLevelOf: topLevel).complete,
          isFalse);
    });

    test('renk bilinmiyorsa yalnız kategori eşleşmesi olarak işaretlenir', () {
      final m = similarPieces(const PieceSpec(categoryId: 'cat.tops'),
          [g('t1', 'cat.tops')], slotOfCategory: slotMap, topLevelOf: topLevel);
      expect(m.single.level, MatchLevel.categoryOnly);
    });

    test('PieceSpec JSON gidiş-dönüş; bozuk veri atlanır', () {
      final p = PieceSpec(
          categoryId: 'cat.tops', color: hex('red'), pattern: GarmentPattern.striped);
      final back = PieceSpec.fromJson(p.toJson())!;
      expect(back.categoryId, 'cat.tops');
      expect(back.color, hex('red'));
      expect(back.pattern, GarmentPattern.striped);
      expect(PieceSpec.fromJson({'color': '#fff'}), isNull);
      expect(PieceSpec.fromJson({'categoryId': 'x', 'color': 'nothex'})!.color, isNull);
    });
  });
}
