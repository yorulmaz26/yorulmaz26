import '../../wardrobe/domain/wardrobe_models.dart';

/// Maliyet/kullanım: yalnızca fiyatı bilinen ve en az bir kez giyilmiş
/// kıyafetler için hesaplanır. Aksi halde `null` = "henüz hesaplanamaz".
class CostPerWear {
  const CostPerWear(this.garmentId, this.currency, this.minorPerWear);
  final String garmentId;
  final String currency;
  final int minorPerWear;
}

class WardrobeStats {
  const WardrobeStats({
    required this.totalItems,
    required this.byCategory,
    required this.byStatus,
    required this.favorites,
    required this.totalWears,
    required this.wornItems,
    required this.neverWorn,
    required this.mostWorn,
    required this.leastWorn,
    required this.knownCostByCurrency,
    required this.pricedItems,
    required this.costPerWear,
    required this.avgCostPerWearByCurrency,
  });

  final int totalItems;

  /// Ana kategori kimliği → adet (çoktan aza).
  final Map<String, int> byCategory;
  final Map<GarmentStatus, int> byStatus;
  final int favorites;

  /// Gerçek kayıtlı giyilme toplamı (WearEvents).
  final int totalWears;
  final int wornItems;
  final int neverWorn;
  final List<GarmentModel> mostWorn; // giyilme > 0
  final List<GarmentModel> leastWorn; // en az giyilen (0 dahil)
  final Map<String, int> knownCostByCurrency; // minor units
  final int pricedItems;
  final List<CostPerWear> costPerWear;

  /// Para birimi başına ortalama maliyet/kullanım (toplam maliyet / toplam
  /// giyilme), yalnızca fiyatlı ve giyilmiş parçalar üzerinden.
  final Map<String, int> avgCostPerWearByCurrency;

  bool get isEmpty => totalItems == 0;
  bool get hasWearData => totalWears > 0;
  bool get costPerWearCalculable => costPerWear.isNotEmpty;
}

abstract final class StatsCalculator {
  /// [items] silinmemiş kıyafetler; arşivdekiler hesaba katılmaz.
  static WardrobeStats compute(List<GarmentModel> items, {int top = 3}) {
    final active = items.where((g) => !g.archived).toList();
    final byCat = <String, int>{};
    final byStatus = {for (final s in GarmentStatus.values) s: 0};
    var fav = 0, wears = 0, worn = 0;
    final cost = <String, int>{};
    var priced = 0;
    final cpw = <CostPerWear>[];
    final cpwCost = <String, int>{};
    final cpwWears = <String, int>{};
    for (final g in active) {
      byCat[g.categoryId] = (byCat[g.categoryId] ?? 0) + 1;
      byStatus[g.status] = byStatus[g.status]! + 1;
      if (g.favorite) fav++;
      wears += g.wearCount;
      if (g.wearCount > 0) worn++;
      final hasPrice = g.priceMinor != null && g.currency != null;
      if (hasPrice) {
        priced++;
        cost[g.currency!] = (cost[g.currency!] ?? 0) + g.priceMinor!;
        if (g.wearCount > 0) {
          cpw.add(CostPerWear(
              g.id, g.currency!, (g.priceMinor! / g.wearCount).round()));
          cpwCost[g.currency!] = (cpwCost[g.currency!] ?? 0) + g.priceMinor!;
          cpwWears[g.currency!] = (cpwWears[g.currency!] ?? 0) + g.wearCount;
        }
      }
    }
    final sortedCat = Map.fromEntries(
        byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
    final most = active.where((g) => g.wearCount > 0).toList()
      ..sort((a, b) => b.wearCount.compareTo(a.wearCount));
    final least = [...active]..sort((a, b) => a.wearCount.compareTo(b.wearCount));
    cpw.sort((a, b) => a.minorPerWear.compareTo(b.minorPerWear));
    return WardrobeStats(
      totalItems: active.length,
      byCategory: sortedCat,
      byStatus: byStatus,
      favorites: fav,
      totalWears: wears,
      wornItems: worn,
      neverWorn: active.length - worn,
      mostWorn: most.take(top).toList(),
      leastWorn: wears == 0 ? const [] : least.take(top).toList(),
      knownCostByCurrency: cost,
      pricedItems: priced,
      costPerWear: cpw,
      avgCostPerWearByCurrency: {
        for (final c in cpwCost.keys)
          c: (cpwCost[c]! / cpwWears[c]!).round(),
      },
    );
  }
}
