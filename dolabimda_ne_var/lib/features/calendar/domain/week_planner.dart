import '../../outfits/domain/advanced_engine.dart';
import '../../wardrobe/domain/wardrobe_models.dart';

/// Haftalık plan önerisi: yalnızca BOŞ günler için, günler arasında aynı
/// gövde parçasını (üst/alt/tek parça) tekrar etmemeye çalışarak.
/// Parça yetmezse tekrar serbest bırakılır; yine de aynı set iki gün
/// önerilmez. Mevcut planlara asla dokunmaz.
Map<String, AdvancedCandidate?> proposeWeek({
  required List<String> dayKeys,
  required Set<String> plannedDays,
  required AdvancedRequest Function(String dayKey) requestFor,
  AdvancedSuggestionEngine engine = const AdvancedSuggestionEngine(),
}) {
  final out = <String, AdvancedCandidate?>{};
  final usedBody = <String>{};
  final usedSets = <Set<String>>[];
  for (final day in dayKeys) {
    if (plannedDays.contains(day)) continue;
    final base = requestFor(day);
    AdvancedRequest withHistory(Set<String> exclude) => AdvancedRequest(
          garments: base.garments,
          slotOfCategory: base.slotOfCategory,
          season: base.season,
          weather: base.weather,
          occasion: base.occasion,
          event: base.event,
          mood: base.mood,
          styleTags: base.styleTags,
          lockedIds: base.lockedIds,
          excludeIds: {...base.excludeIds, ...exclude},
          recentlyWorn: [...base.recentlyWorn, ...usedSets],
          recentHashes: base.recentHashes,
          saved: base.saved,
          feedback: base.feedback,
          favoriteColors: base.favoriteColors,
          avoidedColors: base.avoidedColors,
          materialOf: base.materialOf,
          favoriteMaterials: base.favoriteMaterials,
          avoidedMaterials: base.avoidedMaterials,
          strictness: base.strictness,
          maxCandidates: 1,
          skipHashes: base.skipHashes,
        );
    var r = engine.suggest(withHistory(usedBody));
    if (r.insufficient) r = engine.suggest(withHistory(const {}));
    final c = r.candidates.firstOrNull;
    out[day] = c;
    if (c != null) {
      usedSets.add(c.garmentIds);
      for (final p in c.pieces) {
        if (p.slot == OutfitSlot.top ||
            p.slot == OutfitSlot.bottom ||
            p.slot == OutfitSlot.onePiece) {
          usedBody.add(p.garment.id);
        }
      }
    }
  }
  return out;
}
