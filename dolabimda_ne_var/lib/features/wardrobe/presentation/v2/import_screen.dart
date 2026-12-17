import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../data/import_service.dart';
import 'care_advanced_screen.dart' show InfoNote;

/// Dosya seçme bağımlılığı (testlerde değiştirilebilir). Android'de sistem
/// belge seçicisi kullanılır; genel depolama izni istenmez.
typedef ImportFilePicker = Future<String?> Function();

final importFilePickerProvider = Provider<ImportFilePicker>((ref) => () async {
      final f = await openFile(acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JSON',
          extensions: ['json'],
          mimeTypes: ['application/json', 'text/plain'],
          uniformTypeIdentifiers: ['public.json'],
        ),
      ]);
      if (f == null) return null;
      return f.readAsString();
    });

/// /wardrobe/import — uygulamanın kendi dışa aktarım dosyasından içe aktarma.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});
  @override
  ConsumerState<ImportScreen> createState() => _ImportState();
}

class _ImportState extends ConsumerState<ImportScreen> {
  String? _text;
  String? _source;
  ImportPlan? _preview;
  ImportPlan? _result;
  bool _busy = false;

  List<File> _localExports() {
    final dir = Directory(p.join(ref.read(appFilesDirProvider), 'exports'));
    if (!dir.existsSync()) return const [];
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<void> _load(Future<String?> Function() read, String source) async {
    setState(() {
      _busy = true;
      _result = null;
    });
    try {
      final text = await read();
      if (text == null) return;
      final plan = await ref.read(importServiceProvider).preview(text);
      setState(() {
        _text = text;
        _source = source;
        _preview = plan;
      });
    } catch (_) {
      setState(() {
        _text = null;
        _preview = const ImportPlan.invalid('import.error.read');
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _apply() async {
    if (_text == null) return;
    setState(() => _busy = true);
    try {
      final res = await ref.read(importServiceProvider).apply(_text!);
      setState(() {
        _result = res;
        _preview = null;
        _text = null;
      });
      if (mounted) {
        announce(context, context.tr('import.done', {'count': res.totalAdded}));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final exports = _localExports();
    return AppScaffold(
      title: context.tr('feature.wardrobe_import'),
      body: ListView(
        key: const Key('import_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.s),
          Text(context.tr('import.intro'), style: t.bodyMedium),
          const SizedBox(height: AppSpacing.s),
          InfoNote(context.tr('import.photos_note')),
          const SizedBox(height: AppSpacing.m),
          AppButton(
            key: const Key('import_pick_file'),
            label: context.tr('import.pick_file'),
            icon: Icons.file_open_outlined,
            expand: true,
            loading: _busy,
            onPressed: () => _load(ref.read(importFilePickerProvider), 'file'),
          ),
          if (exports.isNotEmpty) ...[
            SectionHeader(context.tr('import.on_device')),
            for (final f in exports.take(5))
              ListTile(
                key: Key('import_local_${p.basename(f.path)}'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(p.basename(f.path), maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: _busy ? null : () => _load(f.readAsString, p.basename(f.path)),
              ),
          ],
          if (_preview != null) ...[
            const SizedBox(height: AppSpacing.m),
            _PlanCard(
              key: const Key('import_preview'),
              plan: _preview!,
              title: _preview!.valid
                  ? context.tr('import.preview', {'source': _source ?? ''})
                  : context.tr('import.invalid'),
            ),
            if (_preview!.valid)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s),
                child: AppButton(
                  key: const Key('import_apply'),
                  label: _preview!.totalAdded == 0
                      ? context.tr('import.nothing')
                      : context.tr('import.apply', {'count': _preview!.totalAdded}),
                  expand: true,
                  loading: _busy,
                  onPressed: _preview!.totalAdded == 0 ? null : _apply,
                ),
              ),
          ],
          if (_result != null) ...[
            const SizedBox(height: AppSpacing.m),
            _PlanCard(
              key: const Key('import_result'),
              plan: _result!,
              title: context.tr('import.done', {'count': _result!.totalAdded}),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({super.key, required this.plan, required this.title});
  final ImportPlan plan;
  final String title;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (!plan.valid) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: t.titleMedium),
            Text(context.tr(plan.errorKey!), style: t.bodySmall),
          ],
        ),
      );
    }
    const shown = {
      'garments': 'import.t.garments',
      'outfits': 'import.t.outfits',
      'calendar_plans': 'import.t.plans',
      'wear_events': 'import.t.wears',
      'shopping_items': 'import.t.shopping',
      'wardrobes': 'import.t.locations',
    };
    final other = plan.added.entries
        .where((e) => !shown.containsKey(e.key))
        .fold<int>(0, (a, e) => a + e.value);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          for (final e in shown.entries)
            if ((plan.added[e.key] ?? 0) > 0)
              Text('${context.tr(e.value)}: ${plan.added[e.key]}'),
          if (other > 0) Text('${context.tr('import.t.other')}: $other'),
          if (plan.totalSkipped > 0)
            Text(context.tr('import.skipped', {'count': plan.totalSkipped}),
                style: t.bodySmall),
          if (plan.missingPhotos > 0 || plan.noPhotoGarments > 0)
            Text(
              context.tr('import.missing_photos',
                  {'count': plan.missingPhotos > plan.noPhotoGarments
                      ? plan.missingPhotos
                      : plan.noPhotoGarments}),
              style: t.bodySmall,
            ),
          Text(context.tr('import.reminders_note'), style: t.bodySmall),
        ],
      ),
    );
  }
}
