import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/coming_soon_screen.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/flags/feature_registry.dart';
import '../../../core/localization/l10n.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../data/outfit_repository.dart';
import '../domain/outfit_models.dart';
import '../domain/suggestion_engine.dart';

/// Gerekçe metni: argümanlar da i18n anahtarıdır ve çevrilir.
String reasonText(BuildContext context, Reason r) => context.tr(
    r.key, {for (final e in r.args.entries) e.key: context.tr(e.value)});

String formatDateKey(BuildContext context, String key,
    {bool withWeekday = true}) {
  final parts = key.split('-').map(int.parse).toList();
  final d = DateTime(parts[0], parts[1], parts[2]);
  final lang = Localizations.localeOf(context).languageCode;
  return withWeekday
      ? DateFormat.yMMMMEEEEd(lang).format(d)
      : DateFormat.yMMMd(lang).format(d);
}

/// Kombinler | Takvim alt sekme anahtarı (Kombinler sekmesinin sabit parçası).
class OutfitsCalendarSwitch extends StatelessWidget {
  const OutfitsCalendarSwitch({super.key, required this.calendarSelected});
  final bool calendarSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.s),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<bool>(
          key: const Key('outfits_calendar_switch'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.style_outlined),
              label: Text(context.tr('tab.outfits'),
                  key: const Key('switch_outfits')),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(context.tr('feature.calendar'),
                  key: const Key('switch_calendar')),
            ),
          ],
          selected: {calendarSelected},
          onSelectionChanged: (s) {
            if (s.first == calendarSelected) return;
            context.go(s.first ? '/calendar' : '/outfits');
          },
        ),
      ),
    );
  }
}

/// Sabit en-boy oranlı (4:5) kombin önizlemesi: 2×2 küçük resim kolajı.
/// Boş hücreler aynı geometride yer tutucudur.
class OutfitCollage extends StatelessWidget {
  const OutfitCollage({super.key, required this.items, this.semanticLabel});
  final List<({String? thumb, OutfitSlot slot})> items;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    final cells = items.take(4).toList();
    Widget cell(int i) {
      if (i >= cells.length) {
        return AspectRatio(
          aspectRatio: AppSizes.outfitPreviewAspect,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: pal.surfaceVariant.withValues(alpha: 0.5),
              borderRadius: AppRadius.smAll,
            ),
          ),
        );
      }
      return GarmentImage(
        relativePath: cells[i].thumb,
        slot: cells[i].slot,
        aspectRatio: AppSizes.outfitPreviewAspect,
        radius: AppRadius.sm,
      );
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: AppSizes.outfitPreviewAspect,
        child: Column(
          children: [
            for (final row in [0, 2])
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: Center(child: cell(row))),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(child: Center(child: cell(row + 1))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

List<({String? thumb, OutfitSlot slot})> collageOf(OutfitView o) =>
    [for (final i in o.ordered) (thumb: i.thumbPath, slot: i.slot)];

String outfitTitle(BuildContext context, OutfitView o) =>
    o.name.trim().isEmpty ? context.tr('outfit.untitled') : o.name;

class OutfitCard extends StatelessWidget {
  const OutfitCard({super.key, required this.outfit, required this.onTap});
  final OutfitView outfit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final title = outfitTitle(context, outfit);
    return AppCard(
      key: Key('outfit_card_${outfit.id}'),
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s),
      semanticLabel:
          '$title, ${context.tr('outfit.pieces_count', {'count': outfit.items.length})}'
          '${outfit.favorite ? ', ${context.tr('common.favorite')}' : ''}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          OutfitCollage(items: collageOf(outfit)),
          const SizedBox(height: AppSpacing.s),
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: t.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              if (outfit.favorite)
                Icon(Icons.favorite_rounded,
                    size: 18, color: AppTokens.of(context).palette.primary),
            ],
          ),
          Text(
            context.tr('outfit.pieces_count', {'count': outfit.items.length}),
            style: t.bodySmall,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

/// Kart ızgarası: ekran genişliğine göre sütun sayısı, kart ölçüsü sabit.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.children, this.minTile = 150});
  final List<Widget> children;
  final double minTile;

  @override
  Widget build(BuildContext context) {
    // Büyük yazı ölçeğinde kartlar genişler; sütun sayısı azalır.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return LayoutBuilder(builder: (context, c) {
      final cols = (c.maxWidth / (minTile * scale)).floor().clamp(1, 6);
      final w = (c.maxWidth - AppSpacing.s * (cols - 1)) / cols;
      return Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    });
  }
}

/// Kayıttaki bir özellik için kart (Yakında durumu dahil, aynı ölçü).
class RegistryFeatureCard extends ConsumerWidget {
  const RegistryFeatureCard({super.key, required this.featureId});
  final String featureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reg = ref.watch(featureRegistryProvider);
    final d = reg.byId(featureId);
    final soon = reg.availabilityOf(featureId) != FeatureAvailability.available;
    return FeatureCard(
      key: Key('feature_card_$featureId'),
      icon: AppIcon.of(d.iconToken),
      label: context.tr(d.labelKey),
      description: d.descKey == null || soon ? null : context.tr(d.descKey!),
      comingSoon: soon,
      availability: reg.availabilityOf(featureId),
      photo: BrandPhotos.byFeature[featureId],
      onTap: () => context.push(d.route),
    );
  }
}

