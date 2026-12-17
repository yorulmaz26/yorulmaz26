import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/coming_soon_screen.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/flags/feature_registry.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../data/home_summary.dart';

/// Kayıttaki bir özelliğe gider. Aynı sekmedeki rotalar yığına eklenir;
/// başka sekmedeki rotalar o sekmeye geçer (sekme yığınları korunur).
void openFeature(
  BuildContext context,
  FeatureDef d, {
  AppTab from = AppTab.home,
}) {
  if (d.tab == from) {
    context.push(d.route);
  } else {
    context.go(d.route);
  }
}

/// Araç kartı ızgarası (sabit sıra, sabit ölçü; yalnızca büyük yazı
/// ölçeğinde erişilebilirlik için yükseklik artar).
class ToolGrid extends ConsumerWidget {
  const ToolGrid({super.key, required this.features, this.from = AppTab.home});
  final List<FeatureDef> features;
  final AppTab from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reg = ref.watch(featureRegistryProvider);
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.5);
    final extent = AppSizes.featureCardHeight + (scale - 1) * 64;
    return LayoutBuilder(
      builder: (context, c) {
        final cols =
            (c.maxWidth /
                    (AppSizes.featureCardMinWidth * (scale > 1.5 ? 1.6 : 1)))
                .floor()
                .clamp(1, 4);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisExtent: extent,
            crossAxisSpacing: AppSpacing.s,
            mainAxisSpacing: AppSpacing.s,
          ),
          itemCount: features.length,
          itemBuilder: (context, i) {
            final d = features[i];
            return FeatureCard(
              key: Key('tool_${d.featureId}'),
              icon: AppIcon.of(d.iconToken),
              label: context.tr(d.labelKey),
              description: d.descKey == null ? null : context.tr(d.descKey!),
              comingSoon: !reg.isAvailable(d.featureId),
              availability: reg.availabilityOf(d.featureId),
              photo: BrandPhotos.byFeature[d.featureId],
              onTap: () => openFeature(context, d, from: from),
            );
          },
        );
      },
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = AppTokens.of(context);
    final reg = ref.watch(featureRegistryProvider);
    final garments = ref.watch(garmentsProvider);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final t = Theme.of(context).textTheme;

    final emptyCloset = garments.value?.isEmpty ?? false;

    return Scaffold(
      key: const Key('home_screen'),
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text(
            context.tr('app.name_short'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            key: const Key('home_bell'),
            tooltip: unread > 0
                ? context.tr('home.unread', {'count': unread})
                : context.tr('common.notifications'),
            onPressed: () => context.push('/notifications'),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.s,
                AppSpacing.m,
                AppSpacing.xl,
              ),
              children: [
                if (tokens.isDetailed)
                  Text(context.tr('home.greeting'), style: t.bodyLarge),
                if (garments.isLoading)
                  const SizedBox(height: 120, child: LoadingState())
                else if (garments.hasError)
                  ErrorState(onRetry: () => ref.invalidate(garmentsProvider))
                else if (emptyCloset)
                  const _StarterGuide()
                else
                  const _TodayCard(),
                SectionHeader(context.tr('home.quick_add')),
                _QuickAdd(detailed: tokens.isDetailed),
                SectionHeader(context.tr('home.tools')),
                ToolGrid(features: reg.homeTools),
                SectionHeader(
                  context.tr('home.week'),
                  action: TextButton(
                    key: const Key('home_calendar'),
                    onPressed: () => context.go('/calendar'),
                    child: Text(context.tr('feature.calendar')),
                  ),
                ),
                const _WeekSummary(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StarterGuide extends StatelessWidget {
  const _StarterGuide();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    final steps = [
      (
        Icons.add_a_photo_outlined,
        'home.guide.step1',
        'home.guide.step1.desc',
        '/wardrobe/add',
      ),
      (
        Icons.photo_library_outlined,
        'home.guide.step2',
        'home.guide.step2.desc',
        '/wardrobe/batch',
      ),
      (
        Icons.style_outlined,
        'home.guide.step3',
        'home.guide.step3.desc',
        '/outfits/create',
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m),
      child: AppCard(
        key: const Key('home_starter_guide'),
        color: pal.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(context.tr('home.guide.title'), style: t.titleMedium),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(context.tr('home.guide.body'), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            for (var i = 0; i < steps.length; i++)
              ListTile(
                key: Key('guide_step_${i + 1}'),
                contentPadding: EdgeInsets.zero,
                minTileHeight: AppSizes.minTouchTarget,
                leading: CircleAvatar(
                  backgroundColor: pal.primaryContainer,
                  foregroundColor: pal.onPrimaryContainer,
                  child: Icon(steps[i].$1, size: 20),
                ),
                title: Text('${i + 1}. ${context.tr(steps[i].$2)}'),
                subtitle: Text(context.tr(steps[i].$3)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go(steps[i].$4),
              ),
          ],
        ),
      ),
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = localDateKey(ref.watch(clockProvider)());
    final plans = ref.watch(homeWeekPlansProvider);
    final plan = plans.value?[today];
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    final detailed = AppTokens.of(context).isDetailed;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m),
      child: AppCard(
        key: const Key('home_today_card'),
        onTap: plan == null ? null : () => context.go('/calendar/day/$today'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dar ekran/büyük yazıda rozet başlığın altına iner.
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.xs,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.today_outlined, color: pal.primary),
                    const SizedBox(width: AppSpacing.s),
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          context.tr('home.today_outfit'),
                          style: t.titleMedium,
                        ),
                      ),
                    ),
                  ],
                ),
                if (plan != null)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      context.tr(plan.worn ? 'home.worn' : 'home.planned'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            if (plans.isLoading)
              const SizedBox(height: 48, child: LoadingState())
            else if (plan == null) ...[
              Text(context.tr('home.today_none'), style: t.bodyMedium),
              const SizedBox(height: AppSpacing.m),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  AppButton(
                    key: const Key('home_suggest'),
                    icon: Icons.auto_fix_high_outlined,
                    label: context.tr('feature.outfits_suggest_basic'),
                    onPressed: () => context.go('/outfits/suggest/basic'),
                  ),
                  AppButton(
                    key: const Key('home_plan'),
                    kind: AppButtonKind.secondary,
                    icon: Icons.event_outlined,
                    label: context.tr('home.plan_today'),
                    onPressed: () => context.go('/calendar/day/$today'),
                  ),
                ],
              ),
            ] else ...[
              Text(
                plan.outfitName.isEmpty
                    ? context.tr('home.outfit_unnamed')
                    : plan.outfitName,
                style: t.bodyLarge,
              ),
              if (plan.thumbs.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s),
                SizedBox(
                  height: detailed ? 120 : 72,
                  // Dar ekranda yatay kaydırılır, taşmaz.
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: plan.thumbs.length.clamp(0, 4),
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.s),
                    itemBuilder: (_, i) =>
                        GarmentImage(relativePath: plan.thumbs[i]),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickAdd extends StatelessWidget {
  const _QuickAdd({required this.detailed});
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        AppButton(
          key: const Key('home_quick_add'),
          icon: Icons.add_a_photo_outlined,
          label: context.tr('feature.wardrobe_add'),
          onPressed: () => context.go('/wardrobe/add'),
        ),
        AppButton(
          key: const Key('home_quick_batch'),
          kind: AppButtonKind.secondary,
          icon: Icons.photo_library_outlined,
          label: context.tr('feature.wardrobe_batch'),
          onPressed: () => context.go('/wardrobe/batch'),
        ),
        if (detailed)
          AppButton(
            key: const Key('home_quick_outfit'),
            kind: AppButtonKind.secondary,
            icon: Icons.library_add_outlined,
            label: context.tr('feature.outfits_create'),
            onPressed: () => context.go('/outfits/create'),
          ),
      ],
    );
  }
}

