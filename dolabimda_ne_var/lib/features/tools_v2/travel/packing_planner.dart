/// Seyahat/valiz planlayıcısı — tamamen yerel, deterministik, açıklanabilir.
///
/// Kurallar:
/// 1. Uygun parça: temiz, arşivlenmemiş, seyahat mevsimine uyan; seyahat
///    türünün kullanım alanına uyan (kullanım alanı girilmemiş parça uyar).
/// 2. Seyahat mevsimi: kullanıcının girdiği sıcaklıklardan (en yüksek ≥ 24 °C
///    yaz, en düşük ≤ 8 °C kış); yoksa türden (kayak → kış, deniz → yaz); o da
///    yoksa başlangıç ayından.
/// 3. Döngü: çamaşır imkânı varsa kıyafetler en fazla [laundryCycleDays]
///    günde bir tekrarlanabilir; yoksa her gün için ayrı plan yapılır.
/// 4. Az parçayla çeşitlilik: "az parça" tercihinde üst × alt kombin sayısı
///    döngüyü karşılayacak en küçük alt kümeler seçilir; "çeşitlilik"
///    tercihinde mümkün olduğunca farklı üst ve alt kullanılır.
/// 5. Her gün renk kuralını [assessColors] geçen bir kombin alır; aynı kombin,
///    farklı kombinler tükenmeden tekrarlanmaz.
/// 6. Soğuk koşulda (kış/sonbahar, en düşük < 15 °C veya kayak) renk uyumlu
///    tek bir dış giyim eklenir.
/// 7. Temel kalemler (iç çamaşırı, çorap…) miktarları öneridir; kullanıcı
///    düzenler. Ağırlık yalnızca kullanıcının girdiği değerlerden hesaplanır.
library;

import 'dart:math' as math;

import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../common/garment_match.dart';

const laundryCycleDays = 4;

enum TripKind {
  beach,
  business,
  city,
  camping,
  ski;

  String get labelKey => 'travel.kind.$name';
  static TripKind parse(String? s) =>
      TripKind.values.asNameMap()[s] ?? TripKind.city;

  /// Türün öncelikli kullanım alanı.
  Occasion get occasion => switch (this) {
        TripKind.business => Occasion.work,
        TripKind.camping || TripKind.ski => Occasion.sport,
        _ => Occasion.daily,
      };
}

/// Manuel hava koşulları (hava sağlayıcısı bağlı değil).
class TripConditions {
  const TripConditions({
    this.minTempC,
    this.maxTempC,
    this.rain = false,
    this.wind = false,
  });
  final int? minTempC;
  final int? maxTempC;
  final bool rain;
  final bool wind;

  bool get isEmpty => minTempC == null && maxTempC == null && !rain && !wind;

  Map<String, Object?> toJson() => {
        'source': 'manual',
        if (minTempC != null) 'minC': minTempC,
        if (maxTempC != null) 'maxC': maxTempC,
        'rain': rain,
        'wind': wind,
      };

  static TripConditions fromJson(Map<String, dynamic> j) => TripConditions(
        minTempC: (j['minC'] as num?)?.toInt(),
        maxTempC: (j['maxC'] as num?)?.toInt(),
        rain: j['rain'] == true,
        wind: j['wind'] == true,
      );
}

/// Kural 2.
Season tripSeason({
  required TripKind kind,
  required TripConditions conditions,
  required DateTime start,
}) {
  final max = conditions.maxTempC, min = conditions.minTempC;
  if (max != null && max >= 24) return Season.summer;
  if (min != null && min <= 8) return Season.winter;
  if (min != null || max != null) {
    final m = Season.ofMonth(start.month);
    // Ilıman sıcaklık: yaz/kış ayında bile geçiş mevsimi kabul edilir.
    if (m == Season.summer) return Season.spring;
    if (m == Season.winter) return Season.autumn;
    return m;
  }
  if (kind == TripKind.ski) return Season.winter;
  if (kind == TripKind.beach) return Season.summer;
  return Season.ofMonth(start.month);
}

bool tripIsCold(Season s, TripKind kind, TripConditions c) =>
    kind == TripKind.ski ||
    s == Season.winter ||
    s == Season.autumn ||
    (c.minTempC != null && c.minTempC! < 15);

int tripDays(DateTime start, DateTime end) {
  final a = DateTime.utc(start.year, start.month, start.day);
  final b = DateTime.utc(end.year, end.month, end.day);
  return math.max(1, b.difference(a).inDays + 1);
}

/// Planlanacak farklı gün sayısı (kural 3).
int planCycle(int days, bool laundry) =>
    laundry ? math.min(days, laundryCycleDays) : days;

class DayOutfit {
  const DayOutfit(this.dayIndex, this.pieces);
  final int dayIndex;
  final List<({OutfitSlot slot, GarmentModel garment})> pieces;
  Set<String> get garmentIds => {for (final p in pieces) p.garment.id};
}

