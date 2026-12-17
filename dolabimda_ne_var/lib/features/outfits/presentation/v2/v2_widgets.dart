import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/network/weather/weather_provider.dart';
import '../../../../core/util/ids_and_dates.dart';
import '../../../calendar/data/calendar_repository.dart';
import '../../../profile/data/user_prefs_repository.dart';
import '../../../wardrobe/domain/wardrobe_models.dart';
import '../../../wardrobe/presentation/widgets/garment_image.dart';
import '../../data/advanced_context.dart';
import '../../data/outfit_repository.dart';
import '../../domain/advanced_engine.dart';
import '../../domain/suggestion_engine.dart';
import '../outfit_widgets.dart';

// ───────────────────────── Sıcaklık / hava ─────────────────────────

String formatTemp(BuildContext context, double c, String unit) {
  final v = unit == 'f' ? cToF(c) : c;
  return '${v.round()}°${unit == 'f' ? 'F' : 'C'}';
}

String weatherSummary(BuildContext context, WeatherReport w, String unit) {
  final parts = <String>[
    if (w.tempC != null) formatTemp(context, w.tempC!, unit),
    context.tr(Precip.parse(w.precip).labelKey),
    if (w.windKmh != null)
      context.tr('weather.wind_value', {'v': w.windKmh!.round()}),
  ];
  return parts.join(' · ');
}

String dataTime(BuildContext context, DateTime utc) {
  final lang = Localizations.localeOf(context).languageCode;
  return DateFormat.yMMMd(lang).add_Hm().format(utc.toLocal());
}

/// Hava kartı: elle girilen koşulları ve veri zamanını gösterir. Gerçek tahmin
/// sağlayıcısı yoksa bunu açıkça söyler.
class WeatherCard extends ConsumerWidget {
  const WeatherCard({
    super.key,
    required this.dateKey,
    this.city,
    this.onChanged,
  });
  final String dateKey;
  final String? city;
  final ValueChanged<WeatherReport?>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(dayWeatherProvider((city, dateKey))).value;
    final provider = ref.watch(weatherProviderProvider);
    final unit = ref.watch(stylePrefsProvider).value?.temperatureUnit ?? 'c';
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    return AppCard(
      key: Key('weather_card_$dateKey'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.thermostat_outlined, color: pal.primary),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: Text(
                  w == null
                      ? context.tr('weather.not_set')
                      : weatherSummary(context, w, unit),
                  style: t.titleSmall,
                ),
              ),
              TextButton(
                key: Key('weather_edit_$dateKey'),
                onPressed: () async {
                  final r = await showWeatherDialog(context, ref,
                      dateKey: dateKey, city: city, initial: w);
                  if (r != null) onChanged?.call(r);
                },
                child: Text(context.tr(w == null ? 'weather.enter' : 'common.edit')),
              ),
            ],
          ),
          if (w != null)
            Text(
              w.placeLabel.isEmpty
                  ? context.tr('weather.source_manual',
                      {'time': dataTime(context, w.fetchedAt)})
                  : context.tr('weather.source_manual_place', {
                      'time': dataTime(context, w.fetchedAt),
                      'place': w.placeLabel,
                    }),
              style: t.bodySmall,
            ),
          if (!provider.providesForecast)
            Text(context.tr('weather.no_provider'),
                key: const Key('weather_no_provider'), style: t.bodySmall),
        ],
      ),
    );
  }
}

