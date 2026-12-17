import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../data/wardrobe_repository.dart';
import '../../data/wardrobe_v2_repository.dart';
import '../../domain/wardrobe_models.dart';
import '../../domain/wardrobe_v2_models.dart';
import 'care_advanced_screen.dart' show InfoNote;
import 'garment_picker.dart';

/// /wardrobe/archive — mevsimsel arşiv, aktif/pasif ve geri yükleme.
/// Arşivdeki parçalar silinmez; geçmiş kombinler ve istatistik bozulmaz,
/// öneri ve aktif istatistikte kullanılmaz.
class ArchiveScreen extends ConsumerWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(garmentsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.wardrobe_archive'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('archive_add'),
        icon: const Icon(Icons.archive_outlined),
        label: Text(context.tr('archive.add')),
        onPressed: () => _archive(context, ref, null),
      ),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(garmentsProvider)),
        data: (all) {
          final archived = all.where((g) => g.archived).toList();
          final season = Season.ofMonth(ref.read(clockProvider)().month);
          final offSeason = all
              .where((g) => !g.archived && g.seasons.isNotEmpty && !g.seasons.contains(season))
              .toList();
          return ListView(
            key: const Key('archive_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl * 2),
            children: [
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('archive.intro'), style: t.bodyMedium),
              const SizedBox(height: AppSpacing.s),
              AppCard(
                key: const Key('archive_season_card'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('archive.season.title', {'season': context.tr(season.labelKey)}),
                        style: t.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      offSeason.isEmpty
                          ? context.tr('archive.season.none')
                          : context.tr('archive.season.body', {'count': offSeason.length}),
                      style: t.bodySmall,
                    ),
                    if (offSeason.isNotEmpty)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          key: const Key('archive_season_review'),
                          onPressed: () => _archive(context, ref,
                              {for (final g in offSeason) g.id}, ArchiveReason.season),
                          child: Text(context.tr('archive.season.review')),
                        ),
                      ),
                  ],
                ),
              ),
              if (archived.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.l),
                  child: EmptyState(
                    icon: Icons.archive_outlined,
                    title: context.tr('archive.empty'),
                  ),
                )
              else
                for (final r in [...ArchiveReason.values, null]) ...[
                  () {
                    final items = archived
                        .where((g) => ArchiveReason.parse(g.archiveReason) == r)
                        .toList();
                    if (items.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          '${context.tr(r?.labelKey ?? 'archive.reason.other')} (${items.length})',
                          action: TextButton(
                            key: Key('archive_restore_${r?.name ?? 'other'}'),
                            onPressed: () => _restore(context, ref, items),
                            child: Text(context.tr('archive.restore')),
                          ),
                        ),
                        GarmentStrip(items: items, categories: cats),
                      ],
                    );
                  }(),
                ],
              const SizedBox(height: AppSpacing.m),
              InfoNote(context.tr('archive.note')),
            ],
          );
        },
      ),
    );
  }

  Future<void> _archive(BuildContext context, WidgetRef ref, Set<String>? initial,
      [ArchiveReason? reason]) async {
    final picked = await pickGarments(
      context,
      title: context.tr('archive.add'),
      initial: initial ?? const {},
    );
    if (picked == null || picked.isEmpty || !context.mounted) return;
    final r = reason ??
        await showModalBottomSheet<ArchiveReason>(
          context: context,
          showDragHandle: true,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final x in [ArchiveReason.season, ArchiveReason.inactive])
                  ListTile(
                    key: Key('archive_reason_${x.name}'),
                    title: Text(ctx.tr(x.labelKey)),
                    onTap: () => Navigator.of(ctx).pop(x),
                  ),
              ],
            ),
          ),
        );
    if (r == null) return;
    await ref.read(wardrobeV2RepositoryProvider).archive(picked, r);
    if (context.mounted) {
      showAppSnack(context, context.tr('archive.done', {'count': picked.length}));
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref, List<GarmentModel> items) async {
    final picked = await pickGarments(
      context,
      title: context.tr('archive.restore'),
      includeArchived: true,
      where: (g) => items.any((x) => x.id == g.id),
    );
    if (picked == null || picked.isEmpty) return;
    await ref.read(wardrobeV2RepositoryProvider).restore(picked);
    if (context.mounted) {
      showAppSnack(context, context.tr('archive.restored', {'count': picked.length}));
    }
  }
}
