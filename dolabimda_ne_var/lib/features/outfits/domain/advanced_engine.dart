/// Gelişmiş (V2) kombin öneri motoru — tamamen yerel, çevrimdışı, açıklanabilir.
///
/// Temel motorun ([SuggestionEngine]) kurallarına ek olarak:
/// * Kilitli parçalar: kullanıcının "bunu giy" dediği parçalar her adayda olur.
/// * Tek parça değiştirme: diğer parçalar korunur, alternatifler yeniden puanlanır.
/// * Hava (sıcaklık/yağış/rüzgâr), etkinlik/özel gün (dress code), ruh hali,
///   stil etiketleri, favori/kaçınılan renk ve malzeme.
/// * Kural esnekliği: `strict` → renk/etkinlik/kaçınma kuralları sert filtre;
///   `relaxed` → aynı kurallar puan cezasıdır (aday yine geçerli kalır).
/// * Öğrenme: yalnızca kullanıcının açık beğeni/ret geri bildirimleri ve
///   öğrenme açıksa kullanılır.
/// * Tekrar: son giyilen setler elenir; son önerilen/kayıtlı benzer setler
///   (aynı parça özeti) puan kaybeder.
///
/// Puan bileşenleri tamsayıdır ve her biri bir açıklama anahtarıyla döner;
/// rastgele puan YOKTUR. Puan kombine aittir, kullanıcının görünüşü veya bedeni
/// asla puanlanmaz.
library;

import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import 'suggestion_engine.dart';

// ───────────────────────── Girdi modelleri ─────────────────────────

enum Precip {
  none,
  rain,
  snow;

  String get labelKey => 'weather.precip.$name';
  static Precip parse(String? s) => Precip.values.asNameMap()[s] ?? Precip.none;
}

/// Hava girdisi (sağlayıcıdan veya kullanıcıdan). Tüm alanlar isteğe bağlı.
class WeatherInput {
  const WeatherInput({this.tempC, this.precip = Precip.none, this.windKmh});
  final double? tempC;
  final Precip precip;
  final double? windKmh;

  bool get cold => tempC != null && tempC! < 12;
  bool get cool => tempC != null && tempC! >= 12 && tempC! < 18;
  bool get hot => tempC != null && tempC! >= 26;
  bool get windy => windKmh != null && windKmh! >= 30;
  bool get wet => precip != Precip.none;
  bool get isEmpty => tempC == null && precip == Precip.none && windKmh == null;
}

/// Kıyafet kuralları için resmiyet düzeyi.
enum DressCode {
  formal,
  smart,
  casual,
  active;

  String get labelKey => 'events.dress.$name';
}

/// Özel günler. Her biri bir dress code ve isteğe bağlı kullanım alanı taşır.
enum SpecialEvent {
  wedding(DressCode.formal, Occasion.special),
  engagement(DressCode.formal, Occasion.special),
  graduation(DressCode.smart, Occasion.special),
  jobInterview(DressCode.smart, Occasion.work),
  schoolWork(DressCode.smart, Occasion.work),
  birthday(DressCode.casual, Occasion.special),
  anniversary(DressCode.smart, Occasion.special);

  const SpecialEvent(this.dressCode, this.occasion);
  final DressCode dressCode;
  final Occasion occasion;

  String get id => switch (this) {
        jobInterview => 'job_interview',
        schoolWork => 'school_work',
        _ => name,
      };
  String get labelKey => 'events.$id';
  String get hintKey => 'events.$id.hint';
  static SpecialEvent? parse(String? s) =>
      SpecialEvent.values.where((e) => e.id == s || e.name == s).firstOrNull;
}

/// Hissiyat (kullanıcının o günkü isteği; kullanıcıyı etiketlemez).
enum Mood {
  relaxed,
  energetic,
  classic,
  romantic,
  sporty,
  minimal,
  bold;

  String get labelKey => 'mood.$name';
  String get descKey => 'mood.$name.desc';
  static Mood? parse(String? s) => Mood.values.asNameMap()[s];
}

/// Kural esnekliği (UserPrefs.ruleStrictness).
enum RuleStrictness {
  strict,
  relaxed;

  String get labelKey => 'style2.strictness.$name';
  static RuleStrictness parse(String? s) =>
      RuleStrictness.values.asNameMap()[s] ?? RuleStrictness.strict;
}

/// Geri bildirim özeti (öğrenme kapalıysa boş verilir).
class FeedbackStats {
  const FeedbackStats({
    this.likedHashes = const {},
    this.dislikedHashes = const {},
    this.garmentScore = const {},
  });

  final Set<String> likedHashes;
  final Set<String> dislikedHashes;

  /// Kıyafet → (beğeni sayısı − ret sayısı).
  final Map<String, int> garmentScore;

  static const empty = FeedbackStats();
  bool get isEmpty =>
      likedHashes.isEmpty && dislikedHashes.isEmpty && garmentScore.isEmpty;
}

class AdvancedRequest {
  const AdvancedRequest({
    required this.garments,
    required this.slotOfCategory,
    required this.season,
    this.weather = const WeatherInput(),
    this.occasion,
    this.event,
    this.mood,
    this.styleTags = const [],
    this.lockedIds = const {},
    this.excludeIds = const {},
    this.recentlyWorn = const [],
    this.recentHashes = const {},
    this.saved = const {},
    this.feedback = FeedbackStats.empty,
    this.favoriteColors = const [],
    this.avoidedColors = const [],
    this.materialOf = const {},
    this.favoriteMaterials = const [],
    this.avoidedMaterials = const [],
    this.strictness = RuleStrictness.strict,
    this.maxCandidates = 5,
    this.skipHashes = const {},
  });

