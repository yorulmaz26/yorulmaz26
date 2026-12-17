import 'package:collection/collection.dart';

import '../../../core/design_system/app_tokens.dart';

/// Kıyafet durumu ve izin verilen geçişler.
enum GarmentStatus {
  clean,
  dirty,
  laundry,
  repair;

  static GarmentStatus parse(String? s) =>
      GarmentStatus.values.asNameMap()[s] ?? GarmentStatus.clean;

  String get labelKey => 'status.$name';

  /// Durum makinesi: hangi duruma geçilebilir.
  Set<GarmentStatus> get allowedNext => switch (this) {
    GarmentStatus.clean => {GarmentStatus.dirty, GarmentStatus.repair},
    GarmentStatus.dirty => {
      GarmentStatus.laundry,
      GarmentStatus.clean,
      GarmentStatus.repair,
    },
    GarmentStatus.laundry => {GarmentStatus.clean, GarmentStatus.dirty},
    GarmentStatus.repair => {GarmentStatus.clean, GarmentStatus.dirty},
  };

  bool canMoveTo(GarmentStatus next) => allowedNext.contains(next);

  /// Kombin önerisinde kullanılabilir mi?
  bool get wearable => this == GarmentStatus.clean;
}

enum Season {
  spring,
  summer,
  autumn,
  winter;

  String get labelKey => 'season.$name';
  static Season? parse(String s) => Season.values.asNameMap()[s];

  /// Kuzey yarımküre varsayılanı; kullanıcı öneri ekranında değiştirebilir.
  static Season ofMonth(int month) => switch (month) {
    3 || 4 || 5 => Season.spring,
    6 || 7 || 8 => Season.summer,
    9 || 10 || 11 => Season.autumn,
    _ => Season.winter,
  };
}

enum Occasion {
  daily,
  work,
  sport,
  special,
  home;

  String get labelKey => 'occasion.$name';
  static Occasion? parse(String s) => Occasion.values.asNameMap()[s];
}

enum GarmentPattern {
  solid,
  striped,
  checked,
  floral,
  dotted,
  printed,
  other;

  String get labelKey => 'pattern.$name';
  static GarmentPattern? parse(String? s) =>
      s == null ? null : GarmentPattern.values.asNameMap()[s];
}

/// Kombin yuvası (kategori bu yuvaya yerleşir).
enum OutfitSlot {
  top,
  bottom,
  onePiece,
  outer,
  shoes,
  accessory;

  String get labelKey => 'slot.$name';
  static OutfitSlot parse(String s) =>
      OutfitSlot.values.asNameMap()[s] ?? OutfitSlot.accessory;
}

/// Yerleşik kategori tanımı. Kimlikler kalıcıdır.
class BuiltinCategory {
  const BuiltinCategory(this.id, this.slot, {this.parent, this.emphasis});
  final String id; // ör. cat.tops, cat.tops.tshirt
  final OutfitSlot slot;
  final String? parent;

  /// Öne çıkarıldığı görünüm profili (null = her ikisi). Hiçbir kategori
  /// kapatılmaz; yalnızca sıralama/vurgu değişir.
  final LookProfile? emphasis;

  String get labelKey => id;
}

const _f = LookProfile.feminine;
const _m = LookProfile.masculine;

