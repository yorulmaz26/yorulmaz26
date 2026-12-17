/// Gelişmiş istatistikler ve Gardırop Sağlık Puanı.
///
/// Sağlık puanı YALNIZCA gardırobun işlevselliğini ölçer; kişinin bedeni,
/// görünüşü veya kişiliği puanlanmaz. Formül açıktır ve ekranda gösterilir:
///
///   Puan = 100 × (0,40·Kullanım + 0,20·Çeşitlilik + 0,25·Kombin + 0,15·Benzersizlik)
///
/// - Kullanım: aktif parçalardan son 90 günde en az bir kez giyilenlerin oranı.
///   Giyilme geçmişi 30 günden kısa veya 10 kayıttan az ise "yetersiz veri"
///   sayılır ve bu bileşen dışarıda bırakılıp ağırlıklar yeniden ölçeklenir.
/// - Çeşitlilik: temel yuvaların kapsanması (üst, alt/tek parça, ayakkabı,
///   dış giyim) ile farklı renk ailesi sayısının (5 ve üzeri tam) ortalaması.
/// - Kombin: kurulabilen gerçek geçerli kombin sayısı / 30 (30 ve üzeri tam).
/// - Benzersizlik: 1 − (aynı kategori + aynı baskın renk + aynı desendeki
///   tekrar parçaların oranı).
/// Aktif parça sayısı 5'ten azsa puan hesaplanmaz.
library;

import '../../../core/util/ids_and_dates.dart';
import '../../outfits/domain/suggestion_engine.dart' show slotOfGarment;
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/domain/wardrobe_v2_models.dart';

const healthWeights = (usage: 0.40, variety: 0.20, outfits: 0.25, unique: 0.15);
const healthMinItems = 5;
const healthMinHistoryDays = 30;
const healthMinWears = 10;
const healthUsageWindowDays = 90;
const healthOutfitsFull = 30;
const healthColorFamiliesFull = 5;

class HealthComponent {
  const HealthComponent(this.key, this.value, this.weight, {this.detail = const {}});
  final String key; // usage/variety/outfits/unique
  /// 0..1; null = yetersiz veri.
  final double? value;
  final double weight;
  final Map<String, Object> detail;
}

class HealthScore {
  const HealthScore({
    required this.score,
    required this.components,
    required this.activeItems,
    required this.partial,
  });

  /// 0..100; null = hesaplanamaz (yeterli parça yok).
  final int? score;
  final List<HealthComponent> components;
  final int activeItems;

  /// Bazı bileşenler veri yetersizliğinden dışarıda bırakıldı.
  final bool partial;
}

