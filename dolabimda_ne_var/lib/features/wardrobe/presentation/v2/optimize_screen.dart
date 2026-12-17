import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/util/ids_and_dates.dart';
import '../../data/wardrobe_repository.dart';
import '../../data/wardrobe_v2_repository.dart';
import '../../domain/wardrobe_models.dart';
import '../../domain/wardrobe_v2_models.dart';
import '../wardrobe_common.dart';
import '../wardrobe_list_screen.dart' show GarmentTile;
import 'care_advanced_screen.dart' show InfoNote;

/// /wardrobe/optimize — kullanılmayan kıyafetler (gerçek giyilme kayıtları,
/// düzenlenebilir eşik), bağış/satış/tamir listeleri ve elden çıkarma
/// geçmişi. Öneriler silme veya satın alma emri değildir; satış platformu,
/// ödeme veya kargo entegrasyonu yoktur.
class OptimizeScreen extends ConsumerStatefulWidget {
  const OptimizeScreen({super.key});
  @override
  ConsumerState<OptimizeScreen> createState() => _OptimizeState();
}

class _OptimizeState extends ConsumerState<OptimizeScreen> {
  int _threshold = 90;

  Future<void> _customThreshold() async {
    final c = TextEditingController(text: '$_threshold');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('optimize.threshold.custom')),
        content: TextField(
          key: const Key('optimize_threshold_field'),
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(suffixText: ctx.tr('optimize.days')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('common.cancel'))),
          FilledButton(
            key: const Key('optimize_threshold_ok'),
            onPressed: () => Navigator.pop(ctx, int.tryParse(c.text.trim())),
            child: Text(ctx.tr('common.apply')),
          ),
        ],
      ),
    );
    c.dispose();
    if (v != null && v >= 7 && v <= 3650) setState(() => _threshold = v);
  }

  Future<void> _list(GarmentModel g) async {
    final kind = await showModalBottomSheet<DisposalKind>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final k in DisposalKind.values)
              ListTile(
                key: Key('disposal_kind_${k.name}'),
                leading: Icon(_kindIcon(k)),
                title: Text(ctx.tr(k.labelKey)),
                onTap: () => Navigator.pop(ctx, k),
              ),
          ],
        ),
      ),
    );
    if (kind == null) return;
    await ref.read(wardrobeV2RepositoryProvider).addDisposal(g.id, kind);
    if (kind == DisposalKind.repair && g.status != GarmentStatus.repair &&
        g.status.canMoveTo(GarmentStatus.repair)) {
      await ref.read(wardrobeRepositoryProvider).setStatus(g.id, GarmentStatus.repair,
          note: CareAction.repair.noteTag);
    }
    if (mounted) showAppSnack(context, context.tr('disposal.listed'));
  }

  @override
  Widget build(BuildContext context) {
    final garments = ref.watch(garmentsProvider);
    final wears = ref.watch(wearRecordsProvider);
    final disposals = ref.watch(disposalsProvider).value ?? const <DisposalInfo>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final today = ref.watch(clockProvider)();
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (garments.isLoading || wears.isLoading) {
      return AppScaffold(
          title: context.tr('feature.wardrobe_optimize'), body: const LoadingState());
    }
    final all = garments.value ?? const <GarmentModel>[];
    final report = unusedReport(all, wears.value ?? const [],
        thresholdDays: _threshold, today: today);
    final byId = {for (final g in all) g.id: g};
    final listed = disposals.where((d) => d.status == DisposalStatus.listed).toList();
    final history = disposals.where((d) => d.status != DisposalStatus.listed).toList();
    String name(DisposalInfo d) {
      final g = byId[d.garmentId];
      if (g != null) return garmentTitle(context, g, cats);
      final s = d.snapshotName;
      return s == null || s.isEmpty ? context.tr('wardrobe.deleted_item') : s;
    }

    return AppScaffold(
      title: context.tr('feature.wardrobe_optimize'),
      body: ListView(
        key: const Key('optimize_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.s),
          Text(context.tr('optimize.intro'), style: t.bodyMedium),
          SectionHeader(context.tr('optimize.unused.title')),
          Wrap(
            spacing: AppSpacing.s,
            children: [
              for (final d in unusedThresholdPresets)
                ChoiceChip(
                  key: Key('optimize_threshold_$d'),
                  label: Text(context.tr('optimize.threshold', {'days': d})),
                  selected: _threshold == d,
                  onSelected: (_) => setState(() => _threshold = d),
                ),
              ChoiceChip(
                key: const Key('optimize_threshold_custom'),
                label: Text(unusedThresholdPresets.contains(_threshold)
                    ? context.tr('optimize.threshold.custom')
                    : context.tr('optimize.threshold', {'days': _threshold})),
                selected: !unusedThresholdPresets.contains(_threshold),
                onSelected: (_) => _customThreshold(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          if (report.insufficientHistory)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: InfoNote(context.tr('optimize.insufficient', {
                'days': report.historyDays,
                'threshold': _threshold,
              })),
            ),
          Text(
            context.tr('optimize.unused.summary', {
              'count': report.items.length,
              'days': _threshold,
            }) +
                (report.tooNew > 0
                    ? ' ${context.tr('optimize.too_new', {'count': report.tooNew})}'
                    : ''),
            key: const Key('optimize_summary'),
            style: t.bodySmall,
          ),
          for (final u in report.items.take(50))
            ListTile(
              key: Key('unused_${u.garment.id}'),
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(
                  width: 48, child: GarmentTile(garment: u.garment, categories: cats)),
              title: Text(garmentTitle(context, u.garment, cats),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(u.lastWorn == null
                  ? context.tr('optimize.never_worn', {'days': u.daysSince})
                  : context.tr('optimize.last_worn', {
                      'date': DateFormat.yMMMd(locale).format(parseLocalDateKey(u.lastWorn!)),
                      'days': u.daysSince,
                    })),
              trailing: IconButton(
                key: Key('unused_list_${u.garment.id}'),
                tooltip: context.tr('disposal.add'),
                icon: const Icon(Icons.playlist_add_rounded),
                onPressed: () => _list(u.garment),
              ),
            ),
          const SizedBox(height: AppSpacing.s),
          InfoNote(context.tr('optimize.not_an_order')),
          SectionHeader(context.tr('disposal.lists')),
          if (listed.isEmpty)
            Text(context.tr('disposal.empty'), style: t.bodySmall)
          else
            for (final k in DisposalKind.values)
              if (listed.any((d) => d.kind == k)) ...[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s),
                  child: Text(context.tr(k.labelKey), style: t.titleSmall),
                ),
                for (final d in listed.where((d) => d.kind == k))
                  ListTile(
                    key: Key('disposal_${d.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(_kindIcon(k)),
                    title: Text(name(d), maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Wrap(
                      children: [
                        IconButton(
                          key: Key('disposal_done_${d.id}'),
                          tooltip: context.tr('disposal.mark_done'),
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          onPressed: () async {
                            final ok = await confirmDialog(
                              context,
                              title: context.tr('disposal.mark_done'),
                              message: context.tr(k == DisposalKind.repair
                                  ? 'disposal.done_repair_body'
                                  : 'disposal.done_body'),
                              confirmLabel: context.tr('common.done'),
                            );
                            if (!ok) return;
                            await ref
                                .read(wardrobeV2RepositoryProvider)
                                .completeDisposal(d.id);
                          },
                        ),
                        IconButton(
                          key: Key('disposal_cancel_${d.id}'),
                          tooltip: context.tr('common.cancel'),
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                          onPressed: () => ref
                              .read(wardrobeV2RepositoryProvider)
                              .cancelDisposal(d.id),
                        ),
                      ],
                    ),
                  ),
              ],
          SectionHeader(context.tr('disposal.history')),
          if (history.isEmpty)
            Text(context.tr('disposal.history_empty'), style: t.bodySmall)
          else
            for (final d in history.take(50))
              ListTile(
                key: Key('disposal_hist_${d.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(_kindIcon(d.kind)),
                title: Text(name(d), maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                    '${context.tr(d.kind.labelKey)} · ${context.tr(d.status.labelKey)}'
                    '${d.doneAt == null ? '' : ' · ${DateFormat.yMMMd(locale).format(d.doneAt!.toLocal())}'}'),
              ),
          const SizedBox(height: AppSpacing.s),
          InfoNote(context.tr('disposal.no_platform')),
        ],
      ),
    );
  }
}

IconData _kindIcon(DisposalKind k) => switch (k) {
      DisposalKind.donate => Icons.volunteer_activism_outlined,
      DisposalKind.sell => Icons.sell_outlined,
      DisposalKind.repair => Icons.build_outlined,
      DisposalKind.discard => Icons.recycling_rounded,
    };
