/// Dil bağımsız arama/sıralama anahtarı.
///
/// `String.toLowerCase()` Türkçe büyük "İ" harfini "i̇" (i + birleşik nokta)
/// yapar ve "I"yı "i" yapar; aksanlı harfler de ayrı karakter sayılır. Bu
/// yüzden "İPEK" kaydı "ipek" aramasında bulunmaz, "Çanta" listede "Zarf"tan
/// sonra gelirdi. Altı dilde (tr, en, it, de, fr, es) tutarlı sonuç için:
/// büyük/küçük harf, Türkçe noktalı/noktasız i, aksan ve "ß" katlanır.
/// Kullanıcının yazdığı metin hiçbir zaman değiştirilmez; yalnızca karşılaştırma
/// anahtarı üretilir.
String foldForSearch(String input) {
  final b = StringBuffer();
  for (final r in input.runes) {
    final c = String.fromCharCode(r);
    final m = _fold[c];
    if (m != null) {
      b.write(m);
    } else if (r == 0x0307) {
      // birleşik nokta (toLowerCase('İ') artığı) – yok sayılır
    } else {
      b.write(c.toLowerCase());
    }
  }
  return b.toString();
}

/// Ada göre sıralama: katlanmış anahtar, eşitlikte özgün metin (kararlı).
int compareFolded(String a, String b) {
  final c = foldForSearch(a).compareTo(foldForSearch(b));
  return c != 0 ? c : a.compareTo(b);
}

const _fold = <String, String>{
  'İ': 'i', 'I': 'i', 'ı': 'i', 'i': 'i',
  'Ç': 'c', 'ç': 'c', 'Ğ': 'g', 'ğ': 'g', 'Ö': 'o', 'ö': 'o',
  'Ş': 's', 'ş': 's', 'Ü': 'u', 'ü': 'u', 'ß': 'ss', 'ẞ': 'ss',
  'À': 'a', 'Á': 'a', 'Â': 'a', 'Ã': 'a', 'Ä': 'a', 'Å': 'a',
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
  'Æ': 'ae', 'æ': 'ae', 'Œ': 'oe', 'œ': 'oe',
  'È': 'e', 'É': 'e', 'Ê': 'e', 'Ë': 'e', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
  'Ì': 'i', 'Í': 'i', 'Î': 'i', 'Ï': 'i', 'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
  'Ñ': 'n', 'ñ': 'n',
  'Ò': 'o', 'Ó': 'o', 'Ô': 'o', 'Õ': 'o', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o',
  'Ù': 'u', 'Ú': 'u', 'Û': 'u', 'ù': 'u', 'ú': 'u', 'û': 'u',
  'Ý': 'y', 'ý': 'y', 'ÿ': 'y', 'Ÿ': 'y',
};
