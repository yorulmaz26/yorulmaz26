import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/coming_soon_screen.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../profile/data/user_prefs_repository.dart';
import '../../profile/presentation/style_widgets.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../domain/stats_calculator.dart';

final wardrobeStatsProvider = Provider<AsyncValue<WardrobeStats>>((ref) =>
    ref.watch(garmentsProvider).whenData(StatsCalculator.compute));

class StatsBasicScreen extends ConsumerWidget {
  const StatsBasicScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(wardrobeStatsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final garments = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final prefs = ref.watch(stylePrefsProvider).value ?? const StylePrefs();
    final reg = ref.watch(featureRegistryProvider);
    final adv = reg.byId('profile_stats_advanced');
    final t = Theme.of(context).textTheme;
    final nc = context.tr('common.not_calculable');

    String catName(String id) {
      final c = cats.where((c) => c.id == id).firstOrNull;
      return c == null ? context.tr('common.unknown') : categoryLabel(context, c);
    }

    String gName(GarmentModel g) =>
        g.name.isNotEmpty ? g.name : catName(g.effectiveCategoryId);

    String money(int minor, String cur) =>
        Money(minor, cur).format(context.l10n.languageCode);

    return AppScaffold(
      title: context.tr('feature.profile_stats_basic'),
      body: stats.when(
        loading: () => const LoadingState(),
        error: (_, _) => ErrorState(onRetry: () => ref.invalidate(garmentsProvider)),
        data: (s) => ListView(
          key: const Key('stats_list'),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          children: [
            const BrandPhoto(BrandPhotos.profileStatsBasic,
                aspectRatio: 2.6, maxHeightFactor: 0.2),
            const SizedBox(height: AppSpacing.m),
            if (s.isEmpty)
              AppCard(
                key: const Key('stats_empty'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('stats.empty.title'), style: t.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(context.tr('stats.empty.body')),
                    const SizedBox(height: AppSpacing.s),
                    AppButton(
                      label: context.tr('feature.wardrobe_add'),
                      icon: Icons.add_a_photo_outlined,
                      onPressed: () => context.go('/wardrobe/add'),
                    ),
                  ],
                ),
              ),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                _Tile(key: const Key('stat_total'), label: context.tr('stats.total'), value: '${s.totalItems}'),
                _Tile(key: const Key('stat_favorites'), label: context.tr('common.favorites'), value: '${s.favorites}'),
                _Tile(key: const Key('stat_wears'), label: context.tr('stats.total_wears'), value: '${s.totalWears}'),
                _Tile(key: const Key('stat_never'), label: context.tr('stats.never_worn'), value: '${s.neverWorn}'),
              ],
            ),
            SectionHeader(context.tr('stats.by_category')),
            if (s.byCategory.isEmpty)
              Text(nc)
            else
              for (final e in s.byCategory.entries)
                _Bar(label: catName(e.key), count: e.value, total: s.totalItems),
            SectionHeader(context.tr('stats.by_status')),
            for (final e in s.byStatus.entries)
              _Bar(label: context.tr(e.key.labelKey), count: e.value, total: s.totalItems),
            SectionHeader(context.tr('stats.usage')),
            if (!s.hasWearData)
              Text(nc, key: const Key('stats_usage_nc'))
            else ...[
              Text(context.tr('stats.most_worn'), style: t.titleSmall),
              for (final g in s.mostWorn)
                _Line(gName(g), context.tr('stats.wears', {'count': g.wearCount})),
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('stats.least_worn'), style: t.titleSmall),
              for (final g in s.leastWorn)
                _Line(gName(g), context.tr('stats.wears', {'count': g.wearCount})),
            ],
            SectionHeader(context.tr('stats.cost')),
            if (s.knownCostByCurrency.isEmpty)
              Text(nc, key: const Key('stats_cost_nc'))
            else ...[
              for (final e in s.knownCostByCurrency.entries)
                _Line(context.tr('stats.known_cost'), money(e.value, e.key)),
              Text(context.tr('stats.priced_items',
                  {'count': s.pricedItems, 'total': s.totalItems}),
                  style: t.bodySmall),
            ],
            SectionHeader(context.tr('stats.cost_per_wear')),
            if (!s.costPerWearCalculable)
              Text(nc, key: const Key('stats_cpw_nc'))
            else ...[
              for (final e in s.avgCostPerWearByCurrency.entries)
                _Line(context.tr('stats.avg_cpw'), money(e.value, e.key)),
              for (final c in s.costPerWear.take(5))
                _Line(
                    gName(garments.firstWhere((g) => g.id == c.garmentId)),
                    money(c.minorPerWear, c.currency)),
              Text(context.tr('stats.cpw_note'), style: t.bodySmall),
            ],
            SectionHeader(context.tr('stats.style')),
            if (prefs.isEmpty)
              Text(context.tr('stats.style.empty'))
            else ...[
              if (prefs.styleTags.isNotEmpty)
                Text(prefs.styleTags
                    .map((k) => context.tr('profile.tag.$k'))
                    .join(', ')),
              if (prefs.favoriteColors.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s),
                ColorDots(prefs.favoriteColors),
              ],
            ],
            TextButton(
              onPressed: () => context.push('/profile/style/basic'),
              child: Text(context.tr('feature.profile_style_basic')),
            ),
            const SizedBox(height: AppSpacing.m),
            FeatureCard(
              key: const Key('stats_advanced_card'),
              icon: AppIcon.of(adv.iconToken),
              label: context.tr(adv.labelKey),
              description: context.tr(adv.descKey!),
              comingSoon: !reg.isAvailable(adv.featureId),
              availability: reg.availabilityOf(adv.featureId),
              photo: BrandPhotos.byFeature[adv.featureId],
              onTap: () => context.push(adv.route),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 160,
        child: AppCard(
          semanticLabel: '$label: $value',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.count, required this.total});
  final String label;
  final int count;
  final int total;
  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    return Semantics(
      label: '$label: $count',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(label)),
              Text('$count'),
            ]),
            const SizedBox(height: AppSpacing.xxs),
            LinearProgressIndicator(
              value: total == 0 ? 0 : count / total,
              minHeight: 6,
              borderRadius: AppRadius.smAll,
              color: pal.primary,
              backgroundColor: pal.surfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label)),
            const SizedBox(width: AppSpacing.s),
            Flexible(child: Text(value, textAlign: TextAlign.end)),
          ],
        ),
      );
}