const builtinCategories = <BuiltinCategory>[
  BuiltinCategory('cat.tops', OutfitSlot.top),
  BuiltinCategory('cat.tops.tshirt', OutfitSlot.top, parent: 'cat.tops'),
  BuiltinCategory('cat.tops.shirt', OutfitSlot.top, parent: 'cat.tops'),
  BuiltinCategory(
    'cat.tops.blouse',
    OutfitSlot.top,
    parent: 'cat.tops',
    emphasis: _f,
  ),
  BuiltinCategory('cat.tops.sweater', OutfitSlot.top, parent: 'cat.tops'),
  BuiltinCategory('cat.tops.cardigan', OutfitSlot.top, parent: 'cat.tops'),
  BuiltinCategory('cat.bottoms', OutfitSlot.bottom),
  BuiltinCategory(
    'cat.bottoms.jeans',
    OutfitSlot.bottom,
    parent: 'cat.bottoms',
  ),
  BuiltinCategory(
    'cat.bottoms.trousers',
    OutfitSlot.bottom,
    parent: 'cat.bottoms',
  ),
  BuiltinCategory(
    'cat.bottoms.shorts',
    OutfitSlot.bottom,
    parent: 'cat.bottoms',
  ),
  BuiltinCategory(
    'cat.bottoms.leggings',
    OutfitSlot.bottom,
    parent: 'cat.bottoms',
    emphasis: _f,
  ),
  BuiltinCategory('cat.dresses', OutfitSlot.onePiece, emphasis: _f),
  BuiltinCategory('cat.skirts', OutfitSlot.bottom, emphasis: _f),
  BuiltinCategory('cat.jumpsuits', OutfitSlot.onePiece, emphasis: _f),
  BuiltinCategory('cat.outerwear', OutfitSlot.outer),
  BuiltinCategory(
    'cat.outerwear.coat',
    OutfitSlot.outer,
    parent: 'cat.outerwear',
  ),
  BuiltinCategory(
    'cat.outerwear.jacket',
    OutfitSlot.outer,
    parent: 'cat.outerwear',
  ),
  BuiltinCategory(
    'cat.outerwear.blazer',
    OutfitSlot.outer,
    parent: 'cat.outerwear',
  ),
  BuiltinCategory(
    'cat.outerwear.trench',
    OutfitSlot.outer,
    parent: 'cat.outerwear',
  ),
  BuiltinCategory('cat.suits', OutfitSlot.onePiece, emphasis: _m),
  BuiltinCategory('cat.shoes', OutfitSlot.shoes),
  BuiltinCategory('cat.shoes.sneakers', OutfitSlot.shoes, parent: 'cat.shoes'),
  BuiltinCategory(
    'cat.shoes.heels',
    OutfitSlot.shoes,
    parent: 'cat.shoes',
    emphasis: _f,
  ),
  BuiltinCategory('cat.shoes.boots', OutfitSlot.shoes, parent: 'cat.shoes'),
  BuiltinCategory('cat.shoes.flats', OutfitSlot.shoes, parent: 'cat.shoes'),
  BuiltinCategory('cat.shoes.loafers', OutfitSlot.shoes, parent: 'cat.shoes'),
  BuiltinCategory('cat.shoes.sandals', OutfitSlot.shoes, parent: 'cat.shoes'),
  BuiltinCategory('cat.bags', OutfitSlot.accessory, emphasis: _f),
  BuiltinCategory('cat.jewelry', OutfitSlot.accessory, emphasis: _f),
  BuiltinCategory('cat.scarves', OutfitSlot.accessory, emphasis: _f),
  BuiltinCategory('cat.watches', OutfitSlot.accessory, emphasis: _m),
  BuiltinCategory('cat.belts', OutfitSlot.accessory, emphasis: _m),
  BuiltinCategory('cat.ties', OutfitSlot.accessory, emphasis: _m),
  BuiltinCategory('cat.accessories', OutfitSlot.accessory),
];

const systemOwnerId = 'system';

BuiltinCategory? builtinById(String id) =>
    builtinCategories.firstWhereOrNull((c) => c.id == id);

/// Kategori (yerleşik veya kullanıcı tanımlı) – UI'nin izlediği tipli model.
class CategoryInfo {
  const CategoryInfo({
    required this.id,
    required this.slot,
    this.parentId,
    this.builtinKey,
    this.customName,
    this.emphasis,
    this.sortOrder = 0,
  });

  final String id;
  final OutfitSlot slot;
  final String? parentId;
  final String? builtinKey;
  final String? customName;
  final LookProfile? emphasis;
  final int sortOrder;

  bool get isCustom => builtinKey == null;
  bool get isTopLevel => parentId == null;
}

/// Profile göre kategori sıralaması: vurgulanan kategoriler öne alınır,
/// ancak liste HER ZAMAN tüm kategorileri içerir.
List<CategoryInfo> orderCategoriesFor(
  List<CategoryInfo> all,
  LookProfile profile,
) {
  int rank(CategoryInfo c) {
    if (c.emphasis == null) return 1;
    return c.emphasis == profile ? 0 : 2;
  }

  final sorted = [...all];
  if (profile == LookProfile.neutral) {
    sorted.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  } else {
    sorted.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.sortOrder.compareTo(b.sortOrder);
    });
  }
  return sorted;
}

class GarmentPhotoInfo {
  const GarmentPhotoInfo({
    required this.id,
    required this.filePath,
    required this.thumbPath,
    required this.width,
    required this.height,
    this.backgroundRemoved = false,
  });
  final String id;
  final String filePath; // göreli
  final String thumbPath; // göreli
  final int width;
  final int height;
  final bool backgroundRemoved;
}

/// Kıyafet – tipli domain modeli.
class GarmentModel {
  const GarmentModel({
    required this.id,
    required this.wardrobeId,
    required this.categoryId,
    this.subcategoryId,
    this.name = '',
    this.colors = const [],
    this.pattern,
    this.brand,
    this.size,
    this.seasons = const {},
    this.occasions = const {},
    this.priceMinor,
    this.currency,
    this.purchaseDate,
    this.status = GarmentStatus.clean,
    this.location,
    this.favorite = false,
    this.note,
    this.archived = false,
    this.noPhoto = false,
    this.photo,
    this.wearCount = 0,
    this.createdAt,
    this.updatedAt,
    this.material,
    this.careSymbols = const [],
    this.careNote,
    this.archiveReason,
    this.sizeSystem,
  });

  final String id;
  final String wardrobeId;
  final String categoryId;
  final String? subcategoryId;
  final String name;

