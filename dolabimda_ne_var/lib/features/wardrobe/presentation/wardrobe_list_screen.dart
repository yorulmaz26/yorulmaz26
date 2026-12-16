import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/coming_soon_screen.dart';
import '../../../core/design_system/components.dart';
import '../../../core/flags/feature_registry.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/device_prefs.dart';
import '../data/wardrobe_repository.dart';
import '../domain/wardrobe_models.dart';
import 'wardrobe_common.dart';
import 'widgets/garment_image.dart';

/// Ekleme akışının nasıl başlayacağı (alt sayfadan ekleme ekranına aktarılır).
enum AddStart { camera, gallery, noPhoto }

class PendingAddStartNotifier extends Notifier<AddStart?> {
  @override
  AddStart? build() => null;
  void set(AddStart? v) => state = v;
  AddStart? take() {
    final v = state;
    state = null;
    return v;
  }
}

final pendingAddStartProvider =
    NotifierProvider<PendingAddStartNotifier, AddStart?>(
      PendingAddStartNotifier.new,
    );

/// Ekleme seçeneklerini gösteren alt sayfa (dolap, ana sayfa vb. kullanabilir).
Future<void> showAddGarmentSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      void start(AddStart s) {
        Navigator.of(ctx).pop();
        ref.read(pendingAddStartProvider.notifier).set(s);
        context.push('/wardrobe/add');
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('add_camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(ctx.tr('wardrobe.add.camera')),
              onTap: () => start(AddStart.camera),
            ),
            ListTile(
              key: const Key('add_gallery'),
              leading: const Icon(Icons.photo_outlined),
              title: Text(ctx.tr('wardrobe.add.gallery')),
              onTap: () => start(AddStart.gallery),
            ),
            ListTile(
              key: const Key('add_batch'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(ctx.tr('feature.wardrobe_batch')),
              subtitle: Text(ctx.tr('wardrobe.add.batch_hint')),
              onTap: () {
                Navigator.of(ctx).pop();
                context.push('/wardrobe/batch');
              },
            ),
            ListTile(
              key: const Key('add_no_photo'),
              leading: const Icon(Icons.edit_note_rounded),
              title: Text(ctx.tr('wardrobe.add.no_photo')),
              subtitle: Text(ctx.tr('wardrobe.add.no_photo_hint')),
              onTap: () => start(AddStart.noPhoto),
            ),
            const SizedBox(height: AppSpacing.s),
          ],
        ),
      );
    },
  );
}

const _v2WardrobeModules = [
  'wardrobe_archive',
  'wardrobe_capsule',
  'wardrobe_optimize',
  'wardrobe_import',
  'wardrobe_challenges',
];

