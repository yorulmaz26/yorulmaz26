import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/weather/weather_provider.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../outfits/data/advanced_context.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/domain/advanced_engine.dart';
import '../../outfits/presentation/outfit_widgets.dart';
import '../../outfits/presentation/v2/outfit_tools_screens.dart' show livePieces;
import '../../outfits/presentation/v2/v2_widgets.dart';
import '../../profile/data/user_prefs_repository.dart';
import '../../wardrobe/data/image_services.dart';
import '../../wardrobe/data/photo_pipeline.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../data/calendar_repository.dart';
import '../data/journal_repository.dart';
import '../domain/week_planner.dart';

List<String> _weekKeys(DateTime today, int offset) {
  final (start, _) = currentWeek(today);
  return [
    for (var i = 0; i < 7; i++)
      localDateKey(DateTime(start.year, start.month, start.day + offset * 7 + i))
  ];
}

// ───────────────────────── Haftalık plan ─────────────────────────

/// /calendar/week-plan — boş günler için toplu öneri; mevcut planlar
/// korunur, tek gün ayrıca düzenlenir.
class WeekPlanScreen extends ConsumerStatefulWidget {
  const WeekPlanScreen({super.key});

  @override
  ConsumerState<WeekPlanScreen> createState() => _WeekPlanState();
}

class _WeekPlanState extends ConsumerState<WeekPlanScreen> {
  int _offset = 0;
  Map<String, AdvancedCandidate?>? _proposal;
  final Set<String> _selected = {};
  final Map<String, Set<String>> _skip = {};
  bool _saving = false;

  void _propose(AdvancedInputs inp, List<String> keys, Set<String> planned,
      String? city) {
    final weathers = {
      for (final k in keys) k: ref.read(dayWeatherProvider((city, k))).value
    };
    final p = proposeWeek(
      dayKeys: keys,
      plannedDays: planned,
      requestFor: (k) => inp.request(
        season: Season.ofMonth(parseLocalDateKey(k).month),
        weather: weatherInputOf(weathers[k]),
        skipHashes: _skip[k] ?? const {},
      ),
    );
    setState(() {
      _proposal = p;
      _selected
        ..clear()
        ..addAll(p.entries.where((e) => e.value != null).map((e) => e.key));
    });
  }