  /// Hex renk kodları (#RRGGBB), ilk renk baskın renktir.
  final List<String> colors;
  final GarmentPattern? pattern;
  final String? brand;
  final String? size;
  final Set<Season> seasons;
  final Set<Occasion> occasions;
  final int? priceMinor;
  final String? currency;
  final String? purchaseDate; // yyyy-MM-dd
  final GarmentStatus status;
  final String? location;
  final bool favorite;
  final String? note;
  final bool archived;
  final bool noPhoto;
  final GarmentPhotoInfo? photo;
  final int wearCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // ── V2 ──
  /// Malzeme anahtarı (ör. cotton) veya serbest metin.
  final String? material;

  /// Kullanıcının doğruladığı bakım sembolü anahtarları.
  final List<String> careSymbols;
  final String? careNote;

  /// Arşiv nedeni: season/inactive/disposal (arşivde değilse null).
  final String? archiveReason;

  /// Beden sistemi: EU/UK/US/TR/INT.
  final String? sizeSystem;

  /// Etkin kategori (alt kategori varsa o, yoksa ana kategori).
  String get effectiveCategoryId => subcategoryId ?? categoryId;

  /// Mevsim seçilmemişse tüm mevsimlere uygun kabul edilir.
  bool fitsSeason(Season s) => seasons.isEmpty || seasons.contains(s);

  GarmentModel copyWith({
    String? categoryId,
    String? subcategoryId,
    bool clearSubcategory = false,
    String? name,
    List<String>? colors,
    GarmentPattern? pattern,
    bool clearPattern = false,
    String? brand,
    String? size,
    Set<Season>? seasons,
    Set<Occasion>? occasions,
    int? priceMinor,
    bool clearPrice = false,
    String? currency,
    String? purchaseDate,
    bool clearPurchaseDate = false,
    GarmentStatus? status,
    String? location,
    bool? favorite,
    String? note,
    bool? archived,
    bool? noPhoto,
    GarmentPhotoInfo? photo,
    int? wearCount,
    String? wardrobeId,
    String? material,
    List<String>? careSymbols,
    String? careNote,
    String? archiveReason,
    bool clearArchiveReason = false,
    String? sizeSystem,
  }) => GarmentModel(
    id: id,
    wardrobeId: wardrobeId ?? this.wardrobeId,
    categoryId: categoryId ?? this.categoryId,
    subcategoryId: clearSubcategory
        ? null
        : (subcategoryId ?? this.subcategoryId),
    name: name ?? this.name,
    colors: colors ?? this.colors,
    pattern: clearPattern ? null : (pattern ?? this.pattern),
    brand: brand ?? this.brand,
    size: size ?? this.size,
    seasons: seasons ?? this.seasons,
    occasions: occasions ?? this.occasions,
    priceMinor: clearPrice ? null : (priceMinor ?? this.priceMinor),
    currency: clearPrice ? null : (currency ?? this.currency),
    purchaseDate: clearPurchaseDate
        ? null
        : (purchaseDate ?? this.purchaseDate),
    status: status ?? this.status,
    location: location ?? this.location,
    favorite: favorite ?? this.favorite,
    note: note ?? this.note,
    archived: archived ?? this.archived,
    noPhoto: noPhoto ?? this.noPhoto,
    photo: photo ?? this.photo,
    wearCount: wearCount ?? this.wearCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
    material: material ?? this.material,
    careSymbols: careSymbols ?? this.careSymbols,
    careNote: careNote ?? this.careNote,
    archiveReason:
        clearArchiveReason ? null : (archiveReason ?? this.archiveReason),
    sizeSystem: sizeSystem ?? this.sizeSystem,
  );
}

enum GarmentSort { newest, oldest, name, mostWorn, leastWorn }

/// Dolap filtreleri.
class GarmentFilter {
  const GarmentFilter({
    this.query = '',
    this.categoryId,
    this.colors = const {},
    this.seasons = const {},
    this.statuses = const {},
    this.favoritesOnly = false,
    this.includeArchived = false,
    this.sort = GarmentSort.newest,
  });

  final String query;
  final String? categoryId; // ana veya alt kategori
  final Set<String> colors; // renk ailesi anahtarları
  final Set<Season> seasons;
  final Set<GarmentStatus> statuses;
  final bool favoritesOnly;
  final bool includeArchived;
  final GarmentSort sort;

  bool get isActive =>
      query.isNotEmpty ||
      categoryId != null ||
      colors.isNotEmpty ||
      seasons.isNotEmpty ||
      statuses.isNotEmpty ||
      favoritesOnly ||
      includeArchived;

  int get activeCount =>
      (categoryId != null ? 1 : 0) +
      colors.length +
      seasons.length +
      statuses.length +
      (favoritesOnly ? 1 : 0) +
      (includeArchived ? 1 : 0);

  GarmentFilter copyWith({
    String? query,
    String? categoryId,
    bool clearCategory = false,
    Set<String>? colors,
    Set<Season>? seasons,
    Set<GarmentStatus>? statuses,
    bool? favoritesOnly,
    bool? includeArchived,
    GarmentSort? sort,
  }) => GarmentFilter(
    query: query ?? this.query,
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    colors: colors ?? this.colors,
    seasons: seasons ?? this.seasons,
    statuses: statuses ?? this.statuses,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    includeArchived: includeArchived ?? this.includeArchived,
    sort: sort ?? this.sort,
  );
}
