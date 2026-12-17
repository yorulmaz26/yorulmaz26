import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/brand.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/network/weather/weather_provider.dart';
import '../../../../core/util/ids_and_dates.dart';
import '../../../calendar/data/calendar_repository.dart';
import '../../../profile/data/notification_prefs_repository.dart';
import '../../../profile/data/user_prefs_repository.dart';
import '../../../wardrobe/data/wardrobe_repository.dart';
import '../../../wardrobe/domain/wardrobe_models.dart';
import '../../data/advanced_context.dart';
import '../../data/daily_reminder.dart';
import '../../domain/advanced_engine.dart';
import '../../domain/outfit_models.dart';
import '../outfit_widgets.dart';
import 'outfit_tools_screens.dart' show livePieces;
import 'v2_widgets.dart';

/// Günlük giyim asistanı — /daily-style.
class DailyStyleScreen extends ConsumerStatefulWidget {
  const DailyStyleScreen({super.key});

  @override
  ConsumerState<DailyStyleScreen> createState() => _DailyStyleState();
}

class _DailyStyleState extends ConsumerState<DailyStyleScreen> {
  bool _tomorrow = false;
  bool _showAlternatives = false;
  bool _refreshed = false;

  DateTime get _day {
    final n = ref.read(clockProvider)();
    return DateTime(n.year, n.month, n.day + (_tomorrow ? 1 : 0));
  }

  String get _dayKey => localDateKey(_day);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final prefs = ref.watch(stylePrefsProvider).value ?? const StylePrefs();
    final plan = ref.watch(dayPlanProvider(_dayKey));
    final weather = ref.watch(dayWeatherProvider((prefs.homeCity, _dayKey))).value;
    final inputs = ref.watch(advancedInputsProvider);
    final reminder = ref.watch(dailyReminderPrefProvider).value;
    if (reminder != null && !_refreshed) {
      _refreshed = true;
      // Açıksa bir sonraki sabahı yeniden kur (izin sessizce istenmez).
      final title = context.tr('daily.notif.title');
      final body = context.tr('daily.notif.body');
      final svc = ref.read(dailyReminderServiceProvider);
      Future.microtask(() => svc.refresh(reminder, title: title, body: body));
    }