class TripPlan {
  const TripPlan({
    required this.days,
    required this.season,
    required this.outfits,
    required this.missingSlots,
  });
  final int days;
  final Season season;
  final List<DayOutfit> outfits;

  /// Hiç uygun parça bulunmayan zorunlu yuvalar (eksik eşya uyarısı).
  final List<OutfitSlot> missingSlots;

  List<GarmentModel> get distinctGarments {
    final seen = <String, GarmentModel>{};
    for (final d in outfits) {
      for (final p in d.pieces) {
        seen.putIfAbsent(p.garment.id, () => p.garment);
      }
    }
    return seen.values.toList();
  }

  int get distinctComboCount =>
      outfits.map((o) => (o.garmentIds.toList()..sort()).join(',')).toSet().length;
}

class TripPlanner {
  const TripPlanner();

  TripPlan plan({
    required List<GarmentModel> garments,
    required Map<String, OutfitSlot> slotOfCategory,
    required TripKind kind,
    required TripConditions conditions,
    required DateTime start,
    required DateTime end,
    required bool laundry,
    bool preferFewPieces = true,
    Set<Occasion> events = const {},
  }) {
    final days = tripDays(start, end);
    final season = tripSeason(kind: kind, conditions: conditions, start: start);
    final cycle = planCycle(days, laundry);
    final occasion = kind.occasion;
    OutfitSlot slot(GarmentModel g) => slotOfGarmentLocal(g, slotOfCategory);

    bool eligible(GarmentModel g) =>
        !g.archived &&
        g.status.wearable &&
        g.fitsSeason(season) &&
        (g.occasions.isEmpty ||
            g.occasions.contains(occasion) ||
            g.occasions.any(events.contains));

    final pool = garments.where(eligible).toList()..sort(_rank);
    List<GarmentModel> of(OutfitSlot s) => pool.where((g) => slot(g) == s).toList();
    final tops = of(OutfitSlot.top);
    final bottoms = of(OutfitSlot.bottom);
    final ones = of(OutfitSlot.onePiece);
    final shoes = of(OutfitSlot.shoes);
    final outers = of(OutfitSlot.outer);

    final missing = <OutfitSlot>[];
    final hasSeparates = tops.isNotEmpty && bottoms.isNotEmpty;
    if (!hasSeparates && ones.isEmpty) {
      if (tops.isEmpty) missing.add(OutfitSlot.top);
      if (bottoms.isEmpty) missing.add(OutfitSlot.bottom);
    }
    if (shoes.isEmpty) missing.add(OutfitSlot.shoes);
    final cold = tripIsCold(season, kind, conditions);
    if (cold && outers.isEmpty) missing.add(OutfitSlot.outer);
    if (!hasSeparates && ones.isEmpty || shoes.isEmpty) {
      return TripPlan(days: days, season: season, outfits: const [], missingSlots: missing);
    }

    // Alt küme boyutları (kural 4) — kombin sayısı yetmezse büyütülür.
    int t, b;
    if (preferFewPieces) {
      t = math.min(tops.length, math.max(1, math.sqrt(cycle).ceil()));
      b = math.min(bottoms.length, math.max(1, (cycle / math.max(1, t)).ceil()));
    } else {
      t = math.min(tops.length, cycle);
      b = math.min(bottoms.length, math.max(1, (cycle / 2).ceil()));
    }
    var o = preferFewPieces ? 0 : math.min(ones.length, (cycle / 3).floor());

    List<List<GarmentModel>> combos() {
      final r = <List<GarmentModel>>[];
      final chosenShoes = <GarmentModel>[];
      List<GarmentModel>? withShoe(List<GarmentModel> base) {
        // Önce zaten seçilmiş ayakkabılar (az parça), sonra sıradakiler.
        for (final s in [...chosenShoes, ...shoes.where((x) => !chosenShoes.contains(x))]) {
          final pieces = [...base, s];
          if (_colorOk(pieces)) {
            if (!chosenShoes.contains(s)) chosenShoes.add(s);
            return pieces;
          }
        }
        return null;
      }

      if (hasSeparates) {
        // Köşegen sıra: art arda günler farklı üst VE farklı alt alır.
        final ts = tops.take(t).toList(), bs = bottoms.take(b).toList();
        for (var k = 0; k < bs.length; k++) {
          for (var i = 0; i < ts.length; i++) {
            final c = withShoe([ts[i], bs[(i + k) % bs.length]]);
            if (c != null) r.add(c);
          }
        }
      }
      for (final op in ones.take(o)) {
        final c = withShoe([op]);
        if (c != null) r.add(c);
      }
      return r;
    }

    var list = combos();
    // Yeterli farklı kombin yoksa havuzu büyüt (az parça → yine en küçük adım).
    while (list.length < cycle) {
      final canT = t < tops.length, canB = b < bottoms.length, canO = o < ones.length;
      if (!canT && !canB && !canO) break;
      if (canO && (!hasSeparates || (!canT && !canB))) {
        o++;
      } else if (canT && (t <= b || !canB)) {
        t++;
      } else if (canB) {
        b++;
      } else {
        o++;
      }
      list = combos();
    }
    if (list.isEmpty && ones.isNotEmpty && o == 0) {
      o = math.min(ones.length, cycle);
      list = combos();
    }

    GarmentModel? outer;
    if (cold && outers.isNotEmpty) {
      // Kombinlerin çoğuyla renk uyumlu ilk dış giyim.
      var best = -1;
      for (final ot in outers) {
        final ok = list.where((c) => _colorOk([...c, ot])).length;
        if (ok > best) {
          best = ok;
          outer = ot;
        }
      }
    }

    final outfits = <DayOutfit>[];
    if (list.isNotEmpty) {
      for (var d = 0; d < days; d++) {
        final c = list[(d % cycle) % list.length];
        outfits.add(DayOutfit(d, [
          for (final g in c) (slot: slot(g), garment: g),
          if (outer != null && _colorOk([...c, outer]))
            (slot: OutfitSlot.outer, garment: outer),
        ]));
      }
    } else {
      // Renk kuralı hiçbir kombine izin vermedi.
      missing.add(OutfitSlot.shoes);
    }
    return TripPlan(
        days: days, season: season, outfits: outfits, missingSlots: missing);
  }

