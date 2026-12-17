import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/v2/care_advanced_screen.dart' show InfoNote;
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../data/body_sizes_repository.dart';

final _lengthUnitProvider = FutureProvider<String>(
    (ref) => ref.watch(bodySizesRepositoryProvider).lengthUnit());

/// /profile/sizes — beden rehberi: isteğe bağlı ölçüler ve marka/kategori
/// bazlı kendi beden geçmişin. Satın alınacak ürünün bedeni garanti edilmez.
class SizesScreen extends ConsumerWidget {
  const SizesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meas = ref.watch(measurementsProvider);
    final brands = ref.watch(brandSizesProvider).value ?? const <BrandSizeEntry>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final unit = ref.watch(_lengthUnitProvider).value ?? 'cm';
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final nf = NumberFormat('0.#', locale);
    final mainCats = cats.where((c) => c.parentId == null).toList();
    final usualByCat = <String, String>{};
    for (final c in mainCats) {
      final s = usualSize(brands, categoryId: c.id);
      if (s != null) usualByCat[c.id] = s;
    }
    return AppScaffold(
      title: context.tr('feature.profile_sizes'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('sizes_add_brand'),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('sizes.add_brand')),
        onPressed: () => _addBrand(context, ref, mainCats),
      ),
      body: ListView(
        key: const Key('sizes_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl * 2),
        children: [
          const SizedBox(height: AppSpacing.s),
          Text(context.tr('sizes.intro'), style: t.bodyMedium),
          const SizedBox(height: AppSpacing.s),
          InfoNote(context.tr('sizes.no_guarantee')),
          SectionHeader(context.tr('sizes.measurements')),
          Text(context.tr('sizes.measurements_optional'), style: t.bodySmall),
          for (final k in measurementKeys)
            () {
              final m = meas.value?[k];
              final shown = m == null
                  ? context.tr('sizes.not_set')
                  : '${nf.format(convertLength(m.value, m.unit, unit))} $unit';
              return ListTile(
                key: Key('measure_$k'),
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('sizes.m.$k')),
                trailing: Text(shown),
                onTap: () => _editMeasure(context, ref, k, m, unit),
              );
            }(),
          SectionHeader(context.tr('sizes.usual')),
          if (usualByCat.isEmpty)
            Text(context.tr('sizes.usual_none'), style: t.bodySmall)
          else
            for (final e in usualByCat.entries)
              ListTile(
                key: Key('usual_${e.key}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(categoryLabelById(context, cats, e.key)),
                trailing: Text(e.value, style: t.titleMedium),
              ),
          SectionHeader(context.tr('sizes.history')),
          if (brands.isEmpty)
            Text(context.tr('sizes.history_empty'), style: t.bodySmall)
          else
            for (final b in brands)
              ListTile(
                key: Key('brand_size_${b.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text([
                  b.size,
                  if (b.system != null) b.system!,
                  if (b.brand != null) b.brand!,
                ].join(' · ')),
                subtitle: Text([
                  if (b.categoryId != null) categoryLabelById(context, cats, b.categoryId),
                  if (b.fit != null) context.tr(b.fit!.labelKey),
                  DateFormat.yMMMd(locale).format(b.at.toLocal()),
                  if (b.note != null) b.note!,
                ].join(' · ')),
                trailing: IconButton(
                  key: Key('brand_size_delete_${b.id}'),
                  tooltip: context.tr('common.delete'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () =>
                      ref.read(bodySizesRepositoryProvider).deleteBrandSize(b.id),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _editMeasure(BuildContext context, WidgetRef ref, String key,
      MeasurementEntry? cur, String prefUnit) async {
    final res = await showDialog<(double?, String)>(
      context: context,
      builder: (_) => _MeasureDialog(keyName: key, current: cur, unit: prefUnit),
    );
    if (res == null) return;
    final repo = ref.read(bodySizesRepositoryProvider);
    if (res.$1 == null) {
      await repo.clearMeasurement(key);
    } else {
      await repo.setMeasurement(key, res.$1!, res.$2);
    }
  }

  Future<void> _addBrand(
      BuildContext context, WidgetRef ref, List<CategoryInfo> cats) async {
    final res = await showDialog<_BrandSizeInput>(
      context: context,
      builder: (_) => _BrandSizeDialog(categories: cats),
    );
    if (res == null) return;
    await ref.read(bodySizesRepositoryProvider).addBrandSize(
          size: res.size,
          brand: res.brand,
          categoryId: res.categoryId,
          system: res.system,
          fit: res.fit,
          note: res.note,
        );
    if (context.mounted) showAppSnack(context, context.tr('common.saved'));
  }
}

class _MeasureDialog extends StatefulWidget {
  const _MeasureDialog({required this.keyName, this.current, required this.unit});
  final String keyName;
  final MeasurementEntry? current;
  final String unit;
  @override
  State<_MeasureDialog> createState() => _MeasureDialogState();
}

class _MeasureDialogState extends State<_MeasureDialog> {
  late String _unit = widget.unit;
  late final _c = TextEditingController(
    text: widget.current == null
        ? ''
        : convertLength(widget.current!.value, widget.current!.unit, widget.unit)
            .toStringAsFixed(1)
            .replaceAll(RegExp(r'\.0$'), ''),
  );
  String? _err;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('sizes.m.${widget.keyName}')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('measure_value'),
            controller: _c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: InputDecoration(suffixText: _unit, errorText: _err),
          ),
          const SizedBox(height: AppSpacing.s),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'cm', label: Text('cm')),
              ButtonSegment(value: 'in', label: Text('in')),
            ],
            selected: {_unit},
            onSelectionChanged: (s) => setState(() => _unit = s.first),
          ),
        ],
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            key: const Key('measure_clear'),
            onPressed: () => Navigator.pop(context, (null, _unit)),
            child: Text(context.tr('common.clear')),
          ),
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('common.cancel'))),
        FilledButton(
          key: const Key('measure_save'),
          onPressed: () {
            final v = double.tryParse(_c.text.trim().replaceAll(',', '.'));
            if (v == null || v <= 0 || v > 400) {
              setState(() => _err = context.tr('sizes.invalid'));
              return;
            }
            Navigator.pop(context, (v, _unit));
          },
          child: Text(context.tr('common.save')),
        ),
      ],
    );
  }
}

