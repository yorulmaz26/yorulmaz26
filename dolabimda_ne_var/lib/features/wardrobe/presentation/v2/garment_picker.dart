import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../data/wardrobe_repository.dart';
import '../../domain/wardrobe_models.dart';
import '../wardrobe_list_screen.dart' show GarmentTile;

/// Çoklu kıyafet seçimi (tam ekran). Seçilen kimlikleri döndürür; iptalde null.
Future<Set<String>?> pickGarments(
  BuildContext context, {
  required String title,
  Set<String> initial = const {},
  bool includeArchived = false,
  bool Function(GarmentModel g)? where,
  int? max,
}) {
  return Navigator.of(context).push<Set<String>>(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _GarmentPicker(
      title: title,
      initial: initial,
      includeArchived: includeArchived,
      where: where,
      max: max,
    ),
  ));
}

class _GarmentPicker extends ConsumerStatefulWidget {
  const _GarmentPicker({
    required this.title,
    required this.initial,
    required this.includeArchived,
    this.where,
    this.max,
  });
  final String title;
  final Set<String> initial;
  final bool includeArchived;
  final bool Function(GarmentModel g)? where;
  final int? max;

  @override
  ConsumerState<_GarmentPicker> createState() => _GarmentPickerState();
}

class _GarmentPickerState extends ConsumerState<_GarmentPicker> {
  late final Set<String> _sel = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(garmentsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    return AppScaffold(
      title: widget.title,
      subtitle: context.tr('picker.selected', {'count': _sel.length}),
      actions: [
        TextButton(
          key: const Key('picker_done'),
          onPressed: () => Navigator.of(context).pop(_sel),
          child: Text(context.tr('common.done')),
        ),
      ],
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(garmentsProvider)),
        data: (all) {
          final items = all
              .where((g) => widget.includeArchived || !g.archived)
              .where((g) => widget.where?.call(g) ?? true)
              .toList();
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.checkroom_outlined,
              title: context.tr('picker.empty'),
            );
          }
          return LayoutBuilder(builder: (ctx, c) {
            final cols = (c.maxWidth / 110).floor().clamp(3, 6);
            return GridView.builder(
              key: const Key('picker_grid'),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: AppSpacing.s,
                mainAxisSpacing: AppSpacing.s,
                childAspectRatio: AppSizes.garmentAspect * 0.85,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final g = items[i];
                final on = _sel.contains(g.id);
                return GarmentTile(
                  key: Key('pick_${g.id}'),
                  garment: g,
                  categories: cats,
                  selected: on,
                  onTap: () => setState(() {
                    if (on) {
                      _sel.remove(g.id);
                    } else if (widget.max == null || _sel.length < widget.max!) {
                      _sel.add(g.id);
                    } else {
                      showAppSnack(context,
                          context.tr('picker.max', {'count': widget.max!}));
                    }
                  }),
                );
              },
            );
          });
        },
      ),
    );
  }
}

/// Küçük, yatay kıyafet şeridi (sadece görüntüleme).
class GarmentStrip extends StatelessWidget {
  const GarmentStrip({
    super.key,
    required this.items,
    required this.categories,
    this.onTap,
    this.width = 92,
  });
  final List<GarmentModel> items;
  final List<CategoryInfo> categories;
  final void Function(GarmentModel g)? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: width / AppSizes.garmentAspect +
          MediaQuery.textScalerOf(context).scale(20) +
          AppSpacing.s * 2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
        itemBuilder: (_, i) => SizedBox(
          width: width,
          child: GarmentTile(
            garment: items[i],
            categories: categories,
            onTap: onTap == null ? null : () => onTap!(items[i]),
          ),
        ),
      ),
    );
  }
}
