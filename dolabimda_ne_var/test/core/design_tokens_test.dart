import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/design_system/app_icon.dart';
import 'package:dolabimda_ne_var/core/design_system/app_theme.dart';
import 'package:dolabimda_ne_var/core/design_system/app_tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

String hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

void main() {
  group('Kontrast (WCAG AA)', () {
    for (final p in AppPalettes.all) {
      test(p.id, () {
        p.contrastPairs.forEach((name, pair) {
          final r = contrastRatio(pair.$1, pair.$2);
          expect(r, greaterThanOrEqualTo(4.5),
              reason: '${p.id} $name = ${r.toStringAsFixed(2)}');
        });
      });
    }
  });

  test('marka renkleri belgedeki değerlerle aynı', () {
    expect(hex(AppPalettes.feminineLight.background), '#FAF7F2');
    expect(hex(AppPalettes.feminineLight.primaryContainer), '#D9A8AE');
    expect(hex(AppPalettes.feminineLight.accent), '#B89560');
    expect(hex(AppPalettes.feminineLight.textPrimary), '#302B2B');
    expect(hex(AppPalettes.masculineLight.background), '#F7F8FA');
    expect(hex(AppPalettes.masculineLight.primary), '#14243A');
    expect(hex(AppPalettes.masculineLight.textSecondary), '#303A46');
    expect(hex(AppPalettes.masculineLight.accent), '#287C80');
  });

  test('ölçü tokenları sözleşmeye uygun', () {
    expect(AppSpacing.m, 16);
    expect(AppSpacing.s % 4, 0);
    expect([AppRadius.sm, AppRadius.md, AppRadius.lg], [12, 16, 24]);
    expect(AppSizes.minTouchTarget, 48);
    expect(AppSizes.garmentAspect, 3 / 4);
    expect(AppSizes.gridColumns(320), 2);
    expect(AppSizes.gridColumns(800), greaterThan(3));
  });

  test('tema her profil/parlaklıkta kurulur ve token uzantısı taşır', () {
    for (final prof in LookProfile.values) {
      for (final b in Brightness.values) {
        final t = AppTheme.build(
            profile: prof, brightness: b, density: LookDensity.simple);
        expect(t.extension<AppTokens>()!.palette.brightness, b);
        expect(t.useMaterial3, isTrue);
      }
    }
  });

  test('docs/design-tokens.json kod ile eşleşir', () {
    final f = File('docs/design-tokens.json');
    final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final palettes = json['palettes'] as Map<String, dynamic>;
    for (final p in AppPalettes.all) {
      final m = palettes[p.id] as Map<String, dynamic>;
      expect(m['background'], hex(p.background), reason: p.id);
      expect(m['primary'], hex(p.primary), reason: p.id);
      expect(m['textPrimary'], hex(p.textPrimary), reason: p.id);
    }
    expect(json['spacing']['m'], AppSpacing.m);
    expect(json['radius'], {'sm': 12, 'md': 16, 'lg': 24});
    expect(json['sizes']['minTouchTarget'], 48);
  });

  test('ikon tokenları tanımlı', () {
    expect(AppIcon.tokens.length, greaterThan(50));
  });
}
