import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../outfits/presentation/outfit_widgets.dart';
import '../../profile/data/notification_prefs_repository.dart';
import '../data/calendar_repository.dart';

final _calendarWeekViewProvider =
    NotifierProvider<_WeekView, bool>(_WeekView.new);

class _WeekView extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final _focusedDayProvider =
    NotifierProvider<_FocusedDay, DateTime?>(_FocusedDay.new);

class _FocusedDay extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;
  void set(DateTime d) => state = d;
}

/// Yerele göre haftanın ilk günü (0 = Pazar … 6 = Cumartesi).
int _firstWeekday(BuildContext context) =>
    MaterialLocalizations.of(context).firstDayOfWeekIndex;

DateTime _startOfWeek(DateTime d, int firstIndex) {
  final day = DateTime(d.year, d.month, d.day);
  final dow = day.weekday % 7; // Pazar = 0
  final diff = (dow - firstIndex + 7) % 7;
  return DateTime(day.year, day.month, day.day - diff);
}

// ─────────────────────────── /calendar ───────────────────────────

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(clockProvider)();
    final focused = ref.watch(_focusedDayProvider) ?? today;
    final weekView = ref.watch(_calendarWeekViewProvider);
    final first = _firstWeekday(context);
    final lang = Localizations.localeOf(context).languageCode;

    late DateTime start;
    late int days;
    if (weekView) {
      start = _startOfWeek(focused, first);
      days = 7;
    } else {
      final m1 = DateTime(focused.year, focused.month, 1);
      start = _startOfWeek(m1, first);
      final mEnd = DateTime(focused.year, focused.month + 1, 0);
      final end = _startOfWeek(mEnd, first).add(const Duration(days: 6));
      days = DateTime(end.year, end.month, end.day)
              .difference(start)
              .inDays
              .abs() +
          1;
      days = ((days + 6) ~/ 7) * 7;
    }
    final endDay = DateTime(start.year, start.month, start.day + days - 1);
    final plansAsync = ref.watch(
        plansInRangeProvider((localDateKey(start), localDateKey(endDay))));
    final plans = {
      for (final p in plansAsync.value ?? const <PlanView>[]) p.dateKey: p
    };

    void shift(int dir) {
      final next = weekView
          ? DateTime(focused.year, focused.month, focused.day + 7 * dir)
          : DateTime(focused.year, focused.month + dir, 1);
      ref.read(_focusedDayProvider.notifier).set(next);
    }

    final title = weekView
        ? '${DateFormat.MMMd(lang).format(start)} – ${DateFormat.MMMd(lang).format(endDay)}'
        : DateFormat.yMMMM(lang).format(focused);

    return AppScaffold(
      title: context.tr('tab.outfits'),
      showBack: false,
      body: ListView(
        key: const Key('calendar_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          const OutfitsCalendarSwitch(calendarSelected: true),
          const SizedBox(height: AppSpacing.s),
          const BrandPhoto(BrandPhotos.calendarTab,
              aspectRatio: 3.2, maxHeightFactor: 0.14),
          const SizedBox(height: AppSpacing.s),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              key: const Key('calendar_view_mode'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: false,
                    label: Text(context.tr('calendar.month'),
                        key: const Key('calendar_month_btn'))),
                ButtonSegment(
                    value: true,
                    label: Text(context.tr('calendar.week'),
                        key: const Key('calendar_week_btn'))),
              ],
              selected: {weekView},
              onSelectionChanged: (s) =>
                  ref.read(_calendarWeekViewProvider.notifier).set(s.first),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Row(
            children: [
              IconButton(
                key: const Key('calendar_prev'),
                tooltip: context.tr('calendar.previous'),
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => shift(-1),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(title,
                      key: const Key('calendar_title'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
              IconButton(
                key: const Key('calendar_next'),
                tooltip: context.tr('calendar.next'),
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => shift(1),
              ),
            ],
          ),
          if (weekView)
            _WeekList(start: start, plans: plans, today: today)
          else
            _MonthGrid(
              start: start,
              days: days,
              month: focused.month,
              plans: plans,
              today: today,
            ),
          const SizedBox(height: AppSpacing.s),
          const _Legend(),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('calendar_today'),
              onPressed: () => context.push('/calendar/day/${localDateKey(today)}'),
              icon: const Icon(Icons.today_outlined),
              label: Text(context.tr('calendar.open_today')),
            ),
          ),
          SectionHeader(context.tr('calendar.more')),
          const CardGrid(children: [
            RegistryFeatureCard(featureId: 'calendar_week_plan'),
            RegistryFeatureCard(featureId: 'calendar_weather'),
            RegistryFeatureCard(featureId: 'calendar_journal'),
          ]),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();
  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      spacing: AppSpacing.m,
      runSpacing: AppSpacing.xs,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, size: 10, color: pal.primary),
          const SizedBox(width: AppSpacing.xs),
          Text(context.tr('calendar.status.planned'), style: t),
        ]),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.check_circle_rounded, size: 14, color: pal.success),
          const SizedBox(width: AppSpacing.xs),
          Text(context.tr('calendar.status.worn'), style: t),
        ]),
      ],
    );
  }
}

