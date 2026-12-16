import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';

/// Plan hatırlatması kanalı (takvim modülü bu tercihi okur).
const planReminderChannel = 'plan_reminder';

class ReminderPref {
  const ReminderPref({required this.enabled, required this.minuteOfDay});
  final bool enabled;
  final int minuteOfDay;
  static const defaults = ReminderPref(enabled: false, minuteOfDay: 8 * 60);
}

class NotificationPrefsRepository {
  NotificationPrefsRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  SimpleSelectStatement<$NotificationPreferencesTable, NotificationPreference>
      _q(String channel) => db.select(db.notificationPreferences)
        ..where((n) =>
            n.ownerId.equals(ownerId) &
            n.channel.equals(channel) &
            n.deletedAt.isNull())
        ..limit(1);

  Stream<ReminderPref> watch([String channel = planReminderChannel]) =>
      _q(channel).watchSingleOrNull().map((r) => r == null
          ? ReminderPref.defaults
          : ReminderPref(enabled: r.enabled, minuteOfDay: r.minuteOfDay));

  Future<void> save(ReminderPref p, [String channel = planReminderChannel]) async {
    final utc = now().toUtc();
    final cur = await _q(channel).getSingleOrNull();
    if (cur == null) {
      await db.into(db.notificationPreferences).insert(
          NotificationPreferencesCompanion.insert(
            id: newId(),
            ownerId: ownerId,
            createdAt: utc,
            updatedAt: utc,
            channel: channel,
            enabled: Value(p.enabled),
            minuteOfDay: Value(p.minuteOfDay),
          ));
    } else {
      await (db.update(db.notificationPreferences)
            ..where((n) => n.id.equals(cur.id)))
          .write(NotificationPreferencesCompanion(
        enabled: Value(p.enabled),
        minuteOfDay: Value(p.minuteOfDay),
        updatedAt: Value(utc),
        revision: Value(cur.revision + 1),
      ));
    }
  }
}

final notificationPrefsRepositoryProvider =
    Provider<NotificationPrefsRepository>((ref) => NotificationPrefsRepository(
        ref.watch(databaseProvider),
        ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final reminderPrefProvider = StreamProvider<ReminderPref>(
    (ref) => ref.watch(notificationPrefsRepositoryProvider).watch());
