import 'dart:math' as math;

/// Seçilebilir adlandırılmış renkler (renk seçici ve filtre için).
/// Anahtar → hex. Etiketler i18n'de `color.<anahtar>`.
const namedColors = <String, String>{
  // Nötrler
  'black': '#1B1B1B',
  'charcoal': '#3A3D42',
  'grey': '#8E8E8E',
  'lightgrey': '#D3D3D0',
  'white': '#F5F5F2',
  'cream': '#F3E9D2',
  'beige': '#D8C3A5',
  'taupe': '#8B7D6B',
  'camel': '#B98A54',
  'brown': '#6B4A2F',
  'navy': '#1F2A44',
  // Kırmızı / pembe
  'burgundy': '#7B1E2B',
  'red': '#C0392B',
  'coral': '#F27C6B',
  'salmon': '#F4A08A',
  'powderpink': '#EBC7C4',
  'pink': '#E8A0B4',
  'fuchsia': '#C2185B',
  // Turuncu / sarı
  'terracotta': '#B5573A',
  'copper': '#B87333',
  'orange': '#E67E22',
  'mustard': '#D4A017',
  'yellow': '#F1C40F',
  // Yeşil
  'khaki': '#8A8A55',
  'olive': '#5F6B2F',
  'green': '#2E8B57',
  'emerald': '#1E7F5C',
  'mint': '#A8DCC4',
  // Mavi
  'turquoise': '#30B5B0',
  'teal': '#1D5C6B',
  'lightblue': '#9CC7E8',
  'denim': '#4A6A8F',
  'blue': '#2F6DB5',
  'cobalt': '#2850A8',
  'indigo': '#34306E',
  // Mor
  'purple': '#7D4E9F',
  'lilac': '#C3A6D6',
  'lavender': '#B5B3E0',
  // Metalik
  'gold': '#C9A645',
  'silver': '#BFC3C7',
};

/// Renk ailesi: filtreleme ve uyum kuralları için kaba sınıflandırma.
enum ColorFamily {
  neutral,
  red,
  orange,
  yellow,
  green,
  blue,
  purple,
  pink,
  brown;

  String get labelKey => 'colorfamily.$name';
}

class Hsl {
  const Hsl(this.h, this.s, this.l);
  final double h; // 0..360
  final double s; // 0..1
  final double l; // 0..1
}

int? _parseHex(String hex) {
  var h = hex.trim().replaceFirst('#', '');
  if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
  if (h.length != 6) return null;
  return int.tryParse(h, radix: 16);
}

bool isValidHex(String hex) => _parseHex(hex) != null;

Hsl hexToHsl(String hex) {
  final v = _parseHex(hex) ?? 0;
  final r = ((v >> 16) & 0xFF) / 255;
  final g = ((v >> 8) & 0xFF) / 255;
  final b = (v & 0xFF) / 255;
  final mx = math.max(r, math.max(g, b));
  final mn = math.min(r, math.min(g, b));
  final l = (mx + mn) / 2;
  if (mx == mn) return Hsl(0, 0, l);
  final d = mx - mn;
  final s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
  double h;
  if (mx == r) {
    h = ((g - b) / d + (g < b ? 6 : 0));
  } else if (mx == g) {
    h = (b - r) / d + 2;
  } else {
    h = (r - g) / d + 4;
  }
  return Hsl(h * 60, s, l);
}

String rgbToHex(int r, int g, int b) =>
    '#${r.toRadixString(16).padLeft(2, '0')}'
            '${g.toRadixString(16).padLeft(2, '0')}'
            '${b.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();

/// Rengi aileye atar. Düşük doygunluk veya çok açık/koyu → nötr.
/// Lacivert ve bej gibi klasik nötrler de nötr kabul edilir.
ColorFamily familyOf(String hex) {
  final c = hexToHsl(hex);
  if (c.s < 0.18 || c.l < 0.12 || c.l > 0.93) return ColorFamily.neutral;
  // Lacivert: koyu, mavi tonlu
  if (c.h >= 200 && c.h <= 250 && c.l < 0.3) return ColorFamily.neutral;
  // Bej / kum: açık, düşük-orta doygun sıcak ton
  if (c.h >= 25 && c.h <= 50 && c.l > 0.7 && c.s < 0.5) {
    return ColorFamily.neutral;
  }
  // Kahverengi/kamel: koyu-orta sıcak ton
  if (c.h >= 15 && c.h <= 45 && c.l < 0.55) return ColorFamily.brown;
  final h = c.h;
  if (h < 15 || h >= 345) {
    return c.l > 0.7 ? ColorFamily.pink : ColorFamily.red;
  }
  if (h < 40) return ColorFamily.orange;
  if (h < 65) return ColorFamily.yellow;
  if (h < 170) return ColorFamily.green;
  if (h < 255) return ColorFamily.blue;
  if (h < 290) return ColorFamily.purple;
  return ColorFamily.pink;
}

