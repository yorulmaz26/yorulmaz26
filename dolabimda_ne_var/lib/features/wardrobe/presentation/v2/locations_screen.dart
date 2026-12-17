import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/brand.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../data/wardrobe_repository.dart';
import '../../data/wardrobe_v2_repository.dart';
import '../../domain/wardrobe_models.dart';
import '../../domain/wardrobe_v2_models.dart';
import 'garment_picker.dart';

/// Konumun görünen adı (varsayılan dolap yerelleştirilir).
String locationName(BuildContext context, LocationInfo l) =>
    l.name == 'default' ? context.tr('wardrobe.default_name') : l.name;

IconData locationIcon(LocationKind k) => switch (k) {
      LocationKind.closet => Icons.door_sliding_outlined,
      LocationKind.home => Icons.home_work_outlined,
      LocationKind.storage => Icons.inventory_2_outlined,
    };

/// Seçili konum filtresi (null = tüm konumlar). Dolap listesi de kullanır.
final selectedLocationProvider =
    NotifierProvider<SelectedLocation, String?>(SelectedLocation.new);

class SelectedLocation extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

/// /wardrobe/locations — birden fazla dolap/ev/saklama konumu.
class LocationsScreen extends ConsumerWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(locationsProvider);
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.wardrobe_locations'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('location_add'),
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(context.tr('locations.add')),
      ),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(locationsProvider)),
        data: (list) => ListView(
          key: const Key('locations_list'),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl * 2),
          children: [
            const SizedBox(height: AppSpacing.s),
            BrandPhoto(BrandPhotos.byFeature['wardrobe_locations']!,
                aspectRatio: 2.6, maxHeightFactor: 0.16),
            const SizedBox(height: AppSpacing.m),
            Text(context.tr('locations.intro'), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            for (var i = 0; i < list.length; i++)
              _LocationTile(
                loc: list[i],
                canUp: i > 1,
                canDown: i > 0 && i < list.length - 1,
                onMove: (delta) async {
                  final ids = [for (final l in list) l.id];
                  final j = i + delta;
                  final tmp = ids[i];
                  ids[i] = ids[j];
                  ids[j] = tmp;
                  await ref.read(wardrobeV2RepositoryProvider).reorder(ids);
                },
                onEdit: () => _edit(context, ref, list[i]),
                onDelete: () => _delete(context, ref, list[i], list),
                onAssign: () => _assign(context, ref, list[i]),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, LocationInfo? l) async {
    final res = await showDialog<(String, LocationKind, String)>(
      context: context,
      builder: (_) => _LocationDialog(initial: l),
    );
    if (res == null) return;
    final repo = ref.read(wardrobeV2RepositoryProvider);
    if (l == null) {
      await repo.addLocation(res.$1, kind: res.$2, note: res.$3);
    } else {
      await repo.updateLocation(l.id,
          name: l.isDefault && res.$1.trim().isEmpty ? null : res.$1,
          kind: res.$2,
          note: res.$3);
    }
    if (context.mounted) showAppSnack(context, context.tr('common.saved'));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, LocationInfo l,
      List<LocationInfo> all) async {
    final def = all.firstWhere((x) => x.isDefault);
    final ok = await confirmDialog(
      context,
      title: context.tr('locations.delete.title'),
      message: context.tr('locations.delete.body', {
        'count': l.itemCount,
        'target': locationName(context, def),
      }),
      confirmLabel: context.tr('common.delete'),
      destructive: true,
    );
    if (!ok) return;
    final moved =
        await ref.read(wardrobeV2RepositoryProvider).deleteLocation(l.id);
    if (ref.read(selectedLocationProvider) == l.id) {
      ref.read(selectedLocationProvider.notifier).set(null);
    }
    if (context.mounted) {
      showAppSnack(context, context.tr('locations.deleted', {'count': moved}));
    }
  }

  Future<void> _assign(BuildContext context, WidgetRef ref, LocationInfo l) async {
    final all = await ref.read(wardrobeRepositoryProvider).all(includeArchived: true);
    if (!context.mounted) return;
    final current = {for (final g in all) if (g.wardrobeId == l.id) g.id};
    final picked = await pickGarments(
      context,
      title: context.tr('locations.assign.title', {'name': locationName(context, l)}),
      initial: current,
      includeArchived: true,
    );
    if (picked == null) return;
    final added = picked.difference(current);
    if (added.isEmpty) return;
    await ref.read(wardrobeV2RepositoryProvider).moveGarments(added, l.id);
    if (context.mounted) {
      showAppSnack(context, context.tr('locations.assigned', {'count': added.length}));
    }
  }
}

class _LocationTile extends ConsumerWidget {
  const _LocationTile({
    required this.loc,
    required this.canUp,
    required this.canDown,
    required this.onMove,
    required this.onEdit,
    required this.onDelete,
    required this.onAssign,
  });
  final LocationInfo loc;
  final bool canUp, canDown;
  final ValueChanged<int> onMove;
  final VoidCallback onEdit, onDelete, onAssign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garments = (ref.watch(garmentsProvider).value ?? const <GarmentModel>[])
        .where((g) => g.wardrobeId == loc.id && !g.archived)
        .toList();
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        key: Key('location_${loc.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(locationIcon(loc.kind)),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(locationName(context, loc), style: t.titleMedium),
                      Text(
                        '${context.tr(loc.kind.labelKey)} · ${context.tr('wardrobe.count', {'count': loc.itemCount})}'
                        '${loc.isDefault ? ' · ${context.tr('locations.default')}' : ''}',
                        style: t.bodySmall,
                      ),
                      if (loc.note != null) Text(loc.note!, style: t.bodySmall),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  key: Key('location_menu_${loc.id}'),
                  tooltip: context.tr('common.edit'),
                  onSelected: (v) => switch (v) {
                    'edit' => onEdit(),
                    'assign' => onAssign(),
                    'up' => onMove(-1),
                    'down' => onMove(1),
                    'delete' => onDelete(),
                    _ => null,
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(context.tr('common.edit'))),
                    PopupMenuItem(
                        value: 'assign', child: Text(context.tr('locations.assign'))),
                    if (canUp)
                      PopupMenuItem(value: 'up', child: Text(context.tr('locations.move_up'))),
                    if (canDown)
                      PopupMenuItem(
                          value: 'down', child: Text(context.tr('locations.move_down'))),
                    if (!loc.isDefault)
                      PopupMenuItem(
                          value: 'delete', child: Text(context.tr('common.delete'))),
                  ],
                ),
              ],
            ),
            if (garments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s),
              GarmentStrip(items: garments.take(12).toList(), categories: cats, width: 72),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: Key('location_show_${loc.id}'),
                onPressed: () {
                  ref.read(selectedLocationProvider.notifier).set(loc.id);
                  Navigator.of(context).maybePop();
                },
                icon: const Icon(Icons.filter_alt_outlined),
                label: Text(context.tr('locations.show_in_wardrobe')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationDialog extends StatefulWidget {
  const _LocationDialog({this.initial});
  final LocationInfo? initial;
  @override
  State<_LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<_LocationDialog> {
  late final _name = TextEditingController(
      text: widget.initial == null || widget.initial!.name == 'default'
          ? ''
          : widget.initial!.name);
  late final _note = TextEditingController(text: widget.initial?.note ?? '');
  late LocationKind _kind = widget.initial?.kind ?? LocationKind.closet;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDefault = widget.initial?.isDefault ?? false;
    return AlertDialog(
      title: Text(context.tr(widget.initial == null ? 'locations.add' : 'common.edit')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('location_name'),
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: context.tr('locations.name'),
                hintText: isDefault ? context.tr('wardrobe.default_name') : null,
                errorText: _error,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Wrap(
              spacing: AppSpacing.s,
              children: [
                for (final k in LocationKind.values)
                  ChoiceChip(
                    key: Key('location_kind_${k.name}'),
                    avatar: Icon(locationIcon(k), size: 18),
                    label: Text(context.tr(k.labelKey)),
                    selected: _kind == k,
                    onSelected: (_) => setState(() => _kind = k),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            TextField(
              controller: _note,
              decoration: InputDecoration(
                labelText: '${context.tr('wardrobe.form.note')} (${context.tr('common.optional')})',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('common.cancel')),
        ),
        FilledButton(
          key: const Key('location_save'),
          onPressed: () {
            if (_name.text.trim().isEmpty && !isDefault) {
              setState(() => _error = context.tr('common.required'));
              return;
            }
            Navigator.of(context).pop((_name.text, _kind, _note.text));
          },
          child: Text(context.tr('common.save')),
        ),
      ],
    );
  }
}

/// Dolap listesinde konum seçici (filtre). Tüm konumlar veya tek konum.
class LocationFilterChip extends ConsumerWidget {
  const LocationFilterChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locs = ref.watch(locationsProvider).value ?? const <LocationInfo>[];
    final sel = ref.watch(selectedLocationProvider);
    final current = locs.where((l) => l.id == sel).firstOrNull;
    final p = AppTokens.of(context).palette;
    return Semantics(
      label: context.tr('wardrobe.selector_label'),
      child: InputChip(
        key: const Key('wardrobe_selector'),
        avatar: Icon(
          current == null ? Icons.checkroom_outlined : locationIcon(current.kind),
          color: p.primary,
        ),
        label: Text(current == null
            ? context.tr('locations.all')
            : locationName(context, current)),
        selected: current != null,
        showCheckmark: false,
        onDeleted: current == null
            ? null
            : () => ref.read(selectedLocationProvider.notifier).set(null),
        onPressed: () async {
          final picked = await showModalBottomSheet<String>(
            context: context,
            showDragHandle: true,
            builder: (ctx) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    key: const Key('location_pick_all'),
                    leading: const Icon(Icons.all_inclusive_rounded),
                    title: Text(ctx.tr('locations.all')),
                    selected: sel == null,
                    onTap: () => Navigator.of(ctx).pop(''),
                  ),
                  for (final l in locs)
                    ListTile(
                      key: Key('location_pick_${l.id}'),
                      leading: Icon(locationIcon(l.kind)),
                      title: Text(locationName(ctx, l)),
                      subtitle: Text(ctx.tr('wardrobe.count', {'count': l.itemCount})),
                      selected: sel == l.id,
                      onTap: () => Navigator.of(ctx).pop(l.id),
                    ),
                ],
              ),
            ),
          );
          if (picked == null) return;
          ref.read(selectedLocationProvider.notifier).set(picked.isEmpty ? null : picked);
        },
      ),
    );
  }
}

