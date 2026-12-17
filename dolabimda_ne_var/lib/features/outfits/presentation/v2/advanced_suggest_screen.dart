import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/brand.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/network/weather/weather_provider.dart';
import '../../../../core/util/ids_and_dates.dart';
import '../../../profile/data/user_prefs_repository.dart';
import '../../../wardrobe/domain/wardrobe_models.dart';
import '../../data/advanced_context.dart';
import '../../domain/advanced_engine.dart';
import '../outfit_widgets.dart';
import 'v2_widgets.dart';

/// Gelişmiş öneri — /outfits/suggest/advanced.
/// Parça kilitleme, tek parça değiştirme, yenile, hava, etkinlik/özel gün,
/// ruh hali ve açık geri bildirimle öğrenme.
class AdvancedSuggestScreen extends ConsumerStatefulWidget {
  const AdvancedSuggestScreen({
    super.key,
    this.lockedGarmentId,
    this.event,
    this.mood,
    this.dateKey,
    this.titleKey = 'feature.outfits_suggest_advanced',
  });
  final String? lockedGarmentId;
  final SpecialEvent? event;
  final Mood? mood;
  final String? dateKey;
  final String titleKey;

  @override
  ConsumerState<AdvancedSuggestScreen> createState() => _AdvancedSuggestState();
}

class _AdvancedSuggestState extends ConsumerState<AdvancedSuggestScreen> {
  late DateTime _date;
  late Season _season;
  Occasion? _occasion;
  SpecialEvent? _event;
  Mood? _mood;
  final Set<String> _locked = {};
  final Set<String> _skip = {};

