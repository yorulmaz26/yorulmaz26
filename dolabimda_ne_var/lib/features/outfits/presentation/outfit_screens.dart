import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/coming_soon_screen.dart' show featureRegistryProvider;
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
import '../domain/suggestion_engine.dart' show slotOfGarment;
import 'outfit_widgets.dart';

export 'suggest_screen.dart';

/// V2 kombin modülleri: V1'de kendi rotalarında Yakında.
const _v2OutfitModules = [
  'outfits_suggest_advanced',
  'outfits_one_five',
  'outfits_replace',
  'outfits_mood',
  'outfits_recreate',
  'outfits_refresh',
  'outfits_poll',
  'outfits_couple',
  'outfits_accessories',
];

final _favoritesOnlyProvider =
    NotifierProvider<_FavOnly, bool>(_FavOnly.new);

class _FavOnly extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
}

// ─────────────────────────── /outfits ───────────────────────────

class OutfitsScreen extends ConsumerWidget {
  const OutfitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outfits = ref.watch(outfitsProvider);
    final favOnly = ref.watch(_favoritesOnlyProvider);
    return AppScaffold(
      title: context.tr('tab.outfits'),
      showBack: false,
      floatingActionButton: FloatingActionButton(
        key: const Key('outfits_fab'),
        tooltip: context.tr('feature.outfits_create'),
        onPressed: () => context.push('/outfits/create'),
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        key: const Key('outfits_list'),
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          const OutfitsCalendarSwitch(calendarSelected: false),
          const SizedBox(height: AppSpacing.s),
          const BrandPhoto(BrandPhotos.outfitsTab,
              aspectRatio: 2.6, maxHeightFactor: 0.2),
          SectionHeader(context.tr('outfits.modes')),
          const CardGrid(children: [
            RegistryFeatureCard(featureId: 'outfits_create'),
            RegistryFeatureCard(featureId: 'outfits_suggest_basic'),
            RegistryFeatureCard(featureId: 'outfits_try_on'),
          ]),
          SectionHeader(
            context.tr('outfits.saved'),
            action: FilterChip(
              key: const Key('outfits_fav_filter'),
              label: Text(context.tr('common.favorites')),
              selected: favOnly,
              onSelected: (_) =>
                  ref.read(_favoritesOnlyProvider.notifier).toggle(),
            ),
          ),
          outfits.when(
            loading: () => const SizedBox(height: 200, child: LoadingState()),
            error: (e, _) => ErrorState(
                onRetry: () => ref.invalidate(outfitsProvider)),
            data: (list) {
              final shown = favOnly ? list.where((o) => o.favorite).toList() : list;
              if (shown.isEmpty) {
                return EmptyState(
                  key: const Key('outfits_empty'),
                  icon: Icons.style_outlined,
                  photo: BrandPhotos.emptyOutfits,
                  title: context.tr(favOnly
                      ? 'outfits.empty_fav.title'
                      : 'outfits.empty.title'),
                  message: context.tr('outfits.empty.message'),
                  actionLabel: context.tr('feature.outfits_create'),
                  onAction: () => context.push('/outfits/create'),
                );
              }
              return CardGrid(children: [
                for (final o in shown)
                  OutfitCard(
                    outfit: o,
                    onTap: () => context.push('/outfits/${o.id}'),
                  ),
              ]);
            },
          ),
          SectionHeader(context.tr('outfits.more_modes')),
          CardGrid(children: [
            for (final id in _v2OutfitModules) RegistryFeatureCard(featureId: id),
          ]),
        ],
      ),
    );
  }
}

// ───────────────────────── Kombin düzenleyici ─────────────────────────

class OutfitEditorScreen extends ConsumerStatefulWidget {
  const OutfitEditorScreen(
      {super.key, this.id, this.copyFromId, this.withGarmentId});
  final String? id;
  final String? copyFromId;
  final String? withGarmentId;

  @override
  ConsumerState<OutfitEditorScreen> createState() => _OutfitEditorState();
}

class _OutfitEditorState extends ConsumerState<OutfitEditorScreen> {
  final _name = TextEditingController();
  final _note = TextEditingController();
  bool _favorite = false;
  bool _onePieceMode = false;
  String _source = 'manual';
  final Map<OutfitSlot, String> _main = {};
  final List<String> _accessories = [];
  List<String> _errors = const [];
  bool _loading = true;
  bool _saving = false;
  bool _notFound = false;

