import 'package:dolabimda_ne_var/features/outfits/domain/suggestion_engine.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

final slots = {for (final c in builtinCategories) c.id: c.slot};

GarmentModel g(
  String id,
  String cat, {
  List<String> colors = const ['#1B1B1B'],
  GarmentStatus status = GarmentStatus.clean,
  Set<Season> seasons = const {},
  Set<Occasion> occasions = const {},
  int wear = 0,
  bool archived = false,
  bool favorite = false,
}) =>
    GarmentModel(
      id: id,
      wardrobeId: 'w',
      categoryId: cat,
      name: id,
      colors: colors,
      status: status,
      seasons: seasons,
      occasions: occasions,
      wearCount: wear,
      archived: archived,
      favorite: favorite,
      noPhoto: true,
    );

SuggestionResult run(List<GarmentModel> items,
        {Season season = Season.summer,
        String? anchor,
        Occasion? occasion,
        List<Set<String>> recent = const [],
        Map<String, Set<String>> saved = const {}}) =>
    const SuggestionEngine().suggest(SuggestionRequest(
      garments: items,
      slotOfCategory: slots,
      season: season,
      anchorGarmentId: anchor,
      occasion: occasion,
      recentlyWorn: recent,
      saved: saved,
    ));

void main() {
  final basic = [
    g('t1', 'cat.tops', colors: ['#F5F5F2']),
    g('t2', 'cat.tops.shirt', colors: ['#2F6DB5']),
    g('b1', 'cat.bottoms.jeans', colors: ['#1F2A44']),
    g('b2', 'cat.bottoms', colors: ['#D8C3A5']),
    g('s1', 'cat.shoes', colors: ['#1B1B1B']),
  ];

  test('üst+alt+ayakkabı ile geçerli adaylar üretir, en fazla 5', () {
    final many = [
      for (var i = 0; i < 6; i++) g('t$i', 'cat.tops'),
      for (var i = 0; i < 6; i++) g('b$i', 'cat.bottoms'),
      g('s1', 'cat.shoes'),
    ];
    final r = run(many);
    expect(r.insufficient, isFalse);
    expect(r.candidates.length, 5);
    final bases = r.candidates
        .map((c) => c.pieces
            .where((p) => p.slot == OutfitSlot.top || p.slot == OutfitSlot.bottom)
            .map((p) => p.garment.id)
            .join('+'))
        .toSet();
    expect(bases.length, 5, reason: 'aynı üst+alt iki kez önerilmez');
    for (final c in r.candidates) {
      final s = c.pieces.map((p) => p.slot).toSet();
      expect(s.containsAll({OutfitSlot.top, OutfitSlot.bottom, OutfitSlot.shoes}), isTrue);
    }
  });

  test('yalnızca temiz ve arşivlenmemiş parçalar kullanılır', () {
    final items = [
      ...basic,
      g('dirty', 'cat.tops', status: GarmentStatus.dirty),
      g('arch', 'cat.tops', archived: true),
    ];
    final ids = run(items).candidates.expand((c) => c.garmentIds).toSet();
    expect(ids.contains('dirty'), isFalse);
    expect(ids.contains('arch'), isFalse);
  });

  test('mevsime uymayan parçalar elenir', () {
    final items = [
      g('wint', 'cat.tops', seasons: {Season.winter}),
      g('b1', 'cat.bottoms'),
      g('s1', 'cat.shoes'),
    ];
    final r = run(items, season: Season.summer);
    expect(r.insufficient, isTrue);
    expect(r.missing, contains(const Reason('rule.missing.season', {'slot': 'slot.top', 'season': 'season.summer'})));
    expect(run(items, season: Season.winter).insufficient, isFalse);
  });

  test('sabit parça her adayda bulunur', () {
    final r = run(basic, anchor: 'b2');
    expect(r.candidates, isNotEmpty);
    for (final c in r.candidates) {
      expect(c.garmentIds, contains('b2'));
      expect(c.reasons, contains(const Reason('rule.anchor')));
    }
  });

  test('kirli sabit parça için açıklama döner', () {
    final r = run([...basic, g('x', 'cat.tops', status: GarmentStatus.laundry)], anchor: 'x');
    expect(r.insufficient, isTrue);
    expect(r.missing.single.key, 'rule.missing.anchor_not_clean');
  });

  test('ayakkabı yoksa ve tüm altlar kirliyse nedenleri belirtir', () {
    final r = run([
      g('t1', 'cat.tops'),
      g('b1', 'cat.bottoms', status: GarmentStatus.dirty),
    ]);
    expect(r.insufficient, isTrue);
    expect(r.missing, contains(const Reason('rule.missing.base')));
    expect(r.missing, contains(const Reason('rule.missing.dirty', {'slot': 'slot.bottom'})));
    expect(r.missing, contains(const Reason('rule.missing.none', {'slot': 'slot.shoes'})));
  });

  test('tek parça (elbise) gövde olarak yeterlidir', () {
    final r = run([g('d1', 'cat.dresses', colors: ['#7B1E2B']), g('s1', 'cat.shoes')]);
    expect(r.candidates.single.pieces.map((p) => p.slot),
        containsAll([OutfitSlot.onePiece, OutfitSlot.shoes]));
  });

  test('uyumsuz renkler önerilmez', () {
    final r = run([
      g('t1', 'cat.tops', colors: ['#C0392B']), // kırmızı
      g('b1', 'cat.bottoms', colors: ['#2E8B57']), // yeşil (tamamlayıcı ~)
      g('b2', 'cat.bottoms', colors: ['#2F6DB5']), // mavi
      g('s1', 'cat.shoes', colors: ['#F1C40F']), // sarı
    ]);
    for (final c in r.candidates) {
      final fams = c.pieces.map((p) => p.garment.colors.first).toList();
      expect(fams.length, greaterThan(0));
    }
    // Üç farklı vurgu ailesi asla birlikte önerilmez.
    expect(r.candidates, isEmpty);
    expect(r.missing.map((m) => m.key), contains('rule.missing.color'));
  });

  test('son 7 günde giyilen kombin tekrar önerilmez', () {
    final items = [g('t1', 'cat.tops'), g('b1', 'cat.bottoms'), g('s1', 'cat.shoes')];
    final r = run(items, recent: [{'t1', 'b1', 's1'}]);
    expect(r.insufficient, isTrue);
    expect(r.missing.map((m) => m.key), contains('rule.missing.repeat'));
  });

  test('kayıtlı kombin "zaten kayıtlı" olarak işaretlenir ve sona alınır', () {
    final r = run(basic, saved: {'o1': {'t1', 'b1', 's1'}});
    final savedOnes = r.candidates.where((c) => c.alreadySaved).toList();
    expect(savedOnes, isNotEmpty);
    expect(r.candidates.last.alreadySaved, isTrue);
    expect(savedOnes.first.alreadySavedOutfitId, 'o1');
  });

  test('sonbahar/kışta dış giyim eklenir', () {
    final r = run([...basic, g('c1', 'cat.outerwear.coat')], season: Season.winter);
    expect(r.candidates.first.pieces.map((p) => p.slot), contains(OutfitSlot.outer));
    final summer = run([...basic, g('c1', 'cat.outerwear.coat')], season: Season.summer);
    expect(summer.candidates.first.pieces.map((p) => p.slot), isNot(contains(OutfitSlot.outer)));
  });

  test('etkinlik filtresi uygulanır', () {
    final r = run([
      g('t1', 'cat.tops', occasions: {Occasion.sport}),
      g('b1', 'cat.bottoms'),
      g('s1', 'cat.shoes'),
    ], occasion: Occasion.work);
    expect(r.insufficient, isTrue);
    expect(r.missing.map((m) => m.key), contains('rule.missing.occasion'));
  });

  test('sonuç deterministiktir ve az giyilen öne alınır', () {
    final items = [
      g('t1', 'cat.tops', wear: 5),
      g('t2', 'cat.tops', wear: 0),
      g('b1', 'cat.bottoms'),
      g('s1', 'cat.shoes'),
    ];
    final a = run(items).candidates.map((c) => c.garmentIds.toList()..sort()).toList();
    final b = run(items).candidates.map((c) => c.garmentIds.toList()..sort()).toList();
    expect(a, b);
    expect(run(items).candidates.first.garmentIds, contains('t2'));
  });
}
