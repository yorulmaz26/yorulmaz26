import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../data/user_prefs_repository.dart';

Color colorFromHex(String hex) {
  final h = hex.replaceFirst('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

/// Kategori etiketi: yerleşikse i18n, özelse kullanıcının verdiği ad.
String categoryLabel(BuildContext context, CategoryInfo c) =>
    c.builtinKey != null ? context.tr(c.builtinKey!) : (c.customName ?? '');

/// Favori renk seçici (adlandırılmış renkler, çoklu seçim).
class ColorChoiceWrap extends StatelessWidget {
  const ColorChoiceWrap({super.key, required this.selected, required this.onChanged});
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final e in namedColors.entries)
          Semantics(
            button: true,
            selected: selected.contains(e.key),
            label: context.tr('color.${e.key}'),
            excludeSemantics: true,
            child: InkWell(
              key: Key('color_${e.key}'),
              customBorder: const CircleBorder(),
              onTap: () {
                final next = [...selected];
                if (!next.remove(e.key)) next.add(e.key);
                onChanged(next);
              },
              child: SizedBox.square(
                dimension: AppSizes.minTouchTarget,
                child: Center(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colorFromHex(e.value),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected.contains(e.key) ? pal.primary : pal.outline,
                        width: selected.contains(e.key) ? 3 : 1,
                      ),
                    ),
                    child: selected.contains(e.key)
                        ? Icon(Icons.check_rounded,
                            size: 18,
                            color: relativeLuminance(colorFromHex(e.value)) > 0.4
                                ? const Color(0xFF000000)
                                : const Color(0xFFFFFFFF))
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Stil etiketleri (çoklu seçim).
class StyleTagWrap extends StatelessWidget {
  const StyleTagWrap({super.key, required this.selected, required this.onChanged});
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [
          for (final t in styleTagKeys)
            FilterChip(
              key: Key('tag_$t'),
              label: Text(context.tr('profile.tag.$t')),
              selected: selected.contains(t),
              onSelected: (_) {
                final next = [...selected];
                if (!next.remove(t)) next.add(t);
                onChanged(next);
              },
            ),
        ],
      );
}

/// Küçük renk noktaları satırı (salt okunur).
class ColorDots extends StatelessWidget {
  const ColorDots(this.keys, {super.key});
  final List<String> keys;
  @override
  Widget build(BuildContext context) => Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final k in keys.where(namedColors.containsKey))
            Tooltip(
              message: context.tr('color.$k'),
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: colorFromHex(namedColors[k]!),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTokens.of(context).palette.outline),
                ),
              ),
            ),
        ],
      );
}

/// Seçenek listesi için ortak radyo karosu (48dp+).
class ChoiceTile<T> extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.value,
    required this.group,
    required this.label,
    required this.onSelected,
    this.subtitle,
  });
  final T value;
  final T group;
  final String label;
  final String? subtitle;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final sel = value == group;
    return Semantics(
      selected: sel,
      inMutuallyExclusiveGroup: true,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        minTileHeight: AppSizes.minTouchTarget,
        leading: Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
            color: sel ? AppTokens.of(context).palette.primary : null),
        title: Text(label),
        subtitle: subtitle == null ? null : Text(subtitle!),
        onTap: () => onSelected(value),
      ),
    );
  }
}
