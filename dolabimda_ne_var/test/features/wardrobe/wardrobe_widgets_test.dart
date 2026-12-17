import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/image_services.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'wardrobe_test_utils.dart';

DateTime _now() => DateTime(2026, 6, 1, 10);

Future<String> _seedGarment(
  AppDatabase db, {
  String name = 'Mavi gömlek',
  GarmentStatus status = GarmentStatus.clean,
  bool fav = false,
  String cat = 'cat.tops',
}) async {
  final r = WardrobeRepository(db, 'guest-test', _now);
  await r.ensureSeed();
  return r.create(
    GarmentModel(
      id: '',
      wardrobeId: '',
      categoryId: cat,
      name: name,
      status: status,
      favorite: fav,
      noPhoto: true,
    ),
  );
}

void main() {
  testWidgets('boş dolap gerçek başlangıç rehberi gösterir', (t) async {
    await pumpWardrobeApp(t, location: '/wardrobe');
    expect(find.byKey(const Key('wardrobe_starter_guide')), findsOneWidget);
    expect(find.text('Dolabını oluşturmaya başla'), findsOneWidget);
    expect(find.byKey(const Key('wardrobe_grid')), findsNothing);
    expect(find.byKey(const Key('add_fab')), findsOneWidget);
  });

  testWidgets('kayıtlı kıyafet ızgarada görünür ve detaya gider', (t) async {
    late String id;
    await pumpWardrobeApp(
      t,
      seed: (env) async => id = await _seedGarment(env.db),
      location: '/wardrobe',
    );
    expect(find.byKey(const Key('wardrobe_grid')), findsOneWidget);
    expect(find.text('Mavi gömlek'), findsOneWidget);
    await t.tap(find.byKey(Key('garment_tile_$id')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('garment_detail')), findsOneWidget);
  });

  testWidgets('ekleme formu kategori olmadan kaydetmez', (t) async {
    final env = await pumpWardrobeApp(t, location: '/wardrobe/add');
    expect(find.byKey(const Key('source_panel')), findsOneWidget);
    // Fotoğraf/görselsiz seçimi yapmadan kaydet → uyarı.
    await t.ensureVisible(find.byKey(const Key('garment_save')));
    await t.tap(find.byKey(const Key('garment_save')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('photo_error')), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('source_no_photo')));
    await t.tap(find.byKey(const Key('source_no_photo')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('garment_save')));
    await t.tap(find.byKey(const Key('garment_save')));
    await t.pumpAndSettle();
    expect(find.text('Kategori seçmelisin.'), findsOneWidget);
    final saved = await t.runAsync(
      () => WardrobeRepository(env.db, 'guest-test', _now).all(),
    );
    expect(saved, isEmpty);
  });

  testWidgets('galeriden fotoğraf → önizleme, öneri, kaydet', (t) async {
    final src = writeTemp(syntheticJpeg());
    final env = await pumpWardrobeApp(
      t,
      source: FakeImageSource(single: src),
      analysis: FakeAnalysis(const [
        CategorySuggestion('cat.dresses', 0.9, 'Dress'),
      ]),
      location: '/wardrobe/add',
    );
    await t.tap(find.byKey(const Key('source_gallery')));
    await _pumpUntil(t, find.byKey(const Key('suggest_cat.dresses')));
    expect(find.byKey(const Key('garment_preview')), findsOneWidget);
    // Güçlü öneri önceden seçildi, fotoğraftan kırmızı önerildi.
    expect(find.byKey(const Key('suggest_cat.dresses')), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('garment_save')));
    await t.tap(find.byKey(const Key('garment_save')));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    final saved = await t.runAsync(
      () => WardrobeRepository(env.db, 'guest-test', _now).all(),
    );
    expect(saved, hasLength(1));
    expect(saved!.single.categoryId, 'cat.dresses');
    expect(saved.single.photo, isNotNull);
    expect(saved.single.colors, isNotEmpty);
  });

  testWidgets('filtre ekranı favorileri uygular', (t) async {
    await pumpWardrobeApp(
      t,
      seed: (env) async {
        await _seedGarment(env.db, name: 'Favori ceket', fav: true);
        await _seedGarment(env.db, name: 'Sıradan tişört');
      },
      location: '/wardrobe',
    );
    expect(find.text('Sıradan tişört'), findsOneWidget);
    await t.tap(find.byKey(const Key('wardrobe_filter_button')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('filter_favorites')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('filter_apply')));
    await t.tap(find.byKey(const Key('filter_apply')));
    await t.pumpAndSettle();
    expect(find.text('Favori ceket'), findsOneWidget);
    expect(find.text('Sıradan tişört'), findsNothing);
  });

  testWidgets('bakım ekranı toplu işlem durum makinesine uyar', (t) async {
    final env = await pumpWardrobeApp(
      t,
      seed: (env) async {
        await _seedGarment(env.db, name: 'K1', status: GarmentStatus.dirty);
        await _seedGarment(env.db, name: 'K2', status: GarmentStatus.dirty);
      },
      location: '/wardrobe/care/basic',
    );
    await t.tap(find.byKey(const Key('bulk_dirty_to_laundry')));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    final all = await t.runAsync(
      () => WardrobeRepository(env.db, 'guest-test', _now).all(),
    );
    expect(all!.every((g) => g.status == GarmentStatus.laundry), isTrue);
    expect(find.byKey(const Key('bulk_laundry_to_clean')), findsOneWidget);
  });

  testWidgets('V2 dolap kartları gerçek ekranlarını açar', (
    t,
  ) async {
    await pumpWardrobeApp(t, location: '/wardrobe');
    final card = find.byKey(const Key('wardrobe_tool_wardrobe_capsule'));
    final scrollable = find
        .descendant(
          of: find.byKey(const Key('wardrobe_scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    await t.scrollUntilVisible(card, 200, scrollable: scrollable);
    await t.drag(scrollable, const Offset(0, -400));
    await t.pumpAndSettle();
    await t.tap(card);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('coming_soon_screen')), findsNothing);
    expect(find.byKey(const Key('capsule_list')), findsOneWidget);
  });

  testWidgets('dar ekran ve büyük yazıda taşma yok', (t) async {
    await pumpWardrobeApp(
      t,
      seed: (env) async => _seedGarment(
        env.db,
        name: 'Çok uzun adlı bir kıyafet örneği',
        status: GarmentStatus.repair,
      ),
      location: '/wardrobe',
      size: const Size(320, 640),
      textScale: 2.0,
    );
    expect(t.takeException(), isNull);
    expect(find.byKey(const Key('wardrobe_grid')), findsOneWidget);
  });
}

/// Gerçek dosya G/Ç'si sahte zamanda ilerlemez; koşul sağlanana dek gerçek
/// zamanla bekleyip pompalar.
Future<void> _pumpUntil(WidgetTester t, Finder f, {int tries = 50}) async {
  for (var i = 0; i < tries; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump();
    if (f.evaluate().isNotEmpty) return;
  }
}
