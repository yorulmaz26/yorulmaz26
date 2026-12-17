/// V2 gardırop yönetimi: konumlar, bakım sembolleri, arşiv, elden çıkarma,
/// kullanılmayan kıyafet raporu, kapsül analizi ve keşif görevleri.
///
/// Bu dosyadaki hesaplar SAF fonksiyonlardır (testlerde doğrudan kullanılır);
/// yalnızca gerçek kayıtlara (WearEvent, kıyafet alanları) dayanır.
library;

import '../../../core/util/ids_and_dates.dart';
import '../../outfits/domain/suggestion_engine.dart' show slotOfGarment;
import 'color_rules.dart';
import 'wardrobe_models.dart';

// ───────────────────────── Konumlar ─────────────────────────

enum LocationKind {
  closet,
  home,
  storage;

  static LocationKind parse(String? s) =>
      LocationKind.values.asNameMap()[s] ?? LocationKind.closet;
  String get labelKey => 'locations.kind.$name';
}

class LocationInfo {
  const LocationInfo({
    required this.id,
    required this.name,
    required this.kind,
    required this.isDefault,
    required this.sortOrder,
    this.note,
    this.itemCount = 0,
  });
  final String id;
  final String name; // 'default' → yerelleştirilmiş varsayılan ad
  final LocationKind kind;
  final bool isDefault;
  final int sortOrder;
  final String? note;
  final int itemCount;
}

// ───────────────────────── Bakım ─────────────────────────

/// Bakım etiketi sembolleri (kullanıcı doğrular; üretici etiketi önceliklidir).
const careSymbolGroups = <String, List<String>>{
  'wash': ['wash_30', 'wash_40', 'wash_60', 'hand_wash', 'no_wash'],
  'bleach': ['bleach_ok', 'no_bleach'],
  'dry': ['tumble_low', 'tumble_normal', 'no_tumble', 'line_dry', 'flat_dry'],
  'iron': ['iron_low', 'iron_medium', 'iron_high', 'no_iron'],
  'pro': ['dry_clean', 'no_dry_clean'],
};

List<String> get allCareSymbols =>
    [for (final l in careSymbolGroups.values) ...l];

/// Aynı gruptaki çelişkili seçimleri engeller (ör. "yıkanmaz" + "30°").
List<String> normalizeCareSymbols(List<String> picked) {
  final out = <String>[];
  for (final entry in careSymbolGroups.entries) {
    final inGroup = picked.where(entry.value.contains).toList();
    if (inGroup.isEmpty) continue;
    final negative = inGroup.where((s) => s.startsWith('no_')).toList();
    if (entry.key == 'wash' || entry.key == 'iron' || entry.key == 'bleach' ||
        entry.key == 'pro') {
      // Yasak varsa tek başına kalır; yoksa yalnızca son seçilen.
      out.add(negative.isNotEmpty ? negative.last : inGroup.last);
    } else {
      // Kurutma: makine yasağı ile asarak/serip kurutma birlikte olabilir.
      final tumble =
          inGroup.where((s) => s.startsWith('tumble_') || s == 'no_tumble');
      final air = inGroup.where((s) => s == 'line_dry' || s == 'flat_dry');
      if (tumble.isNotEmpty) out.add(tumble.last);
      if (air.isNotEmpty) out.add(air.last);
    }
  }
  return out;
}

/// Bakım işlemleri. Durum geçişleri V1 durum makinesine uyar; ütü durumu
/// değiştirmez (yalnızca kayıt), kuru temizleme "yıkamada" sayılır.
enum CareAction {
  wash,
  dryClean,
  iron,
  repair,
  repaired,
  done;

  String get labelKey => 'care2.action.${name == 'dryClean' ? 'dry_clean' : name}';

  /// Bu işlem kıyafeti hangi duruma taşır (null: durum değişmez).
  GarmentStatus? target(GarmentStatus from) => switch (this) {
    CareAction.wash || CareAction.dryClean => GarmentStatus.laundry,
    CareAction.iron => null,
    CareAction.repair => GarmentStatus.repair,
    CareAction.repaired || CareAction.done => GarmentStatus.clean,
  };

  /// İşlem mevcut durumdan uygulanabilir mi?
  bool allowedFrom(GarmentStatus from) {
    final t = target(from);
    if (t == null) return from == GarmentStatus.clean;
    if (this == CareAction.repaired) return from == GarmentStatus.repair;
    if (this == CareAction.done) return from == GarmentStatus.laundry;
    if (from == t) return false;
    if ((this == CareAction.wash || this == CareAction.dryClean) &&
        from == GarmentStatus.clean) {
      return false; // temiz kıyafet önce kirli işaretlenir
    }
    return from.canMoveTo(t);
  }