    return AppScaffold(
      title: context.tr('feature.daily_style'),
      body: inputs.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(advancedInputsProvider)),
        data: (inp) {
          final req = inp.request(
              season: Season.ofMonth(_day.month), weather: weatherInputOf(weather), max: 3);
          const engine = AdvancedSuggestionEngine();
          final p = plan.value;
          final planPieces = p?.outfit == null ? null : livePieces(p!.outfit!);
          final planEval = (planPieces != null && weather != null)
              ? engine.evaluate(req, planPieces)
              : null;
          final weatherConcern = planEval != null &&
              planEval.parts.any((x) => x.key.startsWith('suggest2.score.weather') && x.points < 0);
          final suggestions = (p == null || _showAlternatives) && !inp.wardrobeEmpty
              ? engine.suggest(p?.outfit == null
                  ? req
                  : req.copyWith(skipHashes: {if (planEval != null) planEval.hash}))
              : null;
          return ListView(
            key: const Key('daily_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              const BrandPhoto(BrandPhotos.homeDailyStyle,
                  aspectRatio: 16 / 9, maxHeightFactor: 0.2),
              const SizedBox(height: AppSpacing.m),
              SegmentedButton<bool>(
                key: const Key('daily_day'),
                segments: [
                  ButtonSegment(value: false, label: Text(context.tr('common.today'))),
                  ButtonSegment(value: true, label: Text(context.tr('daily.tomorrow'))),
                ],
                selected: {_tomorrow},
                onSelectionChanged: (s) => setState(() {
                  _tomorrow = s.first;
                  _showAlternatives = false;
                }),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(formatDateKey(context, _dayKey), style: t.titleMedium),
              const SizedBox(height: AppSpacing.s),
              WeatherCard(dateKey: _dayKey, city: prefs.homeCity),
              SectionHeader(context.tr('daily.plan')),
              if (p != null)
                _PlanCard(
                  plan: p,
                  isToday: !_tomorrow,
                  weatherConcern: weatherConcern,
                  onAlternatives: () => setState(() => _showAlternatives = true),
                )
              else
                Text(context.tr('daily.no_plan'), key: const Key('daily_no_plan')),
              if (suggestions != null) ...[
                SectionHeader(context.tr(p == null ? 'daily.suggestions' : 'daily.alternatives')),
                if (p != null)
                  Text(context.tr('daily.alternatives_note'), style: t.bodySmall),
                if (inp.wardrobeEmpty)
                  Text(context.tr('suggest.empty.message'))
                else if (suggestions.insufficient)
                  MissingCard(reasons: suggestions.missing)
                else
                  for (var i = 0; i < suggestions.candidates.length; i++)
                    AdvancedCandidateCard(
                      key: Key('daily_candidate_$i'),
                      index: i,
                      candidate: suggestions.candidates[i],
                      onFeedback: (like) => sendFeedback(
                          context, ref, suggestions.candidates[i], like, {'mode': 'daily'}),
                      onPlan: () async {
                        final ok = await planCandidate(
                            ref, context, suggestions.candidates[i], _dayKey,
                            weather: weather);
                        if (ok && mounted) setState(() => _showAlternatives = false);
                      },
                    ),
              ],
              SectionHeader(context.tr('daily.reminder')),
              _ReminderTile(pref: reminder ?? ReminderPref.defaults),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  ActionChip(
                    key: const Key('daily_week_plan'),
                    avatar: const Icon(Icons.view_week_outlined),
                    label: Text(context.tr('feature.calendar_week_plan')),
                    onPressed: () => context.push('/calendar/week-plan'),
                  ),
                  ActionChip(
                    key: const Key('daily_events'),
                    avatar: const Icon(Icons.celebration_outlined),
                    label: Text(context.tr('feature.special_events')),
                    onPressed: () => context.push('/special-events'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({
    required this.plan,
    required this.isToday,
    required this.weatherConcern,
    required this.onAlternatives,
  });
  final PlanView plan;
  final bool isToday;
  final bool weatherConcern;
  final VoidCallback onAlternatives;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    final items = plan.outfit != null
        ? collageOf(plan.outfit!)
        : [for (final s in plan.snapshotItems) (thumb: s.thumbPath, slot: s.slot)];
    final name = plan.displayName.trim().isEmpty ? context.tr('outfit.untitled') : plan.displayName;
    return AppCard(
      key: const Key('daily_plan_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(width: 72, child: OutfitCollage(items: items)),
              const SizedBox(width: AppSpacing.m),
              Expanded(child: Text(name, style: t.titleSmall)),
              Chip(
                label: Text(context.tr(plan.worn ? 'calendar.status.worn' : 'calendar.status.planned')),
              ),
            ],
          ),
          if (weatherConcern)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: pal.accent),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                      child: Text(context.tr('daily.weather_concern'),
                          key: const Key('daily_weather_concern'), style: t.bodySmall)),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: [
              if (isToday && !plan.worn)
                AppButton(
                  key: const Key('daily_wore_it'),
                  icon: Icons.check_rounded,
                  label: context.tr('calendar.confirm_worn'),
                  onPressed: () async {
                    await ref.read(calendarRepositoryProvider).confirmWorn(plan.id);
                    if (!context.mounted) return;
                    showAppSnack(context, context.tr('calendar.worn_done'));
                    final garments = <GarmentModel>[
                      for (final i in plan.outfit?.ordered ?? const <OutfitItemView>[])
                        if (i.live != null && i.live!.status == GarmentStatus.clean) i.live!
                    ];
                    if (garments.isEmpty) return;
                    final dirty = await askWhichGotDirty(context, garments);
                    if (dirty == null || dirty.isEmpty) return;
                    final repo = ref.read(wardrobeRepositoryProvider);
                    for (final id in dirty) {
                      await repo.setStatus(id, GarmentStatus.dirty);
                    }
                  },
                ),
              if (!plan.worn)
                AppButton(
                  key: const Key('daily_alternatives'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.autorenew_rounded,
                  label: context.tr('daily.show_alternatives'),
                  onPressed: onAlternatives,
                ),
              AppButton(
                key: const Key('daily_open_day'),
                kind: AppButtonKind.text,
                icon: Icons.event_note_outlined,
                label: context.tr('daily.open_day'),
                onPressed: () => context.push('/calendar/day/${plan.dateKey}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReminderTile extends ConsumerWidget {
  const _ReminderTile({required this.pref});
  final ReminderPref pref;

  String _fmt(BuildContext context, int m) =>
      MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: m ~/ 60, minute: m % 60),
          alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final svc = ref.read(dailyReminderServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const Key('daily_reminder_switch'),
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('daily.reminder.toggle')),
          subtitle: Text(pref.enabled
              ? context.tr('daily.reminder.at', {'time': _fmt(context, pref.minuteOfDay)})
              : context.tr('daily.reminder.off')),
          value: pref.enabled,
          onChanged: (on) async {
            if (!on) {
              await svc.disable(pref.minuteOfDay);
              return;
            }
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(hour: pref.minuteOfDay ~/ 60, minute: pref.minuteOfDay % 60),
              helpText: context.tr('daily.reminder.time'),
            );
            if (time == null || !context.mounted) return;
            final res = await svc.enable(time.hour * 60 + time.minute,
                title: context.tr('daily.notif.title'), body: context.tr('daily.notif.body'));
            if (!context.mounted) return;
            showAppSnack(
                context,
                context.tr(res == DailyReminderResult.scheduled
                    ? 'daily.reminder.set'
                    : 'daily.reminder.denied'));
          },
        ),
        Text(context.tr('daily.reminder.note'), style: t.bodySmall),
      ],
    );
  }
}
