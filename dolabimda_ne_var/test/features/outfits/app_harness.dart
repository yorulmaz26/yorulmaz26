import 'package:dolabimda_ne_var/app/app.dart';
import 'package:dolabimda_ne_var/core/routing/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
export '../../helpers/test_app.dart' show settle;

/// Uygulamayı başlatır ve [location]'a gider. Test sonunda ağacı söküp drift
/// akış kapanış zamanlayıcılarını boşaltır.
Future<TestEnv> startApp(
  WidgetTester t, {
  String? location,
  Size size = const Size(412, 915),
  double textScale = 1.0,
}) async {
  final env = await createTestEnv();
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    t.view.reset();
    t.platformDispatcher.clearAllTestValues();
  });
  await t.pumpWidget(ProviderScope(
    overrides: env.overrides,
    child: const DolabimdaNeVarApp(),
  ));
  await t.pump(const Duration(seconds: 4));
  await passSplash(t);
  await settle(t);
  if (location != null) await navigate(t, location);
  return env;
}

Future<void> navigate(WidgetTester t, String location) async {
  final ctx = t.element(find.byType(Navigator).first);
  ProviderScope.containerOf(ctx).read(routerProvider).go(location);
  await settle(t);
}

/// Test sonu: ağacı kaldır ve bekleyen zamanlayıcıları boşalt.
Future<void> stopApp(WidgetTester t, TestEnv env) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
  await env.db.close();
}
