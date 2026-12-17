import 'dart:typed_data';

import 'package:dolabimda_ne_var/features/ai_billing/data/tryon_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('büyük foto 1536 px uzun kenara iner, EXIF (GPS dahil) silinir, JPEG kalır', () {
    final src = img.Image(width: 4000, height: 3000);
    img.fill(src, color: img.ColorRgb8(120, 90, 60));
    src.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(41, 1);
    src.exif.imageIfd['Make'] = img.IfdValueAscii('TestCam');
    final jpeg = Uint8List.fromList(img.encodeJpg(src));
    expect(img.decodeJpgExif(jpeg)?.isEmpty ?? true, isFalse);

    final out = prepareTryOnInput(jpeg);
    expect(out.sublist(0, 3), [0xFF, 0xD8, 0xFF]);
    expect(out.length, lessThanOrEqualTo(TryOnInputSpec.maxBytes));
    final dec = img.decodeJpg(out)!;
    expect(dec.width, TryOnInputSpec.maxDimension);
    expect(dec.height, 1152);
    final exif = img.decodeJpgExif(out);
    expect(exif == null || exif.gpsIfd.isEmpty, isTrue);
    expect(exif == null || exif.imageIfd['Make'] == null, isTrue);
  });

  test('dikey foto: uzun kenar yükseklik; küçük foto büyütülmez', () {
    final tall = Uint8List.fromList(img.encodePng(img.Image(width: 1000, height: 3000)));
    final d1 = img.decodeJpg(prepareTryOnInput(tall))!;
    expect(d1.height, TryOnInputSpec.maxDimension);
    expect(d1.width, 512);
    final small = Uint8List.fromList(img.encodeJpg(img.Image(width: 640, height: 480)));
    final d2 = img.decodeJpg(prepareTryOnInput(small))!;
    expect([d2.width, d2.height], [640, 480]);
  });

  test('çözülemeyen dosya açık hata kodu verir', () {
    expect(() => prepareTryOnInput(Uint8List.fromList([1, 2, 3])),
        throwsA(isA<TryOnInputException>().having((e) => e.code, 'code', 'decode_failed')));
  });
}
