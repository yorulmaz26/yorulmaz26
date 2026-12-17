import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../calendar/data/calendar_repository.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../data/outfit_repository.dart';
import '../domain/outfit_models.dart';
import '../domain/suggestion_engine.dart';
import 'outfit_widgets.dart';

/// Son 7 günde giyilen parça setleri (tekrar engeli için).
final recentlyWornSetsProvider = FutureProvider<List<Set<String>>>((ref) {
  ref.watch(outfitsProvider); // giyilme değiştiğinde yenilenir
  return ref
      .watch(calendarRepositoryProvider)
      .recentlyWornSets(ref.watch(clockProvider)());
});

/// Temel (yerel kurallı) akıllı kombin önerisi — /outfits/suggest/basic.
class SuggestBasicScreen extends ConsumerStatefulWidget {
  const SuggestBasicScreen({super.key, this.anchorGarmentId});
  final String? anchorGarmentId;

  @override
  ConsumerState<SuggestBasicScreen> createState() => _SuggestBasicState();
}

class _SuggestBasicState extends ConsumerState<SuggestBasicScreen> {
  late DateTime _date;
  late Season _season;
  Occasion? _occasion;
  String? _anchor;

  @override
  void initState() {
    super.initState();
    _date = ref.read(clockProvider)();
    _season = Season.ofMonth(_date.month);
    _anchor = widget.anchorGarmentId;
  }

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider)();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (d != null) {
      setState(() {
        _date = d;
        _season = Season.ofMonth(d.month);
      });
    }
  }

  Future<String> _saveCandidate(SuggestionCandidate c) async {
    if (c.alreadySavedOutfitId != null) return c.alreadySavedOutfitId!;
    return ref.read(outfitRepositoryProvider).create(OutfitDraft(
          name: context.tr('suggest.default_name',
              {'date': formatDateKey(context, localDateKey(_date), withWeekday: false)}),
          source: 'suggested',
          pieces: [for (final p in c.pieces) DraftPiece(p.slot, p.garment.id)],
        ));
  }

  @override
  Widget build(BuildContext context) {
    final garmentsAsync = ref.watch(garmentsProvider);
    final slotMap = ref.watch(slotMapProvider);
    final outfits = ref.watch(outfitsProvider).value ?? const <OutfitView>[];
    final recent = ref.watch(recentlyWornSetsProvider).value ?? const [];
    final t = Theme.of(context).textTheme;

    return AppScaffold(
      title: context.tr('feature.outfits_suggest_basic'),
      body: garmentsAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(garmentsProvider)),
        data: (garments) {
          if (garments.where((g) => !g.archived).isEmpty) {
            return EmptyState(
              key: const Key('suggest_empty_wardrobe'),
              icon: Icons.checkroom_outlined,
              photo: BrandPhotos.emptyWardrobe,
              title: context.tr('suggest.empty.title'),
              message: context.tr('suggest.empty.message'),
              actionLabel: context.tr('feature.wardrobe_add'),
              onAction: () => context.go('/wardrobe/add'),
            );
          }
          final result = const SuggestionEngine().suggest(SuggestionRequest(
            garments: garments,
            slotOfCategory: slotMap,
            season: _season,
            occasion: _occasion,
            anchorGarmentId: _anchor,
            recentlyWorn: recent,
            saved: {
              for (final o in outfits)
                if (o.garmentIds.isNotEmpty) o.id: o.garmentIds
            },
          ));
          final anchorG = garments.where((g) => g.id == _anchor).firstOrNull;
          return ListView(
            key: const Key('suggest_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              Text(context.tr('suggest.intro'), style: t.bodyMedium),
              const SizedBox(height: AppSpacing.s),
              // ── Kontroller ──
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  ActionChip(
                    key: const Key('suggest_date'),
                    avatar: const Icon(Icons.event_outlined),
                    label: Text(formatDateKey(context, localDateKey(_date),
                        withWeekday: false)),
                    onPressed: _pickDate,
                  ),
                  ActionChip(
                    key: const Key('suggest_anchor'),
                    avatar: const Icon(Icons.push_pin_outlined),
                    label: Text(anchorG == null
                        ? context.tr('suggest.anchor_pick')
                        : context.tr('suggest.anchor_with',
                            {'name': garmentDisplayName(context, anchorG)})),
                    onPressed: () async {
                      final id = await pickGarment(context,
                          slots: OutfitSlot.values.toSet(),
                          titleKey: 'suggest.anchor_pick');
                      if (id != null) setState(() => _anchor = id);
                    },
                  ),
                  if (_anchor != null)
                    ActionChip(
                      key: const Key('suggest_anchor_clear'),
                      avatar: const Icon(Icons.close_rounded),
                      label: Text(context.tr('suggest.anchor_clear')),
                      onPressed: () => setState(() => _anchor = null),
                    ),
                ],
              ),
              SectionHeader(context.tr('suggest.season')),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final s in Season.values)
                    ChoiceChip(
                      key: Key('season_${s.name}'),
                      label: Text(context.tr(s.labelKey)),
                      selected: _season == s,
                      onSelected: (_) => setState(() => _season = s),
                    ),
                ],
              ),
              SectionHeader(context.tr('suggest.occasion')),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    key: const Key('occasion_any'),
                    label: Text(context.tr('suggest.occasion_any')),
                    selected: _occasion == null,
                    onSelected: (_) => setState(() => _occasion = null),
                  ),
                  for (final o in Occasion.values)
                    ChoiceChip(
                      key: Key('occasion_${o.name}'),
                      label: Text(context.tr(o.labelKey)),
                      selected: _occasion == o,
                      onSelected: (_) => setState(() => _occasion = o),
                    ),
                ],
              ),
              SectionHeader(context.tr('suggest.results')),
              if (result.insufficient)
                _InsufficientCard(reasons: result.missing)
              else
                for (var i = 0; i < result.candidates.length; i++)
                  _CandidateCard(
                    key: Key('candidate_$i'),
                    index: i,
                    candidate: result.candidates[i],
                    slotMap: slotMap,
                    onSave: () async {
                      final id = await _saveCandidate(result.candidates[i]);
                      if (!context.mounted) return;
                      showAppSnack(context, context.tr('outfit.saved'),
                          actionLabel: context.tr('suggest.view'),
                          onAction: () => context.push('/outfits/$id'));
                    },
                    onPlan: () async {
                      final key = localDateKey(_date);
                      final id = await _saveCandidate(result.candidates[i]);
                      try {
                        await ref
                            .read(calendarRepositoryProvider)
                            .planOutfit(key, id);
                        if (!context.mounted) return;
                        showAppSnack(
                            context,
                            context.tr('calendar.planned_for',
                                {'date': formatDateKey(context, key)}));
                      } on PlanWornException {
                        if (context.mounted) {
                          showAppSnack(context, context.tr('calendar.worn_locked'));
                        }
                      }
                    },
                  ),
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('suggest.disclaimer'), style: t.bodySmall),
              SectionHeader(context.tr('suggest.advanced_modes')),
              const CardGrid(children: [
                RegistryFeatureCard(featureId: 'outfits_suggest_advanced'),
                RegistryFeatureCard(featureId: 'outfits_try_on'),
              ]),
            ],
          );
        },
      ),
    );
  }
}