class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});
  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: ref.read(wardrobeFilterProvider).query,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(wardrobeSeedProvider);
    final garmentsAsync = ref.watch(garmentsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final filter = ref.watch(wardrobeFilterProvider);
    final settings = ref.watch(appSettingsProvider);
    final activeFilters =
        filter.activeCount -
        (filter.categoryId != null ? 1 : 0); // kategori çiplerle gösterilir

    return AppScaffold(
      title: context.tr('tab.wardrobe'),
      subtitle: garmentsAsync.value == null
          ? null
          : context.tr('wardrobe.count', {
              'count': garmentsAsync.value!.where((g) => !g.archived).length,
            }),
      showBack: false,
      padBody: false,
      actions: [
        IconButton(
          key: const Key('wardrobe_filter_button'),
          tooltip: context.tr('common.filter'),
          onPressed: () => context.push('/wardrobe/filter'),
          icon: Badge(
            isLabelVisible: activeFilters > 0,
            label: Text('$activeFilters'),
            child: const Icon(Icons.tune_rounded),
          ),
        ),
      ],
      floatingActionButton: FloatingActionButton(
        key: const Key('add_fab'),
        tooltip: context.tr('feature.wardrobe_add'),
        onPressed: () => showAddGarmentSheet(context, ref),
        child: const Icon(Icons.add_rounded),
      ),
      body: garmentsAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(garmentsProvider)),
        data: (all) {
          final names = {for (final c in cats) c.id: categoryLabel(context, c)};
          final visible = WardrobeRepository.applyFilter(
            all,
            filter,
            categoryNames: names,
          );
          final hasAny = all.isNotEmpty;
          return CustomScrollView(
            key: const Key('wardrobe_scroll'),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                sliver: SliverList.list(
                  children: [
                    const SizedBox(height: AppSpacing.s),
                    const _WardrobeSelector(),
                    const SizedBox(height: AppSpacing.s),
                    if (hasAny)
                      TextField(
                        key: const Key('wardrobe_search'),
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        onChanged: (v) => ref
                            .read(wardrobeFilterProvider.notifier)
                            .setQuery(v),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search_rounded),
                          hintText: context.tr('wardrobe.search_hint'),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: context.tr('common.clear'),
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _search.clear();
                                    ref
                                        .read(wardrobeFilterProvider.notifier)
                                        .setQuery('');
                                  },
                                ),
                        ),
                      ),
                  ],
                ),
              ),
              if (hasAny)
                SliverToBoxAdapter(
                  child: _CategoryChips(
                    categories: cats,
                    selected: filter.categoryId,
                    profile: settings.look,
                    detailed: settings.density == LookDensity.detailed,
                  ),
                ),
              if (!hasAny)
                const SliverToBoxAdapter(child: _StarterGuide())
              else if (visible.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: context.tr('wardrobe.no_match.title'),
                      message: context.tr('wardrobe.no_match.message'),
                      actionLabel: context.tr('wardrobe.filter.clear_all'),
                      onAction: () {
                        _search.clear();
                        ref
                            .read(wardrobeFilterProvider.notifier)
                            .set(const GarmentFilter());
                      },
                    ),
                  ),
                )
              else
                _GarmentGrid(items: visible, categories: cats),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                sliver: SliverToBoxAdapter(child: _WardrobeTools()),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.xxl * 2),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WardrobeSelector extends ConsumerWidget {
  const _WardrobeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wardrobes = ref.watch(_wardrobesProvider).value ?? const [];
    final p = AppTokens.of(context).palette;
    String name(String n) =>
        n == 'default' ? context.tr('wardrobe.default_name') : n;
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          label: context.tr('wardrobe.selector_label'),
          child: InputChip(
            key: const Key('wardrobe_selector'),
            avatar: Icon(Icons.checkroom_outlined, color: p.primary),
            label: Text(
              wardrobes.isEmpty
                  ? context.tr('wardrobe.default_name')
                  : name(wardrobes.first.name),
            ),
            selected: true,
            showCheckmark: false,
            onPressed: () {},
          ),
        ),
        ActionChip(
          key: const Key('wardrobe_locations'),
          avatar: const Icon(Icons.place_outlined),
          label: Text(
            '${context.tr('feature.wardrobe_locations')} · ${context.tr('common.coming_soon')}',
          ),
          onPressed: () => context.push('/wardrobe/locations'),
        ),
      ],
    );
  }
}

final _wardrobesProvider = StreamProvider((ref) {
  ref.watch(wardrobeSeedProvider);
  return ref.watch(wardrobeRepositoryProvider).watchWardrobes();
});

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.profile,
    required this.detailed,
  });
  final List<CategoryInfo> categories;
  final String? selected;
  final LookProfile profile;
  final bool detailed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordered = orderCategoriesFor(categories, profile);
    final tops = ordered.where((c) => c.isTopLevel).toList();
    final list = <CategoryInfo>[];
    for (final t in tops) {
      list.add(t);
      if (detailed) {
        list.addAll(ordered.where((c) => c.parentId == t.id));
      }
    }
    // Sade görünümde seçili bir alt kategori varsa yine görünür kalsın.
    if (!detailed && selected != null && !list.any((c) => c.id == selected)) {
      final sel = categories.where((c) => c.id == selected);
      list.insertAll(0, sel);
    }
    final notifier = ref.read(wardrobeFilterProvider.notifier);
    return SizedBox(
      height: AppSizes.minTouchTarget + AppSpacing.m,
      child: ListView(
        key: const Key('category_chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s,
        ),
        children: [
          ChoiceChip(
            label: Text(context.tr('wardrobe.category.all')),
            selected: selected == null,
            onSelected: (_) => notifier.setCategory(null),
          ),
          for (final c in list) ...[
            const SizedBox(width: AppSpacing.s),
            ChoiceChip(
              key: Key('chip_${c.id}'),
              label: Text(categoryLabel(context, c)),
              selected: selected == c.id,
              onSelected: (on) => notifier.setCategory(on ? c.id : null),
            ),
          ],
        ],
      ),
    );
  }
}

class _GarmentGrid extends StatelessWidget {
  const _GarmentGrid({required this.items, required this.categories});
  final List<GarmentModel> items;
  final List<CategoryInfo> categories;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final cols = AppSizes.gridColumns(width);
        final tileW =
            (width - AppSpacing.m * 2 - AppSpacing.s * (cols - 1)) / cols;
        final extent =
            tileW / AppSizes.garmentAspect +
            scaler.scale(20) +
            AppSpacing.s * 2;
        return SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.s,
          ),
          sliver: SliverGrid(
            key: const Key('wardrobe_grid'),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: AppSpacing.s,
              mainAxisSpacing: AppSpacing.s,
              mainAxisExtent: extent,
            ),
            delegate: SliverChildBuilderDelegate(
              (ctx, i) =>
                  GarmentTile(garment: items[i], categories: categories),
              childCount: items.length,
            ),
          ),
        );
      },
    );
  }
}

