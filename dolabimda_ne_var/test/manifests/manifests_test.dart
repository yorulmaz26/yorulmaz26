// Makine okunabilir sözleşme dosyalarını üretir ve doğrular:
//   docs/design-tokens.json  – tasarım tokenları
//   docs/route-manifest.json – özellik/rota haritası
// Güncellemek için: flutter test test/manifests --dart-define=UPDATE_MANIFESTS=true
import 'dart:convert';
import 'dart:io';

import 'package:dolabimda_ne_var/core/design_system/app_tokens.dart';
import 'package:dolabimda_ne_var/core/flags/feature_registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _update = bool.fromEnvironment('UPDATE_MANIFESTS');
const _enc = JsonEncoder.withIndent('  ');

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

Map<String, dynamic> designTokens() => {
      'version': 1,
      'note': 'Kaynak: lib/core/design_system/app_tokens.dart. Elle düzenlemeyin.',
      'palettes': {
        for (final p in AppPalettes.all)
          p.id: {
            'brightness': p.brightness.name,
            'background': _hex(p.background),
            'surface': _hex(p.surface),
            'surfaceVariant': _hex(p.surfaceVariant),
            'primary': _hex(p.primary),
            'onPrimary': _hex(p.onPrimary),
            'primaryContainer': _hex(p.primaryContainer),
            'onPrimaryContainer': _hex(p.onPrimaryContainer),
            'secondary': _hex(p.secondary),
            'onSecondary': _hex(p.onSecondary),
            'accent': _hex(p.accent),
            'textPrimary': _hex(p.textPrimary),
            'textSecondary': _hex(p.textSecondary),
            'outline': _hex(p.outline),
            'error': _hex(p.error),
            'onError': _hex(p.onError),
            'success': _hex(p.success),
            'contrast': {
              for (final e in p.contrastPairs.entries)
                e.key: double.parse(
                    contrastRatio(e.value.$1, e.value.$2).toStringAsFixed(2)),
            },
          },
      },
      'spacing': {
        'xxs': AppSpacing.xxs,
        'xs': AppSpacing.xs,
        's': AppSpacing.s,
        'm': AppSpacing.m,
        'l': AppSpacing.l,
        'xl': AppSpacing.xl,
        'xxl': AppSpacing.xxl,
        'screenHorizontal': AppSpacing.screenHorizontal,
      },
      'radius': {'sm': AppRadius.sm, 'md': AppRadius.md, 'lg': AppRadius.lg},
      'sizes': {
        'minTouchTarget': AppSizes.minTouchTarget,
        'garmentAspect': '3:4',
        'outfitPreviewAspect': '4:5',
        'featureCardHeight': AppSizes.featureCardHeight,
        'maxContentWidth': AppSizes.maxContentWidth,
      },
      'motion': {
        'shortMs': AppMotion.short.inMilliseconds,
        'mediumMs': AppMotion.medium.inMilliseconds,
        'reducedMotion': 'tüm süreler 0',
      },
    };

Map<String, dynamic> routeManifest() {
  final reg = FeatureRegistry();
  return {
    'version': 1,
    'productVersion': kCurrentProductVersion,
    'note': 'Kaynak: lib/core/flags/feature_registry.dart. Kimlik ve rotalar kalıcıdır.',
    'tabs': [for (final t in AppTab.values) appTabIds[t]],
    'homeToolOrder': homeToolOrder,
    'excludedFeatureIds': excludedFeatureIds,
    'deepLinkScheme': 'dolabimda://app',
    'features': [
      for (final d in reg.defs)
        {
          'featureId': d.featureId,
          'route': d.route,
          'tab': appTabIds[d.tab],
          'parent': d.parent,
          'iconToken': d.iconToken,
          'labelKey': d.labelKey,
          'descKey': d.descKey,
          'minVersion': d.minVersion,
          'entitlement': d.entitlement.name,
          'inShell': d.inShell,
          'isTool': d.isTool,
          'availabilityV1': reg.availabilityOf(d.featureId).name,
        },
    ],
  };
}

void _check(String path, Map<String, dynamic> data) {
  final text = '${_enc.convert(data)}\n';
  final f = File(path);
  if (_update) {
    f.writeAsStringSync(text);
    return;
  }
  expect(f.existsSync(), isTrue, reason: '$path yok; UPDATE_MANIFESTS ile üretin');
  expect(f.readAsStringSync(), text,
      reason: '$path güncel değil; UPDATE_MANIFESTS ile yeniden üretin');
}

void main() {
  test('docs/design-tokens.json güncel', () {
    _check('docs/design-tokens.json', designTokens());
  });
  test('docs/route-manifest.json güncel', () {
    _check('docs/route-manifest.json', routeManifest());
  });
}
