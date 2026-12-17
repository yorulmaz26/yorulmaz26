import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/brand.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/util/ids_and_dates.dart';
import '../../../wardrobe/domain/wardrobe_models.dart';
import '../../../wardrobe/presentation/widgets/garment_image.dart';
import '../../data/advanced_context.dart';
import '../../data/outfit_repository.dart';
import '../../domain/advanced_engine.dart';
import '../../domain/outfit_models.dart';
import '../../domain/suggestion_engine.dart';
import '../outfit_widgets.dart';
import 'v2_widgets.dart';

Season _seasonNow(WidgetRef ref) => Season.ofMonth(ref.read(clockProvider)().month);

/// Kayıtlı kombinin canlı parçaları (silinmiş/arşivlenmiş parça varsa null).
List<SuggestionPiece>? livePieces(OutfitView o) {
  final out = <SuggestionPiece>[];
  for (final i in o.ordered) {
    if (i.live == null) return null;
    out.add(SuggestionPiece(i.slot, i.live!));
  }
  return out;
}

/// Kombin seçme kartı (ilk açılışta veya değiştirmek için).
class _OutfitPickerCard extends StatelessWidget {
  const _OutfitPickerCard({required this.outfit, required this.onPick});
  final OutfitView? outfit;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      key: const Key('tool_outfit_card'),
      onTap: onPick,
      child: Row(
        children: [
          if (outfit != null)
            SizedBox(width: 64, child: OutfitCollage(items: collageOf(outfit!)))
          else
            const Icon(Icons.style_outlined, size: 40),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Text(
              outfit == null ? context.tr('calendar.pick_outfit') : outfitTitle(context, outfit!),
              style: t.titleSmall,
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

Widget _gate(BuildContext context, WidgetRef ref,
    Widget Function(AdvancedInputs inp) build) {
  return ref.watch(advancedInputsProvider).when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(advancedInputsProvider)),
        data: (inp) => inp.wardrobeEmpty
            ? EmptyState(
                icon: Icons.checkroom_outlined,
                title: context.tr('suggest.empty.title'),
                message: context.tr('suggest.empty.message'),
                actionLabel: context.tr('feature.wardrobe_add'),
                onAction: () => context.go('/wardrobe/add'),
              )
            : build(inp),
      );
}

// ───────────────────────── 1 parça → 5 kombin ─────────────────────────

class OneFiveScreen extends ConsumerStatefulWidget {
  const OneFiveScreen({super.key, this.garmentId});
  final String? garmentId;

  @override
  ConsumerState<OneFiveScreen> createState() => _OneFiveState();
}

class _OneFiveState extends ConsumerState<OneFiveScreen> {
  String? _garment;

  @override
  void initState() {
    super.initState();
    _garment = widget.garmentId;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.outfits_one_five'),
      body: _gate(context, ref, (inp) {
        final g = inp.garments.where((x) => x.id == _garment).firstOrNull;
        final result = g == null
            ? null
            : const AdvancedSuggestionEngine()
                .oneFive(inp.request(season: _seasonNow(ref)), g.id);
        final dateKey = todayKey(ref);
        return ListView(
          key: const Key('one_five_list'),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            Text(context.tr('suggest2.one_five.intro'), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            AppCard(
              key: const Key('one_five_pick'),
              onTap: () async {
                final id = await pickGarment(context,
                    slots: OutfitSlot.values.toSet(), titleKey: 'suggest2.one_five.pick');
                if (id != null) setState(() => _garment = id);
              },
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: g == null
                        ? const Icon(Icons.checkroom_outlined, size: 40)
                        : GarmentImage(relativePath: g.photo?.thumbPath),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: Text(
                        g == null
                            ? context.tr('suggest2.one_five.pick')
                            : garmentDisplayName(context, g),
                        style: t.titleSmall),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            if (result != null) ...[
              if (result.insufficient)
                MissingCard(reasons: result.missing)
              else ...[
                Text(
                    context.tr('suggest2.one_five.count',
                        {'n': result.candidates.length}),
                    key: const Key('one_five_count'),
                    style: t.titleSmall),
                if (result.candidates.length < 5)
                  Text(context.tr('suggest2.one_five.fewer'), style: t.bodySmall),
                const SizedBox(height: AppSpacing.s),
                for (var i = 0; i < result.candidates.length; i++)
                  AdvancedCandidateCard(
                    key: Key('one_five_$i'),
                    index: i,
                    candidate: result.candidates[i],
                    locked: {g!.id},
                    onFeedback: (like) => sendFeedback(
                        context, ref, result.candidates[i], like, {'mode': 'one_five'}),
                    onSave: () async {
                      await saveCandidate(ref, context, result.candidates[i], dateKey);
                      if (context.mounted) showAppSnack(context, context.tr('outfit.saved'));
                    },
                    onPlan: () => planCandidate(ref, context, result.candidates[i], dateKey),
                  ),
              ],
            ],
          ],
        );
      }),
    );
  }
}

// ───────────────────────── Tek parça değiştir ─────────────────────────

class ReplacePieceScreen extends ConsumerStatefulWidget {
  const ReplacePieceScreen({super.key, this.outfitId});
  final String? outfitId;

  @override
  ConsumerState<ReplacePieceScreen> createState() => _ReplaceState();
}

class _ReplaceState extends ConsumerState<ReplacePieceScreen> {
  String? _outfitId;
  OutfitSlot? _slot;
  AdvancedCandidate? _chosen;

  @override
  void initState() {
    super.initState();
    _outfitId = widget.outfitId;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final outfits = ref.watch(outfitsProvider).value ?? const <OutfitView>[];
    return AppScaffold(
      title: context.tr('feature.outfits_replace'),
      body: _gate(context, ref, (inp) {
        final o = outfits.where((x) => x.id == _outfitId).firstOrNull;
        final pieces = o == null ? null : livePieces(o);
        final req = inp.request(season: _seasonNow(ref));
        const engine = AdvancedSuggestionEngine();
        final opts = (pieces != null && _slot != null)
            ? engine.replaceOptions(req, pieces, _slot!)
            : const <ReplaceOption>[];
        return ListView(
          key: const Key('replace_list'),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            Text(context.tr('suggest2.replace.intro'), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            _OutfitPickerCard(
              outfit: o,
              onPick: () async {
                final id = await pickOutfit(context);
                if (id != null) {
                  setState(() {
                    _outfitId = id;
                    _slot = null;
                    _chosen = null;
                  });
                }
              },
            ),
            if (o != null && pieces == null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s),
                child: Text(context.tr('suggest2.replace.removed'), key: const Key('replace_removed')),
              ),
            if (pieces != null) ...[
              SectionHeader(context.tr('suggest2.replace.which')),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final p in pieces)
                    ChoiceChip(
                      key: Key('replace_slot_${p.slot.name}_${p.garment.id}'),
                      label: Text('${context.tr(p.slot.labelKey)}: ${garmentDisplayName(context, p.garment)}'),
                      selected: _slot == p.slot,
                      onSelected: (_) => setState(() {
                        _slot = p.slot;
                        _chosen = null;
                      }),
                    ),
                ],
              ),
              if (_slot != null) ...[
                SectionHeader(context.tr('suggest2.replace_title', {'slot': context.tr(_slot!.labelKey)})),
                if (opts.isEmpty)
                  Text(context.tr('suggest2.replace_none'), key: const Key('replace_none')),
                for (var i = 0; i < opts.length; i++)
                  ListTile(
                    key: Key('replace_opt_$i'),
                    selected: _chosen?.hash == opts[i].candidate.hash,
                    onTap: () => setState(() => _chosen = opts[i].candidate),
                    trailing: Icon(_chosen?.hash == opts[i].candidate.hash
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded),
                    leading: SizedBox(
                        width: 44,
                        child: GarmentImage(relativePath: opts[i].garment.photo?.thumbPath, slot: _slot!)),
                    title: Text(garmentDisplayName(context, opts[i].garment)),
                    subtitle: Text(context.tr('suggest2.score_label', {'score': opts[i].candidate.score})),
                  ),
              ],
              if (_chosen != null) ...[
                const SizedBox(height: AppSpacing.s),
                AdvancedCandidateCard(
                  key: const Key('replace_result'),
                  index: 0,
                  title: context.tr('suggest2.replace.result'),
                  candidate: _chosen!,
                ),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    AppButton(
                      key: const Key('replace_save_new'),
                      icon: Icons.library_add_outlined,
                      label: context.tr('suggest2.replace.save_new'),
                      onPressed: () async {
                        final id = await saveCandidate(ref, context, _chosen!, todayKey(ref),
                            parentOutfitId: o!.id, source: 'copy');
                        if (!context.mounted) return;
                        showAppSnack(context, context.tr('outfit.saved'),
                            actionLabel: context.tr('suggest.view'),
                            onAction: () => context.push('/outfits/$id'));
                      },
                    ),
                    AppButton(
                      key: const Key('replace_update'),
                      kind: AppButtonKind.secondary,
                      icon: Icons.edit_outlined,
                      label: context.tr('suggest2.replace.update'),
                      onPressed: () async {
                        final go = await confirmDialog(context,
                            title: context.tr('suggest2.replace.update'),
                            message: context.tr('suggest2.replace.update_msg'),
                            confirmLabel: context.tr('common.save'));
                        if (!go || !context.mounted) return;
                        await ref.read(outfitRepositoryProvider).update(
                            o!.id,
                            OutfitDraft(
                              name: o.name,
                              note: o.note,
                              favorite: o.favorite,
                              pieces: [
                                for (final p in _chosen!.pieces) DraftPiece(p.slot, p.garment.id)
                              ],
                            ));
                        if (context.mounted) {
                          showAppSnack(context, context.tr('common.saved'));
                          setState(() => _chosen = null);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ],
          ],
        );
      }),
    );
  }
}

// ───────────────────────── Kombin yenileme ─────────────────────────

class RefreshOutfitScreen extends ConsumerStatefulWidget {
  const RefreshOutfitScreen({super.key, this.outfitId});
  final String? outfitId;

  @override
  ConsumerState<RefreshOutfitScreen> createState() => _RefreshState();
}

class _RefreshState extends ConsumerState<RefreshOutfitScreen> {
  String? _outfitId;

  @override
  void initState() {
    super.initState();
    _outfitId = widget.outfitId;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final outfits = ref.watch(outfitsProvider).value ?? const <OutfitView>[];
    return AppScaffold(
      title: context.tr('feature.outfits_refresh'),
      body: _gate(context, ref, (inp) {
        final o = outfits.where((x) => x.id == _outfitId).firstOrNull;
        final pieces = o == null ? null : livePieces(o);
        final opts = pieces == null
            ? null
            : const AdvancedSuggestionEngine()
                .refreshOptions(inp.request(season: _seasonNow(ref)), pieces);
        return ListView(
          key: const Key('refresh_list'),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            Text(context.tr('suggest2.refresh.intro'), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            _OutfitPickerCard(
              outfit: o,
              onPick: () async {
                final id = await pickOutfit(context);
                if (id != null) setState(() => _outfitId = id);
              },
            ),
            if (o != null && pieces == null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s),
                child: Text(context.tr('suggest2.replace.removed')),
              ),
            if (opts != null)
              for (final e in opts.entries) ...[
                SectionHeader(context.tr(e.key.labelKey)),
                if (e.value.isEmpty)
                  Text(context.tr('suggest2.refresh.none'), key: Key('refresh_none_${e.key.name}')),
                for (var i = 0; i < e.value.length; i++)
                  ListTile(
                    key: Key('refresh_${e.key.name}_$i'),
                    contentPadding: EdgeInsets.zero,
                    leading: SizedBox(
                        width: 48,
                        child: GarmentImage(relativePath: e.value[i].garment.photo?.thumbPath, slot: e.key)),
                    title: Text(garmentDisplayName(context, e.value[i].garment)),
                    subtitle: Text(context.tr('suggest2.score_label', {'score': e.value[i].candidate.score})),
                    trailing: TextButton(
                      key: Key('refresh_save_${e.key.name}_$i'),
                      onPressed: () async {
                        final id = await saveCandidate(ref, context, e.value[i].candidate, todayKey(ref),
                            parentOutfitId: o!.id, source: 'copy');
                        if (!context.mounted) return;
                        showAppSnack(context, context.tr('outfit.saved'),
                            actionLabel: context.tr('suggest.view'),
                            onAction: () => context.push('/outfits/$id'));
                      },
                      child: Text(context.tr('suggest2.refresh.save_variant')),
                    ),
                  ),
              ],
          ],
        );
      }),
    );
  }
}

// ───────────────────────── Aksesuar ─────────────────────────

class AccessoriesScreen extends ConsumerStatefulWidget {
  const AccessoriesScreen({super.key, this.outfitId});
  final String? outfitId;

