import 'package:dolabimda_ne_var/core/auth/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// pumpApp + güvenli kapanış: önce ağaç sökülür, sonra veritabanı gerçek
/// zamanlı olarak kapatılır (drift akışları sahte zamanda asılı kalmasın).
Future<TestEnv> pumpFeatureApp(
  WidgetTester t, {
  Map<String, Object>? prefs,
  AuthService? auth,
  String? location,
  Size size = const Size(412, 915),
  double textScale = 1.0,
}) async {
  final env = await pumpApp(t,
      prefs: prefs,
      auth: auth,
      initialLocation: location,
      size: size,
      textScale: textScale);
  addTearDown(() async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
    await t.runAsync(env.db.close);
  });
  return env;
}

ProviderContainer containerOf(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(Navigator).first));

/// Görünür hale getirip dokunur ve yerleşmesini bekler.
Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await revealKey(t, key);
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// Veritabanı işlemlerinin (gerçek zamanlı) tamamlanmasını bekler.
Future<void> settleDb(WidgetTester t, [int ms = 300]) async {
  await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  await t.pumpAndSettle();
}

/// Tembel listede henüz kurulmamış öğeyi kaydırarak bulur.
Future<void> revealKey(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  if (f.evaluate().isNotEmpty) return;
  final scrollables = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
  if (scrollables.evaluate().isEmpty) return;
  await t.scrollUntilVisible(f, 200, scrollable: scrollables.last);
  await t.pumpAndSettle();
}

/// Veritabanına dokunan eylemler için: dokun, gerçek zamanla işle, sonra
/// kareleri ilerlet (yükleme göstergesi pumpAndSettle'ı kilitlemesin).
Future<void> tapAndWait(WidgetTester t, String key,
    {int rounds = 20, bool settle = false}) async {
  final f = find.byKey(Key(key));
  await revealKey(t, key);
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 50));
  }
  // Yükleme göstergesi açık kalabileceğinden (ör. diyalog beklerken)
  // varsayılan olarak yalnızca sabit kare ilerletilir.
  if (settle) await t.pumpAndSettle();
  await t.pump(const Duration(milliseconds: 400));
}
