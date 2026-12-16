import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../../core/app_providers.dart';
import '../../../core/util/ids_and_dates.dart';
import '../domain/color_rules.dart';
import 'wardrobe_repository.dart';

/// Fotoğraf işleme ayarları.
abstract final class PhotoSpec {
  static const int maxDimension = 2048;
  static const int thumbDimension = 480;
  static const int jpegQuality = 85;
  static const int thumbQuality = 80;
}

/// İşleme isteği (isolate'e gönderilir).
class ProcessRequest {
  const ProcessRequest(this.bytes, {this.mask});
  final Uint8List bytes;

  /// İsteğe bağlı ön plan güven maskesi (arka plan kaldırma). Uzunluk
  /// görüntünün genişlik × yüksekliği olmalıdır.
  final List<double>? mask;
}

class ProcessedPhoto {
  const ProcessedPhoto({
    required this.jpeg,
    required this.thumb,
    required this.width,
    required this.height,
    required this.hash,
    required this.dominantColors,
  });
  final Uint8List jpeg;
  final Uint8List thumb;
  final int width;
  final int height;
  final String hash; // sha256 (işlenmiş görüntü)
  final List<String> dominantColors;
}

class PhotoProcessingException implements Exception {
  const PhotoProcessingException(this.reason);
  final String reason; // decode_failed, mask_mismatch
  @override
  String toString() => 'PhotoProcessingException($reason)';
}

/// Saf işleme fonksiyonu: yönü sabitler, EXIF'i (konum dahil) temizler,
/// boyutu küçültür, JPEG'e çevirir, küçük resim üretir, özet ve baskın
/// renkleri hesaplar. `compute` ile isolate içinde çalıştırılır.
ProcessedPhoto processPhoto(ProcessRequest req) {
  var image = img.decodeImage(req.bytes);
  if (image == null) throw const PhotoProcessingException('decode_failed');
  image = img.bakeOrientation(image);
  if (req.mask != null) {
    if (req.mask!.length != image.width * image.height) {
      throw const PhotoProcessingException('mask_mismatch');
    }
    image = _applyMask(image, req.mask!);
  }
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > PhotoSpec.maxDimension) {
    image = image.width >= image.height
        ? img.copyResize(
            image,
            width: PhotoSpec.maxDimension,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: PhotoSpec.maxDimension,
            interpolation: img.Interpolation.average,
          );
  }
  // Konum dahil tüm meta veriyi kaldır.
  image.exif = img.ExifData();
  if (image.hasAlpha || image.numChannels == 4) {
    image = _flattenOnWhite(image);
  }
  final jpeg = Uint8List.fromList(
    img.encodeJpg(image, quality: PhotoSpec.jpegQuality),
  );
  final thumbImg = image.width >= image.height
      ? img.copyResize(image, width: PhotoSpec.thumbDimension)
      : img.copyResize(image, height: PhotoSpec.thumbDimension);
  thumbImg.exif = img.ExifData();
  final thumb = Uint8List.fromList(
    img.encodeJpg(thumbImg, quality: PhotoSpec.thumbQuality),
  );
  return ProcessedPhoto(
    jpeg: jpeg,
    thumb: thumb,
    width: image.width,
    height: image.height,
    hash: sha256.convert(jpeg).toString(),
    dominantColors: extractDominantColors(thumbImg),
  );
}

img.Image _applyMask(img.Image src, List<double> mask) {
  final out = img.Image(width: src.width, height: src.height, numChannels: 3);
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      final c = mask[y * src.width + x];
      final px = src.getPixel(x, y);
      if (c >= 0.5) {
        out.setPixelRgb(x, y, px.r, px.g, px.b);
      } else {
        out.setPixelRgb(x, y, 255, 255, 255);
      }
    }
  }
  return out;
}

img.Image _flattenOnWhite(img.Image src) {
  final out = img.Image(width: src.width, height: src.height, numChannels: 3);
  for (final px in src) {
    final a = px.aNormalized;
    out.setPixelRgb(
      px.x,
      px.y,
      (px.r * a + 255 * (1 - a)).round(),
      (px.g * a + 255 * (1 - a)).round(),
      (px.b * a + 255 * (1 - a)).round(),
    );
  }
  return out;
}