  /// Değiştirilen adaylar (sıra → yeni aday).
  final Map<int, AdvancedCandidate> _overrides = {};
  final Map<String, String> _verdicts = {};

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _date = widget.dateKey != null && isValidLocalDateKey(widget.dateKey!)
        ? parseLocalDateKey(widget.dateKey!)
        : now;
    _season = Season.ofMonth(_date.month);
    _event = widget.event;
    _mood = widget.mood;
    if (widget.lockedGarmentId != null) _locked.add(widget.lockedGarmentId!);
  }

  String get _dateKey => localDateKey(_date);

  void _reset() {
    _overrides.clear();
    _skip.clear();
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
        _reset();
      });
    }
  }

  Map<String, String> get _ctx => {
        'date': _dateKey,
        if (_event != null) 'event': _event!.id,
        if (_mood != null) 'mood': _mood!.name,
        if (_occasion != null) 'occasion': _occasion!.name,
      };

  @override
  Widget build(BuildContext context) {
    final inputs = ref.watch(advancedInputsProvider);
    final prefs = ref.watch(stylePrefsProvider).value ?? const StylePrefs();
    final weather =
        ref.watch(dayWeatherProvider((prefs.homeCity, _dateKey))).value;
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr(widget.titleKey),
      body: inputs.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(advancedInputsProvider)),
        data: (inp) {
          if (inp.wardrobeEmpty) {
            return EmptyState(
              key: const Key('adv_empty_wardrobe'),
              icon: Icons.checkroom_outlined,
              photo: BrandPhotos.emptyWardrobe,
              title: context.tr('suggest.empty.title'),
              message: context.tr('suggest.empty.message'),
              actionLabel: context.tr('feature.wardrobe_add'),
              onAction: () => context.go('/wardrobe/add'),
            );
          }
          final req = inp.request(
            season: _season,
            weather: weatherInputOf(weather),
            occasion: _occasion,
            event: _event,
            mood: _mood,
            locked: _locked,
            skipHashes: _skip,
          );
          const engine = AdvancedSuggestionEngine();
          final result = engine.suggest(req);
          final cands = [
            for (var i = 0; i < result.candidates.length; i++)
              _overrides[i] ?? result.candidates[i]
          ];
          return ListView(
            key: const Key('adv_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              Text(context.tr('suggest2.intro'), style: t.bodyMedium),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  ActionChip(
                    key: const Key('adv_date'),
                    avatar: const Icon(Icons.event_outlined),
                    label: Text(formatDateKey(context, _dateKey, withWeekday: false)),
                    onPressed: _pickDate,
                  ),
                  ActionChip(
                    key: const Key('adv_strictness'),
                    avatar: const Icon(Icons.tune_rounded),
                    label: Text(context.tr(RuleStrictness.parse(prefs.ruleStrictness).labelKey)),
                    onPressed: () => context.push('/profile/style/advanced'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s),
              WeatherCard(
                dateKey: _dateKey,
                city: prefs.homeCity,
                onChanged: (_) => setState(_reset),
              ),
              SectionHeader(context.tr('suggest2.locked')),
              LockedChips(
                locked: _locked,
                onRemove: (id) => setState(() {
                  _locked.remove(id);
                  _reset();
                }),
                onAdd: () async {
                  final id = await pickGarment(context,
                      slots: OutfitSlot.values.toSet(),
                      exclude: _locked,
                      titleKey: 'suggest2.lock_pick');
                  if (id != null) {
                    setState(() {
                      _locked.add(id);
                      _reset();
                    });
                  }
                },
              ),
              SectionHeader(context.tr('suggest.season')),
              _chips<Season>(Season.values, _season, (s) => s.labelKey, 'season',
                  (s) => setState(() {
                        _season = s!;
                        _reset();
                      }),
                  allowNone: false),
              SectionHeader(context.tr('events.title')),
              _chips<SpecialEvent>(SpecialEvent.values, _event, (e) => e.labelKey, 'event',
                  (e) => setState(() {
                        _event = e;
                        _reset();
                      })),
              if (_event != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(context.tr(_event!.hintKey), style: t.bodySmall),
                ),
              if (_event == null) ...[
                SectionHeader(context.tr('suggest.occasion')),
                _chips<Occasion>(Occasion.values, _occasion, (o) => o.labelKey, 'occasion',
                    (o) => setState(() {
                          _occasion = o;
                          _reset();
                        })),
              ],
              SectionHeader(context.tr('mood.title')),
              _chips<Mood>(Mood.values, _mood, (m) => m.labelKey, 'mood',
                  (m) => setState(() {
                        _mood = m;
                        _reset();
                      })),
              SectionHeader(context.tr('suggest.results'),
                  action: result.totalValid > 0
                      ? Text(context.tr('suggest2.valid_count', {'n': result.totalValid}),
                          style: t.bodySmall)
                      : null),
              if (result.insufficient)
                MissingCard(reasons: result.missing)
              else
                for (var i = 0; i < cands.length; i++)
                  AdvancedCandidateCard(
                    key: Key('adv_candidate_$i'),
                    index: i,
                    candidate: cands[i],
                    locked: _locked,
                    verdict: _verdicts[cands[i].hash],
                    onToggleLock: (p) => setState(() {
                      if (!_locked.remove(p.garment.id)) _locked.add(p.garment.id);
                      _reset();
                    }),
                    onReplace: (p) async {
                      final opts = engine.replaceOptions(req, cands[i].pieces, p.slot);
                      final pick = await pickReplacement(context, opts, p.slot);
                      if (pick != null) setState(() => _overrides[i] = pick.candidate);
                    },
                    onFeedback: (like) async {
                      await sendFeedback(context, ref, cands[i], like, _ctx);
                      if (!mounted) return;
                      final v = await ref
                          .read(suggestionFeedbackRepositoryProvider)
                          .verdictFor(cands[i].garmentIds);
                      if (mounted) setState(() => _verdicts[cands[i].hash] = v ?? '');
                    },
                    onSave: () async {
                      final id = await saveCandidate(ref, context, cands[i], _dateKey,
                          occasion: _event?.id ?? _occasion?.name, mood: _mood?.name);
                      if (!context.mounted) return;
                      showAppSnack(context, context.tr('outfit.saved'),
                          actionLabel: context.tr('suggest.view'),
                          onAction: () => context.push('/outfits/$id'));
                    },
                    onPlan: () => planCandidate(ref, context, cands[i], _dateKey,
                        occasion: _event?.id ?? _occasion?.name,
                        mood: _mood?.name,
                        weather: weather),
                  ),
              if (!result.insufficient)
                AppButton(
                  key: const Key('adv_refresh'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.refresh_rounded,
                  label: context.tr('suggest2.more'),
                  onPressed: () => setState(() {
                    _skip.addAll(cands.map((c) => c.hash));
                    _overrides.clear();
                  }),
                ),
              if (_skip.isNotEmpty)
                TextButton(
                  key: const Key('adv_restart'),
                  onPressed: () => setState(_reset),
                  child: Text(context.tr('suggest2.restart')),
                ),
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('suggest2.disclaimer'), style: t.bodySmall),
            ],
          );
        },
      ),
    );
  }

  Widget _chips<T>(List<T> values, T? selected, String Function(T) label,
      String keyPrefix, ValueChanged<T?> onSelect,
      {bool allowNone = true}) {
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.xs,
      children: [
        if (allowNone)
          ChoiceChip(
            key: Key('${keyPrefix}_any'),
            label: Text(context.tr('suggest.occasion_any')),
            selected: selected == null,
            onSelected: (_) => onSelect(null),
          ),
        for (final v in values)
          ChoiceChip(
            key: Key('${keyPrefix}_${v is Enum ? v.name : v}'),
            label: Text(context.tr(label(v))),
            selected: selected == v,
            onSelected: (_) => onSelect(v),
          ),
      ],
    );
  }
}
