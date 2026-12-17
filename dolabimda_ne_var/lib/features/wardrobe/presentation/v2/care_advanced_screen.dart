import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/persistence/database.dart';
import '../../data/wardrobe_repository.dart';
import '../../data/wardrobe_v2_repository.dart';
import '../../domain/wardrobe_models.dart';
import '../../domain/wardrobe_v2_models.dart';
import '../wardrobe_common.dart';
import '../wardrobe_list_screen.dart' show GarmentTile;

final _careLogProvider = StreamProvider<List<CareEvent>>(
  (ref) => ref.watch(wardrobeRepositoryProvider).watchCareEvents(),
);

/// Bakım kaydı satırının metni (işlem etiketi veya durum geçişi).
String careEventLabel(BuildContext context, CareEvent e) {
  final a = CareAction.fromNote(e.note?.split(' ').first);
  final transition = e.fromStatus == e.toStatus
      ? ''
      : '${context.tr('status.${e.fromStatus}')} → ${context.tr('status.${e.toStatus}')}';
  if (a == null) return transition;
  return transition.isEmpty
      ? context.tr(a.labelKey)
      : '${context.tr(a.labelKey)} · $transition';
}

/// /wardrobe/care/advanced — yıkama, kuru temizleme, ütü, tamir ve
/// kullanıcı doğrulamalı bakım etiketi.
class CareAdvancedScreen extends ConsumerStatefulWidget {
  const CareAdvancedScreen({super.key});
  @override
  ConsumerState<CareAdvancedScreen> createState() => _CareAdvancedState();
}

class _CareAdvancedState extends ConsumerState<CareAdvancedScreen> {
  GarmentStatus? _status;