/// Yuvaya göre kıyafet seçici (alt sayfa). Seçilen kıyafet kimliğini döndürür.
Future<String?> pickGarment(
  BuildContext context, {
  required Set<OutfitSlot> slots,
  Set<String> exclude = const {},
  String? titleKey,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => _GarmentPickerSheet(
      slots: slots,
      exclude: exclude,
      titleKey: titleKey,
    ),
  );
}

class _GarmentPickerSheet extends ConsumerStatefulWidget {
  const _GarmentPickerSheet(
      {required this.slots, required this.exclude, this.titleKey});
  final Set<OutfitSlot> slots;
  final Set<String> exclude;
  final String? titleKey;

  @override
  ConsumerState<_GarmentPickerSheet> createState() => _GarmentPickerSheetState();
}

class _GarmentPickerSheetState extends ConsumerState<_GarmentPickerSheet> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final garments = ref.watch(garmentsProvider);
    final slotMap = ref.watch(slotMapProvider);
    final t = Theme.of(context).textTheme;
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(context.tr(widget.titleKey ?? 'outfit.pick_garment'),
                  style: t.titleMedium),
            ),
            SwitchListTile(
              key: const Key('picker_show_all'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('outfit.picker.show_all')),
              value: _all,
              onChanged: (v) => setState(() => _all = v),
            ),
            Expanded(
              child: garments.when(
                loading: () => const LoadingState(),
                error: (e, _) => ErrorState(
                    onRetry: () => ref.invalidate(garmentsProvider)),
                data: (list) {
                  final items = list
                      .where((g) =>
                          !g.archived &&
                          !widget.exclude.contains(g.id) &&
                          (_all ||
                              widget.slots.contains(slotOfGarment(g, slotMap))))
                      .toList();
                  if (items.isEmpty) {
                    return EmptyState(
                      icon: Icons.checkroom_outlined,
                      title: context.tr('outfit.picker.empty'),
                      message: context.tr('outfit.picker.empty_hint'),
                    );
                  }
                  return GridView.builder(
                    key: const Key('garment_picker_grid'),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 140,
                      mainAxisSpacing: AppSpacing.s,
                      crossAxisSpacing: AppSpacing.s,
                      childAspectRatio: 0.58,
                    ),
                    itemCount: items.length,
                    itemBuilder: (ctx, i) {
                      final g = items[i];
                      final name = garmentDisplayName(ctx, g);
                      return InkWell(
                        key: Key('pick_${g.id}'),
                        borderRadius: AppRadius.smAll,
                        onTap: () => Navigator.of(ctx).pop(g.id),
                        child: Semantics(
                          button: true,
                          label: '$name, ${ctx.tr(g.status.labelKey)}',
                          excludeSemantics: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GarmentImage(
                                relativePath: g.photo?.thumbPath,
                                slot: slotOfGarment(g, slotMap),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(name,
                                  style: t.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                              if (!g.status.wearable)
                                Text(ctx.tr(g.status.labelKey),
                                    style: t.labelSmall?.copyWith(
                                        color: AppTokens.of(ctx).palette.error),
                                    maxLines: 1),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kıyafetin gösterim adı: ad boşsa kategori adı.
String garmentDisplayName(BuildContext context, GarmentModel g) {
  if (g.name.trim().isNotEmpty) return g.name;
  final key = g.effectiveCategoryId;
  final l = L10n.of(context);
  if (l.has(key)) return l.t(key);
  if (l.has(g.categoryId)) return l.t(g.categoryId);
  return context.tr('outfit.unnamed_garment');
}

/// Kayıtlı kombin seçici (takvim için).
Future<String?> pickOutfit(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => const _OutfitPickerSheet(),
  );
}

class _OutfitPickerSheet extends ConsumerWidget {
  const _OutfitPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outfits = ref.watch(outfitsProvider);
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(context.tr('calendar.pick_outfit'),
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            const SizedBox(height: AppSpacing.s),
            Expanded(
              child: outfits.when(
                loading: () => const LoadingState(),
                error: (e, _) =>
                    ErrorState(onRetry: () => ref.invalidate(outfitsProvider)),
                data: (list) => list.isEmpty
                    ? EmptyState(
                        icon: Icons.style_outlined,
                        title: context.tr('outfits.empty.title'),
                        message: context.tr('outfits.empty.message'),
                      )
                    : SingleChildScrollView(
                        key: const Key('outfit_picker_list'),
                        child: CardGrid(children: [
                          for (final o in list)
                            OutfitCard(
                              outfit: o,
                              onTap: () => Navigator.of(context).pop(o.id),
                            ),
                        ]),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
