import 'package:dolabimda_ne_var/core/localization/l10n.dart';
import 'package:dolabimda_ne_var/core/localization/strings/all_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('altı dil desteklenir', () {
    expect(supportedLanguageCodes, ['tr', 'en', 'de', 'fr', 'es', 'ar']);
  });

  test('her anahtar altı dilde dolu', () {
    allStrings.forEach((k, v) {
      expect(v.length, 6, reason: k);
      for (var i = 0; i < 6; i++) {
        expect(v[i].trim(), isNotEmpty, reason: '$k[${supportedLanguageCodes[i]}]');
      }
    });
  });

  test('tablolar arasında çakışan anahtar yok', () {
    final seen = <String, String>{};
    stringTables.forEach((table, map) {
      for (final k in map.keys) {
        expect(seen.containsKey(k), isFalse,
            reason: '$k hem ${seen[k]} hem $table tablosunda');
        seen[k] = table;
      }
    });
  });

  test('yer tutucular tüm dillerde aynı', () {
    final re = RegExp(r'\{(\w+)\}');
    allStrings.forEach((k, v) {
      final base = re.allMatches(v[0]).map((m) => m.group(1)).toSet();
      for (var i = 1; i < 6; i++) {
        final other = re.allMatches(v[i]).map((m) => m.group(1)).toSet();
        expect(other, base, reason: '$k[${supportedLanguageCodes[i]}]');
      }
    });
  });

  test('çeviri ve yer tutucu doldurma', () {
    expect(L10n('tr').t('tab.wardrobe'), 'Dolabım');
    expect(L10n('ar').t('tab.home'), 'الرئيسية');
    expect(L10n('en').t('missing.key'), 'missing.key');
  });
}
