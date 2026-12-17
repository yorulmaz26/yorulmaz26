import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Sanal deneme girdi fotoğrafı sınırları (sunucu: yalnız JPEG, ≤ 4 MB).
abstract final class TryOnInputSpec {
  /// Uzun kenar üst sınırı: sağlayıcı maliyeti çözünürlükle artar.
  static const int maxDimension = 1536;
  static const int jpegQuality = 85;
  static const int maxBytes = 4 * 1024 * 1024;
}

class TryOnInputException implements Exception {
  const TryOnInputException(this.code);
  final String code;
  @override
  String toString() => 'TryOnInputException($code)';
}

/// Yönü düzeltir, uzun kenarı [TryOnInputSpec.maxDimension]'a indirir,
/// konum dahil TÜM EXIF verisini siler ve JPEG olarak kodlar.
/// `compute` ile isolate içinde çalıştırılabilir (saf fonksiyon).
Uint8List prepareTryOnInput(Uint8List bytes) {
  var image = img.decodeImage(bytes);
  if (image == null) throw const TryOnInputException('decode_failed');
  image = img.bakeOrientation(image);
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > TryOnInputSpec.maxDimension) {
    image = image.width >= image.height
        ? img.copyResize(image,
            width: TryOnInputSpec.maxDimension, interpolation: img.Interpolation.average)
        : img.copyResize(image,
            height: TryOnInputSpec.maxDimension, interpolation: img.Interpolation.average);
  }
  image.exif = img.ExifData();
  if (image.hasAlpha) {
    final flat = img.Image(width: image.width, height: image.height);
    img.fill(flat, color: img.ColorRgb8(255, 255, 255));
    image = img.compositeImage(flat, image);
  }
  var q = TryOnInputSpec.jpegQuality;
  var out = Uint8List.fromList(img.encodeJpg(image, quality: q));
  while (out.length > TryOnInputSpec.maxBytes && q > 50) {
    q -= 10;
    out = Uint8List.fromList(img.encodeJpg(image, quality: q));
  }
  if (out.length > TryOnInputSpec.maxBytes) throw const TryOnInputException('input_too_large');
  return out;
}
