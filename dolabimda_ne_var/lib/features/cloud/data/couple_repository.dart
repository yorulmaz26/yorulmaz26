import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cloud/capabilities_loader.dart';
import '../../../core/cloud/cloud_backend.dart';
import '../../outfits/domain/suggestion_engine.dart';
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';

/// Paylaşılan parça snapshot'ı: yalnız kombin için gereken alanlar. Fotoğraf,
/// fiyat, marka, not ve konum PAYLAŞILMAZ.
Map<String, Object?> garmentShareSnapshot(GarmentModel g, OutfitSlot slot) => {
      'name': g.name,
      'slot': slot.name,
      'colors': g.colors.take(4).toList(),
      'seasons': [for (final s in g.seasons) s.name],
      'occasions': [for (final o in g.occasions) o.name],
      if (g.pattern != null) 'pattern': g.pattern!.name,
    };

/// Partnerin paylaştığı parça (salt okunur).
class SharedGarment {
  const SharedGarment({
    required this.docId,
    required this.ownerId,
    required this.refId,
    required this.snapshot,
  });
  final String docId;
  final String ownerId;
  final String refId;
  final Map<String, Object?> snapshot;

  OutfitSlot get slot =>
      OutfitSlot.values.asNameMap()[snapshot['slot']] ?? OutfitSlot.accessory;
  String get name => (snapshot['name'] as String?) ?? '';

  /// Motorun anlayacağı modele çevrilir; kategori kimliği yuvayı taşır.
  GarmentModel toModel() => GarmentModel(
        id: 'shared:$docId',
        wardrobeId: 'partner',
        categoryId: partnerCategory(slot),
        name: name,
        colors: [
          for (final c in (snapshot['colors'] as List?) ?? const [])
            if (c is String) c,
        ],
        seasons: {
          for (final s in (snapshot['seasons'] as List?) ?? const [])
            if (s is String && Season.parse(s) != null) Season.parse(s)!,
        },
        occasions: {
          for (final o in (snapshot['occasions'] as List?) ?? const [])
            if (o is String && Occasion.parse(o) != null) Occasion.parse(o)!,
        },
        pattern: GarmentPattern.parse(snapshot['pattern'] as String?),
      );
}

String partnerCategory(OutfitSlot s) => 'partner.slot.${s.name}';
Map<String, OutfitSlot> get partnerSlotMap =>
    {for (final s in OutfitSlot.values) partnerCategory(s): s};

/// İki kişilik uyumlu kombin çifti.
class CouplePair {
  const CouplePair(this.mine, this.partner, this.colorReasonKey);
  final SuggestionCandidate mine;
  final SuggestionCandidate partner;
  final String colorReasonKey;
}

List<String> _dominants(SuggestionCandidate c) => [
      for (final p in c.pieces)
        if (p.slot != OutfitSlot.accessory && p.garment.colors.isNotEmpty)
          p.garment.colors.first,
    ];

/// Her kişinin GEÇERLİ kombinlerinden, iki kombinin birlikte renk kuralını
/// geçtiği çiftleri seçer. Deterministik; her kombin en fazla bir kez
/// kullanılır; en fazla [max] çift. Yeterli çift yoksa daha az döner.
List<CouplePair> pairCoupleOutfits(
  List<SuggestionCandidate> mine,
  List<SuggestionCandidate> partner, {
  int max = 5,
}) {
  final out = <CouplePair>[];
  final usedPartner = <int>{};
  for (final m in mine) {
    for (var j = 0; j < partner.length; j++) {
      if (usedPartner.contains(j)) continue;
      final a = assessColors([..._dominants(m), ..._dominants(partner[j])]);
      if (!a.ok) continue;
      out.add(CouplePair(m, partner[j], a.reasonKey));
      usedPartner.add(j);
      break;
    }
    if (out.length >= max) break;
  }
  return out;
}

/// Çift paylaşımı: `families/{fid}/shared/{uid}_{garmentId}`. Kurallar yalnız
/// iki yetişkin de onay verdiyse okuma/yazmaya izin verir; onay geri
/// alınınca sunucu o kişinin paylaşımlarını siler.
class CoupleShareRepository {
  CoupleShareRepository(this.fs, this.uid);
  final FirebaseFirestore fs;
  final String uid;

  CollectionReference<Map<String, dynamic>> _col(String fid) =>
      fs.collection('families/$fid/shared');

  String docIdFor(String garmentId) => '${uid}_$garmentId';

  Stream<List<SharedGarment>> watch(String fid) => _col(fid).snapshots().map((s) => [
        for (final d in s.docs)
          SharedGarment(
            docId: d.id,
            ownerId: d.data()['ownerId'] as String? ?? '',
            refId: d.data()['refId'] as String? ?? '',
            snapshot: (d.data()['snapshot'] as Map?)?.cast<String, Object?>() ?? const {},
          ),
      ]);

  /// Kurallar güncellemeye izin vermez: yeniden paylaşım = sil + oluştur.
  Future<void> share(String fid, GarmentModel g, OutfitSlot slot) async {
    final ref = _col(fid).doc(docIdFor(g.id));
    final existing = await ref.get();
    if (existing.exists) await ref.delete();
    await ref.set({
      'ownerId': uid,
      'kind': 'garment',
      'refId': g.id,
      'snapshot': garmentShareSnapshot(g, slot),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unshare(String fid, String garmentId) =>
      _col(fid).doc(docIdFor(garmentId)).delete();
}

final coupleShareRepositoryProvider = Provider<CoupleShareRepository?>((ref) {
  final uid = ref.watch(cloudAccountUidProvider);
  final fs = ref.watch(cloudBackendProvider).firestore;
  return (uid == null || fs == null) ? null : CoupleShareRepository(fs, uid);
});
