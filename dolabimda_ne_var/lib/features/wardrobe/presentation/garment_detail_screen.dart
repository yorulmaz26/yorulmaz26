import '../../profile/data/user_prefs_repository.dart' show garmentMaterialKeys;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../data/photo_pipeline.dart';
import '../data/wardrobe_repository.dart';
import '../domain/wardrobe_models.dart';
import '../data/wardrobe_v2_repository.dart' show locationsProvider;
import 'v2/locations_screen.dart' show locationNameFor;
import 'wardrobe_common.dart';
import 'widgets/garment_image.dart';

final _wearHistoryProvider = StreamProvider.family<List<WearEvent>, String>((
  ref,
  id,
) {
  return ref.watch(wardrobeRepositoryProvider).watchWearHistory(id);
});

class GarmentDetailScreen extends ConsumerWidget {
  const GarmentDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(garmentProvider(id));
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    return async.when(
      loading: () => AppScaffold(
        title: context.tr('feature.wardrobe_item'),
        body: const LoadingState(),
      ),
      error: (e, _) => AppScaffold(
        title: context.tr('feature.wardrobe_item'),
        body: ErrorState(onRetry: () => ref.invalidate(garmentProvider(id))),
      ),
      data: (g) {
        if (g == null) {
          return AppScaffold(
            title: context.tr('feature.wardrobe_item'),
            body: EmptyState(
              key: const Key('garment_not_found'),
              icon: Icons.search_off_rounded,
              title: context.tr('wardrobe.not_found'),
              message: context.tr('wardrobe.not_found_message'),
              actionLabel: context.tr('tab.wardrobe'),
              onAction: () => context.go('/wardrobe'),
            ),
          );
        }
        return _Detail(garment: g, categories: cats);
      },
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.garment, required this.categories});
  final GarmentModel garment;
  final List<CategoryInfo> categories;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(wardrobeRepositoryProvider);
    final usage = await repo.outfitUsageCount(garment.id);
    if (!context.mounted) return;
    final ok = await confirmDialog(
      context,
      title: context.tr('wardrobe.delete.title'),
      message: usage > 0
          ? context.tr('wardrobe.delete.message_used', {'count': usage})
          : context.tr('wardrobe.delete.message'),
      confirmLabel: context.tr('common.delete'),
      destructive: true,
    );
    if (!ok) return;
    final files = await repo.delete(garment.id);
    await ref.read(photoStoreProvider).deleteRelative(files);
    if (!context.mounted) return;
    showAppSnack(context, context.tr('common.deleted'));
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go('/wardrobe');
    }
  }

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    GarmentStatus next,
  ) async {
    try {
      await ref.read(wardrobeRepositoryProvider).setStatus(garment.id, next);
      if (context.mounted) {
        announce(
          context,
          context.tr('wardrobe.status.changed', {
            'status': context.tr(next.labelKey),
          }),
        );
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnack(context, context.tr('wardrobe.status.invalid'));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = garment;
    final t = Theme.of(context).textTheme;
    final p = AppTokens.of(context).palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = garmentTitle(context, g, categories);
    final repo = ref.read(wardrobeRepositoryProvider);
    final history = ref.watch(_wearHistoryProvider(g.id));
    final locations = ref.watch(locationsProvider).value ?? const [];

    String? catText() {
      final main = categoryLabelById(context, categories, g.categoryId);
      if (g.subcategoryId == null) return main;
      return '$main › ${categoryLabelById(context, categories, g.subcategoryId)}';
    }

    final fields = <(String, String)>[
      (context.tr('wardrobe.form.category'), catText() ?? ''),
      if (g.brand != null) (context.tr('wardrobe.form.brand'), g.brand!),
      if (g.size != null)
        (
          context.tr('wardrobe.form.size'),
          g.sizeSystem == null ? g.size! : '${g.size!} (${g.sizeSystem})',
        ),
      if (g.material != null) (context.tr('garment2.material'),
            garmentMaterialKeys.contains(g.material) ? context.tr('style2.material.${g.material}') : g.material!),
      if (g.careSymbols.isNotEmpty || g.careNote != null)
        (
          context.tr('care2.label'),
          [
            ...g.careSymbols.map((s) => context.tr('care2.symbol.$s')),
            ?g.careNote,
          ].join(' · '),
        ),
      if (g.pattern != null)
        (context.tr('wardrobe.form.pattern'), context.tr(g.pattern!.labelKey)),
      if (g.seasons.isNotEmpty)
        (
          context.tr('wardrobe.form.seasons'),
          g.seasons.map((s) => context.tr(s.labelKey)).join(', '),
        ),
      if (g.occasions.isNotEmpty)
        (
          context.tr('wardrobe.form.occasions'),
          g.occasions.map((s) => context.tr(s.labelKey)).join(', '),
        ),
      if (g.priceMinor != null && g.currency != null)
        (
          context.tr('wardrobe.form.price'),
          Money(g.priceMinor!, g.currency!).format(locale),
        ),
      if (g.purchaseDate != null)
        (
          context.tr('wardrobe.form.purchase_date'),
          DateFormat.yMMMd(locale).format(parseLocalDateKey(g.purchaseDate!)),
        ),
      if (locationNameFor(context, locations, g.wardrobeId) case final l?
          when locations.length > 1)
        (context.tr('garment2.location'), l),
      if (g.location != null)
        (context.tr('wardrobe.form.location'), g.location!),
      if (g.archived && g.archiveReason != null)
        (
          context.tr('archive.reason'),
          context.tr('archive.reason.${g.archiveReason}'),
        ),
      if (g.note != null) (context.tr('wardrobe.form.note'), g.note!),
    ];

    return AppScaffold(
      title: title,
      actions: [
        IconButton(
          key: const Key('detail_favorite'),
          tooltip: context.tr(
            g.favorite ? 'wardrobe.favorite.remove' : 'wardrobe.favorite.add',
          ),
          icon: Icon(
            g.favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          ),
          onPressed: () => repo.setFavorite(g.id, !g.favorite),
        ),
        IconButton(
          key: const Key('detail_edit'),
          tooltip: context.tr('common.edit'),
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.push('/wardrobe/item/${g.id}/edit'),
        ),
        PopupMenuButton<String>(
          key: const Key('detail_menu'),
          tooltip: context.tr('wardrobe.more'),
          onSelected: (v) {
            if (v == 'archive') repo.setArchived(g.id, !g.archived);
            if (v == 'delete') _delete(context, ref);
          },
          itemBuilder: (ctx) => [
            PopupMenuItem(
              value: 'archive',
              child: Text(
                ctx.tr(g.archived ? 'wardrobe.unarchive' : 'wardrobe.archive'),
              ),
            ),
            PopupMenuItem(
              key: const Key('detail_delete'),
              value: 'delete',
              child: Text(ctx.tr('common.delete')),
            ),
          ],
        ),
      ],
      body: ListView(
        key: const Key('garment_detail'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: GarmentImage(
                relativePath: g.photo?.filePath,
                slot: slotOf(categories, g.categoryId),
                radius: AppRadius.md,
                fit: BoxFit.contain,
                cacheWidth: 1000,
                semanticLabel: title,
              ),
            ),
          ),
          if (g.archived)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s),
              child: Text(
                context.tr('wardrobe.archived_note'),
                textAlign: TextAlign.center,
                style: t.bodySmall,
              ),
            ),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: context.tr('wardrobe.detail.wear_count'),
                  value: '${g.wearCount}',
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: _Stat(
                  label: context.tr('wardrobe.form.status'),
                  value: context.tr(g.status.labelKey),
                ),
              ),
            ],
          ),
          if (g.colors.isNotEmpty) ...[
            SectionHeader(context.tr('wardrobe.form.colors')),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [for (final h in g.colors) ColorDot(h, size: 28)],
            ),
          ],
          SectionHeader(context.tr('wardrobe.detail.change_status')),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in GarmentStatus.values)
                if (s != g.status)
                  ActionChip(
                    key: Key('status_${s.name}'),
                    label: Text(
                      context.tr('wardrobe.status.move_to', {
                        'status': context.tr(s.labelKey),
                      }),
                    ),
                    onPressed: g.status.canMoveTo(s)
                        ? () => _setStatus(context, ref, s)
                        : null,
                  ),
            ],
          ),
          SectionHeader(context.tr('wardrobe.detail.info')),
          for (final (k, v) in fields)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k, style: t.bodySmall),
                    Text(v, style: t.bodyLarge),
                  ],
                ),
              ),
            ),
          SectionHeader(context.tr('tab.outfits')),
          AppButton(
            key: const Key('detail_create_outfit'),
            expand: true,
            icon: Icons.library_add_outlined,
            label: context.tr('wardrobe.detail.create_outfit'),
            onPressed: () => context.push('/outfits/create?garment=${g.id}'),
          ),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            key: const Key('detail_suggest'),
            expand: true,
            kind: AppButtonKind.secondary,
            icon: Icons.auto_fix_high_outlined,
            label: context.tr('wardrobe.detail.suggest'),
            onPressed: () =>
                context.push('/outfits/suggest/basic?garment=${g.id}'),
          ),
          SectionHeader(context.tr('wardrobe.detail.wear_history')),
          history.when(
            loading: () => const SizedBox(height: 48, child: LoadingState()),
            error: (e, _) => Text(context.tr('state.error.message')),
            data: (events) => events.isEmpty
                ? Text(
                    context.tr('wardrobe.detail.never_worn'),
                    style: t.bodyMedium?.copyWith(color: p.textSecondary),
                  )
                : Column(
                    children: [
                      for (final e in events.take(30))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_available_outlined),
                          title: Text(
                            DateFormat.yMMMEd(locale)
                                .format(parseLocalDateKey(e.localDate)),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      semanticLabel: '$label: $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.bodySmall, maxLines: 2),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: t.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