  final List<GarmentModel> garments;
  final Map<String, OutfitSlot> slotOfCategory;
  final Season season;
  final WeatherInput weather;
  final Occasion? occasion;
  final SpecialEvent? event;
  final Mood? mood;
  final List<String> styleTags;

  /// Her adayda bulunması gereken parçalar (yuva başına en fazla bir; aksesuar hariç).
  final Set<String> lockedIds;

  /// Hiç kullanılmayacak parçalar.
  final Set<String> excludeIds;

  /// Son 7 günde giyilen setler (aynısı önerilmez).
  final List<Set<String>> recentlyWorn;

  /// Son dönemde önerilen/kaydedilen setlerin özetleri (benzerlik cezası).
  final Set<String> recentHashes;
  final Map<String, Set<String>> saved;
  final FeedbackStats feedback;

  /// namedColors anahtarları.
  final List<String> favoriteColors;
  final List<String> avoidedColors;

  /// Kıyafet → malzeme anahtarı (kayıt yoksa eksik).
  final Map<String, String> materialOf;
  final List<String> favoriteMaterials;
  final List<String> avoidedMaterials;
  final RuleStrictness strictness;
  final int maxCandidates;

  /// "Yenile": daha önce gösterilen setler atlanır.
  final Set<String> skipHashes;

  Occasion? get effectiveOccasion => event?.occasion ?? occasion;

  AdvancedRequest copyWith({
    Set<String>? lockedIds,
    Set<String>? excludeIds,
    Set<String>? skipHashes,
    int? maxCandidates,
    WeatherInput? weather,
  }) =>
      AdvancedRequest(
        garments: garments,
        slotOfCategory: slotOfCategory,
        season: season,
        weather: weather ?? this.weather,
        occasion: occasion,
        event: event,
        mood: mood,
        styleTags: styleTags,
        lockedIds: lockedIds ?? this.lockedIds,
        excludeIds: excludeIds ?? this.excludeIds,
        recentlyWorn: recentlyWorn,
        recentHashes: recentHashes,
        saved: saved,
        feedback: feedback,
        favoriteColors: favoriteColors,
        avoidedColors: avoidedColors,
        materialOf: materialOf,
        favoriteMaterials: favoriteMaterials,
        avoidedMaterials: avoidedMaterials,
        strictness: strictness,
        maxCandidates: maxCandidates ?? this.maxCandidates,
        skipHashes: skipHashes ?? this.skipHashes,
      );
}

// ───────────────────────── Çıktı modelleri ─────────────────────────

/// Bir puan bileşeni: i18n anahtarı + argümanlar + tamsayı puan.
class ScorePart {
  const ScorePart(this.key, this.points, [this.args = const {}]);
  final String key;
  final int points;
  final Map<String, String> args;

  Reason get reason => Reason(key, args);

  @override
  String toString() => '$key:$points';
}

class AdvancedCandidate {
  const AdvancedCandidate({
    required this.pieces,
    required this.parts,
    required this.hash,
    this.alreadySavedOutfitId,
    this.warnings = const [],
  });

  final List<SuggestionPiece> pieces;
  final List<ScorePart> parts;
  final String hash;
  final String? alreadySavedOutfitId;

  /// Kesin olmayan durumlar (ör. hava için dış giyim yok).
  final List<Reason> warnings;

  int get score => parts.fold(0, (s, p) => s + p.points);
  bool get alreadySaved => alreadySavedOutfitId != null;
  Set<String> get garmentIds => {for (final p in pieces) p.garment.id};
  GarmentModel? inSlot(OutfitSlot s) =>
      pieces.where((p) => p.slot == s).firstOrNull?.garment;

  /// Temel motorla uyumlu görünüm (mevcut kartlar/ekranlar için).
  SuggestionCandidate toBasic() => SuggestionCandidate(
        pieces: pieces,
        reasons: [for (final p in parts) p.reason, ...warnings],
        alreadySavedOutfitId: alreadySavedOutfitId,
      );
}

class AdvancedResult {
  const AdvancedResult({
    required this.candidates,
    this.missing = const [],
    this.totalValid = 0,
  });
  final List<AdvancedCandidate> candidates;
  final List<Reason> missing;

  /// Kurallara uyan toplam geçerli set sayısı (gösterilenden fazla olabilir).
  final int totalValid;
  bool get insufficient => candidates.isEmpty;
}

/// Tek parça değiştirme seçeneği.
class ReplaceOption {
  const ReplaceOption(this.garment, this.candidate);
  final GarmentModel garment;
  final AdvancedCandidate candidate;
}

// ───────────────────────── Yardımcılar ─────────────────────────

/// Sıralanmış parça kimliklerinin kararlı özeti (FNV-1a 64, hex).
String pieceHash(Iterable<String> garmentIds) {
  final ids = garmentIds.toSet().toList()..sort();
  var h = BigInt.parse('cbf29ce484222325', radix: 16);
  final prime = BigInt.parse('100000001b3', radix: 16);
  final mask = (BigInt.one << 64) - BigInt.one;
  for (final c in ids.join('|').codeUnits) {
    h = ((h ^ BigInt.from(c)) * prime) & mask;
  }
  return h.toRadixString(16).padLeft(16, '0');
}