/// Elle hava girişi. Sıcaklık kullanıcının biriminde girilir, °C saklanır.
Future<WeatherReport?> showWeatherDialog(
  BuildContext context,
  WidgetRef ref, {
  required String dateKey,
  String? city,
  WeatherReport? initial,
}) async {
  final unit = ref.read(stylePrefsProvider).value?.temperatureUnit ?? 'c';
  final tempCtl = TextEditingController(
      text: initial?.tempC == null
          ? ''
          : (unit == 'f' ? cToF(initial!.tempC!) : initial!.tempC!).round().toString());
  final windCtl = TextEditingController(
      text: initial?.windKmh == null ? '' : initial!.windKmh!.round().toString());
  final cityCtl = TextEditingController(text: initial?.placeLabel ?? city ?? '');
  var precip = Precip.parse(initial?.precip);
  final formKey = GlobalKey<FormState>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(ctx.tr('weather.dialog_title')),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ctx.tr('weather.dialog_hint'), style: Theme.of(ctx).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.s),
                AppTextField(
                  fieldKey: const Key('weather_city'),
                  label: ctx.tr('weather.city'),
                  controller: cityCtl,
                ),
                const SizedBox(height: AppSpacing.s),
                AppTextField(
                  fieldKey: const Key('weather_temp'),
                  label: ctx.tr(unit == 'f' ? 'weather.temp_f' : 'weather.temp_c'),
                  controller: tempCtl,
                  keyboardType: const TextInputType.numberWithOptions(signed: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d{0,3}'))],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final n = int.tryParse(v.trim());
                    if (n == null) return ctx.tr('weather.invalid');
                    final c = unit == 'f' ? fToC(n.toDouble()) : n.toDouble();
                    if (c < -60 || c > 60) return ctx.tr('weather.invalid');
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s),
                Text(ctx.tr('weather.precip')),
                Wrap(
                  spacing: AppSpacing.s,
                  children: [
                    for (final p in Precip.values)
                      ChoiceChip(
                        key: Key('weather_precip_${p.name}'),
                        label: Text(ctx.tr(p.labelKey)),
                        selected: precip == p,
                        onSelected: (_) => setState(() => precip = p),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                AppTextField(
                  fieldKey: const Key('weather_wind'),
                  label: ctx.tr('weather.wind'),
                  controller: windCtl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final n = int.tryParse(v.trim());
                    return (n == null || n > 300) ? ctx.tr('weather.invalid') : null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(ctx.tr('common.cancel'))),
          FilledButton(
            key: const Key('weather_save'),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: Text(ctx.tr('common.save')),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return null;
  final tRaw = int.tryParse(tempCtl.text.trim());
  final tempC = tRaw == null ? null : (unit == 'f' ? fToC(tRaw.toDouble()) : tRaw.toDouble());
  final wind = int.tryParse(windCtl.text.trim())?.toDouble();
  return ref.read(weatherProviderProvider).saveManual(
        city: cityCtl.text.trim().isEmpty ? city : cityCtl.text.trim(),
        dateKey: dateKey,
        tempC: tempC,
        precip: precip.name,
        windKmh: wind,
      );
}

// ───────────────────────── Aday kartı ─────────────────────────

String partText(BuildContext context, ScorePart p) => reasonText(context, p.reason);

/// Gelişmiş öneri kartı: parçalar, kilit/değiştir, puan bileşenleri,
/// beğen/beğenme, kaydet/planla.
class AdvancedCandidateCard extends StatelessWidget {
  const AdvancedCandidateCard({
    super.key,
    required this.index,
    required this.candidate,
    this.locked = const {},
    this.onToggleLock,
    this.onReplace,
    this.onFeedback,
    this.onSave,
    this.onPlan,
    this.verdict,
    this.title,
  });

  final int index;
  final AdvancedCandidate candidate;
  final Set<String> locked;
  final ValueChanged<SuggestionPiece>? onToggleLock;
  final ValueChanged<SuggestionPiece>? onReplace;
  final ValueChanged<bool>? onFeedback;
  final VoidCallback? onSave;
  final VoidCallback? onPlan;

  /// 'like' / 'dislike' / null.
  final String? verdict;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    final visible = candidate.parts.where((p) => p.key != 'rule.already_saved').toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title ?? context.tr('suggest.candidate', {'n': index + 1}),
                      style: t.titleSmall),
                ),
                Semantics(
                  label: context.tr('suggest2.score_label', {'score': candidate.score}),
                  child: Chip(
                    key: Key('adv_score_$index'),
                    label: Text(context.tr('suggest2.score_label', {'score': candidate.score})),
                  ),
                ),
              ],
            ),
            if (candidate.alreadySaved)
              Text(context.tr('rule.already_saved'), style: t.bodySmall),
            const SizedBox(height: AppSpacing.s),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final p in candidate.pieces)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s),
                      child: SizedBox(
                        width: 84,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GarmentImage(
                              relativePath: p.garment.photo?.thumbPath,
                              slot: p.slot,
                              semanticLabel: garmentDisplayName(context, p.garment),
                            ),
                            Text(garmentDisplayName(context, p.garment),
                                style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (onToggleLock != null)
                                  IconButton(
                                    key: Key('adv_lock_${index}_${p.garment.id}'),
                                    visualDensity: VisualDensity.compact,
                                    tooltip: context.tr(locked.contains(p.garment.id)
                                        ? 'suggest2.unlock'
                                        : 'suggest2.lock'),
                                    icon: Icon(locked.contains(p.garment.id)
                                        ? Icons.lock_rounded
                                        : Icons.lock_open_rounded),
                                    color: locked.contains(p.garment.id) ? pal.primary : null,
                                    onPressed: () => onToggleLock!(p),
                                  ),
                                if (onReplace != null && !locked.contains(p.garment.id))
                                  IconButton(
                                    key: Key('adv_replace_${index}_${p.garment.id}'),
                                    visualDensity: VisualDensity.compact,
                                    tooltip: context.tr('suggest2.replace_piece'),
                                    icon: const Icon(Icons.swap_horiz_rounded),
                                    onPressed: () => onReplace!(p),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            for (final w in candidate.warnings)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: pal.accent),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(child: Text(reasonText(context, w), style: t.bodySmall)),
                  ],
                ),
              ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: Key('adv_why_$index'),
                tilePadding: EdgeInsets.zero,
                title: Text(context.tr('suggest2.why_score'), style: t.labelLarge),
                children: [
                  for (final p in visible)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text('• ${partText(context, p)}', style: t.bodySmall)),
                        if (p.points != 0)
                          Text(p.points > 0 ? '+${p.points}' : '${p.points}',
                              style: t.bodySmall?.copyWith(
                                  color: p.points > 0 ? pal.success : pal.error)),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(context.tr('suggest2.score_note'), style: t.bodySmall),
                ],
              ),
            ),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (onSave != null)
                  AppButton(
                    key: Key('adv_save_$index'),
                    icon: Icons.bookmark_add_outlined,
                    label: context.tr(candidate.alreadySaved ? 'rule.already_saved' : 'suggest.save'),
                    onPressed: candidate.alreadySaved ? null : onSave,
                  ),
                if (onPlan != null)
                  AppButton(
                    key: Key('adv_plan_$index'),
                    kind: AppButtonKind.secondary,
                    icon: Icons.event_outlined,
                    label: context.tr('suggest.plan'),
                    onPressed: onPlan,
                  ),
                if (onFeedback != null) ...[
                  IconButton(
                    key: Key('adv_like_$index'),
                    tooltip: context.tr('suggest2.like'),
                    isSelected: verdict == 'like',
                    icon: const Icon(Icons.thumb_up_outlined),
                    selectedIcon: const Icon(Icons.thumb_up_rounded),
                    onPressed: () => onFeedback!(true),
                  ),
                  IconButton(
                    key: Key('adv_dislike_$index'),
                    tooltip: context.tr('suggest2.dislike'),
                    isSelected: verdict == 'dislike',
                    icon: const Icon(Icons.thumb_down_outlined),
                    selectedIcon: const Icon(Icons.thumb_down_rounded),
                    onPressed: () => onFeedback!(false),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Ret gerekçesi seçimi.
Future<String?> pickFeedbackReason(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: Text(ctx.tr('suggest2.reason.title'),
                  style: Theme.of(ctx).textTheme.titleMedium),
            ),
            for (final r in feedbackReasons)
              ListTile(
                key: Key('reason_$r'),
                title: Text(ctx.tr('suggest2.reason.$r')),
                onTap: () => Navigator.of(ctx).pop(r),
              ),
          ],
        ),
      ),
    );

