import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/presentation/outfit_widgets.dart';
import '../../shopping/data/shopping_repository.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../common/garment_match.dart';
import '../common/tools_widgets.dart';
import 'packing_planner.dart';
import 'trip_repository.dart';

String _kg(int grams) => (grams / 1000).toStringAsFixed(grams % 1000 == 0 ? 0 : 1);

/// /travel — seyahat listesi (planlanan ve geçmiş).
class TravelScreen extends ConsumerWidget {
  const TravelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsProvider);
    final today = localDateKey(ref.watch(clockProvider)());
    return AppScaffold(
      title: context.tr('feature.travel'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('travel_new'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const TripEditorPage())),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('travel.new')),
      ),
      body: trips.when(
        loading: () => const LoadingState(),
        error: (_, _) => ErrorState(onRetry: () => ref.invalidate(tripsProvider)),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              key: const Key('travel_empty'),
              photo: BrandPhotos.homeTravel,
              icon: Icons.luggage_outlined,
              title: context.tr('travel.empty.title'),
              message: context.tr('travel.empty.body'),
            );
          }
          final upcoming = list.where((t) => !t.isPast(today)).toList()
            ..sort((a, b) => a.startDate.compareTo(b.startDate));
          final past = list.where((t) => t.isPast(today)).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              if (upcoming.isNotEmpty) ...[
                SectionHeader(context.tr('travel.upcoming')),
                for (final t in upcoming) _TripTile(trip: t),
              ],
              if (past.isNotEmpty) ...[
                SectionHeader(context.tr('travel.past')),
                for (final t in past) _TripTile(trip: t),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({required this.trip});
  final TripModel trip;

  @override
  Widget build(BuildContext context) {
    final dates =
        '${formatDateKey(context, trip.startDate, withWeekday: false)} – ${formatDateKey(context, trip.endDate, withWeekday: false)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        key: Key('trip_${trip.id}'),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => TripDetailPage(tripId: trip.id))),
        child: Row(
          children: [
            const Icon(Icons.luggage_outlined),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trip.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    [
                      if (trip.destination.isNotEmpty) trip.destination,
                      context.tr(trip.kind.labelKey),
                      dates,
                      context.tr('travel.days', {'count': trip.days}),
                      if (trip.status == TripStatus.returned)
                        context.tr('travel.returned'),
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall,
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

/// Planı hesaplar ve kaydeder (oluşturma ve yeniden oluşturma).
Future<void> regeneratePlan(WidgetRef ref, TripModel t) async {
  final garments = await ref.read(wardrobeRepositoryProvider).all();
  final plan = const TripPlanner().plan(
    garments: garments,
    slotOfCategory: ref.read(slotMapProvider),
    kind: t.kind,
    conditions: t.conditions,
    start: t.start,
    end: t.end,
    laundry: t.laundry,
    preferFewPieces: t.preferFewPieces,
    events: t.events,
  );
  await ref.read(tripRepositoryProvider).savePlan(t.id, plan,
      essentials: suggestEssentials(
          days: t.days, laundry: t.laundry, kind: t.kind, conditions: t.conditions));
}

/// Yeni seyahat / düzenleme.
class TripEditorPage extends ConsumerStatefulWidget {
  const TripEditorPage({super.key, this.trip});
  final TripModel? trip;

  @override
  ConsumerState<TripEditorPage> createState() => _TripEditorState();
}

class _TripEditorState extends ConsumerState<TripEditorPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _dest = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  final _limit = TextEditingController();
  late DateTime _start;
  late DateTime _end;
  TripKind _kind = TripKind.city;
  bool _laundry = false;
  bool _rain = false;
  bool _wind = false;
  bool _few = true;
  Set<Occasion> _events = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    if (t == null) {
      _start = today.add(const Duration(days: 7));
      _end = _start.add(const Duration(days: 3));
    } else {
      _name.text = t.name;
      _dest.text = t.destination;
      _start = t.start;
      _end = t.end;
      _kind = t.kind;
      _laundry = t.laundry;
      _rain = t.conditions.rain;
      _wind = t.conditions.wind;
      _few = t.preferFewPieces;
      _events = {...t.events};
      if (t.conditions.minTempC != null) _min.text = '${t.conditions.minTempC}';
      if (t.conditions.maxTempC != null) _max.text = '${t.conditions.maxTempC}';
      if (t.luggageLimitGrams != null) _limit.text = _kg(t.luggageLimitGrams!);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _dest, _min, _max, _limit]) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _int(String s) => s.trim().isEmpty ? null : int.tryParse(s.trim());

  static int? _limitGrams(String s) {
    final v = double.tryParse(s.trim().replaceAll(',', '.'));
    return v == null ? null : (v * 1000).round();
  }

  String? _tempError(String? v) {
    if ((v ?? '').trim().isEmpty) return null;
    final n = _int(v!);
    if (n == null || n < -50 || n > 60) return context.tr('travel.temp_invalid');
    return null;
  }

  Future<void> _pick(bool start) async {
    final now = ref.read(clockProvider)();
    final d = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 3),
    );
    if (d == null) return;
    setState(() {
      if (start) {
        _start = d;
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = d.isBefore(_start) ? _start : d;
      }
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final min = _int(_min.text), max = _int(_max.text);
    final model = TripModel(
      id: widget.trip?.id ?? '',
      name: _name.text,
      destination: _dest.text,
      startDate: localDateKey(_start),
      endDate: localDateKey(_end),
      kind: _kind,
      laundry: _laundry,
      events: _events,
      conditions: TripConditions(
        minTempC: min != null && max != null && min > max ? max : min,
        maxTempC: min != null && max != null && min > max ? min : max,
        rain: _rain,
        wind: _wind,
      ),
      luggageLimitGrams: _limitGrams(_limit.text),
      status: widget.trip?.status ?? TripStatus.planned,
      preferFewPieces: _few,
    );
    final repo = ref.read(tripRepositoryProvider);
    try {
      String id;
      if (widget.trip == null) {
        id = await repo.createTrip(model);
      } else {
        id = model.id;
        await repo.updateTrip(model);
      }
      final saved = (await repo.trip(id))!;
      await regeneratePlan(ref, saved);
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (widget.trip == null) {
        nav.pushReplacement(MaterialPageRoute<void>(
            builder: (_) => TripDetailPage(tripId: id)));
      } else {
        nav.pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showAppSnack(context, context.tr('state.error.message'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr(widget.trip == null ? 'travel.new' : 'travel.edit'),
      body: Form(
        key: _form,
        child: ListView(
          key: const Key('trip_form'),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          children: [
            AppTextField(
              fieldKey: const Key('trip_name'),
              label: context.tr('travel.name'),
              controller: _name,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? context.tr('common.required') : null,
            ),
            AppTextField(
              fieldKey: const Key('trip_destination'),
              label: '${context.tr('travel.destination')} (${context.tr('common.optional')})',
              controller: _dest,
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('trip_start'),
                    icon: const Icon(Icons.event_outlined),
                    label: Text(formatDateKey(context, localDateKey(_start),
                        withWeekday: false)),
                    onPressed: () => _pick(true),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('trip_end'),
                    icon: const Icon(Icons.event_available_outlined),
                    label: Text(formatDateKey(context, localDateKey(_end),
                        withWeekday: false)),
                    onPressed: () => _pick(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            Text(context.tr('travel.kind'), style: t.titleSmall),
            ChoiceWrap<TripKind>(
              values: TripKind.values,
              selected: {_kind},
              multi: false,
              label: (k) => context.tr(k.labelKey),
              onChanged: (s) => setState(() => _kind = s.firstOrNull ?? _kind),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(context.tr('travel.events'), style: t.titleSmall),
            ChoiceWrap<Occasion>(
              values: Occasion.values,
              selected: _events,
              label: (o) => context.tr(o.labelKey),
              onChanged: (s) => setState(() => _events = s),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(context.tr('travel.weather'), style: t.titleSmall),
            InfoNote(context.tr('travel.weather.manual')),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    fieldKey: const Key('trip_min_temp'),
                    label: context.tr('travel.min_temp'),
                    controller: _min,
                    keyboardType: const TextInputType.numberWithOptions(signed: true),
                    validator: _tempError,
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: AppTextField(
                    fieldKey: const Key('trip_max_temp'),
                    label: context.tr('travel.max_temp'),
                    controller: _max,
                    keyboardType: const TextInputType.numberWithOptions(signed: true),
                    validator: _tempError,
                  ),
                ),
              ],
            ),
            SwitchListTile(
              key: const Key('trip_rain'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('travel.rain')),
              value: _rain,
              onChanged: (v) => setState(() => _rain = v),
            ),
            SwitchListTile(
              key: const Key('trip_wind'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('travel.wind')),
              value: _wind,
              onChanged: (v) => setState(() => _wind = v),
            ),
            SwitchListTile(
              key: const Key('trip_laundry'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('travel.laundry')),
              subtitle: Text(context.tr('travel.laundry.help',
                  {'days': laundryCycleDays})),
              value: _laundry,
              onChanged: (v) => setState(() => _laundry = v),
            ),
            SwitchListTile(
              key: const Key('trip_few'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('travel.few_pieces')),
              subtitle: Text(context.tr('travel.few_pieces.help')),
              value: _few,
              onChanged: (v) => setState(() => _few = v),
            ),
            AppTextField(
              fieldKey: const Key('trip_limit'),
              label: '${context.tr('travel.luggage_limit')} (${context.tr('common.optional')})',
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => (v ?? '').trim().isEmpty ||
                      (_limitGrams(v!) ?? 0) > 0
                  ? null
                  : context.tr('travel.limit_invalid'),
            ),
            InfoNote(context.tr('travel.luggage_limit.note')),
            const SizedBox(height: AppSpacing.m),
            AppButton(
              key: const Key('trip_save'),
              expand: true,
              loading: _saving,
              label: context.tr('travel.create_plan'),
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Seyahat ayrıntısı: gün planı, kontrol listesi, ağırlık, eksikler, dönüş.
class TripDetailPage extends ConsumerWidget {
  const TripDetailPage({super.key, required this.tripId});
  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripProvider(tripId));
    final itemsAsync = ref.watch(packingItemsProvider(tripId));
    final garments = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final slotMap = ref.watch(slotMapProvider);
    final byId = {for (final g in garments) g.id: g};
    final title = context.tr('feature.travel');
    final trip = tripAsync.value;
    final items = itemsAsync.value;
    if (trip == null || items == null) {
      return AppScaffold(
        title: title,
        body: tripAsync.isLoading || itemsAsync.isLoading
            ? const LoadingState()
            : EmptyState(
                title: context.tr('state.not_found.title'),
                message: context.tr('travel.not_found')),
      );
    }
    final t = Theme.of(context).textTheme;
    final repo = ref.read(tripRepositoryProvider);
    final checklist = items.where((e) => e.onChecklist).toList();
    final byDay = <String, List<PackingEntry>>{};
    for (final e in items.where((e) => e.kind == PackingKind.outfit)) {
      byDay.putIfAbsent(e.dayDate ?? '', () => []).add(e);
    }
    final weight = estimateWeight(
      [for (final e in checklist) (quantity: e.quantity, weightGrams: e.weightGrams)],
      limitGrams: trip.luggageLimitGrams,
    );
    // Eksik eşya uyarısı: güncel dolapla canlı hesaplanır.
    final live = const TripPlanner().plan(
      garments: garments,
      slotOfCategory: slotMap,
      kind: trip.kind,
      conditions: trip.conditions,
      start: trip.start,
      end: trip.end,
      laundry: trip.laundry,
      preferFewPieces: trip.preferFewPieces,
      events: trip.events,
    );
    String itemLabel(PackingEntry e) => switch (e.kind) {
          PackingKind.essential => context.tr(e.label),
          PackingKind.manual => e.label,
          _ => byId[e.garmentId] == null
              ? context.tr('travel.garment_removed')
              : garmentTitle(context, byId[e.garmentId]!, cats),
        };

    return AppScaffold(
      title: trip.name,
      subtitle: [
        if (trip.destination.isNotEmpty) trip.destination,
        context.tr(trip.kind.labelKey),
        context.tr('travel.days', {'count': trip.days}),
      ].join(' · '),
      actions: [
        IconButton(
          key: const Key('trip_share'),
          tooltip: context.tr('travel.share'),
          icon: const Icon(Icons.ios_share_rounded),
          onPressed: () => _sharePreview(context, trip, byDay, checklist, itemLabel, byId, cats),
        ),
        PopupMenuButton<String>(
          key: const Key('trip_menu'),
          onSelected: (v) async {
            switch (v) {
              case 'edit':
                await Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => TripEditorPage(trip: trip)));
              case 'regen':
                await regeneratePlan(ref, trip);
                if (context.mounted) showAppSnack(context, context.tr('travel.regenerated'));
              case 'delete':
                await repo.deleteTrip(trip.id);
                if (context.mounted) Navigator.of(context).pop();
            }
          },
          itemBuilder: (ctx) => [
            PopupMenuItem(value: 'edit', child: Text(ctx.tr('common.edit'))),
            PopupMenuItem(
                key: const Key('trip_regen'),
                value: 'regen',
                child: Text(ctx.tr('travel.regenerate'))),
            PopupMenuItem(
                key: const Key('trip_delete'),
                value: 'delete',
                child: Text(ctx.tr('common.delete'))),
          ],
        ),
      ],
      body: ListView(
        key: const Key('trip_detail'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          if (trip.conditions.isEmpty)
            InfoNote(context.tr('travel.no_weather'))
          else
            InfoNote(context.tr('travel.weather.summary', {
              'min': trip.conditions.minTempC ?? '–',
              'max': trip.conditions.maxTempC ?? '–',
              'season': context.tr(live.season.labelKey),
            })),
          if (live.missingSlots.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s),
            AppCard(
              key: const Key('trip_missing'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('travel.missing.title'), style: t.titleSmall),
                  for (final s in live.missingSlots)
                    Text('• ${context.tr(s.labelKey)}'),
                  const SizedBox(height: AppSpacing.s),
                  AppButton(
                    key: const Key('trip_missing_to_shop'),
                    kind: AppButtonKind.secondary,
                    icon: Icons.add_shopping_cart_rounded,
                    label: context.tr('travel.missing.to_shopping'),
                    onPressed: () async {
                      final added = await repo.transferToShopping(
                        ref.read(shoppingRepositoryProvider),
                        [
                          for (final s in live.missingSlots)
                            (name: context.tr(s.labelKey), categoryId: _slotCategory(s)),
                        ],
                        note: trip.name,
                      );
                      if (context.mounted) {
                        showAppSnack(context,
                            context.tr('travel.missing.added', {'count': added}));
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
          SectionHeader(context.tr('travel.plan')),
          if (byDay.isEmpty)
            Text(context.tr('travel.plan.none'),
                key: const Key('trip_plan_none'), style: t.bodyMedium)
          else
            for (final day in byDay.keys.toList()..sort())
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: AppCard(
                  key: Key('trip_day_$day'),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 72,
                        child: OutfitCollage(items: [
                          for (final e in byDay[day]!)
                            (
                              thumb: byId[e.garmentId]?.photo?.thumbPath,
                              slot: OutfitSlot.parse(e.label),
                            ),
                        ]),
                      ),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(formatDateKey(context, day), style: t.titleSmall),
                            Text(
                              byDay[day]!.map(itemLabel).join(', '),
                              style: t.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          SectionHeader(
            context.tr('travel.checklist', {
              'packed': checklist.where((e) => e.packed).length,
              'total': checklist.length,
            }),
            action: TextButton.icon(
              key: const Key('trip_add_manual'),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('travel.add_item')),
              onPressed: () => _addManual(context, ref, trip.id),
            ),
          ),
          for (final e in checklist)
            _PackingTile(
              entry: e,
              label: itemLabel(e),
              garment: byId[e.garmentId],
              slot: byId[e.garmentId] == null
                  ? OutfitSlot.accessory
                  : slotOfGarmentLocal(byId[e.garmentId]!, slotMap),
            ),
          SectionHeader(context.tr('travel.weight')),
          AppCard(
            key: const Key('trip_weight'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('travel.weight.known', {'kg': _kg(weight.knownGrams)}),
                    key: const Key('trip_weight_known'), style: t.titleMedium),
                if (weight.missingCount > 0)
                  Text(
                      context.tr('travel.weight.missing',
                          {'count': weight.missingCount, 'total': weight.totalCount}),
                      key: const Key('trip_weight_missing')),
                if (weight.limitGrams != null)
                  Text(
                    context.tr(
                      weight.overLimit
                          ? 'travel.weight.over'
                          : weight.uncertain
                              ? 'travel.weight.uncertain'
                              : 'travel.weight.within',
                      {'limit': _kg(weight.limitGrams!)},
                    ),
                    key: const Key('trip_weight_limit'),
                  ),
                InfoNote(context.tr('travel.weight.note')),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          if (trip.status == TripStatus.planned)
            AppButton(
              key: const Key('trip_return'),
              expand: true,
              kind: AppButtonKind.secondary,
              icon: Icons.home_outlined,
              label: context.tr('travel.return'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => TripReturnPage(tripId: trip.id))),
            )
          else
            InfoNote(context.tr('travel.returned.note',
                {'count': items.where((e) => e.kind == PackingKind.garment && e.usedOnTrip).length})),
        ],
      ),
    );
  }

  static String? _slotCategory(OutfitSlot s) => switch (s) {
        OutfitSlot.top => 'cat.tops',
        OutfitSlot.bottom => 'cat.bottoms',
        OutfitSlot.onePiece => null,
        OutfitSlot.outer => 'cat.outerwear',
        OutfitSlot.shoes => 'cat.shoes',
        OutfitSlot.accessory => 'cat.accessories',
      };

  Future<void> _addManual(BuildContext context, WidgetRef ref, String tripId) async {
    final label = TextEditingController();
    final qty = TextEditingController(text: '1');
    final weight = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('travel.add_item')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('manual_label'),
              controller: label,
              decoration: InputDecoration(labelText: ctx.tr('travel.item_name')),
            ),
            TextField(
              key: const Key('manual_qty'),
              controller: qty,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: ctx.tr('travel.quantity')),
            ),
            TextField(
              key: const Key('manual_weight'),
              controller: weight,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: '${ctx.tr('travel.weight_g')} (${ctx.tr('common.optional')})'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('common.cancel'))),
          FilledButton(
              key: const Key('manual_save'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.tr('common.save'))),
        ],
      ),
    );
    final name = label.text.trim();
    final q = (int.tryParse(qty.text.trim()) ?? 1).clamp(1, 99);
    final w = int.tryParse(weight.text.trim());
    label.dispose();
    qty.dispose();
    weight.dispose();
    if (ok != true || name.isEmpty) return;
    await ref.read(tripRepositoryProvider).addManual(tripId, name,
        quantity: q, weightGrams: w != null && w > 0 && w <= 50000 ? w : null);
  }

  void _sharePreview(
    BuildContext context,
    TripModel trip,
    Map<String, List<PackingEntry>> byDay,
    List<PackingEntry> checklist,
    String Function(PackingEntry) label,
    Map<String, GarmentModel> byId,
    List<CategoryInfo> cats,
  ) {
    final b = StringBuffer()
      ..writeln(trip.name)
      ..writeln([
        if (trip.destination.isNotEmpty) trip.destination,
        '${formatDateKey(context, trip.startDate, withWeekday: false)} – ${formatDateKey(context, trip.endDate, withWeekday: false)}',
      ].join(' · '))
      ..writeln();
    for (final d in byDay.keys.toList()..sort()) {
      b.writeln('${formatDateKey(context, d, withWeekday: false)}: ${byDay[d]!.map(label).join(', ')}');
    }
    b
      ..writeln()
      ..writeln(context.tr('travel.share.checklist'));
    for (final e in checklist) {
      b.writeln('${e.packed ? '☑' : '☐'} ${label(e)}${e.quantity > 1 ? ' ×${e.quantity}' : ''}');
    }
    final text = b.toString().trim();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('trip_share_preview'),
        title: Text(ctx.tr('travel.share.preview')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ctx.tr('travel.share.note'), style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.s),
              SelectableText(text, key: const Key('trip_share_text')),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('trip_share_copy'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(ctx.tr('travel.share.copy')),
          ),
          FilledButton(
            key: const Key('trip_share_send'),
            onPressed: () async {
              Navigator.pop(ctx);
              await SharePlus.instance.share(ShareParams(text: text));
            },
            child: Text(ctx.tr('travel.share')),
          ),
        ],
      ),
    );
  }
}

class _PackingTile extends ConsumerWidget {
  const _PackingTile({
    required this.entry,
    required this.label,
    required this.garment,
    required this.slot,
  });
  final PackingEntry entry;
  final String label;
  final GarmentModel? garment;
  final OutfitSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(tripRepositoryProvider);
    final pal = AppTokens.of(context).palette;
    final meta = [
      if (entry.quantity != 1) '×${entry.quantity}',
      entry.weightGrams == null
          ? context.tr('travel.weight_unknown')
          : '${entry.weightGrams} g',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        key: Key('pack_${entry.id}'),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Row(
          children: [
            Checkbox(
              key: Key('pack_check_${entry.id}'),
              value: entry.packed,
              semanticLabel: context.tr('travel.packed'),
              onChanged: (v) => repo.setPacked(entry.id, v ?? false),
            ),
            if (entry.kind == PackingKind.garment)
              SizedBox(
                width: 36,
                child: GarmentImage(relativePath: garment?.photo?.thumbPath, slot: slot),
              ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(meta,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: pal.textSecondary)),
                ],
              ),
            ),
            if (entry.kind != PackingKind.garment) ...[
              IconButton(
                key: Key('pack_minus_${entry.id}'),
                tooltip: context.tr('travel.decrease'),
                icon: const Icon(Icons.remove_rounded),
                onPressed: entry.quantity <= 0
                    ? null
                    : () => repo.setQuantity(entry.id, entry.quantity - 1),
              ),
              Text('${entry.quantity}', key: Key('pack_qty_${entry.id}')),
              IconButton(
                key: Key('pack_plus_${entry.id}'),
                tooltip: context.tr('travel.increase'),
                icon: const Icon(Icons.add_rounded),
                onPressed: entry.quantity >= 99
                    ? null
                    : () => repo.setQuantity(entry.id, entry.quantity + 1),
              ),
            ],
            PopupMenuButton<String>(
              key: Key('pack_menu_${entry.id}'),
              onSelected: (v) async {
                if (v == 'weight') {
                  final g = await _askWeight(context, entry.weightGrams);
                  if (g != null) await repo.setWeight(entry.id, g < 0 ? null : g);
                } else if (v == 'remove') {
                  await repo.removeItem(entry.id);
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(value: 'weight', child: Text(ctx.tr('travel.set_weight'))),
                PopupMenuItem(value: 'remove', child: Text(ctx.tr('common.delete'))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Gram cinsinden ağırlık; boş bırakılırsa -1 (bilinmiyor), iptal → null.
  static Future<int?> _askWeight(BuildContext context, int? current) async {
    final c = TextEditingController(text: current?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('travel.set_weight')),
        content: TextField(
          key: const Key('weight_input'),
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
              labelText: ctx.tr('travel.weight_g'),
              helperText: ctx.tr('travel.weight.blank_unknown')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('common.cancel'))),
          FilledButton(
              key: const Key('weight_save'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.tr('common.save'))),
        ],
      ),
    );
    final text = c.text.trim();
    c.dispose();
    if (ok != true) return null;
    if (text.isEmpty) return -1;
    final v = int.tryParse(text);
    if (v == null || v <= 0 || v > 50000) return null;
    return v;
  }
}

/// Dönüş: kullanıcı giydiği parçaları seçer; yalnızca onlar kirli olur.
class TripReturnPage extends ConsumerStatefulWidget {
  const TripReturnPage({super.key, required this.tripId});
  final String tripId;

  @override
  ConsumerState<TripReturnPage> createState() => _TripReturnState();
}

class _TripReturnState extends ConsumerState<TripReturnPage> {
  final Set<String> _worn = {};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(packingItemsProvider(widget.tripId)).value;
    final garments = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final byId = {for (final g in garments) g.id: g};
    final title = context.tr('travel.return');
    if (items == null) return AppScaffold(title: title, body: const LoadingState());
    final packed = [
      for (final e in items)
        if (e.kind == PackingKind.garment && byId[e.garmentId] != null)
          byId[e.garmentId]!
    ];
    return AppScaffold(
      title: title,
      body: ListView(
        key: const Key('trip_return_list'),
        children: [
          Text(context.tr('travel.return.intro')),
          const SizedBox(height: AppSpacing.s),
          if (packed.isEmpty)
            Text(context.tr('travel.return.nothing'))
          else
            for (final g in packed)
              CheckboxListTile(
                key: Key('worn_${g.id}'),
                contentPadding: EdgeInsets.zero,
                value: _worn.contains(g.id),
                title: Text(garmentTitle(context, g, cats)),
                subtitle: g.status == GarmentStatus.clean
                    ? null
                    : Text(context.tr(g.status.labelKey)),
                onChanged: (v) => setState(() {
                  if (v == true) {
                    _worn.add(g.id);
                  } else {
                    _worn.remove(g.id);
                  }
                }),
              ),
          const SizedBox(height: AppSpacing.m),
          AppButton(
            key: const Key('trip_return_confirm'),
            expand: true,
            loading: _saving,
            label: context.tr('travel.return.confirm', {'count': _worn.length}),
            onPressed: () async {
              setState(() => _saving = true);
              try {
                final n = await ref.read(tripRepositoryProvider).completeReturn(
                    widget.tripId, {..._worn}, ref.read(wardrobeRepositoryProvider));
                if (!context.mounted) return;
                showAppSnack(context, context.tr('travel.return.done', {'count': n}));
                Navigator.of(context).pop();
              } catch (_) {
                if (context.mounted) {
                  setState(() => _saving = false);
                  showAppSnack(context, context.tr('state.error.message'));
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