  static bool _colorOk(List<GarmentModel> p) => assessColors([
        for (final g in p)
          if (dominantColor(g) != null) dominantColor(g)!
      ]).ok;

  /// Favoriler önce (seyahatte sevilen parçalar), sonra az giyilen, sonra kimlik.
  static int _rank(GarmentModel a, GarmentModel b) {
    final f = (b.favorite ? 1 : 0).compareTo(a.favorite ? 1 : 0);
    if (f != 0) return f;
    final w = a.wearCount.compareTo(b.wearCount);
    if (w != 0) return w;
    return a.id.compareTo(b.id);
  }
}

/// Temel kalem önerisi (kural 7). Etiketler i18n anahtarıdır.
class EssentialSuggestion {
  const EssentialSuggestion(this.labelKey, this.quantity);
  final String labelKey;
  final int quantity;
}

List<EssentialSuggestion> suggestEssentials({
  required int days,
  required bool laundry,
  required TripKind kind,
  required TripConditions conditions,
}) {
  final cycle = planCycle(days, laundry);
  return [
    EssentialSuggestion('packing.ess.underwear', cycle + 1),
    EssentialSuggestion('packing.ess.socks',
        kind == TripKind.beach ? math.max(1, (cycle / 2).ceil()) : cycle + 1),
    EssentialSuggestion('packing.ess.sleepwear', cycle > 4 ? 2 : 1),
    const EssentialSuggestion('packing.ess.toiletries', 1),
    const EssentialSuggestion('packing.ess.charger', 1),
    if (kind == TripKind.beach) const EssentialSuggestion('packing.ess.swimwear', 2),
    if (kind == TripKind.ski) EssentialSuggestion('packing.ess.thermal', math.min(cycle, 3)),
    if (kind == TripKind.ski) const EssentialSuggestion('packing.ess.gloves', 1),
    if (kind == TripKind.camping) const EssentialSuggestion('packing.ess.rain_layer', 1),
    if (conditions.rain && kind != TripKind.camping)
      const EssentialSuggestion('packing.ess.umbrella', 1),
  ];
}

/// Bagaj ağırlığı tahmini: yalnızca kullanıcının girdiği ağırlıklar.
class WeightEstimate {
  const WeightEstimate({
    required this.knownGrams,
    required this.missingCount,
    required this.totalCount,
    this.limitGrams,
  });
  final int knownGrams;

  /// Ağırlığı girilmemiş kalem sayısı (gerçek toplam bundan fazla olabilir).
  final int missingCount;
  final int totalCount;
  final int? limitGrams;

  bool get complete => missingCount == 0;

  /// Bilinen ağırlık zaten sınırı aşıyorsa kesin aşım.
  bool get overLimit => limitGrams != null && knownGrams > limitGrams!;

  /// Bilinen ağırlık sınırın altında ama eksik ağırlıklar yüzünden
  /// sonuç belirsiz.
  bool get uncertain => limitGrams != null && !overLimit && !complete;
}

WeightEstimate estimateWeight(
  Iterable<({int quantity, int? weightGrams})> items, {
  int? limitGrams,
}) {
  var known = 0, missing = 0, total = 0;
  for (final i in items) {
    if (i.quantity <= 0) continue;
    total++;
    if (i.weightGrams == null) {
      missing++;
    } else {
      known += i.weightGrams! * i.quantity;
    }
  }
  return WeightEstimate(
      knownGrams: known, missingCount: missing, totalCount: total, limitGrams: limitGrams);
}
