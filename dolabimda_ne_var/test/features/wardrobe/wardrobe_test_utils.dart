import 'dart:io';
import 'dart:typed_data';

import 'package:dolabimda_ne_var/app/app.dart';
import 'package:dolabimda_ne_var/core/routing/app_router.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/image_services.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/photo_pipeline.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Sentetik test görseli: beyaz arka plan üzerinde renkli bir dikdörtgen.
Uint8List syntheticJpeg({
  int width = 600,
  int height = 800,
  img.Color? garment,
  bool withGpsExif = false,
}) {
  final im = img.Image(width: width, height: height);
  img.fill(im, color: img.ColorRgb8(255, 255, 255));
  img.fillRect(
    im,
    x1: width ~/ 4,
    y1: height ~/ 5,
    x2: width * 3 ~/ 4,
    y2: height * 4 ~/ 5,
    color: garment ?? img.ColorRgb8(200, 30, 40),
  );
  if (withGpsExif) {
    im.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(41, 1);
    im.exif.imageIfd['Make'] = img.IfdValueAscii('TestCam');
  }
  return Uint8List.fromList(img.encodeJpg(im, quality: 95));
}

String writeTemp(Uint8List bytes, {String name = 'src.jpg'}) {
  final dir = Directory.systemTemp.createTempSync('dnv_src_');
  final f = File('${dir.path}/$name')..writeAsBytesSync(bytes);
  return f.path;
}

class FakeImageSource implements ImageSourceService {
  FakeImageSource({this.single, this.multiple = const []});
  String? single;
  List<String> multiple;
  int cropCalls = 0;
  @override
  Future<String?> pickSingle(PhotoSource source) async => single;
  @override
  Future<List<String>> pickMultiple({int limit = 30}) async => multiple;
  @override
  Future<String?> crop(String path, {String? title}) async {
    cropCalls++;
    return path;
  }
}

class FakeAnalysis implements ImageAnalysisService {
  FakeAnalysis([this.result = const []]);
  final List<CategorySuggestion> result;
  @override
  bool get available => true;
  @override
  Future<List<CategorySuggestion>> suggestCategories(String p) async => result;
}

/// Fotoğraf işlemeyi isolate yerine aynı iş parçacığında çalıştırır.
Future<ProcessedPhoto> syncProcessor(ProcessRequest r) async => processPhoto(r);

List<Override> wardrobeFakes({
  ImageSourceService? source,
  ImageAnalysisService? analysis,
}) => [
  photoProcessorProvider.overrideWithValue(syncProcessor),
  imageSourceServiceProvider.overrideWithValue(source ?? FakeImageSource()),
  imageAnalysisServiceProvider.overrideWithValue(
    analysis ?? NoopImageAnalysisService(),
  ),
  backgroundRemovalServiceProvider.overrideWithValue(
    UnavailableBackgroundRemoval(),
  ),
];

/// pumpApp'in ek override destekli eşdeğeri.
Future<TestEnv> pumpWardrobeApp(
  WidgetTester tester, {
  List<Override> extra = const [],
  ImageSourceService? source,
  ImageAnalysisService? analysis,
  Future<void> Function(TestEnv env)? seed,
  String? location,
  Size size = const Size(412, 915),
  double textScale = 1.0,
}) async {
  final env = await createTestEnv();
  if (seed != null) await tester.runAsync(() => seed(env));
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...env.overrides,
        ...wardrobeFakes(source: source, analysis: analysis),
        ...extra,
      ],
      child: const DolabimdaNeVarApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
  await passSplash(tester);
  await tester.pumpAndSettle();
  if (location != null) {
    final ctx = tester.element(find.byType(Navigator).first);
    ProviderScope.containerOf(ctx).read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(env.db.close);
  });
  return env;
}
