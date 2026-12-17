import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/data/wardrobe_v2_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/domain/wardrobe_v2_models.dart';
import '../../wardrobe/presentation/v2/capsule_screen.dart' show slotMapOf;
import '../../wardrobe/presentation/v2/care_advanced_screen.dart' show InfoNote;
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../domain/advanced_stats.dart';
import '../domain/stats_calculator.dart';

/// /profile/stats/advanced — Gardırop Sağlık Puanı (açık formül), en çok
/// kullanılan renk/tür, maliyet/kullanım, aylık ve yıllık grafikler.
class StatsAdvancedScreen extends ConsumerWidget {
  const StatsAdvancedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garments = ref.watch(garmentsProvider);
    final wearsAsync = ref.watch(wearRecordsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final today = ref.watch(clockProvider)();
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (garments.isLoading || wearsAsync.isLoading) {
      return AppScaffold(
          title: context.tr('feature.profile_stats_advanced'),
          body: const LoadingState());
    }
    final all = garments.value ?? const <GarmentModel>[];
    final wears = wearsAsync.value ?? const <WearRecord>[];
    final health = computeHealthScore(all, wears, slotMapOf(cats), today: today);
    final basic = StatsCalculator.compute(all);
    final byColor = wearsByColorFamily(all, wears);
    final byCat = wearsByCategory(all, wears);
    final monthly = monthlyWears(wears, today: today);
    final yearly = yearlyWears(wears);
    final money = NumberFormat.decimalPattern(locale);
    String fmtMoney(String cur, int minor) =>
        '${money.format(minor / 100)} $cur';

    return AppScaffold(
      title: context.tr('feature.profile_stats_advanced'),
      body: ListView(
        key: const Key('stats2_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.s),
          _HealthCard(health: health),
          SectionHeader(context.tr('stats2.most_used')),
          if (wears.isEmpty)
            Text(context.tr('stats2.no_wears'), style: t.bodySmall)
          else ...[
            Text(context.tr('stats2.by_color'), style: t.titleSmall),
            for (final e in byColor.entries.take(5))
              _BarRow(
                label: context.tr(e.key.labelKey),
                value: e.value,
                max: byColor.values.first,
              ),
            const SizedBox(height: AppSpacing.s),
            Text(context.tr('stats2.by_category'), style: t.titleSmall),
            for (final e in byCat.entries.take(5))
              _BarRow(
                label: categoryLabelById(context, cats, e.key),
                value: e.value,
                max: byCat.values.first,
              ),
          ],
          SectionHeader(context.tr('stats2.cost_per_wear')),
          if (!basic.costPerWearCalculable)
            Text(context.tr('stats2.cpw_none'), style: t.bodySmall)
          else ...[
            for (final e in basic.avgCostPerWearByCurrency.entries)
              Text(context.tr('stats2.cpw_avg', {'value': fmtMoney(e.key, e.value)})),
            const SizedBox(height: AppSpacing.xs),
            for (final c in basic.costPerWear.take(5))
              () {
                final g = all.where((x) => x.id == c.garmentId).firstOrNull;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(g == null ? '' : garmentTitle(context, g, cats),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Text(fmtMoney(c.currency, c.minorPerWear)),
                );
              }(),
            Text(context.tr('stats2.cpw_note',
                {'priced': basic.pricedItems, 'total': basic.totalItems}),
                style: t.bodySmall),
          ],
          SectionHeader(context.tr('stats2.monthly')),
          if (wears.isEmpty)
            Text(context.tr('stats2.no_wears'), style: t.bodySmall)
          else
            _Columns(
              key: const Key('stats2_monthly'),
              data: [
                for (final m in monthly)
                  (
                    DateFormat.MMM(locale).format(DateTime.parse('${m.key}-01')),
                    m.count,
                  ),
              ],
            ),
          SectionHeader(context.tr('stats2.yearly')),
          if (yearly.isEmpty)
            Text(context.tr('stats2.no_wears'), style: t.bodySmall)
          else
            for (final y in yearly)
              _BarRow(
                label: y.key,
                value: y.count,
                max: yearly.map((e) => e.count).reduce((a, b) => a > b ? a : b),
              ),
          const SizedBox(height: AppSpacing.m),
          InfoNote(context.tr('stats2.data_note')),
        ],
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.health});
  final HealthScore health;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    String pct(double? v) => v == null ? '—' : '${(v * 100).round()}';
    return AppCard(
      key: const Key('health_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('health.title'), style: t.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          if (health.score == null)
            Text(
              context.tr('health.not_enough',
                  {'count': health.activeItems, 'min': healthMinItems}),
              key: const Key('health_insufficient'),
              style: t.bodyMedium,
            )
          else
            Semantics(
              label: context.tr('health.score_label', {'score': health.score!}),
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${health.score}',
                      key: const Key('health_score'),
                      style: t.displaySmall?.copyWith(color: cs.primary)),
                  Text(' / 100', style: t.titleMedium),
                ],
              ),
            ),
          if (health.partial && health.score != null)
            Text(context.tr('health.partial'), style: t.bodySmall),
          const SizedBox(height: AppSpacing.s),
          for (final c in health.components)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${context.tr('health.c.${c.key}')} · %${(c.weight * 100).round()}',
                          style: t.bodyMedium,
                        ),
                      ),
                      Text(pct(c.value), key: Key('health_c_${c.key}')),
                    ],
                  ),
                  LinearProgressIndicator(value: c.value ?? 0),
                  Text(_detail(context, c), style: t.bodySmall),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(context.tr('health.formula'), key: const Key('health_formula'), style: t.bodySmall),
          Text(context.tr('health.not_person'), style: t.bodySmall),
        ],
      ),
    );
  }

  String _detail(BuildContext context, HealthComponent c) {
    final d = c.detail;
    return switch (c.key) {
      'usage' => c.value == null
          ? context.tr('health.d.usage_insufficient', {
              'days': d['historyDays']!,
              'wears': d['wears']!,
              'minDays': healthMinHistoryDays,
              'minWears': healthMinWears,
            })
          : context.tr('health.d.usage', {'worn': d['worn']!, 'active': d['active']!}),
      'variety' => context.tr('health.d.variety', {'slots': d['slots']!, 'families': d['families']!}),
      'outfits' => context.tr('health.d.outfits', {'count': d['count']!, 'full': healthOutfitsFull}),
      _ => context.tr('health.d.unique', {'dupes': d['dupes']!}),
    };
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({required this.label, required this.value, required this.max});
  final String label;
  final int value;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          children: [
            Expanded(
                flex: 2,
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
            Expanded(
              flex: 3,
              child: LinearProgressIndicator(
                value: max == 0 ? 0 : value / max,
                minHeight: 10,
                borderRadius: AppRadius.smAll,
              ),
            ),
            SizedBox(width: 40, child: Text('$value', textAlign: TextAlign.end)),
          ],
        ),
      ),
    );
  }
}

/// Basit sütun grafik (aylık); değerler ve etiketler ekran okuyucuya okunur.
class _Columns extends StatelessWidget {
  const _Columns({super.key, required this.data});
  final List<(String, int)> data;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final max = data.fold<int>(0, (a, e) => e.$2 > a ? e.$2 : a);
    final t = Theme.of(context).textTheme;
    return Semantics(
      label: data.map((e) => '${e.$1}: ${e.$2}').join(', '),
      excludeSemantics: true,
      child: SizedBox(
        height: 140,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final e in data)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FittedBox(child: Text('${e.$2}', style: t.labelSmall)),
                    Flexible(
                      child: FractionallySizedBox(
                        heightFactor: max == 0 ? 0 : (e.$2 / max).clamp(0.02, 1.0),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                    FittedBox(child: Text(e.$1, style: t.labelSmall)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