  @override
  ConsumerState<AccessoriesScreen> createState() => _AccessoriesState();
}

class _AccessoriesState extends ConsumerState<AccessoriesScreen> {
  String? _outfitId;

  @override
  void initState() {
    super.initState();
    _outfitId = widget.outfitId;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    final outfits = ref.watch(outfitsProvider).value ?? const <OutfitView>[];
    return AppScaffold(
      title: context.tr('feature.outfits_accessories'),
      body: _gate(context, ref, (inp) {
        final o = outfits.where((x) => x.id == _outfitId).firstOrNull;
        final plan = o == null
            ? null
            : planAccessories(
                outfitDominants: [
                  for (final i in o.ordered)
                    if (i.slot != OutfitSlot.accessory && i.colors.isNotEmpty) i.colors.first
                ],
                garments: inp.garments,
                slotOfCategory: inp.slotMap,
                exclude: o.garmentIds,
              );
        return ListView(
          key: const Key('acc_list'),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            Text(context.tr('acc.intro'), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            _OutfitPickerCard(
              outfit: o,
              onPick: () async {
                final id = await pickOutfit(context);
                if (id != null) setState(() => _outfitId = id);
              },
            ),
            if (plan != null) ...[
              SectionHeader(context.tr('acc.owned')),
              if (plan.owned.isEmpty)
                Text(context.tr('acc.owned_none'), key: const Key('acc_owned_none')),
              for (final e in plan.owned.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s),
                  child: Text(context.tr(e.key.labelKey), style: t.labelLarge),
                ),
                for (final m in e.value.take(3))
                  ListTile(
                    key: Key('acc_owned_${m.garment.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: SizedBox(
                        width: 44,
                        child: GarmentImage(relativePath: m.garment.photo?.thumbPath, slot: OutfitSlot.accessory)),
                    title: Text(garmentDisplayName(context, m.garment)),
                    subtitle: Text(context.tr(m.colorOk ? 'acc.color_ok' : 'acc.color_check')),
                    trailing: IconButton(
                      key: Key('acc_add_${m.garment.id}'),
                      tooltip: context.tr('acc.add_to_outfit'),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      onPressed: () async {
                        await ref.read(outfitRepositoryProvider).update(
                            o!.id,
                            OutfitDraft(
                              name: o.name,
                              note: o.note,
                              favorite: o.favorite,
                              pieces: [
                                for (final i in o.ordered)
                                  if (i.garmentId != null) DraftPiece(i.slot, i.garmentId!),
                                DraftPiece(OutfitSlot.accessory, m.garment.id),
                              ],
                            ));
                        if (context.mounted) showAppSnack(context, context.tr('acc.added'));
                      },
                    ),
                  ),
              ],
              SectionHeader(context.tr('acc.ideas')),
              Text(context.tr('acc.ideas_note'), style: t.bodySmall),
              for (final idea in plan.ideas)
                ListTile(
                  key: Key('acc_idea_${idea.kind.name}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lightbulb_outline_rounded, color: pal.accent),
                  title: Text(context.tr(idea.kind.labelKey)),
                  subtitle: Text(idea.colorKey == null
                      ? context.tr('acc.idea.${idea.kind.name}')
                      : context.tr('acc.idea.with_color', {
                          'color': context.tr('color.${idea.colorKey}'),
                        })),
                  trailing: Chip(label: Text(context.tr('acc.suggestion_badge'))),
                ),
            ],
          ],
        );
      }),
    );
  }
}