String _daySemantics(BuildContext context, DateTime d, PlanView? p) {
  final lang = Localizations.localeOf(context).languageCode;
  final base = DateFormat.MMMMEEEEd(lang).format(d);
  if (p == null) return base;
  return '$base, ${context.tr(p.worn ? 'calendar.status.worn' : 'calendar.status.planned')}';
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.start,
    required this.days,
    required this.month,
    required this.plans,
    required this.today,
  });
  final DateTime start;
  final int days;
  final int month;
  final Map<String, PlanView> plans;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final first = loc.firstDayOfWeekIndex;
    final pal = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    final todayKey = localDateKey(today);
    final rows = days ~/ 7;
    return Column(
      key: const Key('calendar_month_grid'),
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: ExcludeSemantics(
                  child: Center(
                    child: Text(loc.narrowWeekdays[(first + i) % 7],
                        style: t.labelMedium),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(child: Builder(builder: (context) {
                  final d = DateTime(
                      start.year, start.month, start.day + r * 7 + c);
                  final key = localDateKey(d);
                  final p = plans[key];
                  final inMonth = d.month == month;
                  final isToday = key == todayKey;
                  return Semantics(
                    button: true,
                    selected: isToday,
                    label: _daySemantics(context, d, p),
                    excludeSemantics: true,
                    child: InkWell(
                      key: Key('day_$key'),
                      borderRadius: AppRadius.smAll,
                      onTap: () => context.push('/calendar/day/$key'),
                      child: Container(
                        constraints: const BoxConstraints(
                            minHeight: AppSizes.minTouchTarget + 4),
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.smAll,
                          color: isToday ? pal.primaryContainer : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${d.day}',
                              style: t.bodyMedium?.copyWith(
                                color: isToday
                                    ? pal.onPrimaryContainer
                                    : inMonth
                                        ? pal.textPrimary
                                        : pal.textSecondary.withValues(alpha: 0.6),
                                fontWeight: isToday ? FontWeight.w700 : null,
                              ),
                            ),
                            SizedBox(
                              height: 14,
                              child: p == null
                                  ? null
                                  : p.worn
                                      ? Icon(Icons.check_circle_rounded,
                                          size: 14, color: pal.success)
                                      : Icon(Icons.circle,
                                          size: 8, color: pal.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                })),
            ],
          ),
      ],
    );
  }
}

class _WeekList extends StatelessWidget {
  const _WeekList(
      {required this.start, required this.plans, required this.today});
  final DateTime start;
  final Map<String, PlanView> plans;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final pal = AppTokens.of(context).palette;
    final todayKey = localDateKey(today);
    return Column(
      key: const Key('calendar_week_list'),
      children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (context) {
            final d = DateTime(start.year, start.month, start.day + i);
            final key = localDateKey(d);
            final p = plans[key];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AppCard(
                key: Key('week_day_$key'),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.m, vertical: AppSpacing.s),
                color: key == todayKey ? pal.primaryContainer : null,
                semanticLabel: _daySemantics(context, d, p) +
                    (p == null ? '' : ', ${p.displayName}'),
                onTap: () => context.push('/calendar/day/$key'),
                child: Row(
                  children: [
                    SizedBox(
                      width: 88,
                      child: Text(DateFormat.MMMEd(lang).format(d),
                          style: Theme.of(context).textTheme.labelLarge),
                    ),
                    Expanded(
                      child: Text(
                        p == null
                            ? context.tr('calendar.no_plan')
                            : (p.displayName.trim().isEmpty
                                ? context.tr('outfit.untitled')
                                : p.displayName),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (p != null)
                      p.worn
                          ? Icon(Icons.check_circle_rounded, color: pal.success)
                          : Icon(Icons.circle, size: 10, color: pal.primary),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

// ─────────────────────── /calendar/day/:date ───────────────────────

class CalendarDayScreen extends ConsumerWidget {
  const CalendarDayScreen({super.key, required this.dateKey});
  final String dateKey;

  Future<void> _choose(BuildContext context, WidgetRef ref, PlanView? p) async {
    final id = await pickOutfit(context);
    if (id == null || !context.mounted) return;
    try {
      await ref.read(calendarRepositoryProvider).planOutfit(dateKey, id);
      if (context.mounted) showAppSnack(context, context.tr('common.saved'));
    } on PlanWornException {
      if (context.mounted) showAppSnack(context, context.tr('calendar.worn_locked'));
    }
  }

  Future<void> _reminder(
      BuildContext context, WidgetRef ref, PlanView p, bool on) async {
    final repo = ref.read(calendarRepositoryProvider);
    if (!on) {
      await repo.setReminder(p.id, localTime: null, title: '', body: '');
      return;
    }
    // Varsayılan saat: Ayarlar > Bildirimler'deki plan hatırlatma saati.
    final pref = ref.read(reminderPrefProvider).value ?? ReminderPref.defaults;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
          hour: pref.minuteOfDay ~/ 60, minute: pref.minuteOfDay % 60),
      helpText: context.tr('calendar.reminder_time'),
    );
    if (time == null || !context.mounted) return;
    final d = parseLocalDateKey(dateKey);
    final when = DateTime(d.year, d.month, d.day, time.hour, time.minute);
    final res = await repo.setReminder(
      p.id,
      localTime: when,
      title: context.tr('calendar.reminder.title'),
      body: context.tr('calendar.reminder.body', {
        'name': p.displayName.trim().isEmpty
            ? context.tr('outfit.untitled')
            : p.displayName
      }),
    );
    if (!context.mounted) return;
    switch (res) {
      case ReminderResult.scheduled:
        showAppSnack(context, context.tr('calendar.reminder.set'));
      case ReminderResult.inPast:
        showAppSnack(context, context.tr('calendar.reminder.past'));
      case ReminderResult.permissionDenied:
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            key: const Key('reminder_permission_dialog'),
            title: Text(ctx.tr('state.permission.title')),
            content: Text(ctx.tr('calendar.reminder.permission')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(ctx.tr('common.close')),
              ),
            ],
          ),
        );
      case ReminderResult.cancelled:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isValidLocalDateKey(dateKey)) {
      return AppScaffold(
        title: context.tr('feature.calendar_day'),
        body: EmptyState(
          key: const Key('day_invalid'),
          icon: Icons.event_busy_outlined,
          title: context.tr('state.not_found.title'),
          message: context.tr('calendar.invalid_date'),
          actionLabel: context.tr('feature.calendar'),
          onAction: () => context.go('/calendar'),
        ),
      );
    }
    final now = ref.watch(clockProvider)();
    final todayKey = localDateKey(now);
    final isPastOrToday = dateKey.compareTo(todayKey) <= 0;
    final async = ref.watch(dayPlanProvider(dateKey));
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    final repo = ref.read(calendarRepositoryProvider);

    return AppScaffold(
      title: formatDateKey(context, dateKey),
      subtitle: context.tr('feature.calendar_day'),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(dayPlanProvider(dateKey))),
        data: (p) {
          if (p == null) {
            return ListView(
              key: const Key('day_empty'),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
              children: [
                const BrandPhoto(BrandPhotos.emptyCalendar,
                    aspectRatio: 1, maxHeightFactor: 0.22),
                const SizedBox(height: AppSpacing.m),
                Text(context.tr('calendar.day_empty'),
                    style: t.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.l),
                AppButton(
                  key: const Key('day_choose_outfit'),
                  icon: Icons.style_outlined,
                  label: context.tr('calendar.pick_outfit'),
                  expand: true,
                  onPressed: () => _choose(context, ref, null),
                ),
                const SizedBox(height: AppSpacing.s),
                AppButton(
                  key: const Key('day_create_outfit'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.library_add_outlined,
                  label: context.tr('feature.outfits_create'),
                  expand: true,
                  onPressed: () => context.push('/outfits/create'),
                ),
                const SizedBox(height: AppSpacing.s),
                AppButton(
                  key: const Key('day_suggest'),
                  kind: AppButtonKind.text,
                  icon: Icons.auto_fix_high_outlined,
                  label: context.tr('feature.outfits_suggest_basic'),
                  expand: true,
                  onPressed: () => context.push('/outfits/suggest/basic'),
                ),
              ],
            );
          }
          final items = p.outfit != null
              ? collageOf(p.outfit!)
              : [for (final s in p.snapshotItems) (thumb: s.thumbPath, slot: s.slot)];
          final name = p.displayName.trim().isEmpty
              ? context.tr('outfit.untitled')
              : p.displayName;
          return ListView(
            key: const Key('day_plan'),
            padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.xxl),
            children: [
              Row(
                children: [
                  Expanded(child: Text(name, style: t.titleLarge)),
                  Chip(
                    key: const Key('day_status'),
                    avatar: Icon(
                      p.worn ? Icons.check_circle_rounded : Icons.schedule_rounded,
                      color: p.worn ? pal.success : pal.primary,
                    ),
                    label: Text(context.tr(p.worn
                        ? 'calendar.status.worn'
                        : 'calendar.status.planned')),
                  ),
                ],
              ),
              if (p.outfitRemoved)
                Text(context.tr('calendar.outfit_removed'), style: t.bodySmall),
              const SizedBox(height: AppSpacing.s),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: InkWell(
                    onTap: p.outfit == null
                        ? null
                        : () => context.push('/outfits/${p.outfit!.id}'),
                    child: OutfitCollage(items: items, semanticLabel: name),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              if (!p.worn && isPastOrToday)
                AppButton(
                  key: const Key('day_confirm_worn'),
                  icon: Icons.check_circle_outline_rounded,
                  label: context.tr('calendar.confirm_worn'),
                  expand: true,
                  onPressed: p.outfit == null
                      ? null
                      : () async {
                          await repo.confirmWorn(p.id);
                          if (!context.mounted) return;
                          showAppSnack(context, context.tr('calendar.worn_done'),
                              actionLabel: context.tr('common.undo'),
                              onAction: () => repo.undoWorn(p.id));
                        },
                ),
              if (!p.worn && !isPastOrToday)
                Text(context.tr('calendar.worn_future'), style: t.bodySmall),
              if (p.worn)
                AppButton(
                  key: const Key('day_undo_worn'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.undo_rounded,
                  label: context.tr('calendar.undo_worn'),
                  expand: true,
                  onPressed: () => repo.undoWorn(p.id),
                ),
              const SizedBox(height: AppSpacing.s),
              if (!p.worn)
                AppButton(
                  key: const Key('day_change_outfit'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.swap_horiz_rounded,
                  label: context.tr('calendar.change_outfit'),
                  expand: true,
                  onPressed: () => _choose(context, ref, p),
                ),
              const SizedBox(height: AppSpacing.s),
              AppButton(
                key: const Key('day_remove_plan'),
                kind: AppButtonKind.text,
                icon: Icons.delete_outline_rounded,
                label: context.tr('calendar.remove_plan'),
                expand: true,
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: context.tr('calendar.remove_plan'),
                    message: context.tr(p.worn
                        ? 'calendar.remove_plan.worn_message'
                        : 'calendar.remove_plan.message'),
                    confirmLabel: context.tr('common.delete'),
                    destructive: true,
                  );
                  if (ok) await repo.removePlan(p.id);
                },
              ),
              if (!p.worn && dateKey.compareTo(todayKey) >= 0) ...[
                const Divider(height: AppSpacing.xl),
                SwitchListTile(
                  key: const Key('day_reminder'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('calendar.reminder')),
                  subtitle: Text(p.remindAtLocal == null
                      ? context.tr('calendar.reminder.hint')
                      : context.tr('calendar.reminder.at', {
                          'time': TimeOfDay.fromDateTime(p.remindAtLocal!)
                              .format(context)
                        })),
                  value: p.remindAtLocal != null,
                  onChanged: (v) => _reminder(context, ref, p, v),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
