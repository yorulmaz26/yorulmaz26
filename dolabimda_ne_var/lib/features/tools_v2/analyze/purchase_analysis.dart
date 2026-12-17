/// Satın almadan önce gardırop uyumluluk analizi (/shopping/analyze).
///
/// Tamamen yerel ve açıklanabilir. Tek bir yüzde/puan ÜRETİLMEZ; yalnızca
/// bileşenler ve kullanılan veriler gösterilir:
/// - Yeni kombin sayısı: adayın katılabildiği GERÇEK geçerli kombinlerin
///   sayısı. Kurallar öneri motoruyla aynıdır (temiz + arşivlenmemiş parça,
///   mevsim, kategori tamlığı, renk uyumu [assessColors]). Aday birden çok
///   mevsime uyuyorsa her mevsim için geçerli kombinler birleştirilir ve aynı
///   parça seti bir kez sayılır.
/// - Renk uyumu: tamamlayıcı yuvalardaki kaç parçayla renk kuralını geçtiği.
/// - Benzer parçalar: [similarPieces] (kesin kopya iddiası değil).
/// - Yuva doluluğu: aynı yuvada, adayın mevsimlerine uyan kaç parça olduğu.
/// - Bütçe: kullanıcının girdiği isteğe bağlı sınır, açık listedeki aynı para
///   birimli toplam ve aday fiyatı. Fiyat tahmin edilmez.
library;

import '../../outfits/domain/suggestion_engine.dart';
import '../../shopping/domain/shopping_models.dart';
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../common/garment_match.dart';

/// Analizde adayın taşıdığı sabit kimlik (dolaptaki hiçbir kimlikle çakışmaz).
const candidateGarmentId = '__purchase_candidate__';

/// Sayım üst sınırı: çok büyük dolaplarda hesap süresini sınırlar; aşılırsa
/// sonuç "en az N" olarak gösterilir.
const outfitCountCap = 500;

class PurchaseCandidate {
  const PurchaseCandidate({
    required this.categoryId,
    this.colors = const [],
    this.pattern,
    this.seasons = const {},
    this.priceMinor,
    this.currency,
    this.kind = ShoppingKind.need,
    this.thumbPath,
  });

  final String categoryId;

  /// Hex renkler; ilki baskın renk.
  final List<String> colors;
  final GarmentPattern? pattern;
  final Set<Season> seasons;
  final int? priceMinor;
  final String? currency;
  final ShoppingKind kind;
  final String? thumbPath;

  bool get hasPrice => priceMinor != null && currency != null;

  /// Öneri motoruna verilecek varsayımsal parça.
  GarmentModel toGarment() => GarmentModel(
        id: candidateGarmentId,
        wardrobeId: '',
        categoryId: categoryId,
        colors: colors,
        pattern: pattern,
        seasons: seasons,
        photo: thumbPath == null
            ? null
            : GarmentPhotoInfo(
                id: candidateGarmentId,
                filePath: thumbPath!,
                thumbPath: thumbPath!,
                width: 0,
                height: 0,
              ),
      );
}

class BudgetCheck {
  const BudgetCheck({
    required this.currency,
    required this.openTotalMinor,
    required this.unknownPriceCount,
    this.limitMinor,
    this.candidateMinor,
  });

  final String currency;

  /// Açık (alınmamış) listede bu para birimindeki toplam; aday listedeyse
  /// iki kez sayılmaz.
  final int openTotalMinor;

  /// Fiyatı bilinmeyen açık öğe sayısı (toplama katılmaz).
  final int unknownPriceCount;
  final int? limitMinor;
  final int? candidateMinor;

  int get projectedMinor => openTotalMinor + (candidateMinor ?? 0);

  bool get overLimit => limitMinor != null && projectedMinor > limitMinor!;

  int get overByMinor => overLimit ? projectedMinor - limitMinor! : 0;
}

class PurchaseAnalysis {
  const PurchaseAnalysis({
    required this.slot,
    required this.seasonsUsed,
    required this.newOutfitCount,
    required this.countCapped,
    required this.colorCompatible,
    required this.colorChecked,
    required this.similar,
    required this.sameSlotInSeason,
    required this.preview,
    required this.missing,
    required this.cleanActiveCount,
    this.budget,
  });

  final OutfitSlot slot;
  final List<Season> seasonsUsed;

  /// Adayla oluşabilecek gerçek, geçerli ve birbirinden farklı kombin sayısı.
  final int newOutfitCount;
  final bool countCapped;

  /// Renk kuralını adayla birlikte geçen tamamlayıcı parça sayısı / bakılan.
  final int colorCompatible;
  final int colorChecked;
  final List<GarmentMatch> similar;

  /// Aynı yuvada, adayın mevsimlerine uyan mevcut parça sayısı.
  final int sameSlotInSeason;

  /// Adayla öneri motorunun ürettiği gerçek kombinler (en fazla 5).
  final List<SuggestionCandidate> preview;

  /// Kombin çıkmıyorsa nedenler.
  final List<Reason> missing;

  /// Hesaba katılan temiz ve aktif parça sayısı (kullanılan veri).
  final int cleanActiveCount;
  final BudgetCheck? budget;

  bool get fillsGap => sameSlotInSeason == 0;
}

class PurchaseAnalyzer {
  const PurchaseAnalyzer();