bool isNeutral(String hex) => familyOf(hex) == ColorFamily.neutral;

/// İki renk arasındaki ton farkı (0..180).
double hueDistance(String a, String b) {
  final d = (hexToHsl(a).h - hexToHsl(b).h).abs() % 360;
  return d > 180 ? 360 - d : d;
}

enum HarmonyKind { neutralBase, monochrome, analogous, complementary, clash }

/// İki rengin uyumu – açıklanabilir kural.
HarmonyKind harmonyOf(String a, String b) {
  if (isNeutral(a) || isNeutral(b)) return HarmonyKind.neutralBase;
  final fa = familyOf(a), fb = familyOf(b);
  final d = hueDistance(a, b);
  if (fa == fb || d <= 20) return HarmonyKind.monochrome;
  if (d <= 60) return HarmonyKind.analogous;
  if (d >= 150) return HarmonyKind.complementary;
  return HarmonyKind.clash;
}

/// Bir kombinin baskın renkleri için uyum değerlendirmesi.
class ColorAssessment {
  const ColorAssessment({required this.ok, required this.reasonKey});
  final bool ok;
  final String reasonKey; // i18n
}

/// Kurallar (docs/suggestion-rules.md):
/// 1) Nötr olmayan (doygun) renk sayısı en fazla 2 olabilir.
/// 2) İki doygun renk varsa tek renk ailesi, analog veya tamamlayıcı olmalı.
/// 3) Tamamen nötr kombinler her zaman uyumludur.
ColorAssessment assessColors(List<String> dominantHexes) {
  final valid = dominantHexes.where(isValidHex).toList();
  final accents = valid.where((h) => !isNeutral(h)).toList();
  if (accents.isEmpty) {
    return const ColorAssessment(ok: true, reasonKey: 'rule.color.all_neutral');
  }
  // Aynı aileden olanları tek vurgu say.
  final families = <ColorFamily>{for (final h in accents) familyOf(h)};
  if (families.length == 1) {
    return const ColorAssessment(
      ok: true,
      reasonKey: 'rule.color.monochrome_with_neutrals',
    );
  }
  if (families.length > 2) {
    return const ColorAssessment(ok: false, reasonKey: 'rule.color.too_many');
  }
  final reps = <ColorFamily, String>{};
  for (final h in accents) {
    reps.putIfAbsent(familyOf(h), () => h);
  }
  final pair = reps.values.toList();
  final k = harmonyOf(pair[0], pair[1]);
  return switch (k) {
    HarmonyKind.analogous => const ColorAssessment(
      ok: true,
      reasonKey: 'rule.color.analogous',
    ),
    HarmonyKind.complementary => const ColorAssessment(
      ok: true,
      reasonKey: 'rule.color.complementary',
    ),
    HarmonyKind.monochrome || HarmonyKind.neutralBase => const ColorAssessment(
      ok: true,
      reasonKey: 'rule.color.monochrome_with_neutrals',
    ),
    HarmonyKind.clash => const ColorAssessment(
      ok: false,
      reasonKey: 'rule.color.clash',
    ),
  };
}

/// Hex'e en yakın adlandırılmış rengi bulur (renk önerisinin etiketi için).
String nearestNamedColor(String hex) {
  final v = _parseHex(hex) ?? 0;
  final r = (v >> 16) & 0xFF, g = (v >> 8) & 0xFF, b = v & 0xFF;
  String best = 'black';
  var bestD = double.infinity;
  namedColors.forEach((k, h) {
    final w = _parseHex(h)!;
    final dr = r - ((w >> 16) & 0xFF);
    final dg = g - ((w >> 8) & 0xFF);
    final db = b - (w & 0xFF);
    final d = (2 * dr * dr + 4 * dg * dg + 3 * db * db).toDouble();
    if (d < bestD) {
      bestD = d;
      best = k;
    }
  });
  return best;
}