  Future<void> _apply(GarmentModel g, CareAction a) async {
    try {
      await ref.read(wardrobeV2RepositoryProvider).applyCare(g.id, a);
      if (mounted) showAppSnack(context, context.tr('care2.applied'));
    } on StateError {
      if (mounted) showAppSnack(context, context.tr('care2.not_allowed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(garmentsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final log = ref.watch(_careLogProvider).value ?? const <CareEvent>[];
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppScaffold(
      title: context.tr('feature.wardrobe_care_advanced'),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(garmentsProvider)),
        data: (all) {
          final active = all.where((g) => !g.archived).toList();
          final items = _status == null
              ? active
              : active.where((g) => g.status == _status).toList();
          final names = {for (final g in all) g.id: garmentTitle(context, g, cats)};
          return ListView(
            key: const Key('care2_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('care2.intro'), style: t.bodyMedium),
              const SizedBox(height: AppSpacing.xs),
              InfoNote(context.tr('care2.label_note')),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    key: const Key('care2_filter_all'),
                    label: Text('${context.tr('locations.all')} (${active.length})'),
                    selected: _status == null,
                    onSelected: (_) => setState(() => _status = null),
                  ),
                  for (final s in GarmentStatus.values)
                    ChoiceChip(
                      key: Key('care2_filter_${s.name}'),
                      label: Text(
                          '${context.tr(s.labelKey)} (${active.where((g) => g.status == s).length})'),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
                  child: Text(context.tr('wardrobe.care.group_empty'),
                      style: t.bodySmall, textAlign: TextAlign.center),
                )
              else
                for (final g in items)
                  _CareRow(
                    garment: g,
                    categories: cats,
                    onAction: (a) => _apply(g, a),
                    onLabel: () => _editLabel(g),
                  ),
              SectionHeader(context.tr('wardrobe.care.recent')),
              if (log.isEmpty)
                Text(context.tr('wardrobe.care.no_events'), style: t.bodySmall)
              else
                for (final e in log.take(30))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history_rounded),
                    title: Text(names[e.garmentId] ?? context.tr('wardrobe.deleted_item')),
                    subtitle: Text(
                      '${careEventLabel(context, e)} · '
                      '${DateFormat.yMMMd(locale).add_Hm().format(e.atUtc.toLocal())}',
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editLabel(GarmentModel g) async {
    final res = await showModalBottomSheet<(List<String>, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CareLabelSheet(garment: g),
    );
    if (res == null) return;
    await ref
        .read(wardrobeV2RepositoryProvider)
        .setCareLabel(g.id, symbols: res.$1, careNote: res.$2);
    if (mounted) showAppSnack(context, context.tr('common.saved'));
  }
}

/// Ekranlar arası ortak bilgi kutusu.
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: cs.onSurfaceVariant),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Text(text,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

class _CareRow extends StatelessWidget {
  const _CareRow({
    required this.garment,
    required this.categories,
    required this.onAction,
    required this.onLabel,
  });
  final GarmentModel garment;
  final List<CategoryInfo> categories;
  final ValueChanged<CareAction> onAction;
  final VoidCallback onLabel;

  @override
  Widget build(BuildContext context) {
    final g = garment;
    final t = Theme.of(context).textTheme;
    final actions = CareAction.values.where((a) => a.allowedFrom(g.status)).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        key: Key('care2_row_${g.id}'),
        padding: const EdgeInsets.all(AppSpacing.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 64, child: GarmentTile(garment: g, categories: categories)),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(garmentTitle(context, g, categories),
                      style: t.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(context.tr(g.status.labelKey), style: t.bodySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    g.careSymbols.isEmpty
                        ? context.tr('care2.no_label')
                        : g.careSymbols.map((s) => context.tr('care2.symbol.$s')).join(' · '),
                    style: t.bodySmall,
                  ),
                  if (g.careNote != null) Text(g.careNote!, style: t.bodySmall),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final a in actions)
                        ActionChip(
                          key: Key('care2_${a.name}_${g.id}'),
                          label: Text(context.tr(a.labelKey)),
                          onPressed: () => onAction(a),
                        ),
                      ActionChip(
                        key: Key('care2_label_${g.id}'),
                        avatar: const Icon(Icons.local_laundry_service_outlined, size: 18),
                        label: Text(context.tr('care2.label')),
                        onPressed: onLabel,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bakım etiketi seçimi: semboller elle, etiketteki gibi seçilir.
class CareLabelSheet extends StatefulWidget {
  const CareLabelSheet({super.key, required this.garment});
  final GarmentModel garment;
  @override
  State<CareLabelSheet> createState() => _CareLabelSheetState();
}

class _CareLabelSheetState extends State<CareLabelSheet> {
  late final _sel = <String>[...widget.garment.careSymbols];
  late final _note = TextEditingController(text: widget.garment.careNote ?? '');

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _toggle(String group, String s) {
    setState(() {
      if (_sel.contains(s)) {
        _sel.remove(s);
      } else {
        _sel.add(s);
        // Normalleştirme çelişkili seçimleri temizler.
        final norm = normalizeCareSymbols(_sel);
        _sel
          ..clear()
          ..addAll(norm);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.m,
        right: AppSpacing.m,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.m,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr('care2.label'), style: t.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            InfoNote(context.tr('care2.label_note')),
            for (final e in careSymbolGroups.entries) ...[
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('care2.group.${e.key}'), style: t.titleSmall),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final s in e.value)
                    FilterChip(
                      key: Key('care_symbol_$s'),
                      label: Text(context.tr('care2.symbol.$s')),
                      selected: _sel.contains(s),
                      onSelected: (_) => _toggle(e.key, s),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.m),
            TextField(
              key: const Key('care_note'),
              controller: _note,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: context.tr('care2.note'),
                helperText: context.tr('care2.note_help'),
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            AppButton(
              key: const Key('care_label_save'),
              label: context.tr('common.save'),
              expand: true,
              onPressed: () => Navigator.of(context).pop((_sel, _note.text)),
            ),
          ],
        ),
      ),
    );
  }
}
