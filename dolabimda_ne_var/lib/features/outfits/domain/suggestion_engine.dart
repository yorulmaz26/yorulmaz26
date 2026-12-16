/// Temel (V1) kombin öneri motoru — tamamen yerel, çevrimdışı, açıklanabilir.
///
/// Kurallar (docs/suggestion-rules.md ile aynı):
/// 1. Uygunluk: yalnızca temiz (status=clean) ve arşivlenmemiş parçalar.
/// 2. Mevsim: seçilen mevsime uyan parçalar (mevsim girilmemiş parça her
///    mevsime uygun sayılır). Varsayılan mevsim tarihin ayından gelir.
/// 3. Etkinlik (isteğe bağlı): kullanım alanı girilmemiş parça her etkinliğe
///    uygundur.
/// 4. Kategori tamlığı: (üst + alt) veya tek parça, + ayakkabı zorunlu.
///    Sonbahar/kışta uygun dış giyim varsa eklenir. Aksesuar isteğe bağlıdır.
/// 5. Renk uyumu: [assessColors] — en fazla iki vurgu renk ailesi; iki aile
///    varsa analog veya tamamlayıcı olmalı.
/// 6. Sabit parça: kullanıcının seçtiği parça her adayda bulunur.
/// 7. Tekrar engeli: son 7 günde giyilen kombinin aynısı önerilmez; kayıtlı bir
///    kombinin aynısı "zaten kayıtlı" olarak işaretlenir ve sona alınır.
/// 8. Çeşitlilik: aynı üst+alt (veya aynı tek parça) iki adayda yer almaz;
///    en fazla 5 aday.
/// 9. Sıralama deterministiktir: az giyilen parçalar öne (rotasyon), eşitlikte
///    favoriler, sonra kimlik sırası. Rastgele puan YOKTUR.
///
/// Yeterli parça yoksa geçersiz kombinle doldurmak yerine eksikleri açıklayan
/// bir sonuç döner.
library;

import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';

/// Açıklama: i18n anahtarı + (çevrilecek) argüman anahtarları.
class Reason {
  const Reason(this.key, [this.args = const {}]);
  final String key;

  /// Değerleri i18n anahtarıdır (ör. {'slot': 'slot.shoes'}).
  final Map<String, String> args;

  @override
  bool operator ==(Object other) =>
      other is Reason && other.key == key && _mapEq(other.args, args);

  @override
  int get hashCode => Object.hash(key, args.length);

  @override
  String toString() => 'Reason($key, $args)';
}