/// Kategori → resmiyet. Bilinmeyen kategoriler nötr (her koda uyar).
const _formalCats = {
  'cat.suits',
  'cat.outerwear.blazer',
  'cat.shoes.heels',
  'cat.shoes.loafers',
  'cat.tops.shirt',
  'cat.tops.blouse',
  'cat.dresses',
  'cat.bottoms.trousers',
  'cat.ties',
  'cat.watches',
  'cat.outerwear.coat',
  'cat.outerwear.trench',
  'cat.skirts',
  'cat.jewelry',
};
const _casualCats = {
  'cat.tops.tshirt',
  'cat.bottoms.jeans',
  'cat.bottoms.shorts',
  'cat.shoes.sneakers',
  'cat.shoes.sandals',
  'cat.bottoms.leggings',
  'cat.tops.cardigan',
};
const _activeCats = {
  'cat.shoes.sneakers',
  'cat.bottoms.leggings',
  'cat.tops.tshirt',
  'cat.bottoms.shorts',
};

/// Resmi günde uygunsuz sayılan (strict'te elenen) kategoriler.
const _tooCasualForFormal = {
  'cat.bottoms.shorts',
  'cat.shoes.sandals',
  'cat.bottoms.leggings',
  'cat.shoes.sneakers',
  'cat.tops.tshirt',
};

const _brightNames = {
  'red', 'coral', 'fuchsia', 'orange', 'yellow', 'mustard', 'green',
  'emerald', 'turquoise', 'cobalt', 'blue', 'purple',
};
const _softNames = {
  'powderpink', 'pink', 'salmon', 'lilac', 'lavender', 'cream', 'mint',
  'lightblue', 'white',
};

bool _catIn(GarmentModel g, Set<String> cats) =>
    cats.contains(g.effectiveCategoryId) || cats.contains(g.categoryId);

String? _dominantName(GarmentModel g) =>
    g.colors.isEmpty ? null : nearestNamedColor(g.colors.first);

class AdvancedSuggestionEngine {
  const AdvancedSuggestionEngine();

  static const hardMax = 5;

  OutfitSlot _slot(AdvancedRequest r, GarmentModel g) =>
      slotOfGarment(g, r.slotOfCategory);

  // ── Uygunluk ──

  /// Sert filtre: null → uygun; aksi halde eleme gerekçesi.
  String? _ineligible(AdvancedRequest r, GarmentModel g, {bool locked = false}) {
    if (g.archived) return 'archived';
    if (!g.status.wearable) return 'dirty';
    if (r.excludeIds.contains(g.id)) return 'excluded';
    if (locked) return null; // kullanıcı açıkça seçti
    if (!g.fitsSeason(r.season)) return 'season';
    final strict = r.strictness == RuleStrictness.strict;
    if (strict) {
      final occ = r.effectiveOccasion;
      if (occ != null && g.occasions.isNotEmpty && !g.occasions.contains(occ)) {
        return 'occasion';
      }
      final name = _dominantName(g);
      if (name != null && r.avoidedColors.contains(name)) return 'avoided_color';
      final m = r.materialOf[g.id];
      if (m != null && r.avoidedMaterials.contains(m)) return 'avoided_material';
      if (r.event?.dressCode == DressCode.formal &&
          _catIn(g, _tooCasualForFormal)) {
        return 'dress_code';
      }
      // Aşırı hava koşulu: sıcakta dış giyim, soğukta şort/sandalet yok.
      final slot = _slot(r, g);
      if (r.weather.hot && slot == OutfitSlot.outer) return 'weather';
      if (r.weather.cold &&
          (_catIn(g, const {'cat.bottoms.shorts', 'cat.shoes.sandals'}))) {
        return 'weather';
      }
      if (r.weather.precip == Precip.snow &&
          _catIn(g, const {'cat.shoes.sandals'})) {
        return 'weather';
      }
    }
    return null;
  }

  // ── Puanlama ──