  PurchaseAnalysis analyze({
    required PurchaseCandidate candidate,
    required List<GarmentModel> garments,
    required Map<String, OutfitSlot> slotOfCategory,
    required TopLevelOf topLevelOf,
    required Season fallbackSeason,
    List<ShoppingEntry> shoppingList = const [],
    String? shoppingItemId,
    int? budgetLimitMinor,
  }) {
    final cand = candidate.toGarment();
    final slot = slotOfGarmentLocal(cand, slotOfCategory);
    final seasons = candidate.seasons.isEmpty
        ? [fallbackSeason]
        : (candidate.seasons.toList()..sort((a, b) => a.index.compareTo(b.index)));

    final active = garments.where((g) => !g.archived).toList();
    final cleanActive = active.where((g) => g.status.wearable).toList();

    // ── Gerçek yeni kombin sayısı ──
    final seen = <String>{};
    var capped = false;
    for (final s in seasons) {
      if (seen.length >= outfitCountCap) {
        capped = true;
        break;
      }
      capped = _collectCombos(
            cand: cand,
            slot: slot,
            pool: cleanActive.where((g) => g.fitsSeason(s)).toList(),
            slotMap: slotOfCategory,
            out: seen,
          ) ||
          capped;
    }

    // ── Renk uyumu (tamamlayıcı yuvalar) ──
    final candColor = candidate.colors.where(isValidHex).firstOrNull;
    final complementary = _complementarySlots(slot);
    var compatible = 0;
    var checked = 0;
    if (candColor != null) {
      for (final g in cleanActive) {
        if (!complementary.contains(slotOfGarmentLocal(g, slotOfCategory))) {
          continue;
        }
        final gc = dominantColor(g);
        if (gc == null) continue;
        checked++;
        if (assessColors([candColor, gc]).ok) compatible++;
      }
    }

    // ── Benzer parçalar ──
    final similar = similarPieces(
      PieceSpec(
        categoryId: candidate.categoryId,
        color: candColor,
        pattern: candidate.pattern,
      ),
      active,
      slotOfCategory: slotOfCategory,
      topLevelOf: topLevelOf,
    );

    final sameSlot = active
        .where((g) =>
            slotOfGarmentLocal(g, slotOfCategory) == slot &&
            seasons.any(g.fitsSeason))
        .length;

    // ── Önizleme: öneri motoru, aday sabit parça olarak ──
    final result = const SuggestionEngine().suggest(SuggestionRequest(
      garments: [...garments, cand],
      slotOfCategory: slotOfCategory,
      season: seasons.first,
      anchorGarmentId: candidateGarmentId,
    ));

    // ── Bütçe ──
    BudgetCheck? budget;
    final currency = candidate.currency;
    if (currency != null) {
      final others = shoppingList.where((e) => e.id != shoppingItemId);
      final b = ShoppingBudget.of(others);
      budget = BudgetCheck(
        currency: currency,
        openTotalMinor: b.totalsByCurrency[currency] ?? 0,
        unknownPriceCount: b.unknownPriceCount,
        limitMinor: budgetLimitMinor,
        candidateMinor: candidate.priceMinor,
      );
    }

    return PurchaseAnalysis(
      slot: slot,
      seasonsUsed: seasons,
      newOutfitCount: seen.length,
      countCapped: capped,
      colorCompatible: compatible,
      colorChecked: checked,
      similar: similar,
      sameSlotInSeason: sameSlot,
      preview: result.candidates,
      missing: result.missing,
      cleanActiveCount: cleanActive.length,
      budget: budget,
    );
  }

  static Set<OutfitSlot> _complementarySlots(OutfitSlot s) => switch (s) {
        OutfitSlot.top => {OutfitSlot.bottom, OutfitSlot.shoes, OutfitSlot.outer},
        OutfitSlot.bottom => {OutfitSlot.top, OutfitSlot.shoes, OutfitSlot.outer},
        OutfitSlot.onePiece => {OutfitSlot.shoes, OutfitSlot.outer},
        OutfitSlot.shoes => {
            OutfitSlot.top,
            OutfitSlot.bottom,
            OutfitSlot.onePiece,
          },
        OutfitSlot.outer => {
            OutfitSlot.top,
            OutfitSlot.bottom,
            OutfitSlot.onePiece,
          },
        OutfitSlot.accessory => {
            OutfitSlot.top,
            OutfitSlot.bottom,
            OutfitSlot.onePiece,
          },
      };

  /// Adayı içeren geçerli kombinleri [out] kümesine (sıralı kimlik anahtarı)
  /// ekler. Sınır aşılırsa true döner.
  static bool _collectCombos({
    required GarmentModel cand,
    required OutfitSlot slot,
    required List<GarmentModel> pool,
    required Map<String, OutfitSlot> slotMap,
    required Set<String> out,
  }) {
    List<GarmentModel> of(OutfitSlot s) {
      if (s == slot) return [cand];
      return pool.where((g) => slotOfGarmentLocal(g, slotMap) == s).toList();
    }

    final tops = of(OutfitSlot.top);
    final bottoms = of(OutfitSlot.bottom);
    final ones = of(OutfitSlot.onePiece);
    final shoes = of(OutfitSlot.shoes);

    final bases = <List<GarmentModel>>[];
    if (slot != OutfitSlot.onePiece) {
      for (final t in tops) {
        for (final b in bottoms) {
          bases.add([t, b]);
        }
      }
    }
    if (slot != OutfitSlot.top && slot != OutfitSlot.bottom) {
      for (final o in ones) {
        bases.add([o]);
      }
    }
    final extra = (slot == OutfitSlot.outer || slot == OutfitSlot.accessory)
        ? cand
        : null;

    for (final base in bases) {
      for (final s in shoes) {
        final pieces = [...base, s, ?extra];
        if (!pieces.any((p) => p.id == candidateGarmentId)) continue;
        final dom = [
          for (final p in pieces)
            if (dominantColor(p) != null) dominantColor(p)!
        ];
        if (!assessColors(dom).ok) continue;
        final key = (pieces.map((p) => p.id).toList()..sort()).join(',');
        out.add(key);
        if (out.length >= outfitCountCap) return true;
      }
    }
    return false;
  }
}
