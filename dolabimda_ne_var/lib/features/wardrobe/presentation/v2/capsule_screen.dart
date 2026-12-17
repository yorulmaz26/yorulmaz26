import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/persistence/database.dart';
import '../../data/wardrobe_repository.dart';
import '../../data/wardrobe_v2_repository.dart';
import '../../domain/wardrobe_models.dart';
import '../../domain/wardrobe_v2_models.dart';
import 'care_advanced_screen.dart' show InfoNote;
import 'garment_picker.dart';

Map<String, OutfitSlot> slotMapOf(List<CategoryInfo> cats) =>
    {for (final c in cats) c.id: c.slot};

/// /wardrobe/capsule — kapsül gardırop listesi.
class CapsuleScreen extends ConsumerWidget {
  const CapsuleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(capsulesProvider);
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.wardrobe_capsule'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('capsule_new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('capsule.new')),
        onPressed: () => _create(context, ref),
      ),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(capsulesProvider)),
        data: (list) => ListView(
          key: const Key('capsule_list'),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl * 2),
          children: [
            const SizedBox(height: AppSpacing.s),
            Text(context.tr('capsule.intro'), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            if (list.isEmpty)
              EmptyState(
                icon: Icons.all_inbox_outlined,
                title: context.tr('capsule.empty'),
                actionLabel: context.tr('capsule.new'),
                onAction: () => _create(context, ref),
              )
            else
              for (final c in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s),
                  child: _CapsuleCard(capsule: c),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final res = await showDialog<(String, int)>(
      context: context,
      builder: (_) => const _CapsuleDialog(),
    );
    if (res == null) return;
    final id = await ref
        .read(wardrobeV2RepositoryProvider)
        .createCapsule(res.$1, targetOutfits: res.$2);
    if (!context.mounted) return;
    final picked = await pickGarments(context, title: context.tr('capsule.pick'));
    if (picked != null) {
      await ref.read(wardrobeV2RepositoryProvider).setCapsuleItems(id, picked);
    }
    if (context.mounted) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CapsuleDetailScreen(capsuleId: id),
      ));
    }
  }
}

class _CapsuleCard extends ConsumerWidget {
  const _CapsuleCard({required this.capsule});
  final Capsule capsule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(capsuleItemsProvider(capsule.id)).value ?? const [];
    final all = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final pieces = all.where((g) => ids.contains(g.id)).toList();
    final a = analyzeCapsule(pieces, slotMapOf(cats), target: capsule.targetOutfits);
    final t = Theme.of(context).textTheme;
    return AppCard(
      key: Key('capsule_${capsule.id}'),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CapsuleDetailScreen(capsuleId: capsule.id),
      )),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(capsule.name, style: t.titleMedium),
          Text(
            context.tr('capsule.summary', {
              'pieces': a.pieceCount,
              'outfits': a.outfits.count,
              'target': a.target,
            }),
            style: t.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(
            value: a.target == 0 ? 0 : (a.outfits.count / a.target).clamp(0.0, 1.0),
          ),
        ],
      ),
    );
  }
}

class _CapsuleDialog extends StatefulWidget {
  const _CapsuleDialog({this.name = '', this.target = 10});
  final String name;
  final int target;
  @override
  State<_CapsuleDialog> createState() => _CapsuleDialogState();
}

class _CapsuleDialogState extends State<_CapsuleDialog> {
  late final _name = TextEditingController(text: widget.name);
  late final _target = TextEditingController(text: '${widget.target}');
  String? _err;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr(widget.name.isEmpty ? 'capsule.new' : 'common.edit')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('capsule_name'),
            controller: _name,
            decoration: InputDecoration(
              labelText: context.tr('capsule.name'),
              hintText: context.tr('capsule.name_hint'),
              errorText: _err,
            ),
          ),
          TextField(
            key: const Key('capsule_target'),
            controller: _target,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: context.tr('capsule.target')),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('common.cancel'))),
        FilledButton(
          key: const Key('capsule_save'),
          onPressed: () {
            if (_name.text.trim().isEmpty) {
              setState(() => _err = context.tr('common.required'));
              return;
            }
            final t = int.tryParse(_target.text.trim()) ?? 10;
            Navigator.pop(context, (_name.text.trim(), t.clamp(1, 999)));
          },
          child: Text(context.tr('common.save')),
        ),
      ],
    );
  }
}

