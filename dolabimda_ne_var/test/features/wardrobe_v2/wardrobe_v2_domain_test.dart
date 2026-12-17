import 'package:dolabimda_ne_var/features/stats/domain/advanced_stats.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/color_rules.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_v2_models.dart';
import 'package:flutter_test/flutter_test.dart';

const slots = {
  'cat.tops': OutfitSlot.top,
  'cat.bottoms': OutfitSlot.bottom,
  'cat.dresses': OutfitSlot.onePiece,
  'cat.shoes': OutfitSlot.shoes,
  'cat.outer': OutfitSlot.outer,
};

GarmentModel g(
  String id,
  String cat, {
  String color = '#1B1B1B',
  DateTime? created,
  bool archived = false,
  Set<Season> seasons = const {},
  GarmentPattern? pattern,
}) =>
    GarmentModel(
      id: id,
      wardrobeId: 'w',
      categoryId: cat,
      colors: [color],
      createdAt: created ?? DateTime(2026, 1, 1),
      archived: archived,
      seasons: seasons,
      pattern: pattern,
    );

void main() {
  final today = DateTime(2026, 12, 17);

  group('kullanılmayan kıyafet raporu', () {
    test('eşik gerçek son giyilmeye göre uygulanır', () {
      final items = [g('a', 'cat.tops'), g('b', 'cat.tops'), g('c', 'cat.tops')];
      final wears = [
        const WearRecord('a', '2026-12-10'),
        const WearRecord('b', '2026-08-01'),
        const WearRecord('b', '2026-06-01'),
      ];
      final r = unusedReport(items, wears, thresholdDays: 90, today: today);
      expect(r.items.map((e) => e.garment.id), ['c', 'b']);
      expect(r.items.last.lastWorn, '2026-08-01');
      expect(r.items.last.daysSince, 138);
      expect(r.items.first.lastWorn, isNull);
      expect(r.insufficientHistory, isFalse);
    });

    test('yeni eklenen ve hiç giyilmeyen parça değerlendirilmez', () {
      final items = [g('n', 'cat.tops', created: DateTime(2026, 12, 1))];
      final r = unusedReport(items, const [], thresholdDays: 30, today: today);
      expect(r.items, isEmpty);
      expect(r.tooNew, 1);
      expect(r.insufficientHistory, isTrue);
    });

    test('arşivdekiler hesaba katılmaz', () {
      final r = unusedReport([g('x', 'cat.tops', archived: true)], const [],
          thresholdDays: 30, today: today);
      expect(r.items, isEmpty);
    });
  });

  group('geçerli kombin sayımı', () {
    test('üst × alt × ayakkabı + tek parça × ayakkabı, renk kuralı', () {
      final items = [
        g('t1', 'cat.tops', color: '#F5F5F2'), // beyaz
        g('t2', 'cat.tops', color: '#C0392B'), // kırmızı
        g('b1', 'cat.bottoms', color: '#1F2A44'), // lacivert
        g('b2', 'cat.bottoms', color: '#3BA55C'), // yeşil (kırmızıyla çatışır mı?)
        g('d1', 'cat.dresses', color: '#1B1B1B'),
        g('s1', 'cat.shoes', color: '#1B1B1B'),
      ];
      final c = countValidOutfits(items, slots);
      // Kendi hesabımız: assessColors ile tek tek doğrula.
      var expected = 0;
      for (final t in ['#F5F5F2', '#C0392B']) {
        for (final b in ['#1F2A44', '#3BA55C']) {
          if (assessColors([t, b, '#1B1B1B']).ok) expected++;
        }
      }
      expected += 1; // elbise + siyah ayakkabı
      expect(c.count, expected);
      expect(c.missingSlots, isEmpty);
    });

    test('ayakkabı yoksa sıfır ve eksik yuva bildirilir', () {
      final c = countValidOutfits([g('t', 'cat.tops'), g('b', 'cat.bottoms')], slots);
      expect(c.count, 0);
      expect(c.missingSlots, [OutfitSlot.shoes]);
    });

    test('kapsül analizi hedef ve mevsim kapsamı', () {
      final items = [
        g('t', 'cat.tops', seasons: {Season.summer}),
        g('b', 'cat.bottoms'),
        g('s', 'cat.shoes'),
      ];
      final a = analyzeCapsule(items, slots, target: 2);
      expect(a.outfits.count, 1);
      expect(a.meetsTarget, isFalse);
      expect(a.seasonsCovered, {Season.summer});
      expect(a.bySlot[OutfitSlot.top], 1);
    });
  });

  group('görevler', () {
    test('7 farklı gün: aynı set tekrar sayılmaz', () {
      final w = [
        const WearRecord('a', '2026-12-01'),
        const WearRecord('b', '2026-12-01'),
        const WearRecord('a', '2026-12-02'),
        const WearRecord('b', '2026-12-02'), // aynı set → sayılmaz
        const WearRecord('c', '2026-12-03'),
        const WearRecord('d', '2026-11-30'), // dönem dışı
      ];
      final e = evaluateChallenge(
        template: ChallengeTemplate.sevenDays,
        startDate: '2026-12-01',
        endDate: '2026-12-14',
        today: DateTime(2026, 12, 5),
        wears: w,
      );
      expect(e.progress, 2);
      expect(e.state, ChallengeState.active);
    });

    test('unutulmuş parça giyilince tamamlanır', () {
      final e = evaluateChallenge(
        template: ChallengeTemplate.forgotten,
        startDate: '2026-12-01',
        endDate: '2026-12-14',
        today: DateTime(2026, 12, 3),
        wears: const [WearRecord('old', '2026-12-02')],
        candidateIds: const ['old'],
      );
      expect(e.state, ChallengeState.completed);
    });

    test('az parça: dışarıdan parça giyilen gün sayılmaz', () {
      final e = evaluateChallenge(
        template: ChallengeTemplate.fewPieces,
        startDate: '2026-12-01',
        endDate: '2026-12-07',
        today: DateTime(2026, 12, 8),
        wears: const [
          WearRecord('a', '2026-12-01'),
          WearRecord('a', '2026-12-02'),
          WearRecord('x', '2026-12-02'),
        ],
        candidateIds: const ['a', 'b', 'c'],
      );
      expect(e.progress, 1);
      expect(e.state, ChallengeState.expired);
    });

    test('alışverişsiz hafta: satın alma görevi bitirir, yoksa gün sayılır', () {
      ChallengeEval ev(List<String> p, DateTime d) => evaluateChallenge(
            template: ChallengeTemplate.noShopping,
            startDate: '2026-12-01',
            endDate: '2026-12-07',
            today: d,
            wears: const [],
            purchaseDates: p,
          );
      expect(ev(const ['2026-12-03'], DateTime(2026, 12, 4)).state,
          ChallengeState.failed);
      expect(ev(const ['2026-11-20'], DateTime(2026, 12, 4)).progress, 3);
      expect(ev(const [], DateTime(2026, 12, 8)).state, ChallengeState.completed);
    });
  });

  group('bakım', () {
    test('çelişkili semboller normalleştirilir', () {
      expect(normalizeCareSymbols(['wash_30', 'no_wash']), ['no_wash']);
      expect(normalizeCareSymbols(['wash_30', 'wash_40']), ['wash_40']);
      expect(normalizeCareSymbols(['no_tumble', 'line_dry', 'iron_low']),
          ['no_tumble', 'line_dry', 'iron_low']);
    });

    test('işlemler durum makinesine uyar', () {
      expect(CareAction.wash.allowedFrom(GarmentStatus.dirty), isTrue);
      expect(CareAction.wash.allowedFrom(GarmentStatus.clean), isFalse);
      expect(CareAction.iron.allowedFrom(GarmentStatus.clean), isTrue);
      expect(CareAction.iron.allowedFrom(GarmentStatus.dirty), isFalse);
      expect(CareAction.repaired.allowedFrom(GarmentStatus.repair), isTrue);
      expect(CareAction.done.allowedFrom(GarmentStatus.laundry), isTrue);
      expect(CareAction.done.allowedFrom(GarmentStatus.dirty), isFalse);
      expect(CareAction.fromNote('action:dryClean'), CareAction.dryClean);
    });
  });

  group('sağlık puanı', () {
    test('5 parçadan azsa puan yok', () {
      final h = computeHealthScore([g('a', 'cat.tops')], const [], slots, today: today);
      expect(h.score, isNull);
    });

    test('formül: kullanım verisi yoksa ağırlıklar yeniden ölçeklenir', () {
      final items = [
        g('t1', 'cat.tops', color: '#F5F5F2'),
        g('t2', 'cat.tops', color: '#F5F5F2'), // t1 ile aynı → tekrar
        g('b1', 'cat.bottoms', color: '#1F2A44'),
        g('s1', 'cat.shoes', color: '#1B1B1B'),
        g('o1', 'cat.outer', color: '#B98A54'),
      ];
      final h = computeHealthScore(items, const [], slots, today: today);
      expect(h.partial, isTrue);
      final usage = h.components.firstWhere((c) => c.key == 'usage');
      expect(usage.value, isNull);
      final variety = h.components.firstWhere((c) => c.key == 'variety').value!;
      final outfits = h.components.firstWhere((c) => c.key == 'outfits').value!;
      final unique = h.components.firstWhere((c) => c.key == 'unique').value!;
      // 4/4 yuva; aileler: nötr + kahverengi = 2 → (1 + 2/5) / 2
      expect(variety, closeTo(0.7, 1e-9));
      expect(outfits, closeTo(2 / 30, 1e-9)); // 2 üst × 1 alt × 1 ayakkabı
      expect(unique, closeTo(0.8, 1e-9));
      final expected =
          ((0.20 * variety + 0.25 * outfits + 0.15 * unique) / 0.60 * 100).round();
      expect(h.score, expected);
    });

    test('yeterli geçmişle kullanım bileşeni hesaplanır', () {
      final items = [for (var i = 0; i < 5; i++) g('t$i', 'cat.tops')];
      final wears = [
        for (var d = 0; d < 10; d++)
          WearRecord('t0', '2026-${(d < 5 ? 10 : 12)}-${(10 + d).toString().padLeft(2, '0')}'),
        const WearRecord('t1', '2026-12-01'),
      ];
      final h = computeHealthScore(items, wears, slots, today: today);
      final usage = h.components.firstWhere((c) => c.key == 'usage');
      expect(usage.value, closeTo(2 / 5, 1e-9));
      expect(h.partial, isFalse);
    });

    test('aylık seri 12 ay ve boş aylar sıfır', () {
      final m = monthlyWears(const [
        WearRecord('a', '2026-12-01'),
        WearRecord('a', '2026-12-02'),
        WearRecord('a', '2025-12-31'), // 12 ay dışı
        WearRecord('a', '2026-01-05'),
      ], today: today);
      expect(m.length, 12);
      expect(m.first.key, '2026-01');
      expect(m.first.count, 1);
      expect(m.last.count, 2);
      expect(yearlyWears(const [
        WearRecord('a', '2025-12-31'),
        WearRecord('a', '2026-01-05'),
      ]).map((e) => e.key), ['2025', '2026']);
    });
  });
}