  List<ScorePart> _score(AdvancedRequest r, List<SuggestionPiece> pieces,
      {required String hash}) {
    final parts = <ScorePart>[];
    final strict = r.strictness == RuleStrictness.strict;
    final dominants = [
      for (final p in pieces)
        if (p.garment.colors.isNotEmpty) p.garment.colors.first
    ];
    final color = assessColors(dominants);
    parts.add(ScorePart(color.reasonKey, color.ok ? 10 : -15));

    // Favori / kaçınılan renk
    final names = [for (final p in pieces) _dominantName(p.garment)];
    final favHits = names.where((n) => n != null && r.favoriteColors.contains(n)).length;
    if (favHits > 0) {
      parts.add(ScorePart('suggest2.score.fav_color', (favHits * 4).clamp(0, 8)));
    }
    final avoidHits = names.where((n) => n != null && r.avoidedColors.contains(n)).length;
    if (avoidHits > 0 && !strict) {
      parts.add(ScorePart('suggest2.score.avoided_color', -8 * avoidHits));
    } else if (avoidHits > 0) {
      // Strict'te yalnızca kilitli parça bu yola düşer.
      parts.add(ScorePart('suggest2.score.avoided_color_locked', 0));
    }

    // Malzeme
    var favMat = 0, avoidMat = 0;
    for (final p in pieces) {
      final m = r.materialOf[p.garment.id];
      if (m == null) continue;
      if (r.favoriteMaterials.contains(m)) favMat++;
      if (r.avoidedMaterials.contains(m)) avoidMat++;
    }
    if (favMat > 0) {
      parts.add(ScorePart('suggest2.score.fav_material', (favMat * 3).clamp(0, 6)));
    }
    if (avoidMat > 0 && !strict) {
      parts.add(ScorePart('suggest2.score.avoided_material', -6 * avoidMat));
    }

    // Mevsim (temel kural)
    parts.add(ScorePart('rule.season', 0, {'season': r.season.labelKey}));

    // Hava
    parts.addAll(_weatherParts(r, pieces));

    // Etkinlik / özel gün
    final occ = r.effectiveOccasion;
    if (occ != null) {
      final match = pieces.where((p) => p.garment.occasions.contains(occ)).length;
      final mismatch = pieces
          .where((p) => p.garment.occasions.isNotEmpty && !p.garment.occasions.contains(occ))
          .length;
      if (match > 0) {
        parts.add(ScorePart('rule.occasion', (match * 3).clamp(0, 9),
            {'occasion': occ.labelKey}));
      }
      if (mismatch > 0 && !strict) {
        parts.add(ScorePart('suggest2.score.occasion_mismatch', -5 * mismatch,
            {'occasion': occ.labelKey}));
      }
    }
    if (r.event != null) {
      parts.add(_dressCodePart(r.event!.dressCode, pieces, r.event!.labelKey));
    }

    // Ruh hali
    if (r.mood != null) {
      final p = _moodPart(r.mood!, pieces);
      if (p != null) parts.add(p);
    }

    // Stil etiketleri (profil)
    final st = _stylePart(r.styleTags, pieces);
    if (st != null) parts.add(st);

    // Kullanım sıklığı (rotasyon): az giyilen öne
    final wear = pieces.fold<int>(0, (s, p) => s + p.garment.wearCount);
    if (pieces.every((p) => p.garment.wearCount == 0)) {
      parts.add(const ScorePart('rule.fresh', 3));
    } else if (wear > 0) {
      parts.add(ScorePart('suggest2.score.rotation', -(wear.clamp(0, 12)),
          {'n': '$wear'}));
    }
    final favs = pieces.where((p) => p.garment.favorite).length;
    if (favs > 0) {
      parts.add(ScorePart('suggest2.score.favorites', (favs * 2).clamp(0, 6)));
    }

    // Kilitli parça
    if (pieces.any((p) => r.lockedIds.contains(p.garment.id))) {
      parts.add(const ScorePart('rule.anchor', 0));
    }

    // Öğrenme (yalnız açık geri bildirim)
    if (!r.feedback.isEmpty) {
      if (r.feedback.likedHashes.contains(hash)) {
        parts.add(const ScorePart('suggest2.score.liked_before', 8));
      }
      var g = 0;
      for (final p in pieces) {
        g += r.feedback.garmentScore[p.garment.id] ?? 0;
      }
      g = (g * 2).clamp(-6, 6);
      if (g != 0) parts.add(ScorePart('suggest2.score.learned', g));
    }

    // Tekrar/benzerlik
    if (r.recentHashes.contains(hash)) {
      parts.add(const ScorePart('suggest2.score.recent_repeat', -10));
    }
    return parts;
  }

  List<ScorePart> _weatherParts(AdvancedRequest r, List<SuggestionPiece> pieces) {
    final w = r.weather;
    if (w.isEmpty) return const [];
    final parts = <ScorePart>[];
    final hasOuter = pieces.any((p) => p.slot == OutfitSlot.outer);
    if (w.cold || w.cool) {
      parts.add(hasOuter
          ? const ScorePart('suggest2.score.weather_outer', 6)
          : ScorePart('suggest2.score.weather_no_outer', w.cold ? -8 : -3));
    }
    if (w.hot) {
      final light = pieces.where((p) => _catIn(p.garment,
          const {'cat.bottoms.shorts', 'cat.shoes.sandals', 'cat.tops.tshirt', 'cat.dresses', 'cat.skirts'})).length;
      final heavy = pieces.where((p) => _catIn(p.garment,
          const {'cat.tops.sweater', 'cat.shoes.boots', 'cat.tops.cardigan'})).length;
      if (light > 0) parts.add(ScorePart('suggest2.score.weather_light', (light * 2).clamp(0, 6)));
      if (heavy > 0) parts.add(ScorePart('suggest2.score.weather_heavy', -4 * heavy));
    }
    if (w.cold) {
      final warm = pieces.where((p) => _catIn(p.garment,
          const {'cat.tops.sweater', 'cat.shoes.boots', 'cat.outerwear.coat', 'cat.tops.cardigan'})).length;
      if (warm > 0) parts.add(ScorePart('suggest2.score.weather_warm', (warm * 2).clamp(0, 6)));
    }
    if (w.wet) {
      final bad = pieces.where((p) => _catIn(p.garment,
          const {'cat.shoes.sandals', 'cat.shoes.heels', 'cat.shoes.flats'})).length;
      final good = pieces.where((p) => _catIn(p.garment,
          const {'cat.shoes.boots', 'cat.outerwear.trench', 'cat.outerwear.jacket', 'cat.outerwear.coat'})).length;
      if (bad > 0) parts.add(ScorePart('suggest2.score.weather_wet_bad', -5 * bad));
      if (good > 0) parts.add(ScorePart('suggest2.score.weather_wet_good', (good * 3).clamp(0, 6)));
    }
    if (w.windy) {
      final skirt = pieces.where((p) => _catIn(p.garment, const {'cat.skirts', 'cat.dresses', 'cat.scarves'})).length;
      if (skirt > 0) parts.add(ScorePart('suggest2.score.weather_windy', -2 * skirt));
    }
    return parts;
  }

