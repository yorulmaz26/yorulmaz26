import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../localization/l10n.dart';

/// Yerel bildirim sözleşmesi. İzin yalnızca kullanıcı hatırlatma açtığında
/// istenir; izin yoksa bildirim gönderilmez. Sunucu bildirimi (FCM) V2'dir.
abstract class LocalNotifications {
  Future<void> init();
  Future<bool> isPermitted();

  /// Sistem izin penceresini açar. Sonucu döndürür.
  Future<bool> requestPermission();

  /// Yerel saatte tek seferlik hatırlatma kurar. İzin yoksa false döner.
  Future<bool> scheduleOnce({
    required int id,
    required DateTime localTime,
    required String title,
    required String body,
    String? payload,
  });

  Future<void> cancel(int id);
}

/// Testler ve desteklenmeyen platformlar için: hiçbir şey göndermez.
class NoopLocalNotifications implements LocalNotifications {
  final scheduled = <int, DateTime>{};
  bool permitted = false;
  @override
  Future<void> init() async {}
  @override
  Future<bool> isPermitted() async => permitted;
  @override
  Future<bool> requestPermission() async => permitted;
  @override
  Future<bool> scheduleOnce({
    required int id,
    required DateTime localTime,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!permitted) return false;
    scheduled[id] = localTime;
    return true;
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

class PluginLocalNotifications implements LocalNotifications {
  /// [languageCode]: bildirim kanalının sistem ayarlarında görünen adını
  /// uygulama diline göre yerelleştirmek için (yoksa İngilizce).
  PluginLocalNotifications({this.languageCode});

  final String Function()? languageCode;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  AndroidNotificationDetails _channel() {
    final l = L10n(languageCode?.call() ?? 'en');
    return AndroidNotificationDetails(
      'plan_reminders', // kalıcı kanal kimliği (değişmez)
      l.t('notif.channel.reminders'),
      channelDescription: l.t('notif.channel.reminders_desc'),
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
  }

  @override
  Future<void> init() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Saat dilimi alınamadı: ${e.runtimeType}');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> isPermitted() async {
    await init();
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.areNotificationsEnabled() ??
          false;
    }
    final perms = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.checkPermissions();
    return perms?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
  }

  @override
  Future<bool> scheduleOnce({
    required int id,
    required DateTime localTime,
    required String title,
    required String body,
    String? payload,
  }) async {
    await init();
    if (!await isPermitted()) return false;
    final when = tz.TZDateTime(tz.local, localTime.year, localTime.month,
        localTime.day, localTime.hour, localTime.minute);
    if (when.isBefore(tz.TZDateTime.now(tz.local))) return false;
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: when,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: NotificationDetails(
        android: _channel(),
        iOS: const DarwinNotificationDetails(),
      ),
      // Tam zamanlı alarm izni gerektirmeyen, pil dostu mod.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  @override
  Future<void> cancel(int id) async {
    await init();
    await _plugin.cancel(id: id);
  }
}

final localNotificationsProvider = Provider<LocalNotifications>(
  (ref) => NoopLocalNotifications(),
);