/// Kapsül ayrıntısı: parçalar ve gerçek analiz.
class CapsuleDetailScreen extends ConsumerWidget {
  const CapsuleDetailScreen({super.key, required this.capsuleId});
  final String capsuleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caps = ref.watch(capsulesProvider).value ?? const <Capsule>[];
    final capsule = caps.where((c) => c.id == capsuleId).firstOrNull;
    final ids = ref.watch(capsuleItemsProvider(capsuleId)).value ?? const [];
    final all = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final t = Theme.of(context).textTheme;
    if (capsule == null) {
      return AppScaffold(
          title: context.tr('feature.wardrobe_capsule'), body: const LoadingState());
    }
    final pieces = all.where((g) => ids.contains(g.id)).toList();
    final a = analyzeCapsule(pieces, slotMapOf(cats), target: capsule.targetOutfits);
    final repo = ref.read(wardrobeV2RepositoryProvider);
    return AppScaffold(
      title: capsule.name,
      actions: [
        IconButton(
          key: const Key('capsule_edit'),
          tooltip: context.tr('common.edit'),
          icon: const Icon(Icons.edit_outlined),
          onPressed: () async {
            final res = await showDialog<(String, int)>(
              context: context,
              builder: (_) =>
                  _CapsuleDialog(name: capsule.name, target: capsule.targetOutfits),
            );
            if (res != null) {
              await repo.updateCapsule(capsuleId, name: res.$1, targetOutfits: res.$2);
            }
          },
        ),
        IconButton(
          key: const Key('capsule_delete'),
          tooltip: context.tr('common.delete'),
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            final ok = await confirmDialog(
              context,
              title: context.tr('common.delete'),
              message: context.tr('capsule.delete_body'),
              confirmLabel: context.tr('common.delete'),
              destructive: true,
            );
            if (!ok) return;
            await repo.deleteCapsule(capsuleId);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
      body: ListView(
        key: const Key('capsule_detail'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.s),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.outfits.capped
                      ? context.tr('capsule.outfits_capped', {'count': a.outfits.count})
                      : context.tr('capsule.outfits', {'count': a.outfits.count}),
                  key: const Key('capsule_outfit_count'),
                  style: t.headlineSmall,
                ),
                Text(
                  a.meetsTarget
                      ? context.tr('capsule.target_met', {'target': a.target})
                      : context.tr('capsule.target_missing',
                          {'target': a.target, 'left': a.target - a.outfits.count}),
                  style: t.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s),
                Text(context.tr('capsule.per_piece',
                    {'value': a.outfitsPerPiece.toStringAsFixed(1)})),
                Text(context.tr('capsule.colors', {'count': a.colorFamilies.length})),
                Text(context.tr('capsule.seasons', {
                  'list': a.seasonsCovered.isEmpty
                      ? context.tr('common.none')
                      : a.seasonsCovered.map((s) => context.tr(s.labelKey)).join(', '),
                })),
                if (a.outfits.missingSlots.isNotEmpty)
                  Text(
                    context.tr('capsule.missing', {
                      'list': a.outfits.missingSlots.map((s) => context.tr(s.labelKey)).join(', '),
                    }),
                    style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          InfoNote(context.tr('capsule.rule_note')),
          SectionHeader(
            context.tr('capsule.pieces', {'count': pieces.length}),
            action: TextButton(
              key: const Key('capsule_pick'),
              onPressed: () async {
                final picked = await pickGarments(context,
                    title: context.tr('capsule.pick'), initial: ids.toSet());
                if (picked != null) await repo.setCapsuleItems(capsuleId, picked);
              },
              child: Text(context.tr('common.edit')),
            ),
          ),
          if (pieces.isEmpty)
            Text(context.tr('capsule.no_pieces'), style: t.bodySmall)
          else
            for (final s in OutfitSlot.values)
              if (a.bySlot[s] != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s),
                  child: Text('${context.tr(s.labelKey)} (${a.bySlot[s]})',
                      style: t.titleSmall),
                ),
                GarmentStrip(
                  items: pieces
                      .where((g) => (slotMapOf(cats)[g.subcategoryId] ??
                              slotMapOf(cats)[g.categoryId] ??
                              OutfitSlot.accessory) ==
                          s)
                      .toList(),
                  categories: cats,
                  width: 80,
                ),
              ],
          const SizedBox(height: AppSpacing.m),
          InfoNote(context.tr('optimize.not_an_order')),
        ],
      ),
    );
  }
}