  ScorePart _dressCodePart(DressCode code, List<SuggestionPiece> pieces, String eventKey) {
    final formal = pieces.where((p) => _catIn(p.garment, _formalCats)).length;
    final casual = pieces.where((p) => _catIn(p.garment, _casualCats)).length;
    final active = pieces.where((p) => _catIn(p.garment, _activeCats)).length;
    final pts = switch (code) {
      DressCode.formal => formal * 4 - casual * 6,
      DressCode.smart => formal * 3 - casual * 2,
      DressCode.casual => casual * 2 + formal,
      DressCode.active => active * 4 - formal * 2,
    };
    return ScorePart('suggest2.score.dress_code', pts.clamp(-15, 15),
        {'event': eventKey, 'code': code.labelKey});
  }

  ScorePart? _moodPart(Mood m, List<SuggestionPiece> pieces) {
    final names = [for (final p in pieces) _dominantName(p.garment)];
    int count(bool Function(SuggestionPiece) f) => pieces.where(f).length;
    final pts = switch (m) {
      Mood.relaxed => count((p) => _catIn(p.garment, _casualCats)) * 3,
      Mood.energetic => names.where((n) => _brightNames.contains(n)).length * 4,
      Mood.classic => count((p) => _catIn(p.garment, _formalCats)) * 2 +
          pieces.where((p) => p.garment.colors.isNotEmpty && isNeutral(p.garment.colors.first)).length,
      Mood.romantic => names.where((n) => _softNames.contains(n)).length * 3 +
          count((p) =>
              _catIn(p.garment, const {'cat.dresses', 'cat.tops.blouse', 'cat.skirts'}) ||
              p.garment.pattern == GarmentPattern.floral) * 2,
      Mood.sporty => count((p) => _catIn(p.garment, _activeCats)) * 4,
      Mood.minimal => pieces.where((p) =>
              p.garment.colors.isNotEmpty && isNeutral(p.garment.colors.first) &&
              (p.garment.pattern == null || p.garment.pattern == GarmentPattern.solid)).length * 2,
      Mood.bold => names.where((n) => _brightNames.contains(n)).length * 3 +
          count((p) => p.garment.pattern != null && p.garment.pattern != GarmentPattern.solid) * 2,
    };
    if (pts == 0) return null;
    return ScorePart('suggest2.score.mood', pts.clamp(0, 12), {'mood': m.labelKey});
  }

  ScorePart? _stylePart(List<String> tags, List<SuggestionPiece> pieces) {
    if (tags.isEmpty) return null;
    var pts = 0;
    for (final t in tags) {
      for (final p in pieces) {
        final g = p.garment;
        final hit = switch (t) {
          'casual' || 'streetwear' => _catIn(g, _casualCats),
          'classic' || 'elegant' || 'business' => _catIn(g, _formalCats),
          'sporty' => _catIn(g, _activeCats),
          'minimal' => g.colors.isNotEmpty && isNeutral(g.colors.first),
          'bohemian' || 'romantic' => g.pattern == GarmentPattern.floral ||
              _catIn(g, const {'cat.dresses', 'cat.skirts', 'cat.tops.blouse'}),
          _ => false,
        };
        if (hit) pts++;
      }
    }
    if (pts == 0) return null;
    return ScorePart('suggest2.score.style', pts.clamp(0, 8));
  }

  // ── Üretim ──

  AdvancedResult suggest(AdvancedRequest r) {
    final max = r.maxCandidates.clamp(1, hardMax);
    final all = _generate(r);
    if (all.candidates.isEmpty) return all;
    final ranked = all.candidates
        .where((c) => !r.skipHashes.contains(c.hash))
        .toList();
    final picked = _diversify(ranked, r.lockedIds, max);
    if (picked.isEmpty) {
      return AdvancedResult(
          candidates: const [],
          missing: const [Reason('suggest2.missing.no_more')],
          totalValid: all.candidates.length);
    }
    return AdvancedResult(candidates: picked, totalValid: all.candidates.length);
  }

  /// Tek kıyafetle en fazla beş farklı kombin (yeterli yoksa daha az).
  AdvancedResult oneFive(AdvancedRequest r, String garmentId) {
    final req = r.copyWith(lockedIds: {garmentId}, maxCandidates: 5);
    final all = _generate(req);
    if (all.candidates.isEmpty) return all;
    // Daha sıkı çeşitlilik: her yeni aday seçilenlerden en az iki parçada farklı.
    final picked = <AdvancedCandidate>[];
    for (final c in all.candidates) {
      if (picked.length >= 5) break;
      final ok = picked.every((p) =>
          c.garmentIds.difference(p.garmentIds).length >= 2 ||
          p.garmentIds.difference(c.garmentIds).length >= 2);
      if (ok) picked.add(c);
    }
    // İkinci tur: farklı olan ama tek parça farkı olanlar (yine aynı set değil).
    for (final c in all.candidates) {
      if (picked.length >= 5) break;
      if (picked.any((p) => p.hash == c.hash)) continue;
      final body = _bodyIds(c);
      if (picked.any((p) => _setEq(_bodyIds(p), body))) continue;
      picked.add(c);
    }
    return AdvancedResult(candidates: picked, totalValid: all.candidates.length);
  }

  /// Bir parçayı değiştirir: diğer parçalar korunur, alternatifler puanlanır.
  List<ReplaceOption> replaceOptions(
      AdvancedRequest r, List<SuggestionPiece> current, OutfitSlot slot,
      {int limit = 8}) {
    final keep = current.where((p) => p.slot != slot).toList();
    final curIds = {for (final p in current) p.garment.id};
    final opts = <ReplaceOption>[];
    final pool = r.garments.where((g) =>
        _slot(r, g) == slot && !curIds.contains(g.id) && _ineligible(r, g) == null);
    for (final g in pool) {
      final pieces = [...keep, SuggestionPiece(slot, g)]
        ..sort((a, b) => _order(a.slot).compareTo(_order(b.slot)));
      final c = _build(r, pieces, strictColor: r.strictness == RuleStrictness.strict);
      if (c == null) continue;
      opts.add(ReplaceOption(g, c));
    }
    opts.sort((a, b) {
      final s = b.candidate.score.compareTo(a.candidate.score);
      return s != 0 ? s : a.garment.id.compareTo(b.garment.id);
    });
    return opts.take(limit).toList();
  }

