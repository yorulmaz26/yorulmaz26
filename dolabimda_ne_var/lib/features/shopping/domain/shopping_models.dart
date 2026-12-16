/// Alışveriş listesi öğesi (tipli domain modeli).
enum ShoppingKind {
  need,
  want;

  static ShoppingKind parse(String? s) =>
      ShoppingKind.values.asNameMap()[s] ?? ShoppingKind.need;
  String get labelKey => 'shop.kind.$name';
}

class ShoppingEntry {
  const ShoppingEntry({
    required this.id,
    required this.name,
    this.kind = ShoppingKind.need,
    this.categoryId,
    this.estPriceMinor,
    this.currency,
    this.priority = 2,
    this.note,
    this.bought = false,
    this.boughtAt,
    this.transferredGarmentId,
    this.createdAt,
  });

  final String id;
  final String name;
  final ShoppingKind kind;
  final String? categoryId;
  final int? estPriceMinor;
  final String? currency;

  /// 1 = yüksek, 2 = orta, 3 = düşük.
  final int priority;
  final String? note;
  final bool bought;
  final DateTime? boughtAt;
  final String? transferredGarmentId;
  final DateTime? createdAt;

  bool get hasPrice => estPriceMinor != null && currency != null;
  bool get transferred => transferredGarmentId != null;
}

/// Bütçe özeti: yalnızca fiyatı bilinen, alınmamış öğeler para birimi
/// bazında toplanır; fiyatı bilinmeyenler ayrıca sayılır (tahmin uydurulmaz).
class ShoppingBudget {
  const ShoppingBudget({
    required this.totalsByCurrency,
    required this.unknownPriceCount,
    required this.openCount,
  });
  final Map<String, int> totalsByCurrency; // minor units
  final int unknownPriceCount;
  final int openCount;

  bool get hasAnyTotal => totalsByCurrency.isNotEmpty;

  static ShoppingBudget of(Iterable<ShoppingEntry> items) {
    final totals = <String, int>{};
    var unknown = 0;
    var open = 0;
    for (final i in items) {
      if (i.bought) continue;
      open++;
      if (!i.hasPrice) {
        unknown++;
        continue;
      }
      totals[i.currency!] = (totals[i.currency!] ?? 0) + i.estPriceMinor!;
    }
    return ShoppingBudget(
        totalsByCurrency: totals, unknownPriceCount: unknown, openCount: open);
  }
}

/// Açık öğeleri önceliğe, sonra eklenme sırasına göre sıralar.
List<ShoppingEntry> sortOpen(Iterable<ShoppingEntry> items) {
  final l = items.where((i) => !i.bought).toList()
    ..sort((a, b) {
      final p = a.priority.compareTo(b.priority);
      if (p != 0) return p;
      return (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0));
    });
  return l;
}
