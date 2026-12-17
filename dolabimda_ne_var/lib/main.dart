import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/app_providers.dart';
import 'core/auth/firebase_auth_service.dart';
import 'core/cloud/cloud_backend.dart';
import 'core/localization/languages.dart';
import 'core/notifications/local_notifications.dart';
import 'core/persistence/database_open.dart';
import 'core/persistence/device_prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Üretimde hassas içerik loglanmaz.
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  final prefs = await SharedPreferences.getInstance();
  final filesDir = (await getApplicationDocumentsDirectory()).path;
  final db = openAppDatabase();
  final auth = await createAuthService();
  final devicePrefs = DevicePrefs(prefs);
  final notifications = PluginLocalNotifications(
    languageCode: () => resolveLanguage(devicePrefs.languageCode,
        fallbackSystem: PlatformDispatcher.instance.locale.languageCode),
  );
  unawaited(notifications.init());

  runApp(
    ProviderScope(
      overrides: [
        devicePrefsProvider.overrideWithValue(devicePrefs),
        databaseProvider.overrideWithValue(db),
        appFilesDirProvider.overrideWithValue(filesDir),
        authServiceProvider.overrideWithValue(auth),
        localNotificationsProvider.overrideWithValue(notifications),
        cloudBackendProvider.overrideWithValue(FirebaseCloudBackend.createIfInitialized()),
      ],
      child: const DolabimdaNeVarApp(),
    ),
  );
}
