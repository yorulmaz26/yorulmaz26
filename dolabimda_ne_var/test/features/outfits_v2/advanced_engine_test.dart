import 'package:dolabimda_ne_var/features/outfits/domain/advanced_engine.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/suggestion_engine.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

final slots = {for (final c in builtinCategories) c.id: c.slot};

GarmentModel g(
  String id,
  String cat, {
  String? sub,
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
      subcategoryId: sub,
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

const black = '#1B1B1B', white = '#F5F5F2', navy = '#1F2A44', beige = '#D8C3A5';
const red = '#C0392B', green = '#2E8B57', blue = '#2F6DB5';

final wardrobe = [
  g('t1', 'cat.tops', sub: 'cat.tops.tshirt', colors: [white]),
  g('t2', 'cat.tops', sub: 'cat.tops.shirt', colors: [blue]),
  g('t3', 'cat.tops', sub: 'cat.tops.sweater', colors: [beige]),
  g('b1', 'cat.bottoms', sub: 'cat.bottoms.jeans', colors: [navy]),
  g('b2', 'cat.bottoms', sub: 'cat.bottoms.trousers', colors: [black]),
  g('s1', 'cat.shoes', sub: 'cat.shoes.sneakers', colors: [white]),
  g('s2', 'cat.shoes', sub: 'cat.shoes.loafers', colors: [black]),
  g('o1', 'cat.outerwear', sub: 'cat.outerwear.coat', colors: [beige]),
  g('a1', 'cat.belts', colors: [black]),
];

AdvancedRequest req({
  List<GarmentModel>? items,
  Season season = Season.spring,
  WeatherInput weather = const WeatherInput(),
  Set<String> locked = const {},
  RuleStrictness strictness = RuleStrictness.strict,
  List<String> avoidedColors = const [],
  Map<String, String> materials = const {},
  List<String> avoidedMaterials = const [],
  FeedbackStats feedback = FeedbackStats.empty,
  SpecialEvent? event,
  Mood? mood,
  List<Set<String>> recentlyWorn = const [],
  Set<String> recentHashes = const {},
  Set<String> skip = const {},
}) =>
    AdvancedRequest(
      garments: items ?? wardrobe,
      slotOfCategory: slots,
      season: season,
      weather: weather,
      lockedIds: locked,
      strictness: strictness,
      avoidedColors: avoidedColors,
      materialOf: materials,
      avoidedMaterials: avoidedMaterials,
      feedback: feedback,
      event: event,
      mood: mood,
      recentlyWorn: recentlyWorn,
      recentHashes: recentHashes,
      skipHashes: skip,
    );

const engine = AdvancedSuggestionEngine();

bool valid(AdvancedCandidate c) {
  final s = c.pieces.map((p) => p.slot).toSet();
  final body = s.contains(OutfitSlot.onePiece) ||
      (s.contains(OutfitSlot.top) && s.contains(OutfitSlot.bottom));
  final ids = c.pieces.map((p) => p.garment.id).toList();
  return body && s.contains(OutfitSlot.shoes) && ids.toSet().length == ids.length;
}

void main() {
  test('tüm adaylar geçerli, temiz ve en fazla 5', () {
    final r = engine.suggest(req());
    expect(r.candidates, isNotEmpty);
    expect(r.candidates.length, lessThanOrEqualTo(5));
    for (final c in r.candidates) {
      expect(valid(c), isTrue, reason: '${c.garmentIds}');
      expect(c.pieces.every((p) => p.garment.status.wearable), isTrue);
    }
  });

  test('puan bileşenlerin toplamıdır ve sıralama azalan puana göredir', () {
    final r = engine.suggest(req());
    for (final c in r.candidates) {
      expect(c.score, c.parts.fold<int>(0, (s, p) => s + p.points));
    }
    // Belirleyici: aynı girdi aynı çıktı.
    final again = engine.suggest(req());
    expect(again.candidates.map((c) => c.hash).toList(),
        r.candidates.map((c) => c.hash).toList());
  });

  test('kirli ve arşivlenmiş parça kullanılmaz', () {
    final items = [
      ...wardrobe.where((x) => x.id != 't1'),
      g('t1', 'cat.tops', sub: 'cat.tops.tshirt', colors: [white], status: GarmentStatus.dirty),
      g('t9', 'cat.tops', colors: [white], archived: true),
    ];
    final r = engine.suggest(req(items: items));
    for (final c in r.candidates) {
      expect(c.garmentIds.contains('t1'), isFalse);
      expect(c.garmentIds.contains('t9'), isFalse);
    }
  });

  test('kilitli parça her adayda bulunur', () {
    final r = engine.suggest(req(locked: {'b2'}));
    expect(r.candidates, isNotEmpty);
    expect(r.candidates.every((c) => c.garmentIds.contains('b2')), isTrue);
  });

  test('aynı yuvada iki kilit çakışma gerekçesi döndürür', () {
    final r = engine.suggest(req(locked: {'b1', 'b2'}));
    expect(r.insufficient, isTrue);
    expect(r.missing.first.key, 'suggest2.missing.lock_conflict');
  });

  test('kirli kilitli parça açıklama döndürür', () {
    final items = [
      ...wardrobe.where((x) => x.id != 'b2'),
      g('b2', 'cat.bottoms', colors: [black], status: GarmentStatus.laundry),
    ];
    final r = engine.suggest(req(items: items, locked: {'b2'}));
    expect(r.missing.single.key, 'rule.missing.anchor_not_clean');
  });

  test('tek parça değiştirme: diğer parçalar korunur, yeniden puanlanır', () {
    final first = engine.suggest(req()).candidates.first;
    final opts = engine.replaceOptions(req(), first.pieces, OutfitSlot.shoes);
    expect(opts, isNotEmpty);
    final others = first.pieces.where((p) => p.slot != OutfitSlot.shoes).map((p) => p.garment.id).toSet();
    for (final o in opts) {
      expect(o.candidate.garmentIds.containsAll(others), isTrue);
      expect(o.candidate.inSlot(OutfitSlot.shoes)!.id, isNot(first.inSlot(OutfitSlot.shoes)!.id));
      expect(o.candidate.score, o.candidate.parts.fold<int>(0, (s, p) => s + p.points));
    }
  });

  test('tek kıyafetle beş kombin: kilit her adayda, setler farklı, en fazla 5', () {
    final many = [
      ...wardrobe,
      g('t4', 'cat.tops', colors: [white]),
      g('t5', 'cat.tops', colors: [black]),
      g('s3', 'cat.shoes', colors: [beige]),
    ];
    final r = engine.oneFive(req(items: many), 'b2');
    expect(r.candidates.length, 5);
    expect(r.candidates.every((c) => c.garmentIds.contains('b2')), isTrue);
    expect(r.candidates.map((c) => c.hash).toSet().length, 5);
  });

  test('yeterli geçerli kombin yoksa beşten az döner (dolgu yok)', () {
    final few = [
      g('t1', 'cat.tops', colors: [white]),
      g('b1', 'cat.bottoms', colors: [navy]),
      g('s1', 'cat.shoes', colors: [black]),
    ];
    final r = engine.oneFive(req(items: few), 't1');
    expect(r.candidates.length, 1);
  });

  test('parça özeti sırasız ve kararlıdır', () {
    expect(pieceHash(['a', 'b', 'c']), pieceHash(['c', 'a', 'b']));
    expect(pieceHash(['a', 'b']), isNot(pieceHash(['a', 'c'])));
    expect(pieceHash(['a']).length, 16);
  });

  test('son giyilen set elenir; son önerilen benzer set puan kaybeder', () {
    final first = engine.suggest(req()).candidates.first;
    final r = engine.suggest(req(recentlyWorn: [first.garmentIds]));
    expect(r.candidates.any((c) => c.hash == first.hash), isFalse);

    final r2 = engine.suggest(req(recentHashes: {first.hash}));
    final same = r2.candidates.where((c) => c.hash == first.hash).firstOrNull;
    if (same != null) {
      expect(same.parts.any((p) => p.key == 'suggest2.score.recent_repeat'), isTrue);
    }
  });

  test('yenile: gösterilen setler atlanır', () {
    final first = engine.suggest(req());
    final next = engine.suggest(req(skip: first.candidates.map((c) => c.hash).toSet()));
    final shown = first.candidates.map((c) => c.hash).toSet();
    expect(next.candidates.any((c) => shown.contains(c.hash)), isFalse);
  });

  test('beğenilmeyen set bir daha önerilmez, beğenilen puan kazanır', () {
    final first = engine.suggest(req()).candidates.first;
    final dis = FeedbackStats(dislikedHashes: {first.hash});
    expect(engine.suggest(req(feedback: dis)).candidates.any((c) => c.hash == first.hash), isFalse);

    final like = FeedbackStats(likedHashes: {first.hash});
    final c = engine.suggest(req(feedback: like)).candidates.firstWhere((c) => c.hash == first.hash);
    expect(c.parts.any((p) => p.key == 'suggest2.score.liked_before' && p.points > 0), isTrue);
  });

  test('öğrenme kapalı (boş istatistik) → kişiselleştirme bileşeni yok', () {
    final r = engine.suggest(req());
    for (final c in r.candidates) {
      expect(c.parts.any((p) => p.key.startsWith('suggest2.score.l')), isFalse);
    }
  });

  test('kaçınılan renk: strict elenir, relaxed cezalı', () {
    // Tek mavi üst t2 → 'blue'
    final strict = engine.suggest(req(avoidedColors: ['blue']));
    expect(strict.candidates.any((c) => c.garmentIds.contains('t2')), isFalse);
    final relaxed = engine.suggest(req(
        avoidedColors: ['blue'], strictness: RuleStrictness.relaxed, locked: {'t2'}));
    expect(relaxed.candidates, isNotEmpty);
    expect(relaxed.candidates.first.parts.any((p) => p.key == 'suggest2.score.avoided_color' && p.points < 0), isTrue);
  });

  test('kaçınılan malzeme strict modda elenir', () {
    final r = engine.suggest(req(materials: {'b1': 'denim'}, avoidedMaterials: ['denim']));
    expect(r.candidates.any((c) => c.garmentIds.contains('b1')), isFalse);
  });

  test('soğuk hava: dış giyim eklenir; sıcak havada dış giyim yok', () {
    final cold = engine.suggest(req(weather: const WeatherInput(tempC: 4)));
    expect(cold.candidates.every((c) => c.inSlot(OutfitSlot.outer) != null), isTrue);
    final hot = engine.suggest(req(weather: const WeatherInput(tempC: 31)));
    expect(hot.candidates.every((c) => c.inSlot(OutfitSlot.outer) == null), isTrue);
  });

  test('soğukta dış giyim yoksa uyarı verir', () {
    final noOuter = wardrobe.where((x) => x.id != 'o1').toList();
    final r = engine.suggest(req(items: noOuter, weather: const WeatherInput(tempC: 3)));
    expect(r.candidates.first.warnings.map((w) => w.key), contains('suggest2.warn.no_outer'));
  });

  test('resmi özel günde spor ayakkabı/tişört strict modda elenir', () {
    final r = engine.suggest(req(event: SpecialEvent.wedding));
    for (final c in r.candidates) {
      expect(c.garmentIds.contains('s1'), isFalse);
      expect(c.garmentIds.contains('t1'), isFalse);
      expect(c.parts.any((p) => p.key == 'suggest2.score.dress_code'), isTrue);
    }
  });

  test('ruh hali bileşeni açıklamayla döner', () {
    final items = [...wardrobe, g('t7', 'cat.tops', colors: [red])];
    final r = engine.suggest(req(items: items, mood: Mood.energetic));
    final top = r.candidates.first;
    expect(top.garmentIds.contains('t7'), isTrue);
    expect(top.parts.any((p) => p.key == 'suggest2.score.mood'), isTrue);
  });

  test('renk uyumsuzluğu strict modda kombin oluşturmaz', () {
    final clash = [
      g('t1', 'cat.tops', colors: [red]),
      g('b1', 'cat.bottoms', colors: [green]),
      g('s1', 'cat.shoes', colors: [blue]),
    ];
    final r = engine.suggest(req(items: clash));
    expect(r.insufficient, isTrue);
    final relaxed = engine.suggest(req(items: clash, strictness: RuleStrictness.relaxed));
    expect(relaxed.candidates, isNotEmpty);
    expect(relaxed.candidates.first.parts.first.points, lessThan(0));
  });

  test('yenileme: gövde korunur, ayakkabı/dış/aksesuar alternatifleri', () {
    final pieces = [
      SuggestionPiece(OutfitSlot.top, wardrobe[0]),
      SuggestionPiece(OutfitSlot.bottom, wardrobe[3]),
      SuggestionPiece(OutfitSlot.shoes, wardrobe[5]),
    ];
    final opts = engine.refreshOptions(req(), pieces);
    expect(opts[OutfitSlot.shoes]!.single.garment.id, 's2');
    expect(opts[OutfitSlot.outer]!.single.garment.id, 'o1');
    for (final l in opts.values) {
      for (final o in l) {
        expect(o.candidate.garmentIds.containsAll({'t1', 'b1'}), isTrue);
      }
    }
  });

  test('aksesuar planı: dolaptaki eşleşmeler ve dolapta olmayan fikirler ayrı', () {
    final plan = planAccessories(
        outfitDominants: [white, navy], garments: wardrobe, slotOfCategory: slots);
    expect(plan.owned[AccessoryKind.belt]!.single.garment.id, 'a1');
    expect(plan.ideas.any((i) => i.kind == AccessoryKind.belt), isFalse);
    expect(plan.ideas.any((i) => i.kind == AccessoryKind.bag), isTrue);
    expect(plan.ideas.any((i) => i.kind == AccessoryKind.hair && i.colorKey == null), isTrue);
  });
}
