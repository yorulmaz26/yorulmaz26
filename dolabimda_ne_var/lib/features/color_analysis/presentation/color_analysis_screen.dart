import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../profile/data/user_prefs_repository.dart';
import '../../wardrobe/data/image_services.dart';
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/presentation/v2/care_advanced_screen.dart' show InfoNote;
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../domain/color_sampler.dart';

/// /profile/color-analysis — kişisel renk paleti. Fotoğraf İSTEĞE BAĞLIDIR,
/// yalnızca cihazda işlenir ve kaydedilmez. Örneklenen renk ışık, kamera ve
/// beyaz dengesine bağlıdır; palet tamamen kullanıcı tarafından düzenlenir.
/// Kişinin fiziksel veya etnik özellikleri hakkında çıkarım yapılmaz.
class ColorAnalysisScreen extends ConsumerStatefulWidget {
  const ColorAnalysisScreen({super.key});
  @override
  ConsumerState<ColorAnalysisScreen> createState() => _ColorAnalysisState();
}

class _ColorAnalysisState extends ConsumerState<ColorAnalysisScreen> {
  String? _photoPath;
  img.Image? _decoded;
  Offset? _point; // 0..1
  ColorSample? _sample;
  bool _busy = false;

  Future<void> _pick() async {
    setState(() => _busy = true);
    try {
      final path =
          await ref.read(imageSourceServiceProvider).pickSingle(PhotoSource.gallery);
      if (path == null) return;
      final bytes = await File(path).readAsBytes();
      final decoded = await compute(decodeForSampling, bytes);
      if (!mounted) return;
      if (decoded == null) {
        showAppSnack(context, context.tr('coloran.decode_failed'));
        return;
      }
      setState(() {
        _photoPath = path;
        _decoded = decoded;
        _point = null;
        _sample = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _tap(Offset local, Size size) {
    if (_decoded == null) return;
    final p = Offset(local.dx / size.width, local.dy / size.height);
    setState(() {
      _point = p;
      _sample = sampleRegion(_decoded!, p.dx, p.dy);
    });
  }

  Future<void> _setPalette(List<String> colors) async {
    final repo = ref.read(userPrefsRepositoryProvider);
    final cur = await repo.get();
    await repo.save(cur.copyWith(favoriteColors: colors));
  }

  Future<void> _addColor(String key, List<String> palette) async {
    if (palette.contains(key)) {
      showAppSnack(context, context.tr('coloran.already'));
      return;
    }
    await _setPalette([...palette, key]);
    if (mounted) showAppSnack(context, context.tr('coloran.added'));
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(stylePrefsProvider).value;
    final palette = prefs?.favoriteColors ?? const <String>[];
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.profile_color_analysis'),
      body: ListView(
        key: const Key('coloran_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.s),
          Text(context.tr('coloran.intro'), style: t.bodyMedium),
          const SizedBox(height: AppSpacing.s),
          InfoNote(context.tr('coloran.no_inference')),
          SectionHeader(context.tr('coloran.palette')),
          if (palette.isEmpty)
            Text(context.tr('coloran.palette_empty'), style: t.bodySmall)
          else
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final k in palette)
                  InputChip(
                    key: Key('palette_$k'),
                    avatar: CircleAvatar(
                        backgroundColor: hexColor(namedColors[k] ?? '#000000')),
                    label: Text(context.tr('color.$k')),
                    onDeleted: () =>
                        _setPalette([...palette]..remove(k)),
                    deleteButtonTooltipMessage: context.tr('common.delete'),
                  ),
              ],
            ),
          SectionHeader(context.tr('coloran.add_manual')),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final e in namedColors.entries)
                Semantics(
                  label: context.tr('color.${e.key}'),
                  button: true,
                  selected: palette.contains(e.key),
                  excludeSemantics: true,
                  child: InkResponse(
                    key: Key('swatch_${e.key}'),
                    onTap: () => palette.contains(e.key)
                        ? _setPalette([...palette]..remove(e.key))
                        : _addColor(e.key, palette),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: hexColor(e.value),
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: palette.contains(e.key) ? 3 : 1,
                          color: palette.contains(e.key)
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SectionHeader(context.tr('coloran.photo')),
          Text(context.tr('coloran.photo_help'), style: t.bodySmall),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            key: const Key('coloran_pick'),
            label: context.tr(_photoPath == null ? 'coloran.pick' : 'coloran.pick_other'),
            icon: Icons.photo_library_outlined,
            kind: AppButtonKind.secondary,
            loading: _busy,
            onPressed: _pick,
          ),
          if (_photoPath != null) ...[
            const SizedBox(height: AppSpacing.s),
            LayoutBuilder(builder: (ctx, c) {
              final ratio = _decoded == null ? 1.0 : _decoded!.width / _decoded!.height;
              final w = c.maxWidth;
              final h = (w / ratio).clamp(120.0, 480.0);
              final size = Size(h * ratio > w ? w : h * ratio, h);
              return Center(
                child: GestureDetector(
                  key: const Key('coloran_image'),
                  onTapDown: (d) => _tap(d.localPosition, size),
                  child: SizedBox(
                    width: size.width,
                    height: size.height,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.file(File(_photoPath!),
                              fit: BoxFit.fill,
                              // Yalnız gösterim; renk örneklemesi ayrı çözülen
                              // görüntüden yapılır. Tam çözünürlük belleğe alınmaz.
                              cacheWidth: 1080),
                        ),
                        if (_point != null)
                          Positioned(
                            left: _point!.dx * size.width - 14,
                            top: _point!.dy * size.height - 14,
                            child: IgnorePointer(
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 3),
                                  boxShadow: const [
                                    BoxShadow(blurRadius: 3, color: Colors.black54),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.s),
            if (_sample == null)
              Text(context.tr('coloran.tap_hint'), style: t.bodySmall)
            else
              _SampleCard(
                sample: _sample!,
                onAdd: () => _addColor(_sample!.nearest, palette),
              ),
          ],
          const SizedBox(height: AppSpacing.m),
          InfoNote(context.tr('coloran.uncertainty')),
        ],
      ),
    );
  }
}

class _SampleCard extends StatelessWidget {
  const _SampleCard({required this.sample, required this.onAdd});
  final ColorSample sample;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      key: const Key('coloran_sample'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
                color: hexColor(sample.hex), borderRadius: AppRadius.smAll),
          ),
          const SizedBox(width: AppSpacing.s),
          Container(
            width: 24,
            height: 48,
            decoration: BoxDecoration(
                color: hexColor(namedColors[sample.nearest]!),
                borderRadius: AppRadius.smAll),
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('coloran.nearest',
                    {'name': context.tr('color.${sample.nearest}')}),
                    style: t.titleSmall),
                Text(sample.hex, style: t.bodySmall),
                if (sample.uncertain)
                  Text(context.tr('coloran.uncertain'),
                      key: const Key('coloran_uncertain'),
                      style: t.bodySmall
                          ?.copyWith(color: Theme.of(context).colorScheme.error)),
              ],
            ),
          ),
          TextButton(
            key: const Key('coloran_add_sample'),
            onPressed: onAdd,
            child: Text(context.tr('common.add')),
          ),
        ],
      ),
    );
  }
}
