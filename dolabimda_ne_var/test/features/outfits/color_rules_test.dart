import 'package:dolabimda_ne_var/features/wardrobe/domain/color_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nötr renkler doğru sınıflandırılır', () {
    for (final k in ['black', 'white', 'grey', 'navy', 'beige']) {
      expect(familyOf(namedColors[k]!), ColorFamily.neutral, reason: k);
    }
    expect(familyOf(namedColors['red']!), ColorFamily.red);
    expect(familyOf(namedColors['blue']!), ColorFamily.blue);
    expect(familyOf(namedColors['green']!), ColorFamily.green);
    expect(familyOf(namedColors['brown']!), ColorFamily.brown);
  });

  test('assessColors kuralları', () {
    expect(assessColors(['#1B1B1B', '#F5F5F2']).reasonKey, 'rule.color.all_neutral');
    expect(assessColors(['#1B1B1B', '#C0392B']).ok, isTrue);
    expect(assessColors(['#C0392B', '#7B1E2B']).reasonKey, 'rule.color.monochrome_with_neutrals');
    expect(assessColors(['#C0392B', '#2F6DB5', '#F1C40F']).ok, isFalse);
    expect(assessColors(['#2F6DB5', '#E67E22']).reasonKey, 'rule.color.complementary');
    expect(assessColors(['#C0392B', '#E67E22']).reasonKey, 'rule.color.analogous');
    expect(assessColors(['#2F6DB5', '#7D4E9F']).reasonKey, 'rule.color.clash');
    expect(assessColors([]).ok, isTrue);
  });
}
