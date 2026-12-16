import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_subject_segmentation/google_mlkit_subject_segmentation.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

bool get _mobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

// ───────────────────────── Görsel kaynağı ─────────────────────────

enum PhotoSource { camera, gallery }

/// Fotoğraf seçimi ve kırpma. Android'de galeri, sistem Fotoğraf Seçici'yi
/// kullanır; genel galeri/depolama izni istenmez.
abstract class ImageSourceService {
  Future<String?> pickSingle(PhotoSource source);
  Future<List<String>> pickMultiple({int limit = 30});

  /// Kırpma/döndürme ekranı. İptal edilirse null.
  Future<String?> crop(String path, {String? title});
}

class PluginImageSourceService implements ImageSourceService {
  final _picker = ImagePicker();

  @override
  Future<String?> pickSingle(PhotoSource source) async {
    final f = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      requestFullMetadata: false,
    );
    return f?.path;
  }

  @override
  Future<List<String>> pickMultiple({int limit = 30}) async {
    final files = await _picker.pickMultiImage(
      limit: limit,
      requestFullMetadata: false,
    );
    return files.map((f) => f.path).toList();
  }

  @override
  Future<String?> crop(String path, {String? title}) async {
    final r = await ImageCropper().cropImage(
      sourcePath: path,
      compressQuality: 95,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          lockAspectRatio: false,
          initAspectRatio: CropAspectRatioPreset.original,
        ),
        IOSUiSettings(title: title),
      ],
    );
    return r?.path;
  }
}

final imageSourceServiceProvider = Provider<ImageSourceService>(
  (ref) => PluginImageSourceService(),
);

// ───────────────────────── Kategori önerisi ─────────────────────────

class CategorySuggestion {
  const CategorySuggestion(this.categoryId, this.confidence, this.label);
  final String categoryId; // yerleşik kategori kimliği
  final double confidence;
  final String label; // modelin ham etiketi (yalnızca hata ayıklama)

  /// Bu eşik altında kategori önceden seçilmez; kullanıcı seçer.
  static const preselectThreshold = 0.75;
  bool get strong => confidence >= preselectThreshold;
}

/// Cihaz içi görüntü analizi. Görüntü cihazdan çıkmaz. Desteklenmeyen
/// platformda veya hata durumunda boş liste döner (uydurma öneri yok).
abstract class ImageAnalysisService {
  bool get available;
  Future<List<CategorySuggestion>> suggestCategories(String absolutePath);
}

class NoopImageAnalysisService implements ImageAnalysisService {
  @override
  bool get available => false;
  @override
  Future<List<CategorySuggestion>> suggestCategories(String p) async =>
      const [];
}

/// ML Kit temel etiket modeli → yerleşik kategori eşlemesi. Model her
/// kıyafet türünü tanımaz; eşleşme yoksa öneri yapılmaz.
const mlKitLabelMap = <String, String>{
  'jeans': 'cat.bottoms.jeans',
  'denim': 'cat.bottoms.jeans',
  'shorts': 'cat.bottoms.shorts',
  'trousers': 'cat.bottoms.trousers',
  'pants': 'cat.bottoms.trousers',
  'shoe': 'cat.shoes',
  'sneakers': 'cat.shoes.sneakers',
  'boot': 'cat.shoes.boots',
  'high heels': 'cat.shoes.heels',
  'sandal': 'cat.shoes.sandals',
  'dress': 'cat.dresses',
  'miniskirt': 'cat.skirts',
  'skirt': 'cat.skirts',
  'shirt': 'cat.tops.shirt',
  't-shirt': 'cat.tops.tshirt',
  'jersey': 'cat.tops.tshirt',
  'sweater': 'cat.tops.sweater',
  'coat': 'cat.outerwear.coat',
  'jacket': 'cat.outerwear.jacket',
  'blazer': 'cat.outerwear.blazer',
  'suit': 'cat.suits',
  'handbag': 'cat.bags',
  'bag': 'cat.bags',
  'backpack': 'cat.bags',
  'scarf': 'cat.scarves',
  'tie': 'cat.ties',
  'watch': 'cat.watches',
  'belt': 'cat.belts',
  'necklace': 'cat.jewelry',
  'jewellery': 'cat.jewelry',
  'jewelry': 'cat.jewelry',
  'earrings': 'cat.jewelry',
  'hat': 'cat.accessories',
  'sunglasses': 'cat.accessories',
};

