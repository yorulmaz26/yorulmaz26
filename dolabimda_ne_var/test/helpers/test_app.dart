import 'dart:io';

import 'package:dolabimda_ne_var/app/app.dart';
import 'package:dolabimda_ne_var/core/app_providers.dart';
import 'package:dolabimda_ne_var/core/auth/auth_service.dart';
import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/core/persistence/device_prefs.dart';
import 'package:dolabimda_ne_var/core/routing/app_router.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth.dart';

/// Bellek içi veritabanı (her test için temiz).
AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Onboarding tamamlanmış varsayılan cihaz tercihleri.
Map<String, Object> onboardedPrefs({
  String lang = 'tr',
  String look = 'neutral',
  String density = 'detailed',
  String theme = 'light',
}) =>
    {
      'lang': lang,
      'lang_chosen': true,
      'onboarding_done': true,
      'auth_choice_done': true,
      'style_prefs_done': true,
      'guest_id': 'guest-test',
      'look_profile': look,
      'look_density': density,
      'theme_mode': theme,
    };

class TestEnv {
  TestEnv({
    required this.db,
    required this.auth,
    required this.notifications,
    required this.prefs,
    required this.filesDir,
  });
  final AppDatabase db;
  final AuthService auth;
  final NoopLocalNotifications notifications;
  final SharedPreferences prefs;
  final String filesDir;

  List<Override> get overrides => [
        devicePrefsProvider.overrideWithValue(DevicePrefs(prefs)),
        databaseProvider.overrideWithValue(db),
        appFilesDirProvider.overrideWithValue(filesDir),
        authServiceProvider.overrideWithValue(auth),
        localNotificationsProvider.overrideWithValue(notifications),
      ];

  ProviderContainer container() =>
      ProviderContainer(overrides: overrides);
}

Future<TestEnv> createTestEnv({
  Map<String, Object>? prefs,
  AuthService? auth,
  AppDatabase? db,
}) async {
  SharedPreferences.setMockInitialValues(prefs ?? onboardedPrefs());
  final p = await SharedPreferences.getInstance();
  final dir = Directory.systemTemp.createTempSync('dnv_test_');
  return TestEnv(
    db: db ?? memoryDb(),
    auth: auth ?? FakeAuthService(),
    notifications: NoopLocalNotifications(),
    prefs: p,
    filesDir: dir.path,
  );
}

/// Uygulamanın tamamını (router + tema + yerelleştirme) başlatır.
Future<TestEnv> pumpApp(
  WidgetTester tester, {
  Map<String, Object>? prefs,
  AuthService? auth,
  String? initialLocation,
  Size size = const Size(412, 915),
  double textScale = 1.0,
}) async {
  final env = await createTestEnv(prefs: prefs, auth: auth);
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  addTearDown(env.db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: env.overrides,
      child: const DolabimdaNeVarApp(),
    ),
  );
  await tester.pump();
  // Marka ekranından geçiş.
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  if (initialLocation != null) {
    await goTo(tester, initialLocation);
  }
  return env;
}

/// Uygulama içi GoRouter ile bir rotaya gider.
Future<void> goTo(WidgetTester tester, String location) async {
  final ctx = tester.element(find.byType(Navigator).first);
  final router = ProviderScope.containerOf(ctx).read(routerProvider);
  router.go(location);
  await tester.pumpAndSettle();
}
