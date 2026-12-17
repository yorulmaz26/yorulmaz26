import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';

/// Kişiye özel stil profili (sahip başına tek kayıt, cihazda saklanır).
class StylePrefs {
  const StylePrefs({
    this.genderPref,
    this.lookProfile,
    this.lookDensity,
    this.styleTags = const [],
    this.favoriteColors = const [],
    this.topSize,
    this.bottomSize,
    this.shoeSize,
    this.currency = 'TRY',
    this.avoidedColors = const [],
    this.favoriteMaterials = const [],
    this.avoidedMaterials = const [],
    this.sizeSystem,
    this.lengthUnit = 'cm',
    this.weightUnit = 'kg',
    this.temperatureUnit = 'c',
    this.homeCity,
    this.learningEnabled = true,
    this.ruleStrictness = 'strict',
  });

  final String? genderPref; // female/male/neutral/null
  final String? lookProfile;
  final String? lookDensity;
  final List<String> styleTags;
  final List<String> favoriteColors; // namedColors anahtarları
  final String? topSize;
  final String? bottomSize;
  final String? shoeSize;
  final String currency;

  // ── V2 gelişmiş stil profili ──
  final List<String> avoidedColors; // namedColors anahtarları
  final List<String> favoriteMaterials; // garmentMaterialKeys
  final List<String> avoidedMaterials;
  final String? sizeSystem; // EU/UK/US/TR
  final String lengthUnit; // cm/in
  final String weightUnit; // kg/lb
  final String temperatureUnit; // c/f
  final String? homeCity;
  final bool learningEnabled;
  final String ruleStrictness; // strict/relaxed

  bool get isEmpty =>
      genderPref == null &&
      styleTags.isEmpty &&
      favoriteColors.isEmpty &&
      (topSize ?? '').isEmpty &&
      (bottomSize ?? '').isEmpty &&
      (shoeSize ?? '').isEmpty;

  StylePrefs copyWith({
    String? genderPref,
    bool clearGender = false,
    String? lookProfile,
    String? lookDensity,
    List<String>? styleTags,
    List<String>? favoriteColors,
    String? topSize,
    String? bottomSize,
    String? shoeSize,
    String? currency,
    List<String>? avoidedColors,
    List<String>? favoriteMaterials,
    List<String>? avoidedMaterials,
    String? sizeSystem,
    bool clearSizeSystem = false,
    String? lengthUnit,
    String? weightUnit,
    String? temperatureUnit,
    String? homeCity,
    bool clearHomeCity = false,
    bool? learningEnabled,
    String? ruleStrictness,
  }) =>
      StylePrefs(
        genderPref: clearGender ? null : (genderPref ?? this.genderPref),
        lookProfile: lookProfile ?? this.lookProfile,
        lookDensity: lookDensity ?? this.lookDensity,
        styleTags: styleTags ?? this.styleTags,
        favoriteColors: favoriteColors ?? this.favoriteColors,
        topSize: topSize ?? this.topSize,
        bottomSize: bottomSize ?? this.bottomSize,
        shoeSize: shoeSize ?? this.shoeSize,
        currency: currency ?? this.currency,
        avoidedColors: avoidedColors ?? this.avoidedColors,
        favoriteMaterials: favoriteMaterials ?? this.favoriteMaterials,
        avoidedMaterials: avoidedMaterials ?? this.avoidedMaterials,
        sizeSystem: clearSizeSystem ? null : (sizeSystem ?? this.sizeSystem),
        lengthUnit: lengthUnit ?? this.lengthUnit,
        weightUnit: weightUnit ?? this.weightUnit,
        temperatureUnit: temperatureUnit ?? this.temperatureUnit,
        homeCity: clearHomeCity ? null : (homeCity ?? this.homeCity),
        learningEnabled: learningEnabled ?? this.learningEnabled,
        ruleStrictness: ruleStrictness ?? this.ruleStrictness,
      );
}

/// Seçilebilir malzemeler (etiketler `style2.material.*`).
const garmentMaterialKeys = [
  'cotton',
  'linen',
  'wool',
  'cashmere',
  'silk',
  'denim',
  'leather',
  'suede',
  'polyester',
  'viscose',
  'nylon',
  'knit',
  'fleece',
  'synthetic_leather',
];

