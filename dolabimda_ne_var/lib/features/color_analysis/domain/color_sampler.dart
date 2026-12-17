import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../wardrobe/domain/color_rules.dart';

/// Fotoğraftaki seçili bölgenin ortalama rengi — tamamen cihaz içinde.
///
/// Sonuç; ışık, kamera ve beyaz dengesine bağlıdır. Bu nedenle yalnızca
/// palete eklenebilecek bir ÖNERİDİR; kişinin fiziksel/etnik özellikleri
/// hakkında hiçbir çıkarım yapılmaz.
class ColorSample {
  const ColorSample({
    required this.hex,
    required this.nearest,
    required this.spread,
    required this.lightness,
  });
  final String hex;

  /// En yakın adlandırılmış renk anahtarı.
  final String nearest;

  /// Bölgedeki renk dağılımı (0..1). Yüksekse örnek tutarsızdır.
  final double spread;

  /// 0..1 parlaklık; çok karanlık/çok parlak fotoğraf belirsizliği artırır.
  final double lightness;

  /// Belirsizlik: yüksek dağılım veya aşırı karanlık/parlak bölge.
  bool get uncertain => spread > 0.12 || lightness < 0.12 || lightness > 0.92;
}

/// Görüntüyü küçültüp çözer (EXIF yönü uygulanır). Çözülemezse null.
img.Image? decodeForSampling(Uint8List bytes, {int maxSide = 512}) {
  final raw = img.decodeImage(bytes);
  if (raw == null) return null;
  final o = img.bakeOrientation(raw);
  final w = o.width, h = o.height;
  if (math.max(w, h) <= maxSide) return o;
  return w >= h
      ? img.copyResize(o, width: maxSide)
      : img.copyResize(o, height: maxSide);
}

/// [x],[y] 0..1 göreli merkez; [radius] kısa kenara göre 0..0.5.
ColorSample sampleRegion(img.Image image, double x, double y,
    {double radius = 0.06}) {
  final short = math.min(image.width, image.height);
  final r = math.max(1, (short * radius.clamp(0.01, 0.5)).round());
  final cx = (x.clamp(0.0, 1.0) * (image.width - 1)).round();
  final cy = (y.clamp(0.0, 1.0) * (image.height - 1)).round();
  var n = 0;
  double sr = 0, sg = 0, sb = 0, qr = 0, qg = 0, qb = 0;
  for (var yy = math.max(0, cy - r); yy <= math.min(image.height - 1, cy + r); yy++) {
    for (var xx = math.max(0, cx - r); xx <= math.min(image.width - 1, cx + r); xx++) {
      if ((xx - cx) * (xx - cx) + (yy - cy) * (yy - cy) > r * r) continue;
      final p = image.getPixel(xx, yy);
      final pr = p.r / 255, pg = p.g / 255, pb = p.b / 255;
      sr += pr;
      sg += pg;
      sb += pb;
      qr += pr * pr;
      qg += pg * pg;
      qb += pb * pb;
      n++;
    }
  }
  if (n == 0) n = 1;
  final mr = sr / n, mg = sg / n, mb = sb / n;
  double sd(double q, double m) => math.sqrt(math.max(0, q / n - m * m));
  final spread = (sd(qr, mr) + sd(qg, mg) + sd(qb, mb)) / 3;
  final hex = rgbToHex(
      (mr * 255).round(), (mg * 255).round(), (mb * 255).round());
  return ColorSample(
    hex: hex,
    nearest: nearestNamedColor(hex),
    spread: spread,
    lightness: hexToHsl(hex).l,
  );
}