  /// Mevcut bir seti puanlar (ör. planlanmış kombinin havaya uygunluğu).
  AdvancedCandidate evaluate(AdvancedRequest r, List<SuggestionPiece> pieces) {
    final hash = pieceHash(pieces.map((p) => p.garment.id));
    return AdvancedCandidate(
      pieces: pieces,
      parts: _score(r, pieces, hash: hash),
      hash: hash,
      warnings: _warnings(r, pieces),
    );
  }

  /// Kombin yenileme: gövde (üst/alt/tek parça) korunur; ayakkabı, dış giyim
  /// ve aksesuar için alternatifler.
  Map<OutfitSlot, List<ReplaceOption>> refreshOptions(
      AdvancedRequest r, List<SuggestionPiece> current,
      {int perSlot = 3}) {
    final out = <OutfitSlot, List<ReplaceOption>>{};
    for (final s in const [OutfitSlot.shoes, OutfitSlot.outer, OutfitSlot.accessory]) {
      final has = current.any((p) => p.slot == s);
      if (has) {
        out[s] = replaceOptions(r, current, s, limit: perSlot);
      } else {
        // Yuva boşsa ekleme önerisi: mevcut sete eklenen parça.
        final opts = <ReplaceOption>[];
        final curIds = {for (final p in current) p.garment.id};
        for (final g in r.garments.where((g) =>
            _slot(r, g) == s && !curIds.contains(g.id) && _ineligible(r, g) == null)) {
          final pieces = [...current, SuggestionPiece(s, g)];
          final c = _build(r, pieces, strictColor: r.strictness == RuleStrictness.strict);
          if (c != null) opts.add(ReplaceOption(g, c));
        }
        opts.sort((a, b) {
          final x = b.candidate.score.compareTo(a.candidate.score);
          return x != 0 ? x : a.garment.id.compareTo(b.garment.id);
        });
        out[s] = opts.take(perSlot).toList();
      }
    }
    return out;
  }

  // ── İç ──

  static int _order(OutfitSlot s) => switch (s) {
        OutfitSlot.onePiece => 0,
        OutfitSlot.top => 1,
        OutfitSlot.bottom => 2,
        OutfitSlot.outer => 3,
        OutfitSlot.shoes => 4,
        OutfitSlot.accessory => 5,
      };

  static Set<String> _bodyIds(AdvancedCandidate c) => {
        for (final p in c.pieces)
          if (p.slot == OutfitSlot.top ||
              p.slot == OutfitSlot.bottom ||
              p.slot == OutfitSlot.onePiece)
            p.garment.id
      };

  List<Reason> _warnings(AdvancedRequest r, List<SuggestionPiece> pieces) {
    final w = <Reason>[];
    if (r.weather.cold && !pieces.any((p) => p.slot == OutfitSlot.outer)) {
      w.add(const Reason('suggest2.warn.no_outer'));
    }
    return w;
  }

  AdvancedCandidate? _build(AdvancedRequest r, List<SuggestionPiece> pieces,
      {required bool strictColor}) {
    final dominants = [
      for (final p in pieces)
        if (p.garment.colors.isNotEmpty) p.garment.colors.first
    ];
    if (strictColor && !assessColors(dominants).ok) return null;
    final ids = {for (final p in pieces) p.garment.id};
    if (r.recentlyWorn.any((w) => _setEq(w, ids))) return null;
    final hash = pieceHash(ids);
    if (r.feedback.dislikedHashes.contains(hash)) return null;
    String? savedId;
    for (final e in r.saved.entries) {
      if (_setEq(e.value, ids)) {
        savedId = e.key;
        break;
      }
    }
    final parts = _score(r, pieces, hash: hash);
    if (savedId != null) parts.add(const ScorePart('rule.already_saved', -5));
    return AdvancedCandidate(
      pieces: pieces,
      parts: parts,
      hash: hash,
      alreadySavedOutfitId: savedId,
      warnings: _warnings(r, pieces),
    );
  }

