import 'dart:io';
import 'dart:typed_data';

import 'package:dolabimda_ne_var/features/wardrobe/data/photo_pipeline.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/color_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'wardrobe_test_utils.dart';

void main() {
  test('büyük foto küçültülür, EXIF temizlenir, küçük resim üretilir', () {
    final src = syntheticJpeg(width: 3000, height: 1500, withGpsExif: true);
    // Kaynakta EXIF gerçekten var.
    expect(img.decodeJpg(src)!.exif.isEmpty, isFalse);
    final out = processPhoto(ProcessRequest(src));
    expect(out.width, PhotoSpec.maxDimension);
    expect(out.height, 1024);
    final decoded = img.decodeJpg(out.jpeg)!;
    expect(decoded.exif.gpsIfd.isEmpty, isTrue);
    expect(decoded.exif.imageIfd.isEmpty, isTrue);
    final thumb = img.decodeJpg(out.thumb)!;
    expect(thumb.width, PhotoSpec.thumbDimension);
    expect(out.hash, hasLength(64));
    // Aynı girdi aynı özeti üretir (mükerrer tespiti).
    expect(processPhoto(ProcessRequest(src)).hash, out.hash);
  });

  test('baskın renk gerçek piksellerden, beyaz arka plan yok sayılır', () {
    final out = processPhoto(ProcessRequest(syntheticJpeg()));
    expect(out.dominantColors, isNotEmpty);
    expect(familyOf(out.dominantColors.first), ColorFamily.red);
    expect(
      out.dominantColors.any((h) => nearestNamedColor(h) == 'white'),
      isFalse,
    );
  });

  test('tamamen beyaz görselde renk uydurulmaz', () {
    final im = img.Image(width: 50, height: 50);
    img.fill(im, color: img.ColorRgb8(255, 255, 255));
    expect(extractDominantColors(im), isEmpty);
  });

  test('maske arka planı beyaza çevirir; uyumsuz maske reddedilir', () {
    final src = syntheticJpeg(width: 40, height: 40);
    final mask = List<double>.filled(40 * 40, 0);
    final out = processPhoto(ProcessRequest(src, mask: mask));
    final d = img.decodeJpg(out.jpeg)!;
    final px = d.getPixel(20, 20);
    expect(px.r, greaterThan(240));
    expect(
      () => processPhoto(ProcessRequest(src, mask: [1, 0])),
      throwsA(isA<PhotoProcessingException>()),
    );
  });

  test('bozuk dosya açık hata verir', () {
    expect(
      () => processPhoto(ProcessRequest(Uint8List.fromList([1, 2, 3]))),
      throwsA(isA<PhotoProcessingException>()),
    );
  });

  test('PhotoStore göreli yollarla yazar ve siler', () async {
    final dir = Directory.systemTemp.createTempSync('dnv_ps_');
    final store = PhotoStore(
      filesDir: dir.path,
      ownerId: 'uid/../x',
      processor: syncProcessor,
    );
    final staged = await store.stageFile(writeTemp(syntheticJpeg()));
    expect(staged.photo.filePath.startsWith('photos/'), isTrue);
    expect(staged.photo.filePath.contains('..'), isFalse);
    expect(File(store.absolute(staged.photo.filePath)).existsSync(), isTrue);
    expect(File(store.absolute(staged.photo.thumbPath)).existsSync(), isTrue);
    await store.deleteRelative(staged.relativePaths);
    expect(File(store.absolute(staged.photo.filePath)).existsSync(), isFalse);
  });
}