/// Ham etiketleri kategori önerilerine çevirir (saf; test edilir).
List<CategorySuggestion> mapLabelsToCategories(
  Iterable<(String label, double confidence)> labels,
) {
  final best = <String, CategorySuggestion>{};
  for (final (label, conf) in labels) {
    final id = mlKitLabelMap[label.toLowerCase()];
    if (id == null) continue;
    final cur = best[id];
    if (cur == null || cur.confidence < conf) {
      best[id] = CategorySuggestion(id, conf, label);
    }
  }
  final out = best.values.toList()
    ..sort((a, b) => b.confidence.compareTo(a.confidence));
  return out.take(3).toList();
}

class MlKitImageAnalysisService implements ImageAnalysisService {
  @override
  bool get available => true;

  @override
  Future<List<CategorySuggestion>> suggestCategories(String path) async {
    final labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.5),
    );
    try {
      final labels = await labeler.processImage(InputImage.fromFilePath(path));
      return mapLabelsToCategories(labels.map((l) => (l.label, l.confidence)));
    } catch (e) {
      debugPrint('Etiketleme başarısız: ${e.runtimeType}');
      return const [];
    } finally {
      await labeler.close();
    }
  }
}

final imageAnalysisServiceProvider = Provider<ImageAnalysisService>(
  (ref) => _mobile ? MlKitImageAnalysisService() : NoopImageAnalysisService(),
);

// ───────────────────────── Arka plan kaldırma ─────────────────────────

class BackgroundRemovalUnavailable implements Exception {
  const BackgroundRemovalUnavailable(this.reason);
  final String reason;
}

/// Ön plan güven maskesi üretir (cihaz içi). Maske, görüntünün piksel
/// sayısı uzunluğunda 0..1 değerlerdir.
abstract class BackgroundRemovalService {
  bool get available;
  Future<List<double>> foregroundMask(String absolutePath);
}

class UnavailableBackgroundRemoval implements BackgroundRemovalService {
  @override
  bool get available => false;
  @override
  Future<List<double>> foregroundMask(String p) async =>
      throw const BackgroundRemovalUnavailable('unsupported_platform');
}

class MlKitBackgroundRemoval implements BackgroundRemovalService {
  @override
  bool get available => Platform.isAndroid; // ML Kit segmentasyon yalnız Android

  @override
  Future<List<double>> foregroundMask(String path) async {
    if (!available) {
      throw const BackgroundRemovalUnavailable('unsupported_platform');
    }
    final seg = SubjectSegmenter(
      options: SubjectSegmenterOptions(
        enableForegroundBitmap: false,
        enableForegroundConfidenceMask: true,
        enableMultipleSubjects: SubjectResultOptions(
          enableConfidenceMask: false,
          enableSubjectBitmap: false,
        ),
      ),
    );
    try {
      final r = await seg.processImage(InputImage.fromFilePath(path));
      final mask = r.foregroundConfidenceMask;
      if (mask == null || mask.isEmpty) {
        throw const BackgroundRemovalUnavailable('no_subject');
      }
      return mask;
    } on BackgroundRemovalUnavailable {
      rethrow;
    } catch (e) {
      throw BackgroundRemovalUnavailable('failed:${e.runtimeType}');
    } finally {
      await seg.close();
    }
  }
}

final backgroundRemovalServiceProvider = Provider<BackgroundRemovalService>(
  (ref) => _mobile ? MlKitBackgroundRemoval() : UnavailableBackgroundRemoval(),
);