  AdvancedResult _generate(AdvancedRequest r) {
    final strict = r.strictness == RuleStrictness.strict;
    final byId = {for (final g in r.garments) g.id: g};

    // Kilitli parçalar
    final locked = <OutfitSlot, GarmentModel>{};
    final lockedAcc = <GarmentModel>[];
    for (final id in r.lockedIds) {
      final g = byId[id];
      if (g == null || g.archived) {
        return const AdvancedResult(
            candidates: [], missing: [Reason('rule.missing.anchor_unavailable')]);
      }
      if (!g.status.wearable) {
        return AdvancedResult(candidates: const [], missing: [
          Reason('rule.missing.anchor_not_clean', {'status': g.status.labelKey}),
        ]);
      }
      final s = _slot(r, g);
      if (s == OutfitSlot.accessory) {
        lockedAcc.add(g);
        continue;
      }
      if (locked.containsKey(s)) {
        return AdvancedResult(candidates: const [], missing: [
          Reason('suggest2.missing.lock_conflict', {'slot': s.labelKey}),
        ]);
      }
      locked[s] = g;
    }
    if (locked.containsKey(OutfitSlot.onePiece) &&
        (locked.containsKey(OutfitSlot.top) || locked.containsKey(OutfitSlot.bottom))) {
      return const AdvancedResult(
          candidates: [], missing: [Reason('suggest2.missing.lock_body_conflict')]);
    }

    List<GarmentModel> pool(OutfitSlot s) {
      if (locked.containsKey(s)) return [locked[s]!];
      final l = r.garments
          .where((g) =>
              _slot(r, g) == s &&
              !r.lockedIds.contains(g.id) &&
              _ineligible(r, g) == null)
          .toList()
        ..sort(_rank);
      return l;
    }

    final tops = pool(OutfitSlot.top);
    final bottoms = pool(OutfitSlot.bottom);
    final onePieces = pool(OutfitSlot.onePiece);
    final shoes = pool(OutfitSlot.shoes);
    final outers = pool(OutfitSlot.outer);
    final accessories = pool(OutfitSlot.accessory);

    final useSeparates = !locked.containsKey(OutfitSlot.onePiece);
    final useOnePiece =
        !locked.containsKey(OutfitSlot.top) && !locked.containsKey(OutfitSlot.bottom);
    final hasSeparates = useSeparates && tops.isNotEmpty && bottoms.isNotEmpty;
    final hasOnePiece = useOnePiece && onePieces.isNotEmpty;

    final missing = <Reason>[];
    if (!hasSeparates && !hasOnePiece) {
      missing.add(const Reason('rule.missing.base'));
      if (useSeparates && tops.isEmpty) missing.add(_why(r, OutfitSlot.top));
      if (useSeparates && bottoms.isEmpty) missing.add(_why(r, OutfitSlot.bottom));
      if (!useSeparates) missing.add(_why(r, OutfitSlot.onePiece));
    }
    if (shoes.isEmpty) missing.add(_why(r, OutfitSlot.shoes));
    if (missing.isNotEmpty) {
      return AdvancedResult(candidates: const [], missing: missing);
    }

    final bases = <List<SuggestionPiece>>[
      if (hasSeparates)
        for (final t in tops)
          for (final b in bottoms)
            [SuggestionPiece(OutfitSlot.top, t), SuggestionPiece(OutfitSlot.bottom, b)],
      if (hasOnePiece)
        for (final o in onePieces) [SuggestionPiece(OutfitSlot.onePiece, o)],
    ];

    final wantOuter = locked.containsKey(OutfitSlot.outer) ||
        r.weather.cold ||
        r.weather.cool ||
        (r.weather.isEmpty &&
            (r.season == Season.autumn || r.season == Season.winter)) ||
        (r.weather.wet && !r.weather.hot);

    final out = <AdvancedCandidate>[];
    var colorFail = 0, repeatFail = 0;
    // Patlamayı sınırla: gövde başına ayakkabı ve dış giyim seçenekleri.
    const shoeLimit = 4, outerLimit = 3, accLimit = 3;
    for (final base in bases) {
      for (final s in shoes.take(shoeLimit)) {
        final core = [...base, SuggestionPiece(OutfitSlot.shoes, s)];
        final outerOptions = <GarmentModel?>[
          if (locked.containsKey(OutfitSlot.outer))
            locked[OutfitSlot.outer]
          else if (wantOuter && outers.isNotEmpty)
            ...outers.take(outerLimit)
          else
            null,
        ];
        for (final o in outerOptions) {
          final withOuter = [
            ...core,
            if (o != null) SuggestionPiece(OutfitSlot.outer, o),
          ];
          // Aksesuar: kilitliler zorunlu; değilse renk uyumlu ilk uygun (veya yok).
          final accSets = <List<GarmentModel>>[
            if (lockedAcc.isNotEmpty) lockedAcc,
            if (lockedAcc.isEmpty) ...[
              for (final a in accessories.take(accLimit)) [a],
              <GarmentModel>[],
            ],
          ];
          AdvancedCandidate? best;
          var anyColorFail = false, anyRepeat = false;
          for (final acc in accSets) {
            final pieces = [
              ...withOuter,
              for (final a in acc) SuggestionPiece(OutfitSlot.accessory, a),
            ];
            final ids = {for (final p in pieces) p.garment.id};
            if (r.recentlyWorn.any((w) => _setEq(w, ids))) {
              anyRepeat = true;
              continue;
            }
            final c = _build(r, pieces, strictColor: strict);
            if (c == null) {
              anyColorFail = true;
              continue;
            }
            if (best == null || c.score > best.score) best = c;
          }
          if (best != null) {
            out.add(best);
          } else if (anyRepeat) {
            repeatFail++;
          } else if (anyColorFail) {
            colorFail++;
          }
        }
      }
    }

    if (out.isEmpty) {
      return AdvancedResult(candidates: const [], missing: [
        if (repeatFail > 0) const Reason('rule.missing.repeat'),
        if (colorFail > 0 || repeatFail == 0) const Reason('rule.missing.color'),
      ]);
    }
    // Aynı set tekrarı (farklı yoldan) teklenir.
    final seen = <String>{};
    final unique = [for (final c in out) if (seen.add(c.hash)) c];
    unique.sort((a, b) {
      final s = b.score.compareTo(a.score);
      if (s != 0) return s;
      return a.hash.compareTo(b.hash);
    });
    return AdvancedResult(candidates: unique, totalValid: unique.length);
  }