  Future<void> _apply() async {
    final p = _proposal;
    if (p == null) return;
    setState(() => _saving = true);
    final cal = ref.read(calendarRepositoryProvider);
    final outfits = ref.read(outfitRepositoryProvider);
    var count = 0, skipped = 0;
    for (final k in _selected) {
      final c = p[k];
      if (c == null) continue;
      // Bu arada plan eklendiyse üzerine yazma.
      if (await cal.planForDay(k) != null) {
        skipped++;
        continue;
      }
      if (!mounted) return;
      final id = c.alreadySavedOutfitId ??
          await outfits.create(draftOf(c,
              name: context.tr('week.outfit_name',
                  {'date': formatDateKey(context, k, withWeekday: true)}),
              source: 'suggested'));
      final city = ref.read(stylePrefsProvider).value?.homeCity;
      final planId = await cal.planOutfit(k, id);
      await cal.setPlanContext(planId,
          weather: ref.read(dayWeatherProvider((city, k))).value);
      count++;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _proposal = null;
      _selected.clear();
    });
    showAppSnack(context, context.tr('week.applied', {'n': count, 's': skipped}));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final today = ref.watch(clockProvider)();
    final keys = _weekKeys(today, _offset);
    final plansAsync = ref.watch(plansInRangeProvider((keys.first, keys.last)));
    final inputs = ref.watch(advancedInputsProvider);
    final city = ref.watch(stylePrefsProvider).value?.homeCity;
    for (final k in keys) {
      ref.watch(dayWeatherProvider((city, k)));
    }
    return AppScaffold(
      title: context.tr('feature.calendar_week_plan'),
      body: plansAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(plansInRangeProvider)),
        data: (plans) {
          final byDay = {for (final p in plans) p.dateKey: p};
          final todayKey = localDateKey(today);
          return ListView(
            key: const Key('week_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              Text(context.tr('week.intro'), style: t.bodyMedium),
              const SizedBox(height: AppSpacing.s),
              SegmentedButton<int>(
                key: const Key('week_offset'),
                segments: [
                  ButtonSegment(value: 0, label: Text(context.tr('week.this'))),
                  ButtonSegment(value: 1, label: Text(context.tr('week.next'))),
                ],
                selected: {_offset},
                onSelectionChanged: (s) => setState(() {
                  _offset = s.first;
                  _proposal = null;
                  _selected.clear();
                }),
              ),
              const SizedBox(height: AppSpacing.s),
              for (final k in keys)
                _DayRow(
                  key: Key('week_day_$k'),
                  dateKey: k,
                  past: k.compareTo(todayKey) < 0,
                  plan: byDay[k],
                  weather: ref.watch(dayWeatherProvider((city, k))).value,
                  proposal: _proposal?[k],
                  proposed: _proposal?.containsKey(k) ?? false,
                  selected: _selected.contains(k),
                  onSelect: (v) => setState(() => v ? _selected.add(k) : _selected.remove(k)),
                  onOther: () {
                    final c = _proposal?[k];
                    if (c == null) return;
                    _skip.putIfAbsent(k, () => {}).add(c.hash);
                    final inp = inputs.value;
                    if (inp != null) {
                      _propose(inp, keys, {
                        ...byDay.keys,
                        ...keys.where((x) => x.compareTo(todayKey) < 0)
                      }, city);
                    }
                  },
                ),
              const SizedBox(height: AppSpacing.m),
              if (inputs.hasValue && !inputs.value!.wardrobeEmpty)
                AppButton(
                  key: const Key('week_propose'),
                  icon: Icons.auto_awesome_outlined,
                  label: context.tr(_proposal == null ? 'week.propose' : 'week.repropose'),
                  expand: true,
                  onPressed: () => _propose(inputs.value!, keys, {
                    ...byDay.keys,
                    // Geçmiş günler için öneri yapılmaz.
                    ...keys.where((x) => x.compareTo(todayKey) < 0)
                  }, city),
                ),
              if (inputs.hasValue && inputs.value!.wardrobeEmpty)
                Text(context.tr('suggest.empty.message')),
              if (_proposal != null) ...[
                const SizedBox(height: AppSpacing.s),
                AppButton(
                  key: const Key('week_apply'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.event_available_outlined,
                  label: context.tr('week.apply', {'n': _selected.length}),
                  expand: true,
                  loading: _saving,
                  onPressed: _selected.isEmpty || _saving ? null : _apply,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(context.tr('week.apply_note'), style: t.bodySmall),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DayRow extends ConsumerWidget {
  const _DayRow({
    super.key,
    required this.dateKey,
    required this.past,
    required this.plan,
    required this.weather,
    required this.proposal,
    required this.proposed,
    required this.selected,
    required this.onSelect,
    required this.onOther,
  });
  final String dateKey;
  final bool past;
  final PlanView? plan;
  final WeatherReport? weather;
  final AdvancedCandidate? proposal;
  final bool proposed;
  final bool selected;
  final ValueChanged<bool> onSelect;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final unit = ref.watch(stylePrefsProvider).value?.temperatureUnit ?? 'c';
    Widget body;
    if (plan != null) {
      body = Row(
        children: [
          Expanded(
            child: Text(
              plan!.displayName.trim().isEmpty ? context.tr('outfit.untitled') : plan!.displayName,
              style: t.bodyMedium,
            ),
          ),
          Chip(
              label: Text(context.tr(
                  plan!.worn ? 'calendar.status.worn' : 'calendar.status.planned'))),
        ],
      );
    } else if (proposed && proposal != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                key: Key('week_select_$dateKey'),
                value: selected,
                onChanged: (v) => onSelect(v ?? false),
              ),
              Expanded(
                child: Text(
                  proposal!.pieces.map((p) => garmentDisplayName(context, p.garment)).join(' · '),
                  style: t.bodySmall,
                ),
              ),
              TextButton(
                key: Key('week_other_$dateKey'),
                onPressed: onOther,
                child: Text(context.tr('week.other')),
              ),
            ],
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final p in proposal!.pieces)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: SizedBox(
                      width: 42,
                      child: GarmentImage(relativePath: p.garment.photo?.thumbPath, slot: p.slot),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    } else if (proposed) {
      body = Text(context.tr('week.no_proposal'), style: t.bodySmall);
    } else {
      body = Text(context.tr(past ? 'week.past' : 'calendar.no_plan'), style: t.bodySmall);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(formatDateKey(context, dateKey), style: t.titleSmall)),
                if (weather != null)
                  Text(weatherSummary(context, weather!, unit), style: t.bodySmall),
                IconButton(
                  key: Key('week_edit_$dateKey'),
                  tooltip: context.tr('week.edit_day'),
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: () => context.push('/calendar/day/$dateKey'),
                ),
              ],
            ),
            body,
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Takvim hava durumu ─────────────────────────

/// /calendar/weather — 7 günlük elle hava girişi; planlı kombinin havaya
/// uygunluğu ve onaylı alternatif (plan izinsiz DEĞİŞMEZ).
class CalendarWeatherScreen extends ConsumerWidget {
  const CalendarWeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final today = ref.watch(clockProvider)();
    final keys = [
      for (var i = 0; i < 7; i++)
        localDateKey(DateTime(today.year, today.month, today.day + i))
    ];
    final prefs = ref.watch(stylePrefsProvider).value ?? const StylePrefs();
    final plans = ref.watch(plansInRangeProvider((keys.first, keys.last))).value ?? const [];
    final byDay = {for (final p in plans) p.dateKey: p};
    final inputs = ref.watch(advancedInputsProvider).value;
    return AppScaffold(
      title: context.tr('feature.calendar_weather'),
      body: ListView(
        key: const Key('cal_weather_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          Text(context.tr('weather.calendar_intro'), style: t.bodyMedium),
          const SizedBox(height: AppSpacing.s),
          for (final k in keys) ...[
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.xs),
              child: Text(formatDateKey(context, k), style: t.titleSmall),
            ),
            WeatherCard(dateKey: k, city: prefs.homeCity),
            _PlanFit(
              dateKey: k,
              plan: byDay[k],
              inputs: inputs,
              weather: ref.watch(dayWeatherProvider((prefs.homeCity, k))).value,
            ),
          ],
        ],
      ),
    );
  }
}

class _PlanFit extends ConsumerWidget {
  const _PlanFit({required this.dateKey, required this.plan, required this.inputs, required this.weather});
  final String dateKey;
  final PlanView? plan;
  final AdvancedInputs? inputs;
  final WeatherReport? weather;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    if (plan == null || weather == null || inputs == null || plan!.outfit == null) {
      return const SizedBox.shrink();
    }
    final pieces = livePieces(plan!.outfit!);
    if (pieces == null) return const SizedBox.shrink();
    final req = inputs!.request(
        season: Season.ofMonth(parseLocalDateKey(dateKey).month), weather: weatherInputOf(weather));
    const engine = AdvancedSuggestionEngine();
    final eval = engine.evaluate(req, pieces);
    final concerns = eval.parts.where((p) => p.key.startsWith('suggest2.score.weather') && p.points < 0).toList();
    if (concerns.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Text(context.tr('weather.plan_ok'), key: Key('plan_ok_$dateKey'), style: t.bodySmall),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in [...concerns.map((p) => p.reason), ...eval.warnings])
            Text('• ${reasonText(context, c)}', style: t.bodySmall),
          if (!plan!.worn)
            TextButton.icon(
              key: Key('plan_alt_$dateKey'),
              icon: const Icon(Icons.autorenew_rounded),
              label: Text(context.tr('weather.suggest_alt')),
              onPressed: () async {
                final r = engine.suggest(req.copyWith(skipHashes: {eval.hash}, maxCandidates: 3));
                if (r.insufficient) {
                  showAppSnack(context, context.tr('weather.no_alt'));
                  return;
                }
                await showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  useSafeArea: true,
                  builder: (ctx) => ListView(
                    padding: const EdgeInsets.all(AppSpacing.m),
                    children: [
                      Text(ctx.tr('weather.alt_title'), style: Theme.of(ctx).textTheme.titleMedium),
                      Text(ctx.tr('weather.alt_note'), style: Theme.of(ctx).textTheme.bodySmall),
                      const SizedBox(height: AppSpacing.s),
                      for (var i = 0; i < r.candidates.length; i++)
                        AdvancedCandidateCard(
                          key: Key('alt_$i'),
                          index: i,
                          candidate: r.candidates[i],
                          onPlan: () async {
                            final ok = await planCandidate(ref, ctx, r.candidates[i], dateKey,
                                weather: weather);
                            if (ok && ctx.mounted) Navigator.of(ctx).pop();
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── Stil günlüğü ─────────────────────────

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalState();
}

class _JournalState extends ConsumerState<JournalScreen> {
  JournalFilter _filter = const JournalFilter();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final entries = ref.watch(journalEntriesProvider);
    return AppScaffold(
      title: context.tr('feature.calendar_journal'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('journal_add'),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('journal.add')),
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          useSafeArea: true,
          builder: (_) => const _JournalEditor(),
        ),
      ),
      body: entries.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(journalEntriesProvider)),
        data: (all) {
          final months = {for (final e in all) e.dateKey.substring(0, 7)}.toList()..sort((a, b) => b.compareTo(a));
          final list = all.where(_filter.matches).toList();
          return ListView(
            key: const Key('journal_list'),
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Row(
                children: [
                  const Icon(Icons.lock_outline_rounded, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(context.tr('journal.private'), style: t.bodySmall)),
                ],
              ),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                children: [
                  FilterChip(
                    key: const Key('journal_filter_photo'),
                    label: Text(context.tr('journal.filter.photo')),
                    selected: _filter.withPhoto,
                    onSelected: (v) => setState(() => _filter =
                        JournalFilter(month: _filter.month, withPhoto: v, mood: _filter.mood)),
                  ),
                  for (final m in months.take(6))
                    ChoiceChip(
                      key: Key('journal_month_$m'),
                      label: Text(m),
                      selected: _filter.month == m,
                      onSelected: (v) => setState(() => _filter = JournalFilter(
                          month: v ? m : null, withPhoto: _filter.withPhoto, mood: _filter.mood)),
                    ),
                  for (final m in Mood.values)
                    if (all.any((e) => e.mood == m.name))
                      ChoiceChip(
                        key: Key('journal_mood_${m.name}'),
                        label: Text(context.tr(m.labelKey)),
                        selected: _filter.mood == m.name,
                        onSelected: (v) => setState(() => _filter = JournalFilter(
                            month: _filter.month, withPhoto: _filter.withPhoto, mood: v ? m.name : null)),
                      ),
                ],
              ),
              const SizedBox(height: AppSpacing.s),
              if (all.isEmpty)
                EmptyState(
                  key: const Key('journal_empty'),
                  icon: Icons.auto_stories_outlined,
                  title: context.tr('journal.empty.title'),
                  message: context.tr('journal.empty.message'),
                )
              else if (list.isEmpty)
                Text(context.tr('journal.filter.none'), key: const Key('journal_filter_none'))
              else
                for (final e in list) _JournalTile(entry: e),
            ],
          );
        },
      ),
    );
  }
}

