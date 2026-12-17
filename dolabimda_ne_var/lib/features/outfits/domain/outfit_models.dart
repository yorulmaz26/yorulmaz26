import '../../../core/util/ids_and_dates.dart';
import '../../wardrobe/domain/wardrobe_models.dart';

/// Kombin parçasının kaydedildiği andaki anlık görüntüsü. Kıyafet daha sonra
/// silinse bile kombin geçmişi bununla gösterilir.
class OutfitSnapshot {
  const OutfitSnapshot({
    this.name = '',
    this.categoryId,
    this.slot = OutfitSlot.accessory,
    this.colors = const [],
    this.thumbPath,
  });

  final String name;
  final String? categoryId;
  final OutfitSlot slot;
  final List<String> colors;
  final String? thumbPath;

  factory OutfitSnapshot.fromGarment(GarmentModel g, OutfitSlot slot) =>
      OutfitSnapshot(
        name: g.name,
        categoryId: g.effectiveCategoryId,
        slot: slot,
        colors: g.colors,
        thumbPath: g.photo?.thumbPath,
      );

  factory OutfitSnapshot.fromJson(Map<String, dynamic> j) => OutfitSnapshot(
        name: (j['name'] as String?) ?? '',
        categoryId: j['categoryId'] as String?,
        slot: OutfitSlot.parse((j['slot'] as String?) ?? 'accessory'),
        colors: ((j['colors'] as List?) ?? const []).map((e) => '$e').toList(),
        thumbPath: j['thumbPath'] as String?,
      );

  static OutfitSnapshot decode(String json) =>
      OutfitSnapshot.fromJson(decodeMap(json));

  Map<String, dynamic> toJson() => {
        'name': name,
        'categoryId': categoryId,
        'slot': slot.name,
        'colors': colors,
        'thumbPath': thumbPath,
      };
}

/// Kombin parçası görünümü: canlı kıyafet varsa o, yoksa anlık görüntü.
class OutfitItemView {
  const OutfitItemView({
    required this.id,
    required this.slot,
    required this.position,
    required this.snapshot,
    this.garmentId,
    this.live,
  });

  final String id;
  final String? garmentId;
  final OutfitSlot slot;
  final int position;
  final OutfitSnapshot snapshot;
  final GarmentModel? live;

  /// Kıyafet dolaptan silinmiş mi?
  bool get removed => live == null;
  String get name => live?.name ?? snapshot.name;
  String? get categoryId => live?.effectiveCategoryId ?? snapshot.categoryId;
  List<String> get colors => live?.colors ?? snapshot.colors;
  String? get thumbPath => live?.photo?.thumbPath ?? snapshot.thumbPath;
}

class OutfitView {
  const OutfitView({
    required this.id,
    required this.name,
    required this.items,
    this.favorite = false,
    this.note,
    this.source = 'manual',
    this.createdAt,
  });

  final String id;
  final String name;
  final bool favorite;
  final String? note;
  final String source;
  final List<OutfitItemView> items;
  final DateTime? createdAt;

  Set<String> get garmentIds =>
      {for (final i in items) if (i.garmentId != null) i.garmentId!};

  /// Önizleme için sıralı parçalar (gövde → dış giyim → ayakkabı → aksesuar).
  List<OutfitItemView> get ordered {
    final l = [...items];
    l.sort((a, b) {
      final s = slotOrder(a.slot).compareTo(slotOrder(b.slot));
      return s != 0 ? s : a.position.compareTo(b.position);
    });
    return l;
  }
}

int slotOrder(OutfitSlot s) => switch (s) {
      OutfitSlot.onePiece => 0,
      OutfitSlot.top => 1,
      OutfitSlot.bottom => 2,
      OutfitSlot.outer => 3,
      OutfitSlot.shoes => 4,
      OutfitSlot.accessory => 5,
    };

/// Editördeki bir parça seçimi.
class DraftPiece {
  const DraftPiece(this.slot, this.garmentId);
  final OutfitSlot slot;
  final String garmentId;
}

class OutfitDraft {
  const OutfitDraft({
    this.name = '',
    this.note,
    this.favorite = false,
    this.source = 'manual',
    this.pieces = const [],
    this.occasion,
    this.mood,
    this.parentOutfitId,
  });

  final String name;
  final String? note;
  final bool favorite;
  final String source;
  final List<DraftPiece> pieces;

  /// V2: öneri bağlamı (etkinlik/özel gün kimliği, ruh hali) ve kaynak kombin.
  final String? occasion;
  final String? mood;
  final String? parentOutfitId;
}

/// Kombin geçerliliği: üst+alt ya da tek parça zorunludur.
/// Hata anahtarlarını döndürür (boş liste = geçerli).
List<String> validateDraft(List<DraftPiece> pieces) {
  final slots = pieces.map((p) => p.slot).toSet();
  final errors = <String>[];
  final hasOnePiece = slots.contains(OutfitSlot.onePiece);
  final hasTop = slots.contains(OutfitSlot.top);
  final hasBottom = slots.contains(OutfitSlot.bottom);
  if (!hasOnePiece && !(hasTop && hasBottom)) {
    if (hasTop && !hasBottom) {
      errors.add('outfit.validation.need_bottom');
    } else if (hasBottom && !hasTop) {
      errors.add('outfit.validation.need_top');
    } else {
      errors.add('outfit.validation.need_base');
    }
  }
  final ids = pieces.map((p) => p.garmentId).toList();
  if (ids.toSet().length != ids.length) {
    errors.add('outfit.validation.duplicate');
  }
  return errors;
}