/// Gerçek piksellerden baskın renkler (en fazla [maxColors]). Saydam ve
/// neredeyse beyaz (arka plan olması muhtemel) pikseller yok sayılır.
/// Aynı adlandırılmış renge düşen kümeler birleştirilir. Hiç uygun piksel
/// yoksa boş liste döner (uydurma renk yok).
List<String> extractDominantColors(img.Image source, {int maxColors = 3}) {
  final small = source.width > 64 || source.height > 64
      ? (source.width >= source.height
            ? img.copyResize(source, width: 64)
            : img.copyResize(source, height: 64))
      : source;
  final buckets = <int, _Bucket>{};
  var counted = 0;
  for (final px in small) {
    if (px.aNormalized < 0.5) continue;
    final r = px.r.toInt(), g = px.g.toInt(), b = px.b.toInt();
    final mx = [r, g, b].reduce((a, c) => a > c ? a : c);
    final mn = [r, g, b].reduce((a, c) => a < c ? a : c);
    if (mn > 235 && mx - mn < 18) continue; // arka plan beyazı
    final key = ((r >> 5) << 6) | ((g >> 5) << 3) | (b >> 5);
    (buckets[key] ??= _Bucket()).add(r, g, b);
    counted++;
  }
  if (counted == 0) return const [];
  final byName = <String, _Bucket>{};
  for (final bk in buckets.values) {
    final name = nearestNamedColor(bk.hex);
    (byName[name] ??= _Bucket()).merge(bk);
  }
  final sorted = byName.values.toList()..sort((a, b) => b.n.compareTo(a.n));
  return sorted
      .where((bk) => bk.n / counted >= 0.08)
      .take(maxColors)
      .map((bk) => bk.hex)
      .toList();
}

class _Bucket {
  int n = 0, r = 0, g = 0, b = 0;
  void add(int rr, int gg, int bb) {
    n++;
    r += rr;
    g += gg;
    b += bb;
  }

  void merge(_Bucket o) {
    n += o.n;
    r += o.r;
    g += o.g;
    b += o.b;
  }

  String get hex => rgbToHex(r ~/ n, g ~/ n, b ~/ n);
}

/// Diske yazılmış, henüz kayda bağlanmamış (veya bağlanmış) fotoğraf.
class StagedPhoto {
  const StagedPhoto({
    required this.photo,
    required this.suggestedColors,
    this.sourceBytesPath,
  });
  final NewPhoto photo;
  final List<String> suggestedColors;

  /// Arka plan kaldırma için işlenmemiş kaynak (uygulama dizininde).
  final String? sourceBytesPath;

  List<String> get relativePaths => [photo.filePath, photo.thumbPath];
}

typedef PhotoProcessor = Future<ProcessedPhoto> Function(ProcessRequest req);

/// Fotoğrafları uygulamanın özel dizininde saklar. Veritabanında yalnızca
/// göreli yol tutulur.
class PhotoStore {
  PhotoStore({
    required this.filesDir,
    required this.ownerId,
    PhotoProcessor? processor,
  }) : _process = processor ?? ((r) => compute(processPhoto, r));

  final String filesDir;
  final String ownerId;
  final PhotoProcessor _process;

  String get _ownerDir =>
      p.join('photos', ownerId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_'));

  String absolute(String relative) =>
      p.isAbsolute(relative) ? relative : p.join(filesDir, relative);

  /// Bayt dizisini işler ve diske yazar.
  Future<StagedPhoto> stageBytes(
    Uint8List bytes, {
    List<double>? mask,
    String? sourceBytesPath,
  }) async {
    final res = await _process(ProcessRequest(bytes, mask: mask));
    final id = newId();
    final rel = p.join(_ownerDir, '$id.jpg');
    final relThumb = p.join(_ownerDir, '${id}_t.jpg');
    final dir = Directory(p.join(filesDir, _ownerDir));
    await dir.create(recursive: true);
    await File(absolute(rel)).writeAsBytes(res.jpeg, flush: true);
    await File(absolute(relThumb)).writeAsBytes(res.thumb, flush: true);
    return StagedPhoto(
      photo: NewPhoto(
        filePath: rel,
        thumbPath: relThumb,
        width: res.width,
        height: res.height,
        bytes: res.jpeg.length,
        backgroundRemoved: mask != null,
        contentHash: res.hash,
      ),
      suggestedColors: res.dominantColors,
      sourceBytesPath: sourceBytesPath,
    );
  }

  Future<StagedPhoto> stageFile(String path) async {
    final bytes = await File(path).readAsBytes();
    return stageBytes(bytes, sourceBytesPath: path);
  }

  /// Dosyaları siler (yoksa sessizce geçer).
  Future<void> deleteRelative(Iterable<String> relativePaths) async {
    for (final r in relativePaths) {
      try {
        final f = File(absolute(r));
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }
}

final photoProcessorProvider = Provider<PhotoProcessor?>((ref) => null);

final photoStoreProvider = Provider<PhotoStore>(
  (ref) => PhotoStore(
    filesDir: ref.watch(appFilesDirProvider),
    ownerId: ref.watch(ownerIdProvider),
    processor: ref.watch(photoProcessorProvider),
  ),
);
