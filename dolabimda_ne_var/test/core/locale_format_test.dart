import 'package:dolabimda_ne_var/core/localization/l10n.dart';
import 'package:dolabimda_ne_var/core/util/ids_and_dates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(() async {
    for (final l in supportedLanguageCodes) {
      await initializeDateFormatting(l);
    }
  });

  test('fiyat dile göre biçimlenir ama para birimi ve tutar değişmez', () {
    const m = Money(129990, 'EUR');
    final out = {for (final l in supportedLanguageCodes) l: m.format(l)};
    for (final s in out.values) {
      expect(s.contains('€'), isTrue, reason: s);
      expect(s.replaceAll(RegExp(r'[^0-9]'), ''), '129990', reason: s);
    }
    // Ondalık ayırıcı locale'e uyar (en: nokta, de/tr/it/fr/es: virgül).
    expect(out['en'], contains('1,299.90'));
    expect(out['de'], contains('1.299,90'));
    // Dil değişimi TRY tutarını başka para birimine çevirmez.
    expect(const Money(50000, 'TRY').format('en'), contains('500'));
  });

  test('ondalık ve binlik ayırıcıyla girilen tutar her dilde aynı minor değer', () {
    expect(Money.parseMinor('1.299,90', 'EUR'), 129990);
    expect(Money.parseMinor('1,299.90', 'EUR'), 129990);
    expect(Money.parseMinor('1 299,90', 'EUR'), 129990);
    expect(Money.parseMinor('1299', 'JPY'), 1299);
  });

  test('tarih ve hafta günü adları altı dilde yerel', () {
    final d = DateTime(2026, 3, 11); // Çarşamba
    final names = {
      for (final l in supportedLanguageCodes) l: DateFormat.EEEE(l).format(d)
    };
    expect(names, {
      'tr': 'Çarşamba',
      'en': 'Wednesday',
      'it': 'mercoledì',
      'de': 'Mittwoch',
      'fr': 'mercredi',
      'es': 'miércoles',
    });
  });
}
