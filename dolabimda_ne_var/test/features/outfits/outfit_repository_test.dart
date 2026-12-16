import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'db_helper.dart';

DateTime now() => DateTime(2026, 5, 1, 12);

void main() {
  late AppDatabase db;
  late WardrobeRepository w;
  late OutfitRepository o;

  setUp(() async {
    db = memoryDb();
    w = WardrobeRepository(db, 'me', now);
    o = OutfitRepository(db, 'me', now);
    await w.ensureSeed();
  });
  tearDown(() => db.close());

  Future<String> add(String cat, String name, {List<String> colors = const []}) =>
      w.create(GarmentModel(
          id: '', wardrobeId: '', categoryId: cat, name: name, colors: colors, noPhoto: true));

  test('doğrulama: üst+alt veya tek parça gerekir', () {
    expect(validateDraft([const DraftPiece(OutfitSlot.top, 'a')]),
        ['outfit.validation.need_bottom']);
    expect(validateDraft([const DraftPiece(OutfitSlot.shoes, 'a')]),
        ['outfit.validation.need_base']);
    expect(validateDraft([const DraftPiece(OutfitSlot.onePiece, 'a')]), isEmpty);
    expect(
        validateDraft([
          const DraftPiece(OutfitSlot.top, 'a'),
          const DraftPiece(OutfitSlot.bottom, 'a'),
        ]),
        ['outfit.validation.duplicate']);
  });

  test('kıyafet silinse de kombin anlık görüntüyle bozulmaz', () async {
    final t = await add('cat.tops', 'Mavi gömlek', colors: ['#2F6DB5']);
    final b = await add('cat.bottoms', 'Siyah pantolon');
    final id = await o.create(OutfitDraft(name: 'Ofis', pieces: [
      DraftPiece(OutfitSlot.top, t),
      DraftPiece(OutfitSlot.bottom, b),
    ]));
    await w.delete(t);
    final v = (await o.byId(id))!;
    final top = v.items.firstWhere((i) => i.slot == OutfitSlot.top);
    expect(top.removed, isTrue);
    expect(top.name, 'Mavi gömlek');
    expect(top.colors, ['#2F6DB5']);
    expect(v.items.firstWhere((i) => i.slot == OutfitSlot.bottom).removed, isFalse);
  });

  test('düzenle, kopyala, favori, sil', () async {
    final t = await add('cat.tops', 'T');
    final b = await add('cat.bottoms', 'B');
    final s = await add('cat.shoes', 'S');
    final id = await o.create(OutfitDraft(name: 'A', pieces: [
      DraftPiece(OutfitSlot.top, t),
      DraftPiece(OutfitSlot.bottom, b),
    ]));
    await o.update(id, OutfitDraft(name: 'A2', pieces: [
      DraftPiece(OutfitSlot.top, t),
      DraftPiece(OutfitSlot.bottom, b),
      DraftPiece(OutfitSlot.shoes, s),
    ]));
    var v = (await o.byId(id))!;
    expect(v.name, 'A2');
    expect(v.items.length, 3);
    final copy = await o.copy(id);
    expect((await o.byId(copy))!.source, 'copy');
    expect((await o.byId(copy))!.garmentIds, {t, b, s});
    await o.setFavorite(id, true);
    expect((await o.byId(id))!.favorite, isTrue);
    await o.delete(id);
    expect(await o.byId(id), isNull);
    expect((await o.all()).length, 1);
    expect(() => o.create(const OutfitDraft(pieces: [])), throwsArgumentError);
  });

  test('sahip izolasyonu', () async {
    final t = await add('cat.tops', 'T');
    final b = await add('cat.bottoms', 'B');
    await o.create(OutfitDraft(pieces: [
      DraftPiece(OutfitSlot.top, t),
      DraftPiece(OutfitSlot.bottom, b),
    ]));
    expect(await OutfitRepository(db, 'other', now).all(), isEmpty);
    // Başka sahip, bu sahibin kıyafetiyle kombin oluşturamaz.
    expect(
        () => OutfitRepository(db, 'other', now).create(OutfitDraft(pieces: [
              DraftPiece(OutfitSlot.top, t),
              DraftPiece(OutfitSlot.bottom, b),
            ])),
        throwsStateError);
  });
}
