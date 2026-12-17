import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/network/weather/weather_provider.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../profile/data/user_prefs_repository.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../domain/advanced_engine.dart';
import '../domain/outfit_models.dart';
import '../presentation/suggest_screen.dart' show recentlyWornSetsProvider;
import 'outfit_repository.dart';

/// Ret gerekçeleri (sabit anahtarlar; etiketler `suggest2.reason.*`).
const feedbackReasons = ['color', 'occasion', 'weather', 'style', 'comfort', 'other'];

/// Kombin önerisine açık beğeni/ret geri bildirimi. Öğrenme kapalıysa
/// HİÇBİR kayıt yazılmaz.
class SuggestionFeedbackRepository {
  SuggestionFeedbackRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  Future<bool> _learningEnabled() async =>
      (await UserPrefsRepository(db, ownerId, now).get()).learningEnabled;

  /// Kaydeder; öğrenme kapalıysa false döner ve hiçbir şey yazmaz.
  /// Aynı set için son geri bildirim öncekinin yerine geçer.
  Future<bool> record({
    required Set<String> garmentIds,
    required bool like,
    String? reason,
    Map<String, String> context = const {},
  }) async {
    if (!await _learningEnabled()) return false;
    if (reason != null && !feedbackReasons.contains(reason)) {
      throw ArgumentError('Geçersiz gerekçe: $reason');
    }
    final hash = pieceHash(garmentIds);
    final utc = now().toUtc();
    await db.transaction(() async {
      await (db.update(db.suggestionFeedbacks)
            ..where((f) =>
                f.ownerId.equals(ownerId) &
                f.pieceHash.equals(hash) &
                f.deletedAt.isNull()))
          .write(SuggestionFeedbacksCompanion(
              deletedAt: Value(utc), updatedAt: Value(utc)));
      await db.into(db.suggestionFeedbacks).insert(
            SuggestionFeedbacksCompanion.insert(
              id: newId(),
              ownerId: ownerId,
              createdAt: utc,
              updatedAt: utc,
              pieceHash: hash,
              garmentIds: Value(encodeStringList(garmentIds.toList()..sort())),
              verdict: like ? 'like' : 'dislike',
              reason: Value(like ? null : reason),
              context: Value(jsonEncode(context)),
            ),
          );
    });
    return true;
  }

  SimpleSelectStatement<$SuggestionFeedbacksTable, SuggestionFeedback> _active() =>
      db.select(db.suggestionFeedbacks)
        ..where((f) => f.ownerId.equals(ownerId) & f.deletedAt.isNull());

  static FeedbackStats statsOf(List<SuggestionFeedback> rows) {
    final liked = <String>{}, disliked = <String>{};
    final g = <String, int>{};
    for (final r in rows) {
      final like = r.verdict == 'like';
      (like ? liked : disliked).add(r.pieceHash);
      for (final id in decodeStringList(r.garmentIds)) {
        g[id] = (g[id] ?? 0) + (like ? 1 : -1);
      }
    }
    return FeedbackStats(likedHashes: liked, dislikedHashes: disliked, garmentScore: g);
  }

  Future<FeedbackStats> stats() async => statsOf(await _active().get());
  Stream<FeedbackStats> watchStats() => _active().watch().map(statsOf);
  Stream<int> watchCount() => _active().watch().map((l) => l.length);

  Future<String?> verdictFor(Set<String> garmentIds) async {
    final hash = pieceHash(garmentIds);
    final r = await (_active()..where((f) => f.pieceHash.equals(hash)))
        .getSingleOrNull();
    return r?.verdict;
  }

  /// Stil profili sıfırlama: tüm geri bildirimler silinir (tombstone).
  Future<int> clearAll() async {
    final utc = now().toUtc();
    return (db.update(db.suggestionFeedbacks)
          ..where((f) => f.ownerId.equals(ownerId) & f.deletedAt.isNull()))
        .write(SuggestionFeedbacksCompanion(
            deletedAt: Value(utc), updatedAt: Value(utc)));
  }
}

