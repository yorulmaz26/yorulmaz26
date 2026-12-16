import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/components.dart';
import '../../domain/wardrobe_models.dart';

/// Yuva/kategoriye göre yer tutucu ikon.
IconData slotIcon(OutfitSlot slot) => switch (slot) {
  OutfitSlot.top => Icons.checkroom_rounded,
  OutfitSlot.bottom => Icons.straighten_rounded,
  OutfitSlot.onePiece => Icons.woman_rounded,
  OutfitSlot.outer => Icons.dry_cleaning_outlined,
  OutfitSlot.shoes => Icons.ice_skating_outlined,
  OutfitSlot.accessory => Icons.watch_outlined,
};

/// Göreli fotoğraf yolunu uygulama dizinine göre çözer.
String resolvePhotoPath(String filesDir, String relative) =>
    p.isAbsolute(relative) ? relative : p.join(filesDir, relative);

/// Kıyafet/kombin görseli. Yükleniyor, yer tutucu ve dolu durumlar AYNI
/// geometriye (varsayılan 3:4) sahiptir; böylece ızgarada kayma olmaz.
class GarmentImage extends ConsumerWidget {
  const GarmentImage({
    super.key,
    this.relativePath,
    this.slot = OutfitSlot.top,
    this.aspectRatio = AppSizes.garmentAspect,
    this.radius = AppRadius.sm,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.cacheWidth = 400,
  });

  /// Göreli küçük resim veya fotoğraf yolu. null → yer tutucu.
  final String? relativePath;
  final OutfitSlot slot;
  final double aspectRatio;
  final double radius;
  final String? semanticLabel;
  final BoxFit fit;
  final int cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pal = AppTokens.of(context).palette;
    final placeholder = ColoredBox(
      color: pal.surfaceVariant,
      child: Center(
        child: Icon(
          slotIcon(slot),
          size: AppSizes.iconL,
          color: pal.textSecondary,
        ),
      ),
    );
    Widget child = placeholder;
    if (relativePath != null && relativePath!.isNotEmpty) {
      final dir = ref.watch(appFilesDirProvider);
      final file = File(resolvePhotoPath(dir, relativePath!));
      child = Image.file(
        file,
        fit: fit,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => placeholder,
        frameBuilder: (ctx, img, frame, sync) =>
            (frame == null && !sync) ? placeholder : img,
      );
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: child,
        ),
      ),
    );
  }
}
