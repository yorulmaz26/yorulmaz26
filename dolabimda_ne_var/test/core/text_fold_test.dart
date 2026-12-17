import 'package:dolabimda_ne_var/core/util/text_fold.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

GarmentModel g(String id, String name, {String? brand}) => GarmentModel(
    id: id, wardrobeId: 'w', categoryId: 'cat.tops', name: name,
    brand: brand, noPhoto: true);

List<String> search(List<GarmentModel> items, String q) =>
    WardrobeRepository.applyFilter(items, GarmentFilter(query: q))
        .map((e) => e.id)
        .toList();

void main() {
  test('Türkçe İ/I/ı ve aksanlar katlanır', () {
    expect(foldForSearch('İPEK GÖMLEK'), 'ipek gomlek');
    expect(foldForSearch('IŞIK'), 'isik');
    expect(foldForSearch('ılık'), 'ilik');
    expect(foldForSearch('Straße'), 'strasse');
    expect(foldForSearch('Écharpe à pois'), 'echarpe a pois');
    expect(foldForSearch('Camicia Señora'), 'camicia senora');
  });

  final items = [
    g('silk', 'İPEK GÖMLEK'),
    g('light', 'Işıklı ceket'),
    g('scarf', 'Écharpe', brand: 'Hermès'),
    g('de', 'Straßenschuhe'),
    g('es', 'Falda de señora'),
  ];

  test('arama dilden ve yazımdan bağımsız bulur', () {
    expect(search(items, 'ipek'), ['silk']);
    expect(search(items, 'gömlek'), ['silk']);
    expect(search(items, 'Gomlek'), ['silk']);
    expect(search(items, 'ışık'), ['light']);
    expect(search(items, 'ISIK'), ['light']);
    expect(search(items, 'echarpe'), ['scarf']);
    expect(search(items, 'hermes'), ['scarf']);
    expect(search(items, 'strasse'), ['de']);
    expect(search(items, 'Straß'), ['de']);
    expect(search(items, 'senora'), ['es']);
  });

  test('ada göre sıralama aksanlı harfi sona atmaz; kullanıcı metni korunur', () {
    final list = [g('z', 'Zarf'), g('c', 'Çanta'), g('a', 'Atkı'), g('e', 'Écharpe'), g('i', 'İç gömlek')];
    final sorted = WardrobeRepository.applyFilter(
            list, const GarmentFilter(sort: GarmentSort.name))
        .map((e) => e.name)
        .toList();
    expect(sorted, ['Atkı', 'Çanta', 'Écharpe', 'İç gömlek', 'Zarf']);
  });
}
