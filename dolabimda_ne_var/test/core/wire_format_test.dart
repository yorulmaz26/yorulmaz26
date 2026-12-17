import 'package:dolabimda_ne_var/core/sync/sync_engine.dart';
import 'package:dolabimda_ne_var/core/sync/wire_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('snake ↔ camel dönüşümü gidiş-dönüş tutarlı', () {
    for (final s in ['owner_id', 'deleted_at', 'price_minor', 'care_symbols', 'id', 'archive_reason']) {
      expect(camelToSnake(snakeToCamel(s)), s);
    }
    expect(snakeToCamel('owner_id'), 'ownerId');
  });

  test('bulut belgesi kuralların zorunlu alanlarını taşır, cihaz yolu taşımaz', () {
    final w = toWire({'id': 'g1', 'owner_id': 'u', 'revision': 2, 'deleted_at': null,
      'updated_at': 'x', 'category_id': 'cat.tops'}, opId: 'op1');
    expect(w.keys, containsAll(['id', 'ownerId', 'revision', 'deletedAt', 'opId', 'categoryId']));
    expect(w.containsKey('updatedAt'), isFalse); // sunucu zamanı adaptörde
    expect(fromWire(w)['owner_id'], 'u');
    expect(fromWire(w).containsKey('op_id'), isFalse);
  });

  test('senkronlanan koleksiyonlar kurallardaki listeyle aynı', () {
    expect(syncedTables.values.toSet(), {
      'wardrobes', 'garments', 'outfits', 'outfitItems', 'plans', 'wearEvents',
      'careEvents', 'shopping', 'trips', 'packingItems', 'inspirations', 'journal',
      'bodySizes', 'challenges', 'disposals', 'capsules', 'capsuleItems', 'feedback', 'prefs',
    });
  });
}