  /// Bakım kaydının notuna yazılan işlem etiketi.
  String get noteTag => 'action:$name';

  static CareAction? fromNote(String? note) {
    if (note == null || !note.startsWith('action:')) return null;
    return CareAction.values.asNameMap()[note.substring(7)];
  }
}

// ───────────────────────── Arşiv ve elden çıkarma ─────────────────────────

enum ArchiveReason {
  season,
  inactive,
  disposal;

  static ArchiveReason? parse(String? s) =>
      s == null ? null : ArchiveReason.values.asNameMap()[s];
  String get labelKey => 'archive.reason.$name';
}

enum DisposalKind {
  donate,
  sell,
  repair,
  discard;

  static DisposalKind parse(String? s) =>
      DisposalKind.values.asNameMap()[s] ?? DisposalKind.donate;
  String get labelKey => 'disposal.kind.$name';
}

enum DisposalStatus {
  listed,
  done,
  cancelled;

  static DisposalStatus parse(String? s) =>
      DisposalStatus.values.asNameMap()[s] ?? DisposalStatus.listed;
  String get labelKey => 'disposal.status.$name';
}

class DisposalInfo {
  const DisposalInfo({
    required this.id,
    required this.garmentId,
    required this.kind,
    required this.status,
    required this.createdAt,
    this.note,
    this.doneAt,
    this.snapshotName,
  });
  final String id;
  final String garmentId;
  final DisposalKind kind;
  final DisposalStatus status;
  final DateTime createdAt;
  final String? note;
  final DateTime? doneAt;
  final String? snapshotName;
}

// ───────────────────────── Giyilme kaydı ─────────────────────────

/// Hesaplarda kullanılan sade giyilme kaydı.
class WearRecord {
  const WearRecord(this.garmentId, this.localDate, {this.outfitId});
  final String garmentId;
  final String localDate; // yyyy-MM-dd
  final String? outfitId;
}

DateTime _day(String key) => parseLocalDateKey(key);
int _daysBetween(DateTime a, DateTime b) =>
    DateTime(b.year, b.month, b.day)
        .difference(DateTime(a.year, a.month, a.day))
        .inDays;

// ───────────────────────── Kullanılmayan kıyafetler ─────────────────────────

const unusedThresholdPresets = [30, 90, 365];

class UnusedItem {
  const UnusedItem(this.garment, this.lastWorn, this.daysSince);
  final GarmentModel garment;

  /// Son giyilme günü; hiç giyilmediyse null.
  final String? lastWorn;

  /// Son giyilmeden (veya kayıttan) bu yana geçen gün.
  final int daysSince;
}

class UnusedReport {
  const UnusedReport({
    required this.thresholdDays,
    required this.items,
    required this.tooNew,
    required this.historyDays,
  });
  final int thresholdDays;
  final List<UnusedItem> items;

  /// Eşikten daha yeni eklenmiş ve hiç giyilmemiş parçalar (değerlendirilmez).
  final int tooNew;

  /// İlk kayıttan (kıyafet veya giyilme) bugüne gün sayısı.
  final int historyDays;

  /// Geçmiş, eşiği karşılamıyorsa sonuçlar kesin değildir.
  bool get insufficientHistory => historyDays < thresholdDays;
}

/// Gerçek WearEvent kayıtlarına göre [thresholdDays] gündür giyilmeyenler.
/// Arşivdekiler hesaba katılmaz.
UnusedReport unusedReport(
  List<GarmentModel> garments,
  List<WearRecord> wears, {
  required int thresholdDays,
  required DateTime today,
}) {
  final last = <String, String>{};
  String? earliest;
  for (final w in wears) {
    final cur = last[w.garmentId];
    if (cur == null || w.localDate.compareTo(cur) > 0) {
      last[w.garmentId] = w.localDate;
    }
    if (earliest == null || w.localDate.compareTo(earliest) < 0) {
      earliest = w.localDate;
    }
  }
  final active = garments.where((g) => !g.archived).toList();
  var firstDay = earliest == null ? null : _day(earliest);
  for (final g in active) {
    final c = g.createdAt?.toLocal();
    if (c != null && (firstDay == null || c.isBefore(firstDay))) firstDay = c;
  }
  final historyDays = firstDay == null ? 0 : _daysBetween(firstDay, today);
  final items = <UnusedItem>[];
  var tooNew = 0;
  for (final g in active) {
    final lw = last[g.id];
    if (lw != null) {
      final d = _daysBetween(_day(lw), today);
      if (d >= thresholdDays) items.add(UnusedItem(g, lw, d));
    } else {
      final c = g.createdAt?.toLocal();
      final d = c == null ? historyDays : _daysBetween(c, today);
      if (d >= thresholdDays) {
        items.add(UnusedItem(g, null, d));
      } else {
        tooNew++;
      }
    }
  }
  items.sort((a, b) {
    final c = b.daysSince.compareTo(a.daysSince);
    return c != 0 ? c : a.garment.id.compareTo(b.garment.id);
  });
  return UnusedReport(
    thresholdDays: thresholdDays,
    items: items,
    tooNew: tooNew,
    historyDays: historyDays,
  );
}

