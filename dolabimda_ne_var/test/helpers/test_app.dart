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
    this.clock,
  });
  final DateTime Function()? clock;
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
        if (clock != null) clockProvider.overrideWithValue(clock!),
      ];

  ProviderContainer container() =>
      ProviderContainer(overrides: overrides);
}

Future<TestEnv> createTestEnv({
  Map<String, Object>? prefs,
  AuthService? auth,
  AppDatabase? db,
  DateTime Function()? clock,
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
    clock: clock,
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
  DateTime Function()? clock,
  Future<void> Function(TestEnv env)? seed,
}) async {
  final env = await createTestEnv(prefs: prefs, auth: auth, clock: clock);
  if (seed != null) await seed(env);
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  addTearDown(() async {
    // Ağacı sök ve drift akış zamanlayıcılarını boşalt, sonra DB'yi kapat.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => env.db.close());
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: env.overrides,
      child: const DolabimdaNeVarApp(),
    ),
  );
  await tester.pump();
  // Marka ekranından geçiş.
  await tester.pump(const Duration(seconds: 4));
  await passSplash(tester);
  await settle(tester);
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
  await settle(tester);
}

/// Sınırlı "settle": sonsuz animasyonlu göstergelerden etkilenmeden, kare
/// kalmayana veya üst sınıra kadar pompalar.
Future<void> settle(WidgetTester t, {int max = 60}) async {
  for (var i = 0; i < max; i++) {
    await t.pump(const Duration(milliseconds: 100));
    if (!t.binding.hasScheduledFrame) break;
  }
}

/// Ekrandaki görselleri gerçekten çözer (widget testlerinde görüntü çözme
/// gerçek zamanlı iş gerektirir); golden'ların kararlı olması için.
Future<void> decodeImages(WidgetTester t) async {
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final img = e.widget as Image;
      await precacheImage(img.image, e);
    }
  });
  await t.pump();
}

/// Marka (açılış) ekranı kendiliğinden kapanana kadar zamanı ilerletir;
/// aksi hâlde geç tetiklenen geçiş testin gittiği rotayı ezebilir.
Future<void> passSplash(WidgetTester t) async {
  for (var i = 0;
      i < 100 && find.byKey(const Key('splash_screen')).evaluate().isNotEmpty;
      i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}
