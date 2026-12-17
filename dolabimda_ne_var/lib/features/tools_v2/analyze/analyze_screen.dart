import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/presentation/outfit_widgets.dart';
import '../../profile/data/user_prefs_repository.dart';
import '../../shopping/data/shopping_repository.dart';
import '../../shopping/domain/shopping_models.dart';
import '../../wardrobe/data/photo_pipeline.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../common/garment_match.dart';
import '../common/tools_widgets.dart';
import 'purchase_analysis.dart';

/// /shopping/analyze — Satın almadan önce gardırop uyumluluğu.
class PurchaseAnalyzeScreen extends ConsumerStatefulWidget {
  const PurchaseAnalyzeScreen({super.key, this.itemId});

  /// Alışveriş listesindeki öğeden açıldıysa kimliği.
  final String? itemId;

  @override
  ConsumerState<PurchaseAnalyzeScreen> createState() => _AnalyzeState();
}

class _AnalyzeState extends ConsumerState<PurchaseAnalyzeScreen> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _budget = TextEditingController();
  final _link = TextEditingController();
  String? _categoryId;
  String? _colorKey;
  GarmentPattern? _pattern;
  Set<Season> _seasons = {};
  ShoppingKind _kind = ShoppingKind.need;
  String _currency = 'TRY';
  StagedPhoto? _photo;
  PhotoStore? _store;
  List<String> _suggestedColorKeys = const [];
  ShoppingEntry? _item;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await ref.read(userPrefsRepositoryProvider).get();
    _currency = prefs.currency;
    if (widget.itemId != null) {
      final e = await ref.read(shoppingRepositoryProvider).byId(widget.itemId!);
      if (e != null) {
        _item = e;
        _name.text = e.name;
        _kind = e.kind;
        _categoryId = e.categoryId;
        if (e.hasPrice) {
          _currency = e.currency!;
          _price.text = Money(e.estPriceMinor!, e.currency!).toInputString();
        }
        final note = e.note ?? '';
        final url = RegExp(r'https://\S+').firstMatch(note)?.group(0);
        if (url != null) _link.text = url;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    // Fotoğraf yalnızca bu analiz için kullanıldı; cihazdan kaldırılır.
    final staged = _photo;
    if (staged != null) _store?.deleteRelative(staged.relativePaths);
    _name.dispose();
    _price.dispose();
    _budget.dispose();
    _link.dispose();
    super.dispose();
  }

  int? get _priceMinor => _price.text.trim().isEmpty
      ? null
      : Money.parseMinor(_price.text, _currency);

  int? get _budgetMinor => _budget.text.trim().isEmpty
      ? null
      : Money.parseMinor(_budget.text, _currency);

  bool get _linkValid =>
      _link.text.trim().isEmpty || isSafeProductUrl(_link.text);

  Future<void> _pickPhoto() async {
    try {
      final s = ref.read(photoStoreProvider);
      _store = s;
      final staged = await pickAndStagePhoto(ref);
      if (staged == null || !mounted) return;
      final old = _photo;
      if (old != null) await s.deleteRelative(old.relativePaths);
      setState(() {
        _photo = staged;
        _suggestedColorKeys = {
          for (final h in staged.suggestedColors.where(isValidHex))
            nearestNamedColor(h)
        }.take(3).toList();
      });
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('state.error.message'));
    }
  }

  PurchaseCandidate? _candidate() {
    if (_categoryId == null) return null;
    final p = _priceMinor;
    return PurchaseCandidate(
      categoryId: _categoryId!,
      colors: [if (_colorKey != null) namedColors[_colorKey]!],
      pattern: _pattern,
      seasons: _seasons,
      priceMinor: p,
      currency: _currency,
      kind: _kind,
      thumbPath: _photo?.photo.thumbPath,
    );
  }

  String _noteWithLink() {
    final link = _link.text.trim();
    final base = (_item?.note ?? '').replaceAll(RegExp(r'https://\S+'), '').trim();
    return [if (base.isNotEmpty) base, if (link.isNotEmpty) link].join('\n');
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      showAppSnack(context, context.tr('analyze.name_required'));
      return;
    }
    if (!_linkValid) return;
    setState(() => _saving = true);
    final repo = ref.read(shoppingRepositoryProvider);
    final p = _priceMinor;
    final entry = ShoppingEntry(
      id: _item?.id ?? '',
      name: _name.text,
      kind: _kind,
      categoryId: _categoryId,
      estPriceMinor: p,
      currency: p == null ? null : _currency,
      priority: _item?.priority ?? 2,
      note: _noteWithLink(),
      bought: _item?.bought ?? false,
    );
    try {
      if (_item == null) {
        await repo.add(entry);
      } else {
        await repo.update(entry);
      }
      if (!mounted) return;
      showAppSnack(context, context.tr('common.saved'));
      context.pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showAppSnack(context, context.tr('state.error.message'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = context.tr('feature.shopping_analyze');
    if (_loading) return AppScaffold(title: title, body: const LoadingState());
    final t = Theme.of(context).textTheme;
    final garments = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final slotMap = ref.watch(slotMapProvider);
    final topLevelOf = ref.watch(topLevelOfProvider);
    final shopping = ref.watch(shoppingItemsProvider).value ?? const <ShoppingEntry>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final now = ref.watch(clockProvider)();
    final cand = _candidate();
    final analysis = cand == null
        ? null
        : const PurchaseAnalyzer().analyze(
            candidate: cand,
            garments: garments,
            slotOfCategory: slotMap,
            topLevelOf: topLevelOf,
            fallbackSeason: Season.ofMonth(now.month),
            shoppingList: shopping,
            shoppingItemId: _item?.id,
            budgetLimitMinor: _budgetMinor,
          );

    return AppScaffold(
      title: title,
      body: ListView(
        key: const Key('analyze_list'),
        padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.xxl),
        children: [
          const BrandPhoto(BrandPhotos.homeShoppingAnalyze,
              aspectRatio: 16 / 9, maxHeightFactor: 0.2),
          const SizedBox(height: AppSpacing.m),
          Text(context.tr('analyze.intro'), style: t.bodyMedium),
          const SizedBox(height: AppSpacing.m),
          AppTextField(
            fieldKey: const Key('analyze_name'),
            label: context.tr('shop.name'),
            controller: _name,
          ),
          CategoryDropdown(
            fieldKey: const Key('analyze_category'),
            value: _categoryId,
            label: context.tr('analyze.category'),
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          const SizedBox(height: AppSpacing.m),
          Text(context.tr('analyze.color'), style: t.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          // ── Fotoğraf (isteğe bağlı) ──
          Row(
            children: [
              if (_photo != null)
                SizedBox(
                  width: 56,
                  child: GarmentImage(
                    key: const Key('analyze_photo'),
                    relativePath: _photo!.photo.thumbPath,
                  ),
                ),
              if (_photo != null) const SizedBox(width: AppSpacing.s),
              Expanded(
                child: AppButton(
                  key: const Key('analyze_pick_photo'),
                  kind: AppButtonKind.secondary,
                  icon: Icons.add_photo_alternate_outlined,
                  label: context.tr(_photo == null
                      ? 'analyze.photo.add'
                      : 'analyze.photo.change'),
                  onPressed: _pickPhoto,
                ),
              ),
            ],
          ),
          if (_suggestedColorKeys.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(context.tr('analyze.photo.suggested'), style: t.bodySmall),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final k in _suggestedColorKeys)
                  ActionChip(
                    key: Key('analyze_suggested_$k'),
                    avatar: ColorDot(namedColors[k]!, size: 16),
                    label: Text(context.tr('color.$k')),
                    onPressed: () => setState(() => _colorKey = k),
                  ),
              ],
            ),
          ],
          InfoNote(context.tr('analyze.photo.note')),
          const SizedBox(height: AppSpacing.xs),
          SingleColorPicker(
            keyPrefix: 'analyze_color',
            selected: _colorKey,
            onChanged: (k) => setState(() => _colorKey = k),
          ),
          const SizedBox(height: AppSpacing.m),
          Text(context.tr('analyze.pattern'), style: t.titleSmall),
          ChoiceWrap<GarmentPattern>(
            values: GarmentPattern.values,
            selected: {?_pattern},
            multi: false,
            label: (p) => context.tr(p.labelKey),
            onChanged: (s) => setState(() => _pattern = s.firstOrNull),
          ),
          const SizedBox(height: AppSpacing.m),
          Text(context.tr('analyze.seasons'), style: t.titleSmall),
          ChoiceWrap<Season>(
            values: Season.values,
            selected: _seasons,
            label: (s) => context.tr(s.labelKey),
            onChanged: (s) => setState(() => _seasons = s),
          ),
          const SizedBox(height: AppSpacing.m),
          SegmentedButton<ShoppingKind>(
            key: const Key('analyze_kind'),
            segments: [
              for (final k in ShoppingKind.values)
                ButtonSegment(value: k, label: Text(context.tr(k.labelKey))),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: AppTextField(
                  fieldKey: const Key('analyze_price'),
                  label:
                      '${context.tr('shop.est_price')} (${context.tr('common.optional')})',
                  controller: _price,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  key: const Key('analyze_currency'),
                  initialValue: _currency,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: context.tr('shop.currency')),
                  items: [
                    for (final c in {...supportedCurrencies, _currency})
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setState(() => _currency = v ?? _currency),
                ),
              ),
            ],
          ),
          AppTextField(
            fieldKey: const Key('analyze_budget'),
            label: '${context.tr('analyze.budget_limit')} ($_currency)',
            hint: context.tr('common.optional'),
            controller: _budget,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          AppTextField(
            fieldKey: const Key('analyze_link'),
            label: '${context.tr('analyze.link')} (${context.tr('common.optional')})',
            controller: _link,
            keyboardType: TextInputType.url,
            onChanged: (_) => setState(() {}),
          ),
          if (!_linkValid)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(context.tr('analyze.link.invalid'),
                  key: const Key('analyze_link_invalid'),
                  style: t.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error)),
            ),
          InfoNote(context.tr('analyze.link.note')),
          const SizedBox(height: AppSpacing.l),
          if (analysis == null)
            InfoNote(context.tr('analyze.pick_category'),
                key: const Key('analyze_need_category'))
          else
            _Results(
              analysis: analysis,
              candidate: cand!,
              cats: cats,
              slotMap: slotMap,
            ),
          const SizedBox(height: AppSpacing.l),
          AppButton(
            key: const Key('analyze_save'),
            expand: true,
            loading: _saving,
            icon: Icons.playlist_add_rounded,
            label: context.tr(_item == null ? 'analyze.add_to_list' : 'analyze.update_item'),
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.analysis,
    required this.candidate,
    required this.cats,
    required this.slotMap,
  });
  final PurchaseAnalysis analysis;
  final PurchaseCandidate candidate;
  final List<CategoryInfo> cats;
  final Map<String, OutfitSlot> slotMap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final a = analysis;
    final seasonNames = a.seasonsUsed.map((s) => context.tr(s.labelKey)).join(', ');
    Widget row(String key, String text, {IconData icon = Icons.check_circle_outline}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: AppSpacing.s),
              Expanded(child: Text(text, key: Key(key), style: t.bodyMedium)),
            ],
          ),
        );

    final b = a.budget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(context.tr('analyze.results')),
        AppCard(
          key: const Key('analyze_components'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row(
                'analyze_outfit_count',
                context.tr(
                    a.countCapped ? 'analyze.outfits.capped' : 'analyze.outfits',
                    {'count': a.newOutfitCount, 'seasons': seasonNames}),
                icon: Icons.style_outlined,
              ),
              row(
                'analyze_color_result',
                candidate.colors.isEmpty
                    ? context.tr('analyze.color.unknown')
                    : a.colorChecked == 0
                        ? context.tr('analyze.color.nothing_to_compare')
                        : context.tr('analyze.color.result',
                            {'ok': a.colorCompatible, 'total': a.colorChecked}),
                icon: Icons.palette_outlined,
              ),
              row(
                'analyze_slot_fill',
                a.fillsGap
                    ? context.tr('analyze.slot.gap', {'slot': context.tr(a.slot.labelKey)})
                    : context.tr('analyze.slot.count', {
                        'count': a.sameSlotInSeason,
                        'slot': context.tr(a.slot.labelKey),
                      }),
                icon: Icons.checkroom_outlined,
              ),
              row(
                'analyze_kind_note',
                context.tr(candidate.kind == ShoppingKind.need
                    ? 'analyze.kind.need'
                    : 'analyze.kind.want'),
                icon: Icons.flag_outlined,
              ),
              if (b != null) _budgetRow(context, b, row),
              const Divider(),
              InfoNote(
                context.tr('analyze.data_used', {'count': a.cleanActiveCount}),
                key: const Key('analyze_data_used'),
              ),
            ],
          ),
        ),
        if (a.similar.isNotEmpty) ...[
          SectionHeader(context.tr('analyze.similar', {'count': a.similar.length})),
          InfoNote(context.tr('analyze.similar.note')),
          const SizedBox(height: AppSpacing.xs),
          GarmentStrip(
            key: const Key('analyze_similar'),
            garments: [for (final m in a.similar) m.garment],
            slotOf: (g) => slotOfGarmentLocal(g, slotMap),
            onTap: (g) => context.push('/wardrobe/item/${g.id}'),
          ),
        ],
        SectionHeader(context.tr('analyze.preview')),
        if (a.preview.isEmpty) ...[
          Text(context.tr('analyze.preview.none'),
              key: const Key('analyze_preview_none'), style: t.bodyMedium),
          for (final r in a.missing)
            Text('• ${reasonText(context, r)}', style: t.bodySmall),
        ] else
          SizedBox(
            height: 200,
            child: ListView.separated(
              key: const Key('analyze_preview'),
              scrollDirection: Axis.horizontal,
              itemCount: a.preview.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
              itemBuilder: (_, i) {
                final c = a.preview[i];
                return SizedBox(
                  width: 160,
                  child: OutfitCollage(
                    semanticLabel: context.tr('analyze.preview.item', {'n': i + 1}),
                    items: [
                      for (final p in c.pieces)
                        (thumb: p.garment.photo?.thumbPath, slot: p.slot),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _budgetRow(BuildContext context, BudgetCheck b,
      Widget Function(String, String, {IconData icon}) row) {
    String money(int m) => Money(m, b.currency).format(context.l10n.languageCode);
    final lines = <Widget>[];
    if (b.candidateMinor == null) {
      lines.add(row('analyze_budget_no_price', context.tr('analyze.budget.no_price'),
          icon: Icons.savings_outlined));
    } else if (b.limitMinor == null) {
      lines.add(row(
          'analyze_budget_total',
          context.tr('analyze.budget.projected', {'total': money(b.projectedMinor)}),
          icon: Icons.savings_outlined));
    } else if (b.overLimit) {
      lines.add(row(
          'analyze_budget_over',
          context.tr('analyze.budget.over', {
            'total': money(b.projectedMinor),
            'over': money(b.overByMinor),
          }),
          icon: Icons.warning_amber_rounded));
    } else {
      lines.add(row(
          'analyze_budget_ok',
          context.tr('analyze.budget.within', {
            'total': money(b.projectedMinor),
            'limit': money(b.limitMinor!),
          }),
          icon: Icons.savings_outlined));
    }
    if (b.unknownPriceCount > 0) {
      lines.add(InfoNote(
          context.tr('shop.budget.unknown', {'count': b.unknownPriceCount})));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines);
  }
}