/// Beğen/beğenme geri bildirimini kaydeder ve sonucu bildirir.
Future<void> sendFeedback(BuildContext context, WidgetRef ref,
    AdvancedCandidate c, bool like, Map<String, String> ctx) async {
  String? reason;
  if (!like) {
    reason = await pickFeedbackReason(context);
    if (reason == null) return;
  }
  final ok = await ref.read(suggestionFeedbackRepositoryProvider).record(
      garmentIds: c.garmentIds, like: like, reason: reason, context: ctx);
  if (!context.mounted) return;
  showAppSnack(
      context,
      context.tr(ok
          ? (like ? 'suggest2.feedback.liked' : 'suggest2.feedback.disliked')
          : 'suggest2.feedback.learning_off'));
}

/// Adayı kaydeder (aynısı kayıtlıysa onu döndürür).
Future<String> saveCandidate(WidgetRef ref, BuildContext context,
    AdvancedCandidate c, String dateKey,
    {String? occasion, String? mood, String? parentOutfitId, String source = 'suggested'}) async {
  if (c.alreadySavedOutfitId != null) return c.alreadySavedOutfitId!;
  return ref.read(outfitRepositoryProvider).create(draftOf(c,
      name: context.tr('suggest.default_name',
          {'date': formatDateKey(context, dateKey, withWeekday: false)}),
      source: source,
      occasion: occasion,
      mood: mood,
      parentOutfitId: parentOutfitId));
}

/// Adayı güne planlar. Gün doluysa ÖNCE kullanıcıya sorar (sessiz üzerine
/// yazma yok). Başarılıysa true.
Future<bool> planCandidate(WidgetRef ref, BuildContext context,
    AdvancedCandidate c, String dateKey,
    {String? occasion, String? mood, WeatherReport? weather}) async {
  final cal = ref.read(calendarRepositoryProvider);
  final existing = await cal.planForDay(dateKey);
  if (!context.mounted) return false;
  if (existing != null) {
    if (existing.worn) {
      showAppSnack(context, context.tr('calendar.worn_locked'));
      return false;
    }
    final go = await confirmDialog(context,
        title: context.tr('week.replace.title'),
        message: context.tr('week.replace.message',
            {'date': formatDateKey(context, dateKey)}),
        confirmLabel: context.tr('week.replace.confirm'));
    if (!go || !context.mounted) return false;
  }
  final id = await saveCandidate(ref, context, c, dateKey, occasion: occasion, mood: mood);
  try {
    final planId = await cal.planOutfit(dateKey, id);
    await cal.setPlanContext(planId, occasion: occasion, weather: weather);
    if (!context.mounted) return true;
    showAppSnack(context, context.tr('calendar.planned_for', {'date': formatDateKey(context, dateKey)}));
    return true;
  } on PlanWornException {
    if (context.mounted) showAppSnack(context, context.tr('calendar.worn_locked'));
    return false;
  }
}