// ───────────────────────── Kombin sayımı ─────────────────────────

/// Bir parça kümesinden kurulabilecek GEÇERLİ kombinlerin gerçek sayısı.
///
/// Kural (öneri motoruyla aynı): (üst + alt) veya tek parça, + ayakkabı;
/// baskın renkler [assessColors] ile uyumlu olmalı. Dış giyim/aksesuar
/// isteğe bağlıdır ve sayıyı çarpmaz. Mevsim verilirse yalnızca o mevsime
/// uyan parçalar kullanılır. Durum (kirli/temiz) planlama için yok sayılır.
class ComboCount {
  const ComboCount({
    required this.count,
    required this.capped,
    required this.missingSlots,
  });
  final int count;

  /// Hesap sınırına ulaşıldı (gerçek sayı en az [count]).
  final bool capped;
  final List<OutfitSlot> missingSlots;
}

const _comboCap = 5000;

ComboCount countValidOutfits(
  List<GarmentModel> pieces,
  Map<String, OutfitSlot> slotOfCategory, {
  Season? season,
}) {
  final usable = pieces
      .where((g) => !g.archived && (season == null || g.fitsSeason(season)))
      .toList();
  List<GarmentModel> of(OutfitSlot s) =>
      usable.where((g) => slotOfGarment(g, slotOfCategory) == s).toList();
  final tops = of(OutfitSlot.top);
  final bottoms = of(OutfitSlot.bottom);
  final ones = of(OutfitSlot.onePiece);
  final shoes = of(OutfitSlot.shoes);
  final missing = <OutfitSlot>[];
  if (ones.isEmpty) {
    if (tops.isEmpty) missing.add(OutfitSlot.top);
    if (bottoms.isEmpty) missing.add(OutfitSlot.bottom);
  }
  if (shoes.isEmpty) missing.add(OutfitSlot.shoes);
  String? dom(GarmentModel g) => g.colors.isEmpty ? null : g.colors.first;
  bool ok(List<GarmentModel> set) =>
      assessColors([for (final g in set) ?dom(g)]).ok;
  var n = 0;
  var capped = false;
  outer:
  for (final s in shoes) {
    for (final t in tops) {
      for (final b in bottoms) {
        if (ok([t, b, s])) n++;
        if (n >= _comboCap) {
          capped = true;
          break outer;
        }
      }
    }
    for (final o in ones) {
      if (ok([o, s])) n++;
      if (n >= _comboCap) {
        capped = true;
        break outer;
      }
    }
  }
  return ComboCount(count: n, capped: capped, missingSlots: missing);
}

// ───────────────────────── Kapsül ─────────────────────────

class CapsuleAnalysis {
  const CapsuleAnalysis({
    required this.pieceCount,
    required this.outfits,
    required this.target,
    required this.bySlot,
    required this.colorFamilies,
    required this.seasonsCovered,
  });
  final int pieceCount;
  final ComboCount outfits;
  final int target;
  final Map<OutfitSlot, int> bySlot;
  final Set<ColorFamily> colorFamilies;

  /// En az bir geçerli kombin kurulabilen mevsimler.
  final Set<Season> seasonsCovered;

  bool get meetsTarget => outfits.count >= target;
  double get outfitsPerPiece =>
      pieceCount == 0 ? 0 : outfits.count / pieceCount;
}

CapsuleAnalysis analyzeCapsule(
  List<GarmentModel> pieces,
  Map<String, OutfitSlot> slotOfCategory, {
  required int target,
}) {
  final bySlot = <OutfitSlot, int>{};
  final fams = <ColorFamily>{};
  for (final g in pieces) {
    final s = slotOfGarment(g, slotOfCategory);
    bySlot[s] = (bySlot[s] ?? 0) + 1;
    if (g.colors.isNotEmpty) fams.add(familyOf(g.colors.first));
  }
  return CapsuleAnalysis(
    pieceCount: pieces.length,
    outfits: countValidOutfits(pieces, slotOfCategory),
    target: target,
    bySlot: bySlot,
    colorFamilies: fams,
    seasonsCovered: {
      for (final s in Season.values)
        if (countValidOutfits(pieces, slotOfCategory, season: s).count > 0) s,
    },
  );
}

