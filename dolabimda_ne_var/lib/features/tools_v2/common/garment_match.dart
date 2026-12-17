/// Alışveriş analizi ve ilham panosunun ortak, açıklanabilir eşleştirme
/// kuralları. Tamamen yereldir; görüntü tanıma veya rastgele puan YOKTUR.
///
/// "Benzer" bir öneridir, kesin kopya iddiası değildir:
/// 1) Aynı kombin yuvası (üst, alt, ayakkabı…) ve aynı ana kategori.
/// 2) Baskın renk yakın: ikisi de nötrse açıklık farkı ≤ 0.18; değilse aynı
///    renk ailesi ve ton farkı ≤ 35°.
/// 3) Desen biliniyorsa aynı (girilmemiş desen düz kabul edilir).
library;

import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';

/// Kategori kimliğini ana kategoriye çeviren işlev (alt kategori → ebeveyn).
typedef TopLevelOf = String Function(String categoryId);

/// Yerleşik kategoriler için varsayılan çözümleyici; özel kategoriler
/// [CategoryInfo.parentId] üzerinden çözülür.
TopLevelOf topLevelResolver(List<CategoryInfo> cats) {
  final parent = <String, String?>{
    for (final c in builtinCategories) c.id: c.parent,
    for (final c in cats) c.id: c.parentId,
  };
  return (id) {
    var cur = id;
    for (var i = 0; i < 4; i++) {
      final p = parent[cur];
      if (p == null) return cur;
      cur = p;
    }
    return cur;
  };
}

/// İki rengin "yakın" olup olmadığı (kural 2).
bool colorsClose(String a, String b) {
  if (!isValidHex(a) || !isValidHex(b)) return false;
  final na = isNeutral(a), nb = isNeutral(b);
  if (na && nb) return (hexToHsl(a).l - hexToHsl(b).l).abs() <= 0.18;
  if (na != nb) return false;
  return familyOf(a) == familyOf(b) && hueDistance(a, b) <= 35;
}

/// Kıyafetin baskın rengi (renk girilmemişse null).
String? dominantColor(GarmentModel g) =>
    g.colors.where(isValidHex).firstOrNull;

/// Kullanıcının tarif ettiği parça (satın alma adayı veya ilham parçası).
class PieceSpec {
  const PieceSpec({
    required this.categoryId,
    this.color,
    this.pattern,
  });
  final String categoryId;

  /// Hex (ör. #1B1B1B). null → renk bilinmiyor.
  final String? color;
  final GarmentPattern? pattern;

  Map<String, Object?> toJson() => {
        'categoryId': categoryId,
        if (color != null) 'color': color,
        if (pattern != null) 'pattern': pattern!.name,
      };

  static PieceSpec? fromJson(Object? j) {
    if (j is! Map) return null;
    final c = j['categoryId'];
    if (c is! String || c.isEmpty) return null;
    final col = j['color'];
    return PieceSpec(
      categoryId: c,
      color: col is String && isValidHex(col) ? col : null,
      pattern: GarmentPattern.parse(j['pattern'] as String?),
    );
  }
}

/// Eşleşme kalitesi: tam (kategori + renk + desen) veya kısmi (renk bilinmiyor).
enum MatchLevel { strong, categoryOnly }

class GarmentMatch {
  const GarmentMatch(this.garment, this.level);
  final GarmentModel garment;
  final MatchLevel level;
}

/// [spec] ile benzer, arşivlenmemiş dolap parçaları (kural 1–3). Renk
/// bilinmiyorsa yalnızca kategori eşleşmesi döner ve öyle işaretlenir.
List<GarmentMatch> similarPieces(
  PieceSpec spec,
  List<GarmentModel> garments, {
  required Map<String, OutfitSlot> slotOfCategory,
  required TopLevelOf topLevelOf,
  String? excludeId,
}) {
  final slot = slotOfCategory[spec.categoryId] ?? OutfitSlot.accessory;
  final top = topLevelOf(spec.categoryId);
  final out = <GarmentMatch>[];
  for (final g in garments) {
    if (g.archived || g.id == excludeId) continue;
    if (slotOfGarmentLocal(g, slotOfCategory) != slot) continue;
    if (topLevelOf(g.categoryId) != top) continue;
    final gp = g.pattern ?? GarmentPattern.solid;
    final sp = spec.pattern ?? GarmentPattern.solid;
    if (spec.pattern != null && g.pattern != null && gp != sp) continue;
    if (spec.color == null) {
      out.add(GarmentMatch(g, MatchLevel.categoryOnly));
      continue;
    }
    final gc = dominantColor(g);
    if (gc == null || !colorsClose(spec.color!, gc)) continue;
    out.add(GarmentMatch(g, MatchLevel.strong));
  }
  out.sort((a, b) {
    final l = a.level.index.compareTo(b.level.index);
    if (l != 0) return l;
    final exact = (b.garment.effectiveCategoryId == spec.categoryId ? 1 : 0)
        .compareTo(a.garment.effectiveCategoryId == spec.categoryId ? 1 : 0);
    if (exact != 0) return exact;
    return a.garment.id.compareTo(b.garment.id);
  });
  return out;
}

/// Öneri motorundaki eşlemeyle aynı: alt kategori → kategori → aksesuar.
OutfitSlot slotOfGarmentLocal(GarmentModel g, Map<String, OutfitSlot> map) =>
    map[g.subcategoryId] ?? map[g.categoryId] ?? OutfitSlot.accessory;

/// Güvenli ürün bağlantısı doğrulaması: yalnızca https, geçerli ana makine,
/// kimlik bilgisi içermeyen adres. Bağlantıdan veri ÇEKİLMEZ; yalnızca not
/// olarak saklanır.
bool isSafeProductUrl(String input) {
  final s = input.trim();
  if (s.isEmpty || s.length > 2048) return false;
  final u = Uri.tryParse(s);
  if (u == null || u.scheme != 'https' || u.host.isEmpty) return false;
  if (u.userInfo.isNotEmpty) return false;
  if (!u.host.contains('.')) return false;
  return true;
}