/// Bir yuva için değiştirme seçenekleri (alt sayfa).
Future<ReplaceOption?> pickReplacement(
    BuildContext context, List<ReplaceOption> options, OutfitSlot slot) {
  return showModalBottomSheet<ReplaceOption>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) {
      final t = Theme.of(ctx).textTheme;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          children: [
            Text(ctx.tr('suggest2.replace_title', {'slot': ctx.tr(slot.labelKey)}),
                style: t.titleMedium),
            const SizedBox(height: AppSpacing.s),
            if (options.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Text(ctx.tr('suggest2.replace_none'), key: const Key('replace_none')),
              ),
            for (var i = 0; i < options.length; i++)
              ListTile(
                key: Key('replace_opt_$i'),
                leading: SizedBox(
                  width: 48,
                  child: GarmentImage(
                      relativePath: options[i].garment.photo?.thumbPath, slot: slot),
                ),
                title: Text(garmentDisplayName(ctx, options[i].garment)),
                subtitle: Text(ctx.tr('suggest2.score_label', {'score': options[i].candidate.score})),
                onTap: () => Navigator.of(ctx).pop(options[i]),
              ),
          ],
        ),
      );
    },
  );
}

/// Kilitli parçaları gösteren çip satırı.
class LockedChips extends ConsumerWidget {
  const LockedChips({super.key, required this.locked, required this.onRemove, required this.onAdd});
  final Set<String> locked;
  final ValueChanged<String> onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inputs = ref.watch(advancedInputsProvider).value;
    final byId = {for (final g in inputs?.garments ?? const <GarmentModel>[]) g.id: g};
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final id in locked)
          if (byId[id] != null)
            InputChip(
              key: Key('locked_$id'),
              avatar: const Icon(Icons.lock_rounded, size: 18),
              label: Text(garmentDisplayName(context, byId[id]!)),
              onDeleted: () => onRemove(id),
              deleteButtonTooltipMessage: context.tr('suggest2.unlock'),
            ),
        ActionChip(
          key: const Key('lock_add'),
          avatar: const Icon(Icons.push_pin_outlined),
          label: Text(context.tr('suggest2.lock_pick')),
          onPressed: onAdd,
        ),
      ],
    );
  }
}

/// Yetersiz sonuç kartı.
class MissingCard extends StatelessWidget {
  const MissingCard({super.key, required this.reasons});
  final List<Reason> reasons;

  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    return AppCard(
      key: const Key('adv_insufficient'),
      color: pal.surfaceVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('suggest.insufficient.title'),
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.s),
          for (final r in reasons) Text('• ${reasonText(context, r)}'),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            kind: AppButtonKind.secondary,
            icon: Icons.add_a_photo_outlined,
            label: context.tr('feature.wardrobe_add'),
            onPressed: () => context.go('/wardrobe/add'),
          ),
        ],
      ),
    );
  }
}

/// Bugünün/seçili günün yerel gün anahtarı.
String todayKey(WidgetRef ref) => localDateKey(ref.read(clockProvider)());

/// Giyildi onayından sonra hangi parçaların kirlendiğini kullanıcı seçer
/// (otomatik toplu kirli işaretleme YOK). Seçilenlerin kimliklerini döndürür.
Future<Set<String>?> askWhichGotDirty(
    BuildContext context, List<GarmentModel> garments) {
  final selected = <String>{};
  return showDialog<Set<String>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(ctx.tr('daily.dirty.title')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ctx.tr('daily.dirty.message')),
              for (final g in garments)
                CheckboxListTile(
                  key: Key('dirty_${g.id}'),
                  contentPadding: EdgeInsets.zero,
                  value: selected.contains(g.id),
                  title: Text(garmentDisplayName(ctx, g)),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      selected.add(g.id);
                    } else {
                      selected.remove(g.id);
                    }
                  }),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
              key: const Key('dirty_skip'),
              onPressed: () => Navigator.of(ctx).pop(<String>{}),
              child: Text(ctx.tr('common.skip'))),
          FilledButton(
              key: const Key('dirty_save'),
              onPressed: () => Navigator.of(ctx).pop(selected),
              child: Text(ctx.tr('common.save'))),
        ],
      ),
    ),
  );
}
