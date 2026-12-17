// Yeni zemin (ton geçişi + altın ışıltı) metin kontrastını bozmamalı:
// tüm paletlerde metin renkleri zeminin en uç tonlarına karşı WCAG AA.
import 'package:dolabimda_ne_var/core/design_system/app_tokens.dart';
import 'package:dolabimda_ne_var/core/design_system/luxe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final p in AppPalettes.all) {
    test('zemin kontrastı – ${p.id}', () {
      for (final bg in [
        p.background,
        AppBackdrop.bottomTone(p),
        AppBackdrop.glowTone(p),
      ]) {
        for (final fg in [p.textPrimary, p.textSecondary, p.primary]) {
          expect(contrastRatio(fg, bg), greaterThanOrEqualTo(4.5),
              reason: '${p.id}: $fg / $bg');
        }
      }
    });
  }
}