/// Izgaradaki kıyafet kartı (diğer özellikler de kullanabilir).
class GarmentTile extends StatelessWidget {
  const GarmentTile({
    super.key,
    required this.garment,
    required this.categories,
    this.onTap,
    this.selected = false,
  });
  final GarmentModel garment;
  final List<CategoryInfo> categories;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final g = garment;
    final p = AppTokens.of(context).palette;
    final title = garmentTitle(context, g, categories);
    final parts = <String>[
      title,
      if (g.favorite) context.tr('common.favorite'),
      if (g.status != GarmentStatus.clean) context.tr(g.status.labelKey),
      if (g.archived) context.tr('wardrobe.archived'),
    ];
    return Semantics(
      key: Key('garment_tile_${g.id}'),
      button: true,
      selected: selected,
      label: parts.join(', '),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadius.smAll,
        onTap: onTap ?? () => context.push('/wardrobe/item/${g.id}'),
        child: Container(
          decoration: selected
              ? BoxDecoration(
                  borderRadius: AppRadius.smAll,
                  border: Border.all(color: p.primary, width: 3),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  GarmentImage(
                    relativePath: g.photo?.thumbPath,
                    slot: slotOf(categories, g.categoryId),
                  ),
                  if (g.favorite)
                    PositionedDirectional(
                      top: AppSpacing.xs,
                      end: AppSpacing.xs,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: p.surface,
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 16,
                          color: p.primary,
                        ),
                      ),
                    ),
                  if (g.status != GarmentStatus.clean)
                    PositionedDirectional(
                      bottom: AppSpacing.xs,
                      start: AppSpacing.xs,
                      end: AppSpacing.xs,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StatusBadge(g.status),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarterGuide extends ConsumerWidget {
  const _StarterGuide();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final p = AppTokens.of(context).palette;
    Widget step(int n, String key) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: p.primaryContainer,
            child: Text(
              '$n',
              style: t.labelLarge?.copyWith(color: p.onPrimaryContainer),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(child: Text(context.tr(key), style: t.bodyMedium)),
        ],
      ),
    );
    return Padding(
      key: const Key('wardrobe_starter_guide'),
      padding: const EdgeInsets.all(AppSpacing.m),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.checkroom_outlined,
              size: AppSizes.iconXl,
              color: p.primary,
            ),
            const SizedBox(height: AppSpacing.s),
            Semantics(
              header: true,
              child: Text(
                context.tr('wardrobe.empty.title'),
                style: t.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              context.tr('wardrobe.empty.message'),
              style: t.bodyMedium?.copyWith(color: p.textSecondary),
            ),
            const SizedBox(height: AppSpacing.m),
            step(1, 'wardrobe.empty.step1'),
            step(2, 'wardrobe.empty.step2'),
            step(3, 'wardrobe.empty.step3'),
            const SizedBox(height: AppSpacing.m),
            AppButton(
              key: const Key('starter_add'),
              expand: true,
              icon: Icons.add_a_photo_outlined,
              label: context.tr('feature.wardrobe_add'),
              onPressed: () => showAddGarmentSheet(context, ref),
            ),
            const SizedBox(height: AppSpacing.s),
            AppButton(
              expand: true,
              kind: AppButtonKind.secondary,
              icon: Icons.photo_library_outlined,
              label: context.tr('feature.wardrobe_batch'),
              onPressed: () => context.push('/wardrobe/batch'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WardrobeTools extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reg = ref.watch(featureRegistryProvider);
    FeatureCard card(String id) {
      final d = reg.byId(id);
      final avail = reg.availabilityOf(id);
      return FeatureCard(
        key: Key('wardrobe_tool_$id'),
        icon: AppIcon.of(d.iconToken),
        label: context.tr(d.labelKey),
        comingSoon: avail != FeatureAvailability.available,
        onTap: () => context.push(d.route),
      );
    }

    final ids = ['wardrobe_care_basic', ..._v2WardrobeModules];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(context.tr('wardrobe.tools')),
        LayoutBuilder(
          builder: (ctx, c) {
            final cols = (c.maxWidth / AppSizes.featureCardMinWidth)
                .floor()
                .clamp(2, 4);
            final w = (c.maxWidth - AppSpacing.s * (cols - 1)) / cols;
            return Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                for (final id in ids) SizedBox(width: w, child: card(id)),
              ],
            );
          },
        ),
      ],
    );
  }
}