/// Beden sistemleri.
const sizeSystems = ['EU', 'UK', 'US', 'TR'];

/// Seçilebilir stil etiketleri (anahtarlar sabit; etiketler `profile.tag.*`).
const styleTagKeys = [
  'casual',
  'classic',
  'sporty',
  'minimal',
  'bohemian',
  'elegant',
  'streetwear',
  'business',
  'romantic',
  'vintage',
];

class UserPrefsRepository {
  UserPrefsRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  static StylePrefs fromRow(UserPref? r) => r == null
      ? const StylePrefs()
      : StylePrefs(
          genderPref: r.genderPref,
          lookProfile: r.lookProfile,
          lookDensity: r.lookDensity,
          styleTags: decodeStringList(r.styleTags),
          favoriteColors: decodeStringList(r.favoriteColors),
          topSize: r.topSize,
          bottomSize: r.bottomSize,
          shoeSize: r.shoeSize,
          currency: r.currency,
          avoidedColors: decodeStringList(r.avoidedColors),
          favoriteMaterials: decodeStringList(r.favoriteMaterials),
          avoidedMaterials: decodeStringList(r.avoidedMaterials),
          sizeSystem: r.sizeSystem,
          lengthUnit: r.lengthUnit,
          weightUnit: r.weightUnit,
          temperatureUnit: r.temperatureUnit,
          homeCity: r.homeCity,
          learningEnabled: r.learningEnabled,
          ruleStrictness: r.ruleStrictness,
        );

  SimpleSelectStatement<$UserPrefsTable, UserPref> _q() => db.select(db.userPrefs)
    ..where((u) => u.ownerId.equals(ownerId) & u.deletedAt.isNull())
    ..limit(1);

  Future<StylePrefs> get() async => fromRow(await _q().getSingleOrNull());

  Stream<StylePrefs> watch() =>
      _q().watchSingleOrNull().map(fromRow);

  Future<void> save(StylePrefs p) async {
    final utc = now().toUtc();
    String? blank(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
    final companion = UserPrefsCompanion(
      genderPref: Value(p.genderPref),
      lookProfile: Value(p.lookProfile),
      lookDensity: Value(p.lookDensity),
      styleTags: Value(encodeStringList(p.styleTags)),
      favoriteColors: Value(encodeStringList(p.favoriteColors)),
      topSize: Value(blank(p.topSize)),
      bottomSize: Value(blank(p.bottomSize)),
      shoeSize: Value(blank(p.shoeSize)),
      currency: Value(p.currency),
      avoidedColors: Value(encodeStringList(p.avoidedColors)),
      favoriteMaterials: Value(encodeStringList(p.favoriteMaterials)),
      avoidedMaterials: Value(encodeStringList(p.avoidedMaterials)),
      sizeSystem: Value(blank(p.sizeSystem)),
      lengthUnit: Value(p.lengthUnit),
      weightUnit: Value(p.weightUnit),
      temperatureUnit: Value(p.temperatureUnit),
      homeCity: Value(blank(p.homeCity)),
      learningEnabled: Value(p.learningEnabled),
      ruleStrictness: Value(p.ruleStrictness),
      updatedAt: Value(utc),
    );
    await db.transaction(() async {
      final existing = await _q().getSingleOrNull();
      if (existing == null) {
        await db.into(db.userPrefs).insert(companion.copyWith(
              id: Value(newId()),
              ownerId: Value(ownerId),
              createdAt: Value(utc),
            ));
      } else {
        await (db.update(db.userPrefs)..where((u) => u.id.equals(existing.id)))
            .write(companion.copyWith(revision: Value(existing.revision + 1)));
      }
    });
  }
}

final userPrefsRepositoryProvider = Provider<UserPrefsRepository>((ref) =>
    UserPrefsRepository(ref.watch(databaseProvider), ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final stylePrefsProvider = StreamProvider<StylePrefs>(
    (ref) => ref.watch(userPrefsRepositoryProvider).watch());
