import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/device_prefs.dart';
import '../data/wardrobe_repository.dart';
import '../domain/color_rules.dart';
import '../domain/wardrobe_models.dart';
import 'wardrobe_common.dart';

class WardrobeFilterScreen extends ConsumerStatefulWidget {
  const WardrobeFilterScreen({super.key});
  @override
  ConsumerState<WardrobeFilterScreen> createState() =>
      _WardrobeFilterScreenState();
}

class _WardrobeFilterScreenState extends ConsumerState<WardrobeFilterScreen> {
  late GarmentFilter _f;

  @override
  void initState() {
    super.initState();
    _f = ref.read(wardrobeFilterProvider);
  }

  void _apply() {
    ref.read(wardrobeFilterProvider.notifier).set(_f);
    final r = GoRouter.of(context);
    if (r.canPop()) {
      r.pop();
    } else {
      r.go('/wardrobe');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final look = ref.watch(appSettingsProvider).look;
    final ordered = orderCategoriesFor(cats, look);
    return AppScaffold(
      title: context.tr('feature.wardrobe_filter'),
      actions: [
        TextButton(
          key: const Key('filter_clear'),
          onPressed: () => setState(() => _f = GarmentFilter(query: _f.query)),
          child: Text(context.tr('common.clear')),
        ),
      ],
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.m),
              children: [
                const SizedBox(height: AppSpacing.s),
                BrandPhoto(BrandPhotos.byFeature['wardrobe_filter']!,
                    aspectRatio: 2.6, maxHeightFactor: 0.16),
                SectionHeader(context.tr('wardrobe.form.category')),
                DropdownButtonFormField<String?>(
                  key: const Key('filter_category'),
                  initialValue: cats.any((c) => c.id == _f.categoryId)
                      ? _f.categoryId
                      : null,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(context.tr('wardrobe.category.all')),
                    ),
                    for (final c in ordered)
                      DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(
                          c.isTopLevel
                              ? categoryLabel(context, c)
                              : '  · ${categoryLabel(context, c)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(
                    () => _f = v == null
                        ? _f.copyWith(clearCategory: true)
                        : _f.copyWith(categoryId: v),
                  ),
                ),
                SectionHeader(context.tr('wardrobe.filter.color_family')),
                ChoiceWrap<ColorFamily>(
                  values: ColorFamily.values,
                  selected: {
                    for (final f in ColorFamily.values)
                      if (_f.colors.contains(f.name)) f,
                  },
                  label: (v) => context.tr(v.labelKey),
                  onChanged: (s) => setState(
                    () =>
                        _f = _f.copyWith(colors: s.map((e) => e.name).toSet()),
                  ),
                ),
                SectionHeader(context.tr('wardrobe.form.seasons')),
                ChoiceWrap<Season>(
                  values: Season.values,
                  selected: _f.seasons,
                  label: (v) => context.tr(v.labelKey),
                  onChanged: (s) =>
                      setState(() => _f = _f.copyWith(seasons: s)),
                ),
                SectionHeader(context.tr('wardrobe.form.status')),
                ChoiceWrap<GarmentStatus>(
                  key: const Key('filter_status'),
                  values: GarmentStatus.values,
                  selected: _f.statuses,
                  label: (v) => context.tr(v.labelKey),
                  onChanged: (s) =>
                      setState(() => _f = _f.copyWith(statuses: s)),
                ),
                const SizedBox(height: AppSpacing.s),
                SwitchListTile(
                  key: const Key('filter_favorites'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('wardrobe.filter.favorites_only')),
                  value: _f.favoritesOnly,
                  onChanged: (v) =>
                      setState(() => _f = _f.copyWith(favoritesOnly: v)),
                ),
                SwitchListTile(
                  key: const Key('filter_archived'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('wardrobe.filter.include_archived')),
                  value: _f.includeArchived,
                  onChanged: (v) =>
                      setState(() => _f = _f.copyWith(includeArchived: v)),
                ),
                SectionHeader(context.tr('wardrobe.filter.sort')),
                RadioGroup<GarmentSort>(
                  groupValue: _f.sort,
                  onChanged: (v) => setState(() => _f = _f.copyWith(sort: v)),
                  child: Column(
                    children: [
                      for (final s in GarmentSort.values)
                        RadioListTile<GarmentSort>(
                          contentPadding: EdgeInsets.zero,
                          value: s,
                          title: Text(context.tr('wardrobe.sort.${s.name}')),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              child: AppButton(
                key: const Key('filter_apply'),
                expand: true,
                label: context.tr('common.apply'),
                onPressed: _apply,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