class _BrandSizeInput {
  const _BrandSizeInput(
      this.size, this.brand, this.categoryId, this.system, this.fit, this.note);
  final String size;
  final String? brand, categoryId, system, note;
  final SizeFit? fit;
}

class _BrandSizeDialog extends StatefulWidget {
  const _BrandSizeDialog({required this.categories});
  final List<CategoryInfo> categories;
  @override
  State<_BrandSizeDialog> createState() => _BrandSizeDialogState();
}

class _BrandSizeDialogState extends State<_BrandSizeDialog> {
  final _size = TextEditingController();
  final _brand = TextEditingController();
  final _note = TextEditingController();
  String? _cat, _system;
  SizeFit? _fit;
  String? _err;

  @override
  void dispose() {
    _size.dispose();
    _brand.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('sizes.add_brand')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('brand_size_value'),
              controller: _size,
              decoration: InputDecoration(
                  labelText: context.tr('sizes.size'),
                  hintText: context.tr('sizes.size_hint'),
                  errorText: _err),
            ),
            TextField(
              key: const Key('brand_size_brand'),
              controller: _brand,
              decoration: InputDecoration(
                  labelText: '${context.tr('sizes.brand')} (${context.tr('common.optional')})'),
            ),
            DropdownButtonFormField<String?>(
              key: const Key('brand_size_category'),
              initialValue: _cat,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.tr('sizes.category')),
              items: [
                DropdownMenuItem(value: null, child: Text(context.tr('common.none'))),
                for (final c in widget.categories)
                  DropdownMenuItem(value: c.id, child: Text(categoryLabel(context, c))),
              ],
              onChanged: (v) => setState(() => _cat = v),
            ),
            DropdownButtonFormField<String?>(
              key: const Key('brand_size_system'),
              initialValue: _system,
              decoration: InputDecoration(labelText: context.tr('sizes.system')),
              items: [
                DropdownMenuItem(value: null, child: Text(context.tr('common.none'))),
                for (final s in brandSizeSystems) DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) => setState(() => _system = v),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(context.tr('sizes.fit')),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final f in SizeFit.values)
                  ChoiceChip(
                    key: Key('brand_size_fit_${f.name}'),
                    label: Text(context.tr(f.labelKey)),
                    selected: _fit == f,
                    onSelected: (on) => setState(() => _fit = on ? f : null),
                  ),
              ],
            ),
            TextField(
              controller: _note,
              decoration: InputDecoration(
                  labelText: '${context.tr('wardrobe.form.note')} (${context.tr('common.optional')})'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('common.cancel'))),
        FilledButton(
          key: const Key('brand_size_save'),
          onPressed: () {
            if (_size.text.trim().isEmpty) {
              setState(() => _err = context.tr('common.required'));
              return;
            }
            Navigator.pop(
                context,
                _BrandSizeInput(_size.text, _brand.text, _cat, _system, _fit,
                    _note.text));
          },
          child: Text(context.tr('common.save')),
        ),
      ],
    );
  }
}