class _WeekSummary extends ConsumerWidget {
  const _WeekSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final keys = weekKeys(now);
    final today = localDateKey(now);
    final plans = ref.watch(homeWeekPlansProvider).value ?? const {};
    final lang = context.l10n.languageCode;
    final pal = AppTokens.of(context).palette;
    final planned = plans.length;
    final worn = plans.values.where((p) => p.worn).length;

    return AppCard(
      key: const Key('home_week'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandPhoto(BrandPhotos.homeWeekSummary,
              aspectRatio: 3.2, maxHeightFactor: 0.14),
          const SizedBox(height: AppSpacing.s),
          Text(
            context.tr('home.week_summary', {'planned': planned, 'worn': worn}),
          ),
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final k in keys)
                _DayChip(
                  dateKey: k,
                  label: DateFormat.E(lang).format(parseLocalDateKey(k)),
                  isToday: k == today,
                  plan: plans[k],
                  palette: pal,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.dateKey,
    required this.label,
    required this.isToday,
    required this.plan,
    required this.palette,
  });
  final String dateKey;
  final String label;
  final bool isToday;
  final DayPlanSummary? plan;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final status = plan == null
        ? context.tr('home.day.none')
        : context.tr(plan!.worn ? 'home.worn' : 'home.planned');
    final day = parseLocalDateKey(dateKey).day;
    return Semantics(
      button: true,
      label: '$label $day, $status',
      excludeSemantics: true,
      child: InkWell(
        key: Key('day_$dateKey'),
        borderRadius: AppRadius.smAll,
        onTap: () => context.go('/calendar/day/$dateKey'),
        child: Container(
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouchTarget,
            minHeight: 64,
          ),
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: isToday ? palette.primaryContainer : palette.surfaceVariant,
            borderRadius: AppRadius.smAll,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelSmall),
              Text('$day', style: Theme.of(context).textTheme.titleSmall),
              Icon(
                plan == null
                    ? Icons.remove_rounded
                    : plan!.worn
                    ? Icons.check_circle_rounded
                    : Icons.event_available_outlined,
                size: 16,
                color: plan == null ? palette.textSecondary : palette.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
