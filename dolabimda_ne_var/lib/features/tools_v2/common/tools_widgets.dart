import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../wardrobe/data/image_services.dart';
import '../../wardrobe/data/photo_pipeline.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../common/garment_match.dart';

/// Tek renk seçici (adlandırılmış renkler). Seçim yoksa "renk bilinmiyor".
class SingleColorPicker extends StatelessWidget {
  const SingleColorPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.keyPrefix = 'pick_color',
  });
  final String? selected; // namedColors anahtarı
  final ValueChanged<String?> onChanged;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final e in namedColors.entries)
          Semantics(
            button: true,
            selected: selected == e.key,
            label: context.tr('color.${e.key}'),
            excludeSemantics: true,
            child: InkWell(
              key: Key('${keyPrefix}_${e.key}'),
              customBorder: const CircleBorder(),
              onTap: () => onChanged(selected == e.key ? null : e.key),
              child: SizedBox.square(
                dimension: AppSizes.minTouchTarget,
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: hexColor(e.value),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected == e.key ? pal.primary : pal.outline,
                        width: selected == e.key ? 3 : 1,
                      ),
                    ),
                    child: selected == e.key
                        ? Icon(Icons.check_rounded,
                            size: 18,
                            color: isNeutral(e.value) &&
                                    hexToHsl(e.value).l > 0.6
                                ? Colors.black
                                : Colors.white)
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Ana ve alt kategorilerden seçim.
class CategoryDropdown extends ConsumerWidget {
  const CategoryDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.fieldKey,
  });
  final String? value;
  final ValueChanged<String?> onChanged;
  final String label;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final ordered = <CategoryInfo>[];
    for (final top in cats.where((c) => c.isTopLevel)) {
      ordered.add(top);
      ordered.addAll(cats.where((c) => c.parentId == top.id));
    }
    return DropdownButtonFormField<String>(
      key: fieldKey,
      initialValue: ordered.any((c) => c.id == value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final c in ordered)
          DropdownMenuItem(
            value: c.id,
            child: Padding(
              padding: EdgeInsets.only(left: c.isTopLevel ? 0 : AppSpacing.m),
              child: Text(categoryLabel(context, c),
                  overflow: TextOverflow.ellipsis),
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Kategori kimliği → ana kategori çözümleyicisi (özel kategoriler dahil).
final topLevelOfProvider = Provider<TopLevelOf>((ref) => topLevelResolver(
    ref.watch(categoriesProvider).value ?? const <CategoryInfo>[]));

/// Yatay küçük resim şeridi.
class GarmentStrip extends StatelessWidget {
  const GarmentStrip({
    super.key,
    required this.garments,
    required this.slotOf,
    this.onTap,
  });
  final List<GarmentModel> garments;
  final OutfitSlot Function(GarmentModel) slotOf;
  final void Function(GarmentModel)? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: garments.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
        itemBuilder: (_, i) {
          final g = garments[i];
          return SizedBox(
            width: 72,
            child: InkWell(
              onTap: onTap == null ? null : () => onTap!(g),
              child: GarmentImage(
                relativePath: g.photo?.thumbPath,
                slot: slotOf(g),
                semanticLabel: g.name,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Sistem Fotoğraf Seçici ile tek fotoğraf seçer ve uygulama dizinine
/// (EXIF/konum temizlenmiş, küçültülmüş) yazar. İptal → null.
Future<StagedPhoto?> pickAndStagePhoto(WidgetRef ref) async {
  final path =
      await ref.read(imageSourceServiceProvider).pickSingle(PhotoSource.gallery);
  if (path == null) return null;
  return ref.read(photoStoreProvider).stageFile(path);
}

/// Bilgi notu (dürüst sınırlamalar için).
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key, this.icon = Icons.info_outline_rounded});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: pal.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(text,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: pal.textSecondary)),
        ),
      ],
    );
  }
}