// ───────────────────────── Keşif görevleri ─────────────────────────

enum ChallengeTemplate {
  /// Uzun süredir giyilmeyen bir parçayı giy.
  forgotten(days: 14, target: 1),

  /// 7 farklı günde farklı kombin giy.
  sevenDays(days: 14, target: 7),

  /// Seçili az parçayla bir hafta: 5 gün yalnız bu parçalardan giy.
  fewPieces(days: 7, target: 5),

  /// Alışverişsiz hafta: 7 gün yeni satın alma kaydı olmadan.
  noShopping(days: 7, target: 7);

  const ChallengeTemplate({required this.days, required this.target});
  final int days;
  final int target;

  String get key => switch (this) {
    ChallengeTemplate.forgotten => 'forgotten',
    ChallengeTemplate.sevenDays => 'seven_days',
    ChallengeTemplate.fewPieces => 'few_pieces',
    ChallengeTemplate.noShopping => 'no_shopping',
  };

  static ChallengeTemplate? parse(String s) =>
      ChallengeTemplate.values.where((t) => t.key == s).firstOrNull;

  String get titleKey => 'challenge.$key.title';
  String get descKey => 'challenge.$key.desc';
}

enum ChallengeState { active, completed, failed, expired, abandoned }

class ChallengeEval {
  const ChallengeEval(this.progress, this.state);
  final int progress;
  final ChallengeState state;
}

/// Görev ilerlemesi yalnız gerçek kayıtlardan hesaplanır.
///
/// - forgotten: [candidateIds] içinden dönemde giyilen farklı parça sayısı.
/// - sevenDays: dönemde, parça seti bir önceki günlerden farklı olan gün sayısı.
/// - fewPieces: dönemde giyilen TÜM parçaları [candidateIds] içinde olan gün.
/// - noShopping: dönemde satın alma yoksa geçen gün sayısı; satın alma
///   kaydı (alış tarihi/alışveriş "alındı") varsa görev başarısız olur.
ChallengeEval evaluateChallenge({
  required ChallengeTemplate template,
  required String startDate,
  required String endDate,
  required DateTime today,
  required List<WearRecord> wears,
  List<String> candidateIds = const [],
  List<String> purchaseDates = const [],
}) {
  final inRange = wears
      .where((w) =>
          w.localDate.compareTo(startDate) >= 0 &&
          w.localDate.compareTo(endDate) <= 0)
      .toList();
  final todayKey = localDateKey(today);
  final ended = todayKey.compareTo(endDate) > 0;
  final target = template.target;
  int progress;
  switch (template) {
    case ChallengeTemplate.forgotten:
      final c = candidateIds.toSet();
      progress = inRange.where((w) => c.contains(w.garmentId))
          .map((w) => w.garmentId).toSet().length;
    case ChallengeTemplate.sevenDays:
      final byDay = <String, Set<String>>{};
      for (final w in inRange) {
        (byDay[w.localDate] ??= <String>{}).add(w.garmentId);
      }
      final seen = <String>{};
      progress = 0;
      for (final d in byDay.keys.toList()..sort()) {
        final sig = (byDay[d]!.toList()..sort()).join(',');
        if (seen.add(sig)) progress++;
      }
    case ChallengeTemplate.fewPieces:
      final c = candidateIds.toSet();
      final byDay = <String, Set<String>>{};
      for (final w in inRange) {
        (byDay[w.localDate] ??= <String>{}).add(w.garmentId);
      }
      progress = byDay.values.where((s) => s.every(c.contains)).length;
    case ChallengeTemplate.noShopping:
      final bought = purchaseDates.any((d) =>
          d.compareTo(startDate) >= 0 && d.compareTo(endDate) <= 0);
      if (bought) return const ChallengeEval(0, ChallengeState.failed);
      final last = ended ? endDate : todayKey;
      progress = (_daysBetween(_day(startDate), _day(last)) + (ended ? 1 : 0))
          .clamp(0, target);
  }
  progress = progress.clamp(0, target);
  if (progress >= target) return ChallengeEval(progress, ChallengeState.completed);
  if (ended) return ChallengeEval(progress, ChallengeState.expired);
  return ChallengeEval(progress, ChallengeState.active);
}
