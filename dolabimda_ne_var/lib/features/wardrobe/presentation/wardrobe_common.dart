import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../domain/color_rules.dart';
import '../domain/wardrobe_models.dart';

/// Kategori görünen adı (yerleşik → çeviri, özel → kullanıcının adı).
String categoryLabel(BuildContext context, CategoryInfo? c) {
  if (c == null) return context.tr('wardrobe.category.unknown');
  if (c.customName != null) return c.customName!;
  return context.tr(c.builtinKey ?? c.id);
}

String categoryLabelById(
  BuildContext context,
  List<CategoryInfo> cats,
  String? id,
) {
  if (id == null) return '';
  return categoryLabel(context, cats.where((c) => c.id == id).firstOrNull);
}

/// Kıyafetin görünen adı: ad yoksa kategori adı.
String garmentTitle(
  BuildContext context,
  GarmentModel g,
  List<CategoryInfo> cats,
) {
  if (g.name.trim().isNotEmpty) return g.name.trim();
  return categoryLabelById(context, cats, g.effectiveCategoryId);
}

OutfitSlot slotOf(List<CategoryInfo> cats, String categoryId) =>
    cats.where((c) => c.id == categoryId).firstOrNull?.slot ??
    OutfitSlot.accessory;

Color hexColor(String hex) {
  final h = hex.replaceFirst('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

/// Renk noktası (erişilebilir etiketli).
class ColorDot extends StatelessWidget {
  const ColorDot(this.hex, {super.key, this.size = 20, this.label});
  final String hex;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    return Semantics(
      label: label ?? context.tr('color.${nearestNamedColor(hex)}'),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isValidHex(hex) ? hexColor(hex) : p.surfaceVariant,
          shape: BoxShape.circle,
          border: Border.all(color: p.outline.withValues(alpha: 0.6)),
        ),
      ),
    );
  }
}

/// Durum rozeti (temiz değilse gösterilir).
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final GarmentStatus status;

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: p.outline.withValues(alpha: 0.5)),
      ),
      child: Text(
        context.tr(status.labelKey),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: p.textPrimary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Basit seçmeli çip grubu.
class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.multi = true,
  });
  final List<T> values;
  final Set<T> selected;
  final String Function(T) label;
  final ValueChanged<Set<T>> onChanged;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.xs,
      children: [
        for (final v in values)
          FilterChip(
            label: Text(label(v)),
            selected: selected.contains(v),
            onSelected: (on) {
              final next = multi ? {...selected} : <T>{};
              if (on) {
                next.add(v);
              } else {
                next.remove(v);
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}

/// Dolap listesi ve filtre ekranı arasında paylaşılan filtre durumu.
class WardrobeFilterNotifier extends Notifier<GarmentFilter> {
  @override
  GarmentFilter build() => const GarmentFilter();
  void set(GarmentFilter f) => state = f;
  void setQuery(String q) => state = state.copyWith(query: q);
  void setCategory(String? id) => state = id == null
      ? state.copyWith(clearCategory: true)
      : state.copyWith(categoryId: id);
  void clear() => state = GarmentFilter(query: state.query);
}

final wardrobeFilterProvider =
    NotifierProvider<WardrobeFilterNotifier, GarmentFilter>(
      WardrobeFilterNotifier.new,
    );
