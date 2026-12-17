import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/coming_soon_screen.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/database.dart';
import '../data/wardrobe_repository.dart';
import '../domain/wardrobe_models.dart';
import 'v2/care_advanced_screen.dart' show careEventLabel;
import 'wardrobe_common.dart';
import 'wardrobe_list_screen.dart';

final _careEventsProvider = StreamProvider<List<CareEvent>>(
  (ref) => ref.watch(wardrobeRepositoryProvider).watchCareEvents(),
);

/// Temel bakım: kirli / yıkamada / tamirde gruplar, toplu durum geçişleri
/// (durum makinesine uygun) ve son bakım kayıtları.
class CareBasicScreen extends ConsumerWidget {
  const CareBasicScreen({super.key});

  Future<void> _bulk(
    BuildContext context,
    WidgetRef ref,
    List<GarmentModel> items,
    GarmentStatus to,
  ) async {
    final repo = ref.read(wardrobeRepositoryProvider);
    var n = 0;
    for (final g in items) {
      if (g.status.canMoveTo(to)) {
        await repo.setStatus(g.id, to);
        n++;
      }
    }
    if (context.mounted) {
      showAppSnack(
        context,
        context.tr('wardrobe.care.bulk_done', {'count': n}),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(garmentsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final reg = ref.watch(featureRegistryProvider);
    final events = ref.watch(_careEventsProvider).value ?? const [];
    final locale = Localizations.localeOf(context).toLanguageTag();
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.wardrobe_care_basic'),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(garmentsProvider)),
        data: (all) {
          final active = all.where((g) => !g.archived).toList();
          List<GarmentModel> of(GarmentStatus s) =>
              active.where((g) => g.status == s).toList();
          final dirty = of(GarmentStatus.dirty);
          final laundry = of(GarmentStatus.laundry);
          final repair = of(GarmentStatus.repair);
          final names = {
            for (final g in all) g.id: garmentTitle(context, g, cats),
          };

          Widget group(
            String titleKey,
            List<GarmentModel> items, {
            String? actionKey,
            GarmentStatus? to,
            Key? actionButtonKey,
          }) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  '${context.tr(titleKey)} (${items.length})',
                  action: (items.isEmpty || to == null)
                      ? null
                      : TextButton(
                          key: actionButtonKey,
                          onPressed: () => _bulk(context, ref, items, to),
                          child: Text(context.tr(actionKey!)),
                        ),
                ),
                if (items.isEmpty)
                  Text(
                    context.tr('wardrobe.care.group_empty'),
                    style: t.bodySmall,
                  )
                else
                  SizedBox(
                    height:
                        100 / AppSizes.garmentAspect +
                        MediaQuery.textScalerOf(context).scale(20) +
                        AppSpacing.s * 2,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.s),
                      itemBuilder: (_, i) => SizedBox(
                        width: 100,
                        child: GarmentTile(garment: items[i], categories: cats),
                      ),
                    ),
                  ),
              ],
            );
          }

          return ListView(
            key: const Key('care_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('wardrobe.care.intro'), style: t.bodyMedium),
              group(
                'status.dirty',
                dirty,
                actionKey: 'wardrobe.care.all_to_laundry',
                to: GarmentStatus.laundry,
                actionButtonKey: const Key('bulk_dirty_to_laundry'),
              ),
              group(
                'status.laundry',
                laundry,
                actionKey: 'wardrobe.care.all_clean',
                to: GarmentStatus.clean,
                actionButtonKey: const Key('bulk_laundry_to_clean'),
              ),
              group('status.repair', repair),
              SectionHeader(context.tr('wardrobe.care.recent')),
              if (events.isEmpty)
                Text(context.tr('wardrobe.care.no_events'), style: t.bodySmall)
              else
                for (final e in events.take(20))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history_rounded),
                    title: Text(
                      names[e.garmentId] ?? context.tr('wardrobe.deleted_item'),
                    ),
                    subtitle: Text(
                      '${careEventLabel(context, e)} · '
                      '${DateFormat.yMMMd(locale).add_Hm().format(e.atUtc.toLocal())}',
                    ),
                  ),
              const SizedBox(height: AppSpacing.m),
              Builder(
                builder: (ctx) {
                  final d = reg.byId('wardrobe_care_advanced');
                  return FeatureCard(
                    key: const Key('care_advanced_card'),
                    icon: AppIcon.of(d.iconToken),
                    photo: BrandPhotos.byFeature[d.featureId],
                    label: context.tr(d.labelKey),
                    comingSoon: !reg.isAvailable(d.featureId),
                    availability: reg.availabilityOf(d.featureId),
                    onTap: () => context.push(d.route),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
