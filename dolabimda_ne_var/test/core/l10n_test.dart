import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/localization/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// ARB kaynaklarının kalite kapısı (CI'da da çalışır).
Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Iterable<String> _msgKeys(Map<String, dynamic> a) =>
    a.keys.where((k) => !k.startsWith('@'));

void main() {
  test('altı dil: tr, en, it, de, fr, es', () {
    expect(supportedLanguageCodes, ['tr', 'en', 'it', 'de', 'fr', 'es']);
    for (final c in supportedLanguageCodes) {
      expect(File('lib/l10n/app_$c.arb').existsSync(), isTrue, reason: c);
    }
  });

  test('her ARB aynı anahtar kümesine sahip ve hiçbir çeviri boş değil', () {
    final base = _msgKeys(_arb('en')).toSet();
    for (final c in supportedLanguageCodes) {
      final a = _arb(c);
      expect(_msgKeys(a).toSet(), base, reason: c);
      for (final k in base) {
        expect((a[k] as String).trim(), isNotEmpty, reason: '$c.$k');
      }
    }
  });

  test('yer tutucular tüm dillerde aynı ve şablonda tanımlı', () {
    final re = RegExp(r'\{(\w+)\}');
    final en = _arb('en');
    for (final k in _msgKeys(en)) {
      final declared =
          ((en['@$k'] as Map)['placeholders'] as Map?)?.keys.toSet() ?? {};
      final base = re.allMatches(en[k] as String).map((m) => m[1]).toSet();
      expect(base, declared, reason: k);
      for (final c in supportedLanguageCodes) {
        final v = _arb(c)[k] as String;
        expect(re.allMatches(v).map((m) => m[1]).toSet(), base,
            reason: '$c.$k');
      }
    }
  });

  test('anahtar tablosu ARB ile eşleşir (gen_l10n_lookup güncel)', () {
    final en = _arb('en');
    final fromArb = {
      for (final k in _msgKeys(en))
        ((en['@$k'] as Map)['description'] as String).substring(5).trim()
    };
    expect(L10n.keys.toSet(), fromArb);
  });

  test('çeviri, yer tutucu doldurma ve dil çözümleme', () {
    expect(L10n('tr').t('tab.wardrobe'), 'Dolabım');
    expect(L10n('it').t('cat.tops'), 'Top');
    expect(L10n('en').t('app.name'), 'ClosetNexa');
    expect(L10n('tr').t('app.name'), 'Dolabımda Ne Var? – ClosetNexa');
    expect(L10n('en').t('missing.key'), 'missing.key');
    // Eski sürümde seçilmiş, artık desteklenmeyen dil İngilizceye düşer.
    expect(L10n('ar').languageCode, 'en');
    expect(resolveLanguage('system', fallbackSystem: 'it'), 'it');
    expect(resolveLanguage('system', fallbackSystem: 'ja'), 'en');
    expect(resolveLanguage(null, fallbackSystem: 'de'), 'de');
  });
}