  bool get _editing => widget.id != null;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final repo = ref.read(outfitRepositoryProvider);
    final sourceId = widget.id ?? widget.copyFromId;
    if (sourceId != null) {
      final o = await repo.byId(sourceId);
      if (o == null) {
        if (mounted) {
          setState(() {
            _notFound = true;
            _loading = false;
          });
        }
        return;
      }
      _name.text = o.name;
      _note.text = o.note ?? '';
      _favorite = widget.id != null && o.favorite;
      _source = widget.id != null ? o.source : 'copy';
      for (final i in o.ordered) {
        if (i.removed) continue;
        if (i.slot == OutfitSlot.accessory) {
          _accessories.add(i.garmentId!);
        } else {
          _main[i.slot] = i.garmentId!;
        }
      }
      _onePieceMode = _main.containsKey(OutfitSlot.onePiece);
    } else if (widget.withGarmentId != null) {
      final g = await ref.read(wardrobeRepositoryProvider).byId(widget.withGarmentId!);
      if (g != null) {
        final slot = slotOfGarment(g, ref.read(slotMapProvider));
        if (slot == OutfitSlot.accessory) {
          _accessories.add(g.id);
        } else {
          _main[slot] = g.id;
          _onePieceMode = slot == OutfitSlot.onePiece;
        }
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  List<DraftPiece> get _pieces => [
        if (_onePieceMode && _main[OutfitSlot.onePiece] != null)
          DraftPiece(OutfitSlot.onePiece, _main[OutfitSlot.onePiece]!),
        if (!_onePieceMode && _main[OutfitSlot.top] != null)
          DraftPiece(OutfitSlot.top, _main[OutfitSlot.top]!),
        if (!_onePieceMode && _main[OutfitSlot.bottom] != null)
          DraftPiece(OutfitSlot.bottom, _main[OutfitSlot.bottom]!),
        if (_main[OutfitSlot.outer] != null)
          DraftPiece(OutfitSlot.outer, _main[OutfitSlot.outer]!),
        if (_main[OutfitSlot.shoes] != null)
          DraftPiece(OutfitSlot.shoes, _main[OutfitSlot.shoes]!),
        for (final a in _accessories) DraftPiece(OutfitSlot.accessory, a),
      ];

  Set<String> get _usedIds => {..._pieces.map((p) => p.garmentId)};

  Future<void> _pick(OutfitSlot slot) async {
    final id = await pickGarment(
      context,
      slots: {slot},
      exclude: _usedIds.difference({_main[slot]}.whereType<String>().toSet()),
      titleKey: slot.labelKey,
    );
    if (id == null) return;
    setState(() {
      if (slot == OutfitSlot.accessory) {
        _accessories.add(id);
      } else {
        _main[slot] = id;
      }
      _errors = const [];
    });
  }

  Future<void> _save() async {
    final pieces = _pieces;
    final errors = validateDraft(pieces);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      announce(context, errors.map(context.tr).join('. '));
      return;
    }
    setState(() => _saving = true);
    final draft = OutfitDraft(
      name: _name.text,
      note: _note.text,
      favorite: _favorite,
      source: _source,
      pieces: pieces,
    );
    try {
      final repo = ref.read(outfitRepositoryProvider);
      if (_editing) {
        await repo.update(widget.id!, draft);
        if (!mounted) return;
        showAppSnack(context, context.tr('common.saved'));
        context.pop();
      } else {
        final id = await repo.create(draft);
        if (!mounted) return;
        showAppSnack(context, context.tr('outfit.saved'));
        context.go('/outfits/$id');
      }
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('state.error.message'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = context.tr(_editing ? 'feature.outfit_edit' : 'feature.outfits_create');
    if (_loading) return AppScaffold(title: title, body: const LoadingState());
    if (_notFound) {
      return AppScaffold(
        title: title,
        body: EmptyState(
          icon: Icons.search_off_rounded,
          title: context.tr('outfit.not_found'),
        ),
      );
    }
    final garments = {
      for (final g in ref.watch(garmentsProvider).value ?? const <GarmentModel>[])
        g.id: g
    };
    final pal = AppTokens.of(context).palette;
    final notClean = [
      for (final p in _pieces)
        if (garments[p.garmentId] != null &&
            !garments[p.garmentId]!.status.wearable)
          garments[p.garmentId]!
    ];

    Widget slotTile(OutfitSlot slot, {bool required = false}) {
      final g = garments[_main[slot]];
      return _SlotTile(
        key: Key('slot_${slot.name}'),
        slot: slot,
        garment: g,
        required: required,
        onTap: () => _pick(slot),
        onClear: g == null ? null : () => setState(() => _main.remove(slot)),
      );
    }

    return AppScaffold(
      title: title,
      actions: [
        IconButton(
          key: const Key('editor_favorite'),
          tooltip: context.tr('common.favorite'),
          isSelected: _favorite,
          icon: const Icon(Icons.favorite_border_rounded),
          selectedIcon: Icon(Icons.favorite_rounded, color: pal.primary),
          onPressed: () => setState(() => _favorite = !_favorite),
        ),
      ],
      body: ListView(
        key: const Key('outfit_editor'),
        padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.xxl),
        children: [
          AppTextField(
            fieldKey: const Key('outfit_name'),
            controller: _name,
            label: context.tr('outfit.name'),
            hint: context.tr('outfit.name_hint'),
            textInputAction: TextInputAction.done,
          ),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              key: const Key('body_mode'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: false, label: Text(context.tr('outfit.mode.separates'))),
                ButtonSegment(
                    value: true, label: Text(context.tr('outfit.mode.one_piece'))),
              ],
              selected: {_onePieceMode},
              onSelectionChanged: (s) => setState(() {
                _onePieceMode = s.first;
                _errors = const [];
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          if (_onePieceMode)
            slotTile(OutfitSlot.onePiece, required: true)
          else ...[
            slotTile(OutfitSlot.top, required: true),
            slotTile(OutfitSlot.bottom, required: true),
          ],
          slotTile(OutfitSlot.outer),
          slotTile(OutfitSlot.shoes),
          SectionHeader(
            context.tr('slot.accessory'),
            action: TextButton.icon(
              key: const Key('add_accessory'),
              onPressed: () => _pick(OutfitSlot.accessory),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('outfit.add_accessory')),
            ),
          ),
          if (_accessories.isEmpty)
            Text(context.tr('outfit.no_accessories'),
                style: Theme.of(context).textTheme.bodySmall),
          for (var i = 0; i < _accessories.length; i++)
            _AccessoryRow(
              key: Key('acc_${_accessories[i]}'),
              garment: garments[_accessories[i]],
              canUp: i > 0,
              canDown: i < _accessories.length - 1,
              onUp: () => setState(() {
                final x = _accessories.removeAt(i);
                _accessories.insert(i - 1, x);
              }),
              onDown: () => setState(() {
                final x = _accessories.removeAt(i);
                _accessories.insert(i + 1, x);
              }),
              onRemove: () => setState(() => _accessories.removeAt(i)),
            ),
          const SizedBox(height: AppSpacing.m),
          AppTextField(
            fieldKey: const Key('outfit_note'),
            controller: _note,
            label: context.tr('outfit.note'),
            maxLines: 3,
          ),
          if (notClean.isNotEmpty)
            AppCard(
              key: const Key('editor_not_clean_warning'),
              color: pal.surfaceVariant,
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: pal.textSecondary),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: Text(context.tr('outfit.warning.not_clean', {
                      'items': notClean
                          .map((g) =>
                              '${garmentDisplayName(context, g)} (${context.tr(g.status.labelKey)})')
                          .join(', ')
                    })),
                  ),
                ],
              ),
            ),
          if (_errors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.m),
              child: Semantics(
                liveRegion: true,
                child: Column(
                  key: const Key('editor_errors'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final e in _errors)
                      Text(context.tr(e),
                          style: TextStyle(color: pal.error)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.l),
          AppButton(
            key: const Key('outfit_save'),
            label: context.tr('common.save'),
            icon: Icons.check_rounded,
            expand: true,
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _SlotTile extends ConsumerWidget {
  const _SlotTile({
    super.key,
    required this.slot,
    required this.garment,
    required this.onTap,
    this.onClear,
    this.required = false,
  });
  final OutfitSlot slot;
  final GarmentModel? garment;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool required;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final label = context.tr(slot.labelKey);
    final value = garment == null
        ? context.tr('outfit.choose')
        : garmentDisplayName(context, garment!);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.s),
        child: Semantics(
          button: true,
          label: '$label${required ? ', ${context.tr('common.required')}' : ''}: $value',
          excludeSemantics: true,
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: GarmentImage(
                  relativePath: garment?.photo?.thumbPath,
                  slot: slot,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(required ? '$label *' : label, style: t.labelLarge),
                    Text(value,
                        style: t.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  tooltip: context.tr('common.clear'),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClear,
                )
              else
                const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccessoryRow extends StatelessWidget {
  const _AccessoryRow({
    super.key,
    required this.garment,
    required this.canUp,
    required this.canDown,
    required this.onUp,
    required this.onDown,
    required this.onRemove,
  });
  final GarmentModel? garment;
  final bool canUp;
  final bool canDown;
  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final name = garment == null
        ? context.tr('outfit.removed_from_closet')
        : garmentDisplayName(context, garment!);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: GarmentImage(
                relativePath: garment?.photo?.thumbPath,
                slot: OutfitSlot.accessory),
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis)),
          IconButton(
            tooltip: context.tr('outfit.move_up'),
            onPressed: canUp ? onUp : null,
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
          IconButton(
            tooltip: context.tr('outfit.move_down'),
            onPressed: canDown ? onDown : null,
            icon: const Icon(Icons.arrow_downward_rounded),
          ),
          IconButton(
            tooltip: context.tr('common.delete'),
            onPressed: onRemove,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── Kombin detayı ───────────────────────────

class OutfitDetailScreen extends ConsumerWidget {
  const OutfitDetailScreen({super.key, required this.id});
  final String id;

  Future<void> _plan(BuildContext context, WidgetRef ref) async {
    final now = ref.read(clockProvider)();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      helpText: context.tr('outfit.plan_to_calendar'),
    );
    if (d == null || !context.mounted) return;
    final key = localDateKey(d);
    try {
      await ref.read(calendarRepositoryProvider).planOutfit(key, id);
      if (!context.mounted) return;
      showAppSnack(context, context.tr('calendar.planned_for', {'date': formatDateKey(context, key)}),
          actionLabel: context.tr('common.see_all'),
          onAction: () => context.go('/calendar/day/$key'));
    } on PlanWornException {
      if (context.mounted) showAppSnack(context, context.tr('calendar.worn_locked'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(outfitProvider(id));
    final today = localDateKey(ref.watch(clockProvider)());
    final wearDates = ref.watch(outfitWearDatesProvider(id)).value ?? const [];
    final todayPlan = ref.watch(dayPlanProvider(today)).value;
    final pal = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;

    return async.when(
      loading: () => AppScaffold(
          title: context.tr('feature.outfit_detail'), body: const LoadingState()),
      error: (e, _) => AppScaffold(
          title: context.tr('feature.outfit_detail'),
          body: ErrorState(onRetry: () => ref.invalidate(outfitProvider(id)))),
      data: (o) {
        if (o == null) {
          return AppScaffold(
            title: context.tr('feature.outfit_detail'),
            body: EmptyState(
              key: const Key('outfit_not_found'),
              icon: Icons.search_off_rounded,
              title: context.tr('outfit.not_found'),
              actionLabel: context.tr('tab.outfits'),
              onAction: () => context.go('/outfits'),
            ),
          );
        }
        final wornToday = wearDates.contains(today);
        final repo = ref.read(outfitRepositoryProvider);
        final reg = ref.watch(featureRegistryProvider);
        final cal = ref.read(calendarRepositoryProvider);
        return AppScaffold(
          title: outfitTitle(context, o),
          actions: [
            IconButton(
              key: const Key('detail_favorite'),
              tooltip: context.tr('common.favorite'),
              isSelected: o.favorite,
              icon: const Icon(Icons.favorite_border_rounded),
              selectedIcon: Icon(Icons.favorite_rounded, color: pal.primary),
              onPressed: () => repo.setFavorite(o.id, !o.favorite),
            ),
            IconButton(
              key: const Key('detail_edit'),
              tooltip: context.tr('common.edit'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/outfits/${o.id}/edit'),
            ),
            PopupMenuButton<String>(
              key: const Key('detail_menu'),
              tooltip: context.tr('outfit.more'),
              onSelected: (v) async {
                if (v == 'copy') {
                  context.push('/outfits/create?copy=${o.id}');
                } else if (v.startsWith('/')) {
                  context.push('$v?outfit=${o.id}');
                } else if (v == 'delete') {
                  final ok = await confirmDialog(
                    context,
                    title: context.tr('outfit.delete.title'),
                    message: context.tr('outfit.delete.message'),
                    confirmLabel: context.tr('common.delete'),
                    destructive: true,
                  );
                  if (!ok) return;
                  await repo.delete(o.id);
                  if (context.mounted) {
                    showAppSnack(context, context.tr('common.deleted'));
                    context.go('/outfits');
                  }
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                    key: const Key('menu_copy'),
                    value: 'copy',
                    child: Text(ctx.tr('outfit.copy'))),
                // V2 araçları (yalnızca bu derlemede açıksa).
                for (final (id, route) in const [
                  ('outfits_replace', '/outfits/replace'),
                  ('outfits_refresh', '/outfits/refresh'),
                  ('outfits_accessories', '/outfits/accessories'),
                ])
                  if (reg.isAvailable(id))
                    PopupMenuItem(
                        key: Key('menu_$id'),
                        value: route,
                        child: Text(ctx.tr('feature.$id'))),
                PopupMenuItem(
                    key: const Key('menu_delete'),
                    value: 'delete',
                    child: Text(ctx.tr('common.delete'))),
              ],
            ),
          ],
          body: ListView(
            key: const Key('outfit_detail'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              const SizedBox(height: AppSpacing.s),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: OutfitCollage(
                    items: collageOf(o),
                    semanticLabel: outfitTitle(context, o),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  AppButton(
                    key: const Key('detail_plan'),
                    kind: AppButtonKind.secondary,
                    icon: Icons.event_outlined,
                    label: context.tr('outfit.plan_to_calendar'),
                    onPressed: () => _plan(context, ref),
                  ),
                  if (!wornToday)
                    AppButton(
                      key: const Key('detail_worn_today'),
                      icon: Icons.check_circle_outline_rounded,
                      label: context.tr('outfit.worn_today'),
                      onPressed: () async {
                        await cal.markOutfitWorn(o.id, today);
                        if (context.mounted) {
                          showAppSnack(context, context.tr('outfit.worn_today_done'));
                        }
                      },
                    )
                  else
                    AppButton(
                      key: const Key('detail_undo_worn'),
                      kind: AppButtonKind.text,
                      icon: Icons.undo_rounded,
                      label: context.tr('outfit.worn_today_undo'),
                      onPressed: () async {
                        if (todayPlan != null && todayPlan.outfitId == o.id) {
                          await cal.undoWorn(todayPlan.id);
                        } else {
                          await cal.unmarkOutfitWorn(o.id, today);
                        }
                      },
                    ),
                ],
              ),
              SectionHeader(context.tr('outfit.pieces')),
              for (final i in o.ordered)
                ListTile(
                  key: Key('detail_item_${i.id}'),
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: AppSizes.minTouchTarget,
                  leading: SizedBox(
                    width: 48,
                    child: GarmentImage(relativePath: i.thumbPath, slot: i.slot),
                  ),
                  title: Text(
                    i.name.trim().isEmpty
                        ? context.tr(L10n.of(context).has(i.categoryId ?? '')
                            ? i.categoryId!
                            : 'outfit.unnamed_garment')
                        : i.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(i.removed
                      ? '${context.tr(i.slot.labelKey)} · ${context.tr('outfit.removed_from_closet')}'
                      : '${context.tr(i.slot.labelKey)} · ${context.tr(i.live!.status.labelKey)}'),
                ),
              if (o.note != null) ...[
                SectionHeader(context.tr('outfit.note')),
                Text(o.note!, style: t.bodyMedium),
              ],
              SectionHeader(context.tr('outfit.history')),
              if (wearDates.isEmpty)
                Text(context.tr('outfit.history_empty'), style: t.bodySmall)
              else
                for (final d in wearDates.take(20))
                  Text('• ${formatDateKey(context, d)}', style: t.bodyMedium),
            ],
          ),
        );
      },
    );
  }
}
