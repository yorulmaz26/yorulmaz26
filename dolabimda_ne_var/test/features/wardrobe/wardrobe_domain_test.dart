import 'package:dolabimda_ne_var/core/design_system/app_tokens.dart';
import 'package:dolabimda_ne_var/core/util/ids_and_dates.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/image_services.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/color_rules.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

GarmentModel g(
  String id, {
  String cat = 'cat.tops',
  String? sub,
  String name = '',
  List<String> colors = const [],
  Set<Season> seasons = const {},
  GarmentStatus status = GarmentStatus.clean,
  bool fav = false,
  bool archived = false,
  int wear = 0,
  String? brand,
  DateTime? created,
}) => GarmentModel(
  id: id,
  wardrobeId: 'w',
  categoryId: cat,
  subcategoryId: sub,
  name: name,
  colors: colors,
  seasons: seasons,
  status: status,
  favorite: fav,
  archived: archived,
  wearCount: wear,
  brand: brand,
  createdAt: created ?? DateTime(2026, 1, 1),
);

void main() {
  group('applyFilter', () {
    final items = [
      g(
        '1',
        name: 'Kırmızı gömlek',
        colors: ['#C0392B'],
        sub: 'cat.tops.shirt',
        fav: true,
        wear: 5,
        created: DateTime(2026, 1, 3),
      ),
      g(
        '2',
        cat: 'cat.bottoms',
        name: 'Kot',
        colors: ['#2F6DB5'],
        seasons: {Season.winter},
        wear: 1,
        created: DateTime(2026, 1, 2),
      ),
      g(
        '3',
        cat: 'cat.shoes',
        name: 'Bot',
        colors: ['#1B1B1B'],
        status: GarmentStatus.dirty,
        brand: 'Acme',
        created: DateTime(2026, 1, 1),
      ),
      g('4', name: 'Eski', archived: true),
    ];
    List<String> ids(GarmentFilter f) =>
        WardrobeRepository.applyFilter(items, f).map((e) => e.id).toList();

    test('arşivdekiler varsayılan olarak gizli', () {
      expect(ids(const GarmentFilter()), isNot(contains('4')));
      expect(ids(const GarmentFilter(includeArchived: true)), contains('4'));
    });
    test('alt kategori ile de ana kategori ile de eşleşir', () {
      expect(ids(const GarmentFilter(categoryId: 'cat.tops.shirt')), ['1']);
      expect(ids(const GarmentFilter(categoryId: 'cat.tops')), ['1']);
    });
    test('renk ailesi, durum, favori, mevsim', () {
      expect(ids(const GarmentFilter(colors: {'red'})), ['1']);
      expect(ids(const GarmentFilter(colors: {'neutral'})), ['3']);
      expect(ids(const GarmentFilter(statuses: {GarmentStatus.dirty})), ['3']);
      expect(ids(const GarmentFilter(favoritesOnly: true)), ['1']);
      // Mevsimsiz parçalar her mevsime uygun sayılır.
      expect(ids(const GarmentFilter(seasons: {Season.summer})), ['1', '3']);
    });
    test('arama ad, marka ve kategori adında', () {
      expect(ids(const GarmentFilter(query: 'acme')), ['3']);
      expect(
        WardrobeRepository.applyFilter(
          items,
          const GarmentFilter(query: 'ayakkabı'),
          categoryNames: {'cat.shoes': 'Ayakkabılar'},
        ).map((e) => e.id),
        ['3'],
      );
    });
    test('sıralama', () {
      expect(ids(const GarmentFilter(sort: GarmentSort.mostWorn)).first, '1');
      expect(ids(const GarmentFilter(sort: GarmentSort.oldest)).first, '3');
      expect(ids(const GarmentFilter(sort: GarmentSort.name)).first, '3');
    });
  });

  test('durum makinesi', () {
    expect(GarmentStatus.clean.canMoveTo(GarmentStatus.dirty), isTrue);
    expect(GarmentStatus.clean.canMoveTo(GarmentStatus.laundry), isFalse);
    expect(GarmentStatus.dirty.canMoveTo(GarmentStatus.laundry), isTrue);
    expect(GarmentStatus.laundry.canMoveTo(GarmentStatus.clean), isTrue);
    expect(GarmentStatus.laundry.canMoveTo(GarmentStatus.repair), isFalse);
    expect(GarmentStatus.repair.canMoveTo(GarmentStatus.clean), isTrue);
    expect(GarmentStatus.parse('nonsense'), GarmentStatus.clean);
  });

  test('form fiyat girdisi minor units', () {
    expect(Money.parseMinor('249,90', 'TRY'), 24990);
    expect(Money.parseMinor('1.299,90', 'TRY'), 129990);
    expect(Money.parseMinor('1299.9', 'USD'), 129990);
    expect(Money.parseMinor('12a', 'TRY'), isNull);
    expect(Money(24990, 'TRY').toInputString(), '249.90');
    expect(Money.parseMinor(Money(24990, 'TRY').toInputString(), 'TRY'), 24990);
  });

  test('renk aileleri', () {
    expect(familyOf('#1B1B1B'), ColorFamily.neutral);
    expect(familyOf('#1F2A44'), ColorFamily.neutral); // lacivert
    expect(familyOf('#C0392B'), ColorFamily.red);
    expect(familyOf('#2F6DB5'), ColorFamily.blue);
    expect(nearestNamedColor('#C8202A'), 'red');
  });

  test('kategori sıralaması profile göre ama hepsi mevcut', () {
    final cats = [
      for (var i = 0; i < builtinCategories.length; i++)
        CategoryInfo(
          id: builtinCategories[i].id,
          slot: builtinCategories[i].slot,
          parentId: builtinCategories[i].parent,
          builtinKey: builtinCategories[i].id,
          emphasis: builtinCategories[i].emphasis,
          sortOrder: i,
        ),
    ];
    final f = orderCategoriesFor(cats, LookProfile.feminine);
    final m = orderCategoriesFor(cats, LookProfile.masculine);
    expect(f.length, cats.length);
    expect(m.length, cats.length);
    expect(
      f.indexWhere((c) => c.id == 'cat.dresses'),
      lessThan(f.indexWhere((c) => c.id == 'cat.ties')),
    );
    expect(
      m.indexWhere((c) => c.id == 'cat.ties'),
      lessThan(m.indexWhere((c) => c.id == 'cat.dresses')),
    );
  });

  test('ML Kit etiket eşlemesi ve güven eşiği', () {
    final s = mapLabelsToCategories([
      ('Jeans', 0.92),
      ('Denim', 0.6),
      ('Shoe', 0.55),
      ('Sky', 0.99),
    ]);
    expect(s.first.categoryId, 'cat.bottoms.jeans');
    expect(s.first.confidence, 0.92);
    expect(s.first.strong, isTrue);
    final shoe = s.firstWhere((e) => e.categoryId == 'cat.shoes');
    expect(shoe.strong, isFalse); // düşük güven: önceden seçilmez
    expect(s.any((e) => e.label == 'Sky'), isFalse);
    expect(mapLabelsToCategories([('Sky', 0.9)]), isEmpty);
  });
}