class _JournalTile extends ConsumerWidget {
  const _JournalTile({required this.entry});
  final JournalEntryView entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        key: Key('journal_entry_${entry.id}'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 72,
              child: entry.thumbPath != null
                  ? GarmentImage(relativePath: entry.thumbPath)
                  : OutfitCollage(items: [for (final s in entry.items) (thumb: s.thumbPath, slot: s.slot)]),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatDateKey(context, entry.dateKey), style: t.titleSmall),
                  if (entry.outfitName.isNotEmpty) Text(entry.outfitName, style: t.bodySmall),
                  if (entry.mood != null)
                    Text(context.tr(Mood.parse(entry.mood)?.labelKey ?? 'common.unknown'),
                        style: t.bodySmall),
                  if (entry.note != null) Text(entry.note!, style: t.bodyMedium),
                ],
              ),
            ),
            IconButton(
              key: Key('journal_delete_${entry.id}'),
              tooltip: context.tr('common.delete'),
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final ok = await confirmDialog(context,
                    title: context.tr('journal.delete.title'),
                    message: context.tr('journal.delete.message'),
                    confirmLabel: context.tr('common.delete'),
                    destructive: true);
                if (ok) await ref.read(journalRepositoryProvider).delete(entry.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _JournalEditor extends ConsumerStatefulWidget {
  const _JournalEditor();

  @override
  ConsumerState<_JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends ConsumerState<_JournalEditor> {
  late DateTime _date;
  String? _outfitId;
  StagedPhoto? _photo;
  String? _mood;
  final _note = TextEditingController();
  bool _busy = false;
  late final PhotoStore _store;

  @override
  void initState() {
    super.initState();
    _date = ref.read(clockProvider)();
    _store = ref.read(photoStoreProvider);
  }

  @override
  void dispose() {
    // Kaydedilmeden kapatılırsa seçilen fotoğraf cihazdan silinir.
    final orphan = _photo;
    if (orphan != null) _store.deleteRelative(orphan.relativePaths);
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(PhotoSource src) async {
    final path = await ref.read(imageSourceServiceProvider).pickSingle(src);
    if (path == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final staged = await ref.read(photoStoreProvider).stageFile(path);
      if (!mounted) return;
      // Kullanıcı önizlemeyi onaylamazsa dosya silinir.
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.tr('journal.photo.confirm_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 180, child: GarmentImage(relativePath: staged.photo.thumbPath, fit: BoxFit.contain)),
              const SizedBox(height: AppSpacing.s),
              Text(ctx.tr('journal.photo.confirm_message')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.tr('common.cancel'))),
            FilledButton(
                key: const Key('journal_photo_ok'),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(ctx.tr('common.add'))),
          ],
        ),
      );
      if (ok == true) {
        if (_photo != null) {
          await ref.read(photoStoreProvider).deleteRelative(_photo!.relativePaths);
        }
        setState(() => _photo = staged);
      } else {
        await ref.read(photoStoreProvider).deleteRelative(staged.relativePaths);
      }
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('journal.photo.failed'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final outfits = ref.watch(outfitsProvider).value ?? const [];
    final o = outfits.where((x) => x.id == _outfitId).firstOrNull;
    final dateKey = localDateKey(_date);
    return Padding(
      padding: EdgeInsets.only(
          left: AppSpacing.m,
          right: AppSpacing.m,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.m),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('journal.add'), style: t.titleMedium),
            const SizedBox(height: AppSpacing.s),
            ActionChip(
              key: const Key('journal_date'),
              avatar: const Icon(Icons.event_outlined),
              label: Text(formatDateKey(context, dateKey, withWeekday: false)),
              onPressed: () async {
                final now = ref.read(clockProvider)();
                final d = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(now.year - 5),
                    lastDate: now);
                if (d != null) setState(() => _date = d);
              },
            ),
            const SizedBox(height: AppSpacing.s),
            ListTile(
              key: const Key('journal_outfit'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.style_outlined),
              title: Text(o == null ? context.tr('journal.outfit_optional') : outfitTitle(context, o)),
              trailing: o == null ? null : IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: context.tr('common.clear'),
                onPressed: () => setState(() => _outfitId = null),
              ),
              onTap: () async {
                final id = await pickOutfit(context);
                if (id != null) setState(() => _outfitId = id);
              },
            ),
            Row(
              children: [
                if (_photo != null)
                  SizedBox(width: 64, child: GarmentImage(relativePath: _photo!.photo.thumbPath)),
                if (_photo != null) const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.s,
                    children: [
                      ActionChip(
                        key: const Key('journal_photo_gallery'),
                        avatar: const Icon(Icons.photo_library_outlined),
                        label: Text(context.tr('journal.photo.gallery')),
                        onPressed: _busy ? null : () => _pickPhoto(PhotoSource.gallery),
                      ),
                      ActionChip(
                        key: const Key('journal_photo_camera'),
                        avatar: const Icon(Icons.photo_camera_outlined),
                        label: Text(context.tr('journal.photo.camera')),
                        onPressed: _busy ? null : () => _pickPhoto(PhotoSource.camera),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text(context.tr('journal.photo.note'), style: t.bodySmall),
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.xs,
              children: [
                for (final m in Mood.values)
                  ChoiceChip(
                    key: Key('journal_editor_mood_${m.name}'),
                    label: Text(context.tr(m.labelKey)),
                    selected: _mood == m.name,
                    onSelected: (v) => setState(() => _mood = v ? m.name : null),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            AppTextField(
              fieldKey: const Key('journal_note'),
              label: context.tr('outfit.note'),
              controller: _note,
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.m),
            AppButton(
              key: const Key('journal_save'),
              icon: Icons.check_rounded,
              label: context.tr('common.save'),
              expand: true,
              loading: _busy,
              onPressed: _busy
                  ? null
                  : () async {
                      if (_outfitId == null && _photo == null && _note.text.trim().isEmpty) {
                        showAppSnack(context, context.tr('journal.need_content'));
                        return;
                      }
                      await ref.read(journalRepositoryProvider).add(
                            dateKey: dateKey,
                            outfitId: _outfitId,
                            photo: _photo,
                            note: _note.text,
                            mood: _mood,
                          );
                      _photo = null;
                      if (context.mounted) Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }
}
