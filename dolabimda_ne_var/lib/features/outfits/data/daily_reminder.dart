import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../profile/data/notification_prefs_repository.dart';

/// Günlük stil asistanı sabah bildirimi kanalı.
const dailyStyleChannel = 'daily_style';

/// Sabit bildirim kimliği (plan hatırlatmalarıyla çakışmaz: plan kimlikleri
/// FNV-1a; bu değer elle ayrılmıştır).
const dailyStyleNotificationId = 0x0D41157E;

enum DailyReminderResult { scheduled, disabled, permissionDenied }

/// Sabah bildirimi. Platform yalnızca tek seferlik zamanlama sunduğundan bir
/// SONRAKİ sabah kurulur ve uygulama/ekran her açıldığında yeniden kurulur.
/// Cihaz kısıtları (pil tasarrufu, yeniden başlatma) nedeniyle kesin dakika
/// garantisi verilmez; izin yoksa uygulama içi öneri gösterilir.
class DailyReminderService {
  DailyReminderService(this.prefs, this.notifications, this.now);
  final NotificationPrefsRepository prefs;
  final LocalNotifications notifications;
  final DateTime Function() now;

  /// Bir sonraki tetikleme zamanı (yerel).
  static DateTime nextFire(DateTime nowLocal, int minuteOfDay) {
    var t = DateTime(nowLocal.year, nowLocal.month, nowLocal.day,
        minuteOfDay ~/ 60, minuteOfDay % 60);
    if (!t.isAfter(nowLocal)) {
      t = DateTime(nowLocal.year, nowLocal.month, nowLocal.day + 1,
          minuteOfDay ~/ 60, minuteOfDay % 60);
    }
    return t;
  }

  Future<DailyReminderResult> enable(int minuteOfDay,
      {required String title, required String body}) async {
    var ok = await notifications.isPermitted();
    if (!ok) ok = await notifications.requestPermission();
    await prefs.save(ReminderPref(enabled: ok, minuteOfDay: minuteOfDay),
        dailyStyleChannel);
    if (!ok) return DailyReminderResult.permissionDenied;
    return _schedule(minuteOfDay, title, body);
  }

  Future<void> disable(int minuteOfDay) async {
    await notifications.cancel(dailyStyleNotificationId);
    await prefs.save(
        ReminderPref(enabled: false, minuteOfDay: minuteOfDay), dailyStyleChannel);
  }

  /// Açıksa bir sonraki sabahı yeniden kurar (izin sessizce istenmez).
  Future<DailyReminderResult> refresh(ReminderPref p,
      {required String title, required String body}) async {
    if (!p.enabled) return DailyReminderResult.disabled;
    if (!await notifications.isPermitted()) {
      return DailyReminderResult.permissionDenied;
    }
    return _schedule(p.minuteOfDay, title, body);
  }

  Future<DailyReminderResult> _schedule(int minute, String title, String body) async {
    final ok = await notifications.scheduleOnce(
      id: dailyStyleNotificationId,
      localTime: nextFire(now(), minute),
      title: title,
      body: body,
      payload: '/daily-style',
    );
    return ok ? DailyReminderResult.scheduled : DailyReminderResult.permissionDenied;
  }
}

final dailyReminderServiceProvider = Provider<DailyReminderService>((ref) =>
    DailyReminderService(ref.watch(notificationPrefsRepositoryProvider),
        ref.watch(localNotificationsProvider), ref.watch(clockProvider)));

final dailyReminderPrefProvider = StreamProvider<ReminderPref>((ref) =>
    ref.watch(notificationPrefsRepositoryProvider).watch(dailyStyleChannel));