HealthScore computeHealthScore(
  List<GarmentModel> garments,
  List<WearRecord> wears,
  Map<String, OutfitSlot> slotOfCategory, {
  required DateTime today,
}) {
  final active = garments.where((g) => !g.archived).toList();
  final activeIds = {for (final g in active) g.id};

  // Kullanım
  final relevant = wears.where((w) => activeIds.contains(w.garmentId)).toList();
  String? first;
  for (final w in relevant) {
    if (first == null || w.localDate.compareTo(first) < 0) first = w.localDate;
  }
  final historyDays = first == null
      ? 0
      : DateTime(today.year, today.month, today.day)
          .difference(parseLocalDateKey(first))
          .inDays;
  final windowStart = localDateKey(
      DateTime(today.year, today.month, today.day - healthUsageWindowDays));
  final wornRecently = relevant
      .where((w) => w.localDate.compareTo(windowStart) >= 0)
      .map((w) => w.garmentId)
      .toSet();
  final usageOk = relevant.length >= healthMinWears &&
      historyDays >= healthMinHistoryDays;
  final usage = active.isEmpty || !usageOk
      ? null
      : wornRecently.length / active.length;

  // Çeşitlilik
  final slots = {for (final g in active) slotOfGarment(g, slotOfCategory)};
  var covered = 0;
  if (slots.contains(OutfitSlot.top)) covered++;
  if (slots.contains(OutfitSlot.bottom) || slots.contains(OutfitSlot.onePiece)) {
    covered++;
  }
  if (slots.contains(OutfitSlot.shoes)) covered++;
  if (slots.contains(OutfitSlot.outer)) covered++;
  final fams = {
    for (final g in active)
      if (g.colors.isNotEmpty) familyOf(g.colors.first),
  };
  final variety = active.isEmpty
      ? 0.0
      : (covered / 4 +
              (fams.length / healthColorFamiliesFull).clamp(0.0, 1.0)) /
          2;

  // Kombin
  final combos = countValidOutfits(active, slotOfCategory);
  final outfits = (combos.count / healthOutfitsFull).clamp(0.0, 1.0);

  // Benzersizlik
  final groups = <String, int>{};
  for (final g in active) {
    final key = [
      g.effectiveCategoryId,
      g.colors.isEmpty ? '-' : nearestNamedColor(g.colors.first),
      g.pattern?.name ?? '-',
    ].join('|');
    groups[key] = (groups[key] ?? 0) + 1;
  }
  final dupes = groups.values.fold<int>(0, (a, n) => a + (n - 1));
  final unique = active.isEmpty ? 0.0 : 1 - dupes / active.length;

  final components = [
    HealthComponent('usage', usage, healthWeights.usage, detail: {
      'worn': wornRecently.length,
      'active': active.length,
      'historyDays': historyDays,
      'wears': relevant.length,
    }),
    HealthComponent('variety', variety, healthWeights.variety, detail: {
      'slots': covered,
      'families': fams.length,
    }),
    HealthComponent('outfits', outfits, healthWeights.outfits, detail: {
      'count': combos.count,
      'capped': combos.capped,
    }),
    HealthComponent('unique', unique, healthWeights.unique, detail: {
      'dupes': dupes,
    }),
  ];
  if (active.length < healthMinItems) {
    return HealthScore(
        score: null,
        components: components,
        activeItems: active.length,
        partial: true);
  }
  var sum = 0.0, w = 0.0;
  for (final c in components) {
    if (c.value == null) continue;
    sum += c.value! * c.weight;
    w += c.weight;
  }
  return HealthScore(
    score: w == 0 ? null : (sum / w * 100).round().clamp(0, 100),
    components: components,
    activeItems: active.length,
    partial: usage == null,
  );
}

// ───────────────────────── Zaman serileri ─────────────────────────

class PeriodCount {
  const PeriodCount(this.key, this.count);
  final String key; // yyyy-MM veya yyyy
  final int count;
}

/// Son [months] ayın giyilme sayıları (en eski → en yeni; boş aylar 0).
List<PeriodCount> monthlyWears(List<WearRecord> wears,
    {required DateTime today, int months = 12}) {
  final keys = [
    for (var i = months - 1; i >= 0; i--)
      () {
        final d = DateTime(today.year, today.month - i, 1);
        return '${d.year}-${d.month.toString().padLeft(2, '0')}';
      }(),
  ];
  final counts = {for (final k in keys) k: 0};
  for (final w in wears) {
    final k = w.localDate.substring(0, 7);
    if (counts.containsKey(k)) counts[k] = counts[k]! + 1;
  }
  return [for (final k in keys) PeriodCount(k, counts[k]!)];
}

/// Yıllara göre giyilme sayıları (kayıt olan yıllar, artan).
List<PeriodCount> yearlyWears(List<WearRecord> wears) {
  final counts = <String, int>{};
  for (final w in wears) {
    final k = w.localDate.substring(0, 4);
    counts[k] = (counts[k] ?? 0) + 1;
  }
  final keys = counts.keys.toList()..sort();
  return [for (final k in keys) PeriodCount(k, counts[k]!)];
}

/// Giyilme kayıtlarına göre en çok kullanılan renk aileleri.
Map<ColorFamily, int> wearsByColorFamily(
    List<GarmentModel> garments, List<WearRecord> wears) {
  final fam = {
    for (final g in garments)
      if (g.colors.isNotEmpty) g.id: familyOf(g.colors.first),
  };
  final out = <ColorFamily, int>{};
  for (final w in wears) {
    final f = fam[w.garmentId];
    if (f != null) out[f] = (out[f] ?? 0) + 1;
  }
  return Map.fromEntries(
      out.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
}

/// Giyilme kayıtlarına göre en çok kullanılan ana kategoriler.
Map<String, int> wearsByCategory(
    List<GarmentModel> garments, List<WearRecord> wears) {
  final cat = {for (final g in garments) g.id: g.categoryId};
  final out = <String, int>{};
  for (final w in wears) {
    final c = cat[w.garmentId];
    if (c != null) out[c] = (out[c] ?? 0) + 1;
  }
  return Map.fromEntries(
      out.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
}