  /// Aynı gövde iki kez seçilmez; tek parça kullanımı sınırlı.
  List<AdvancedCandidate> _diversify(
      List<AdvancedCandidate> ranked, Set<String> locked, int max) {
    final picked = <AdvancedCandidate>[];
    final bodies = <String>{};
    final useCount = <String, int>{};
    for (final pass in [1, 2, 99]) {
      for (final c in ranked) {
        if (picked.length >= max) break;
        if (picked.contains(c)) continue;
        final body = _bodyIds(c);
        final bodyKey = (body.toList()..sort()).join(',');
        if (pass < 99 && bodies.contains(bodyKey)) continue;
        final free = body.where((id) => !locked.contains(id));
        if (free.any((id) => (useCount[id] ?? 0) >= pass)) continue;
        picked.add(c);
        bodies.add(bodyKey);
        for (final id in free) {
          useCount[id] = (useCount[id] ?? 0) + 1;
        }
      }
    }
    return picked;
  }

  Reason _why(AdvancedRequest r, OutfitSlot slot) {
    final inSlot =
        r.garments.where((g) => !g.archived && _slot(r, g) == slot).toList();
    final args = {'slot': slot.labelKey};
    if (inSlot.isEmpty) return Reason('rule.missing.none', args);
    final clean = inSlot.where((g) => g.status.wearable).toList();
    if (clean.isEmpty) return Reason('rule.missing.dirty', args);
    final inSeason = clean.where((g) => g.fitsSeason(r.season)).toList();
    if (inSeason.isEmpty) {
      return Reason('rule.missing.season', {...args, 'season': r.season.labelKey});
    }
    return Reason('suggest2.missing.filtered', args);
  }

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

// ───────────────────────── Aksesuar ─────────────────────────

/// Cinsiyetten bağımsız aksesuar türleri. Makyaj/saç/oje yalnızca fikir
/// olarak sunulur (dolapta takip edilmez).
enum AccessoryKind {
  bag('cat.bags'),
  jewelry('cat.jewelry'),
  scarf('cat.scarves'),
  watch('cat.watches'),
  belt('cat.belts'),
  tie('cat.ties'),
  other('cat.accessories'),
  makeup(null),
  hair(null),
  nails(null);

  const AccessoryKind(this.categoryId);
  final String? categoryId;
  String get labelKey => 'acc.kind.$name';
  bool get trackable => categoryId != null;
}

class AccessoryMatch {
  const AccessoryMatch(this.garment, this.kind, this.colorOk);
  final GarmentModel garment;
  final AccessoryKind kind;
  final bool colorOk;
}

/// Dolapta olmayan öneri (sahip olunmuş gibi gösterilmez).
class AccessoryIdea {
  const AccessoryIdea(this.kind, this.colorKey);
  final AccessoryKind kind;

  /// namedColors anahtarı (ör. 'camel'); saç fikri için null.
  final String? colorKey;
}

class AccessoryPlan {
  const AccessoryPlan({required this.owned, required this.ideas});
  final Map<AccessoryKind, List<AccessoryMatch>> owned;
  final List<AccessoryIdea> ideas;
}

AccessoryKind accessoryKindOf(GarmentModel g) {
  for (final k in AccessoryKind.values) {
    if (k.categoryId != null &&
        (g.categoryId == k.categoryId || g.subcategoryId == k.categoryId)) {
      return k;
    }
  }
  return AccessoryKind.other;
}

/// Kombine aksesuar eşleştirme: dolaptaki uygun aksesuarlar (renk uyumu
/// önce) + dolapta olmayan türler için renk fikri.
AccessoryPlan planAccessories({
  required List<String> outfitDominants,
  required List<GarmentModel> garments,
  required Map<String, OutfitSlot> slotOfCategory,
  Set<String> exclude = const {},
}) {
  final owned = <AccessoryKind, List<AccessoryMatch>>{};
  for (final g in garments) {
    if (g.archived || !g.status.wearable || exclude.contains(g.id)) continue;
    if (slotOfGarment(g, slotOfCategory) != OutfitSlot.accessory) continue;
    final dom = g.colors.isEmpty ? null : g.colors.first;
    final ok = dom == null || assessColors([...outfitDominants, dom]).ok;
    owned.putIfAbsent(accessoryKindOf(g), () => []).add(AccessoryMatch(g, accessoryKindOf(g), ok));
  }
  for (final l in owned.values) {
    l.sort((a, b) {
      final c = (b.colorOk ? 1 : 0).compareTo(a.colorOk ? 1 : 0);
      if (c != 0) return c;
      final w = a.garment.wearCount.compareTo(b.garment.wearCount);
      return w != 0 ? w : a.garment.id.compareTo(b.garment.id);
    });
  }
  // Fikir rengi: kombinde vurgu renk yoksa tek vurgu; varsa nötr.
  final accents =
      outfitDominants.where((h) => isValidHex(h) && !isNeutral(h)).toList();
  final ideaColor = accents.isEmpty ? 'burgundy' : 'camel';
  final ideas = <AccessoryIdea>[
    for (final k in AccessoryKind.values)
      if (!k.trackable || !(owned[k]?.any((m) => m.colorOk) ?? false))
        if (k != AccessoryKind.other)
          AccessoryIdea(
              k,
              switch (k) {
                AccessoryKind.jewelry || AccessoryKind.watch =>
                  accents.isEmpty ? 'gold' : 'silver',
                AccessoryKind.makeup || AccessoryKind.nails =>
                  accents.isEmpty ? 'red' : nearestNamedColor(accents.first),
                AccessoryKind.hair => null,
                _ => ideaColor,
              }),
  ];
  return AccessoryPlan(owned: owned, ideas: ideas);
}
