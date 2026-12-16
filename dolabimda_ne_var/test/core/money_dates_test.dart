import 'package:dolabimda_ne_var/core/util/ids_and_dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money (minor units)', () {
    test('ayrıştırma', () {
      expect(Money.parseMinor('1299,90', 'TRY'), 129990);
      expect(Money.parseMinor('1.299,90', 'TRY'), 129990);
      expect(Money.parseMinor('1,299.90', 'USD'), 129990);
      expect(Money.parseMinor('15', 'EUR'), 1500);
      expect(Money.parseMinor('0.5', 'EUR'), 50);
      expect(Money.parseMinor('500', 'JPY'), 500);
      expect(Money.parseMinor('', 'TRY'), isNull);
      expect(Money.parseMinor('abc', 'TRY'), isNull);
      expect(Money.parseMinor('-5', 'TRY'), isNull);
    });
    test('düzenleme dizesi', () {
      expect(const Money(129990, 'TRY').toInputString(), '1299.90');
      expect(const Money(5, 'EUR').toInputString(), '0.05');
    });
    test('biçimlendirme para birimini içerir', () {
      expect(const Money(129990, 'TRY').format('tr'), contains('1.299,90'));
    });
  });

  group('yerel gün anahtarı', () {
    test('saat diliminden bağımsız gün', () {
      final d = DateTime(2026, 3, 9, 23, 59);
      expect(localDateKey(d), '2026-03-09');
      expect(parseLocalDateKey('2026-03-09'), DateTime(2026, 3, 9));
      // UTC'ye çevrilen bir an farklı güne düşebilir; anahtar yerel günden üretilir.
      expect(localDateKey(parseLocalDateKey('2026-12-31')), '2026-12-31');
    });
    test('geçerlilik', () {
      expect(isValidLocalDateKey('2026-02-29'), isFalse);
      expect(isValidLocalDateKey('2028-02-29'), isTrue);
      expect(isValidLocalDateKey('2026-1-1'), isFalse);
      expect(isValidLocalDateKey('x'), isFalse);
    });
  });

  test('UUID kimlikler benzersiz', () {
    final ids = List.generate(1000, (_) => newId()).toSet();
    expect(ids.length, 1000);
  });
}