class _InsufficientCard extends StatelessWidget {
  const _InsufficientCard({required this.reasons});
  final List<Reason> reasons;

  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    return AppCard(
      key: const Key('suggest_insufficient'),
      color: pal.surfaceVariant,
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('suggest.insufficient.title'),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.s),
            for (final r in reasons)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text('• ${reasonText(context, r)}'),
              ),
            const SizedBox(height: AppSpacing.s),
            AppButton(
              key: const Key('suggest_add_items'),
              kind: AppButtonKind.secondary,
              icon: Icons.add_a_photo_outlined,
              label: context.tr('feature.wardrobe_add'),
              onPressed: () => context.go('/wardrobe/add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    super.key,
    required this.index,
    required this.candidate,
    required this.slotMap,
    required this.onSave,
    required this.onPlan,
  });
  final int index;
  final SuggestionCandidate candidate;
  final Map<String, OutfitSlot> slotMap;
  final VoidCallback onSave;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                      context.tr('suggest.candidate', {'n': index + 1}),
                      style: t.titleSmall),
                ),
                if (candidate.alreadySaved)
                  Chip(label: Text(context.tr('rule.already_saved'))),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final p in candidate.pieces)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s),
                      child: SizedBox(
                        width: 72,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GarmentImage(
                              relativePath: p.garment.photo?.thumbPath,
                              slot: p.slot,
                              semanticLabel: garmentDisplayName(context, p.garment),
                            ),
                            Text(garmentDisplayName(context, p.garment),
                                style: t.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(context.tr('suggest.why'), style: t.labelLarge),
            for (final r in candidate.reasons.where((r) => r.key != 'rule.already_saved'))
              Text('• ${reasonText(context, r)}', style: t.bodySmall),
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                AppButton(
                  key: Key('candidate_save_$index'),
                  icon: Icons.bookmark_add_outlined,
                  label: context.tr(candidate.alreadySaved
                      ? 'rule.already_saved'
                      : 'suggest.save'),
                  onPressed: candidate.alreadySaved ? null : onSave,
                ),
                AppButton(
                  key: Key('candidate_plan_$index'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.event_outlined,
                  label: context.tr('suggest.plan'),
                  onPressed: onPlan,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