bool _mapEq(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.keys.every((k) => a[k] == b[k]);

class SuggestionPiece {
  const SuggestionPiece(this.slot, this.garment);
  final OutfitSlot slot;
  final GarmentModel garment;
}

class SuggestionCandidate {
  const SuggestionCandidate({
    required this.pieces,
    required this.reasons,
    this.alreadySavedOutfitId,
  });

  final List<SuggestionPiece> pieces;
  final List<Reason> reasons;

  /// Aynı parça setine sahip kayıtlı kombin varsa kimliği.
  final String? alreadySavedOutfitId;

  bool get alreadySaved => alreadySavedOutfitId != null;
  Set<String> get garmentIds => {for (final p in pieces) p.garment.id};
}

class SuggestionResult {
  const SuggestionResult({
    required this.candidates,
    this.missing = const [],
  });

  final List<SuggestionCandidate> candidates;

  /// Aday çıkmadığında nedenler.
  final List<Reason> missing;

  bool get insufficient => candidates.isEmpty;
}

class SuggestionRequest {
  const SuggestionRequest({
    required this.garments,
    required this.slotOfCategory,
    required this.season,
    this.occasion,
    this.anchorGarmentId,
    this.recentlyWorn = const [],
    this.saved = const {},
    this.maxCandidates = 5,
  });

  final List<GarmentModel> garments;

  /// Kategori kimliği → kombin yuvası.
  final Map<String, OutfitSlot> slotOfCategory;
  final Season season;
  final Occasion? occasion;
  final String? anchorGarmentId;

  /// Son 7 günde giyilen kombinlerin parça kimliği setleri.
  final List<Set<String>> recentlyWorn;

  /// Kayıtlı kombinler: kombin kimliği → parça kimliği seti.
  final Map<String, Set<String>> saved;
  final int maxCandidates;
}

OutfitSlot slotOfGarment(GarmentModel g, Map<String, OutfitSlot> map) =>
    map[g.subcategoryId] ?? map[g.categoryId] ?? OutfitSlot.accessory;

const _maxCandidatesHard = 5;

class SuggestionEngine {
  const SuggestionEngine();

  SuggestionResult suggest(SuggestionRequest r) {
    final max = r.maxCandidates.clamp(1, _maxCandidatesHard);
    final seasonArg = r.season.labelKey;
    OutfitSlot slotOf(GarmentModel g) => slotOfGarment(g, r.slotOfCategory);

    final active = r.garments.where((g) => !g.archived).toList();
    bool eligible(GarmentModel g) =>
        g.status.wearable &&
        g.fitsSeason(r.season) &&
        (r.occasion == null ||
            g.occasions.isEmpty ||
            g.occasions.contains(r.occasion));

    // ── Sabit parça ──
    GarmentModel? anchor;
    if (r.anchorGarmentId != null) {
      anchor = r.garments.where((g) => g.id == r.anchorGarmentId).firstOrNull;
      if (anchor == null || anchor.archived) {
        return const SuggestionResult(
            candidates: [], missing: [Reason('rule.missing.anchor_unavailable')]);
      }
      if (!anchor.status.wearable) {
        return SuggestionResult(candidates: const [], missing: [
          Reason('rule.missing.anchor_not_clean',
              {'status': anchor.status.labelKey}),
        ]);
      }
    }
    final anchorSlot = anchor == null ? null : slotOf(anchor);

    List<GarmentModel> pool(OutfitSlot s) {
      if (anchor != null && anchorSlot == s) return [anchor];
      final l = active.where((g) => slotOf(g) == s && eligible(g)).toList();
      l.sort(_rank);
      return l;
    }

    final tops = pool(OutfitSlot.top);
    final bottoms = pool(OutfitSlot.bottom);
    final onePieces = pool(OutfitSlot.onePiece);
    final shoes = pool(OutfitSlot.shoes);
    final outers = pool(OutfitSlot.outer);
    final accessories = pool(OutfitSlot.accessory);

    // Sabit parça gövde ise diğer gövde türü kullanılmaz.
    final useSeparates = anchorSlot != OutfitSlot.onePiece;
    final useOnePiece =
        anchorSlot != OutfitSlot.top && anchorSlot != OutfitSlot.bottom;

    // ── Eksik analizi ──
    final missing = <Reason>[];
    final hasSeparates = useSeparates && tops.isNotEmpty && bottoms.isNotEmpty;
    final hasOnePiece = useOnePiece && onePieces.isNotEmpty;
    if (!hasSeparates && !hasOnePiece) {
      missing.add(const Reason('rule.missing.base'));
      if (useSeparates) {
        if (tops.isEmpty) missing.add(_why(OutfitSlot.top, active, slotOf, r));
        if (bottoms.isEmpty) {
          missing.add(_why(OutfitSlot.bottom, active, slotOf, r));
        }
      }
      if (useOnePiece && !useSeparates) {
        missing.add(_why(OutfitSlot.onePiece, active, slotOf, r));
      }
    }
    if (shoes.isEmpty) missing.add(_why(OutfitSlot.shoes, active, slotOf, r));
    if (missing.isNotEmpty) {
      return SuggestionResult(candidates: const [], missing: missing);
    }

    // ── Gövde adayları (çeşitlilik: her gövde en fazla bir aday) ──
    final bases = <List<SuggestionPiece>>[];
    if (hasSeparates) {
      for (final t in tops) {
        for (final b in bottoms) {
          bases.add([
            SuggestionPiece(OutfitSlot.top, t),
            SuggestionPiece(OutfitSlot.bottom, b),
          ]);
        }
      }
    }
    if (hasOnePiece) {
      for (final o in onePieces) {
        bases.add([SuggestionPiece(OutfitSlot.onePiece, o)]);
      }
    }

    final cold = r.season == Season.autumn || r.season == Season.winter;
    final mustOuter = anchorSlot == OutfitSlot.outer;
    final mustAccessory = anchorSlot == OutfitSlot.accessory;

    final candidates = <({SuggestionCandidate c, int wear, int fav, String key})>[];
    var rejectedColor = 0;
    var rejectedRepeat = 0;

    for (final base in bases) {
      SuggestionCandidate? found;
      var colorFail = false;
      var repeatFail = false;
      for (final s in shoes) {
        final pieces = [...base, SuggestionPiece(OutfitSlot.shoes, s)];
        if (!_colorOk(pieces)) {
          colorFail = true;
          continue;
        }
        final reasons = <Reason>[];
        // Dış giyim
        if (mustOuter) {
          pieces.add(SuggestionPiece(OutfitSlot.outer, anchor!));
          if (!_colorOk(pieces)) {
            colorFail = true;
            continue;
          }
        } else if (cold && outers.isNotEmpty) {
          for (final o in outers) {
            final withOuter = [...pieces, SuggestionPiece(OutfitSlot.outer, o)];
            if (_colorOk(withOuter)) {
              pieces.add(SuggestionPiece(OutfitSlot.outer, o));
              reasons.add(Reason('rule.outer.cold_season', {'season': seasonArg}));
              break;
            }
          }
        }
        // Aksesuar
        if (mustAccessory) {
          pieces.add(SuggestionPiece(OutfitSlot.accessory, anchor!));
          if (!_colorOk(pieces)) {
            colorFail = true;
            continue;
          }
        } else {
          for (final a in accessories) {
            final withAcc = [...pieces, SuggestionPiece(OutfitSlot.accessory, a)];
            if (_colorOk(withAcc)) {
              pieces.add(SuggestionPiece(OutfitSlot.accessory, a));
              reasons.add(const Reason('rule.accessory.added'));
              break;
            }
          }
        }
        final ids = {for (final p in pieces) p.garment.id};
        if (r.recentlyWorn.any((w) => _setEq(w, ids))) {
          repeatFail = true;
          continue;
        }
        String? savedId;
        for (final e in r.saved.entries) {
          if (_setEq(e.value, ids)) {
            savedId = e.key;
            break;
          }
        }
        final color = assessColors(_dominants(pieces));
        final allReasons = <Reason>[
          Reason(color.reasonKey),
          Reason('rule.season', {'season': seasonArg}),
          const Reason('rule.clean'),
          if (r.occasion != null)
            Reason('rule.occasion', {'occasion': r.occasion!.labelKey}),
          if (anchor != null) const Reason('rule.anchor'),
          ...reasons,
          if (pieces.every((p) => p.garment.wearCount == 0))
            const Reason('rule.fresh'),
          if (savedId != null) const Reason('rule.already_saved'),
        ];
        found = SuggestionCandidate(
          pieces: pieces,
          reasons: allReasons,
          alreadySavedOutfitId: savedId,
        );
        break;
      }
      if (found == null) {
        if (repeatFail) {
          rejectedRepeat++;
        } else if (colorFail) {
          rejectedColor++;
        }
        continue;
      }
      final sortedIds = (found.garmentIds.toList()..sort()).join(',');
      candidates.add((
        c: found,
        wear: found.pieces.fold(0, (s, p) => s + p.garment.wearCount),
        fav: found.pieces.where((p) => p.garment.favorite).length,
        key: sortedIds,
      ));
    }

    candidates.sort((a, b) {
      final saved = (a.c.alreadySaved ? 1 : 0).compareTo(b.c.alreadySaved ? 1 : 0);
      if (saved != 0) return saved;
      final w = a.wear.compareTo(b.wear);
      if (w != 0) return w;
      final f = b.fav.compareTo(a.fav);
      if (f != 0) return f;
      return a.key.compareTo(b.key);
    });

    // Çeşitlilik: aynı üst veya alt en fazla iki kez, ayakkabı tekrarı sınırlı.
    final picked = <SuggestionCandidate>[];
    final useCount = <String, int>{};
    for (final pass in [1, 2, 99]) {
      for (final x in candidates) {
        if (picked.length >= max) break;
        if (picked.contains(x.c)) continue;
        final body = x.c.pieces
            .where((p) => p.slot != OutfitSlot.accessory && p.slot != OutfitSlot.outer)
            .map((p) => p.garment.id)
            .where((id) => id != anchor?.id);
        if (body.any((id) => (useCount[id] ?? 0) >= pass)) continue;
        picked.add(x.c);
        for (final id in body) {
          useCount[id] = (useCount[id] ?? 0) + 1;
        }
      }
    }

    if (picked.isEmpty) {
      return SuggestionResult(candidates: const [], missing: [
        if (rejectedRepeat > 0) const Reason('rule.missing.repeat'),
        if (rejectedColor > 0 || rejectedRepeat == 0)
          const Reason('rule.missing.color'),
      ]);
    }
    return SuggestionResult(candidates: picked);
  }

  /// Bir yuvada neden uygun parça olmadığını açıklar.
  static Reason _why(OutfitSlot slot, List<GarmentModel> active,
      OutfitSlot Function(GarmentModel) slotOf, SuggestionRequest r) {
    final inSlot = active.where((g) => slotOf(g) == slot).toList();
    final args = {'slot': slot.labelKey};
    if (inSlot.isEmpty) return Reason('rule.missing.none', args);
    final clean = inSlot.where((g) => g.status.wearable).toList();
    if (clean.isEmpty) return Reason('rule.missing.dirty', args);
    final inSeason = clean.where((g) => g.fitsSeason(r.season)).toList();
    if (inSeason.isEmpty) {
      return Reason('rule.missing.season', {...args, 'season': r.season.labelKey});
    }
    return Reason('rule.missing.occasion', {
      ...args,
      if (r.occasion != null) 'occasion': r.occasion!.labelKey,
    });
  }

  static List<String> _dominants(List<SuggestionPiece> p) => [
        for (final x in p)
          if (x.garment.colors.isNotEmpty) x.garment.colors.first
      ];

  static bool _colorOk(List<SuggestionPiece> p) =>
      assessColors(_dominants(p)).ok;

  /// Az giyilen → favori → kimlik.
  static int _rank(GarmentModel a, GarmentModel b) {
    final w = a.wearCount.compareTo(b.wearCount);
    if (w != 0) return w;
    final f = (b.favorite ? 1 : 0).compareTo(a.favorite ? 1 : 0);
    if (f != 0) return f;
    return a.id.compareTo(b.id);
  }

  static bool _setEq(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);
}