// ───────────────────────── Ruh hali ─────────────────────────

class MoodScreen extends ConsumerWidget {
  const MoodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.outfits_mood'),
      body: ListView(
        key: const Key('mood_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          Text(context.tr('mood.intro'), style: t.bodyMedium),
          const SizedBox(height: AppSpacing.s),
          for (final m in Mood.values)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: AppCard(
                key: Key('mood_${m.name}'),
                onTap: () => context.push('/outfits/suggest/advanced?mood=${m.name}'),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr(m.labelKey), style: t.titleSmall),
                          Text(context.tr(m.descKey), style: t.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          Text(context.tr('mood.note'), style: t.bodySmall),
        ],
      ),
    );
  }
}

// ───────────────────────── Özel günler ─────────────────────────

class SpecialEventsScreen extends ConsumerWidget {
  const SpecialEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.special_events'),
      body: ListView(
        key: const Key('events_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          const BrandPhoto(BrandPhotos.homeSpecialEvents,
              aspectRatio: 16 / 9, maxHeightFactor: 0.2),
          const SizedBox(height: AppSpacing.m),
          Text(context.tr('events.intro'), style: t.bodyMedium),
          const SizedBox(height: AppSpacing.s),
          for (final e in SpecialEvent.values)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: AppCard(
                key: Key('event_${e.id}'),
                onTap: () async {
                  final now = ref.read(clockProvider)();
                  final d = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 2),
                    helpText: context.tr('events.pick_date'),
                  );
                  if (d == null || !context.mounted) return;
                  context.push('/outfits/suggest/advanced?event=${e.id}&date=${localDateKey(d)}');
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(context.tr(e.labelKey), style: t.titleSmall)),
                        Chip(label: Text(context.tr(e.dressCode.labelKey))),
                      ],
                    ),
                    Text(context.tr(e.hintKey), style: t.bodySmall),
                  ],
                ),
              ),
            ),
          Text(context.tr('events.note'), style: t.bodySmall),
        ],
      ),
    );
  }
}