/// Konum adını kıyafet kimliğinden bulmak için (detay ekranı vb.).
String? locationNameFor(BuildContext context, List<LocationInfo> locs, String wardrobeId) {
  final l = locs.where((x) => x.id == wardrobeId).firstOrNull;
  return l == null ? null : locationName(context, l);
}

/// Kıyafet için konum seçim satırı (düzenleyicide kullanılır).
class LocationDropdown extends ConsumerWidget {
  const LocationDropdown({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locs = ref.watch(locationsProvider).value ?? const <LocationInfo>[];
    if (locs.length < 2) return const SizedBox.shrink();
    final v = locs.any((l) => l.id == value) ? value : locs.first.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: DropdownButtonFormField<String>(
        key: const Key('garment_location'),
        initialValue: v,
        isExpanded: true,
        decoration: InputDecoration(labelText: context.tr('garment2.location')),
        items: [
          for (final l in locs)
            DropdownMenuItem(
              value: l.id,
              child: Row(children: [
                Icon(locationIcon(l.kind), size: 18),
                const SizedBox(width: AppSpacing.s),
                Flexible(child: Text(locationName(context, l), overflow: TextOverflow.ellipsis)),
              ]),
            ),
        ],
        onChanged: (x) {
          if (x != null) onChanged(x);
        },
      ),
    );
  }
}