final suggestionFeedbackRepositoryProvider =
    Provider<SuggestionFeedbackRepository>((ref) => SuggestionFeedbackRepository(
        ref.watch(databaseProvider),
        ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final feedbackStatsProvider = StreamProvider<FeedbackStats>(
    (ref) => ref.watch(suggestionFeedbackRepositoryProvider).watchStats());

final feedbackCountProvider = StreamProvider<int>(
    (ref) => ref.watch(suggestionFeedbackRepositoryProvider).watchCount());

/// Kıyafet → malzeme (V2 sütunu; girilmemişse eksik).
final garmentMaterialsProvider = StreamProvider<Map<String, String>>((ref) {
  final db = ref.watch(databaseProvider);
  final owner = ref.watch(ownerIdProvider);
  final q = db.selectOnly(db.garments)
    ..addColumns([db.garments.id, db.garments.material])
    ..where(db.garments.ownerId.equals(owner) &
        db.garments.deletedAt.isNull() &
        db.garments.material.isNotNull());
  return q.watch().map((rows) => {
        for (final r in rows)
          if ((r.read(db.garments.material) ?? '').isNotEmpty)
            r.read(db.garments.id)!: r.read(db.garments.material)!
      });
});

final recentOutfitHashesProvider = FutureProvider<Set<String>>((ref) {
  ref.watch(outfitsProvider);
  return ref.watch(outfitRepositoryProvider).recentHashes();
});

/// Gelişmiş motor için hazır girdiler (kullanıcı tercihi + geçmiş + öğrenme).
class AdvancedInputs {
  const AdvancedInputs({
    required this.garments,
    required this.slotMap,
    required this.prefs,
    required this.feedback,
    required this.materials,
    required this.recentlyWorn,
    required this.recentHashes,
    required this.saved,
  });

  final List<GarmentModel> garments;
  final Map<String, OutfitSlot> slotMap;
  final StylePrefs prefs;
  final FeedbackStats feedback;
  final Map<String, String> materials;
  final List<Set<String>> recentlyWorn;
  final Set<String> recentHashes;
  final Map<String, Set<String>> saved;

  bool get wardrobeEmpty => garments.where((g) => !g.archived).isEmpty;

  AdvancedRequest request({
    required Season season,
    WeatherInput weather = const WeatherInput(),
    Occasion? occasion,
    SpecialEvent? event,
    Mood? mood,
    Set<String> locked = const {},
    Set<String> exclude = const {},
    Set<String> skipHashes = const {},
    List<Set<String>> extraWorn = const [],
    int max = 5,
  }) =>
      AdvancedRequest(
        garments: garments,
        slotOfCategory: slotMap,
        season: season,
        weather: weather,
        occasion: occasion,
        event: event,
        mood: mood,
        styleTags: prefs.styleTags,
        lockedIds: locked,
        excludeIds: exclude,
        recentlyWorn: [...recentlyWorn, ...extraWorn],
        recentHashes: recentHashes,
        saved: saved,
        feedback: prefs.learningEnabled ? feedback : FeedbackStats.empty,
        favoriteColors: prefs.favoriteColors,
        avoidedColors: prefs.avoidedColors,
        materialOf: materials,
        favoriteMaterials: prefs.favoriteMaterials,
        avoidedMaterials: prefs.avoidedMaterials,
        strictness: RuleStrictness.parse(prefs.ruleStrictness),
        maxCandidates: max,
        skipHashes: skipHashes,
      );
}

/// Tüm girdiler yüklendiğinde değer verir; eksikse yükleniyor/hata.
final advancedInputsProvider = Provider<AsyncValue<AdvancedInputs>>((ref) {
  final garments = ref.watch(garmentsProvider);
  final prefs = ref.watch(stylePrefsProvider);
  final fb = ref.watch(feedbackStatsProvider);
  final mats = ref.watch(garmentMaterialsProvider);
  final worn = ref.watch(recentlyWornSetsProvider);
  final hashes = ref.watch(recentOutfitHashesProvider);
  final outfits = ref.watch(outfitsProvider);
  final all = [garments, prefs, fb, mats, worn, hashes, outfits];
  final err = all.where((a) => a.hasError).firstOrNull;
  if (err != null) return AsyncValue.error(err.error!, err.stackTrace ?? StackTrace.current);
  if (all.any((a) => !a.hasValue)) return const AsyncValue.loading();
  return AsyncValue.data(AdvancedInputs(
    garments: garments.value!,
    slotMap: ref.watch(slotMapProvider),
    prefs: prefs.value!,
    feedback: fb.value!,
    materials: mats.value!,
    recentlyWorn: worn.value!,
    recentHashes: hashes.value!,
    saved: {
      for (final o in outfits.value!)
        if (o.garmentIds.isNotEmpty) o.id: o.garmentIds
    },
  ));
});

/// Hava raporunu motor girdisine çevirir.
WeatherInput weatherInputOf(WeatherReport? w) => w == null
    ? const WeatherInput()
    : WeatherInput(
        tempC: w.tempC, precip: Precip.parse(w.precip), windKmh: w.windKmh);

/// Adayı kombin taslağına çevirir.
OutfitDraft draftOf(AdvancedCandidate c,
        {required String name,
        String source = 'suggested',
        String? occasion,
        String? mood,
        String? parentOutfitId}) =>
    OutfitDraft(
      name: name,
      source: source,
      occasion: occasion,
      mood: mood,
      parentOutfitId: parentOutfitId,
      pieces: [for (final p in c.pieces) DraftPiece(p.slot, p.garment.id)],
    );
