import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';

/// Uygulama içi bildirim merkezi (yalnızca yerel kayıtlar).
class InboxRepository {
  InboxRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  Stream<List<InboxNotification>> watchAll() => (db.select(db.inboxNotifications)
        ..where((n) => n.ownerId.equals(ownerId) & n.deletedAt.isNull())
        ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
      .watch();

  /// Diğer modüllerin yerel bildirim merkezi kaydı eklemesi için.
  Future<String> add({
    required String kind,
    required String titleKey,
    required String bodyKey,
    Map<String, Object?> args = const {},
    String? route,
  }) async {
    final id = newId();
    final utc = now().toUtc();
    await db.into(db.inboxNotifications).insert(InboxNotificationsCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: utc,
          updatedAt: utc,
          kind: kind,
          titleKey: titleKey,
          bodyKey: bodyKey,
          args: Value(encodeArgs(args)),
          route: Value(route),
        ));
    return id;
  }

  static String encodeArgs(Map<String, Object?> args) =>
      jsonEncode({for (final e in args.entries) e.key: '${e.value ?? ''}'});

  Future<void> markRead(String id) =>
      (db.update(db.inboxNotifications)
            ..where((n) => n.id.equals(id) & n.ownerId.equals(ownerId)))
          .write(InboxNotificationsCompanion(
              readAt: Value(now().toUtc()), updatedAt: Value(now().toUtc())));

  Future<void> markAllRead() =>
      (db.update(db.inboxNotifications)
            ..where((n) => n.ownerId.equals(ownerId) & n.readAt.isNull()))
          .write(InboxNotificationsCompanion(
              readAt: Value(now().toUtc()), updatedAt: Value(now().toUtc())));

  Future<void> clearAll() => (db.delete(db.inboxNotifications)
        ..where((n) => n.ownerId.equals(ownerId)))
      .go();
}

final inboxRepositoryProvider = Provider<InboxRepository>((ref) =>
    InboxRepository(ref.watch(databaseProvider), ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final inboxProvider = StreamProvider<List<InboxNotification>>(
    (ref) => ref.watch(inboxRepositoryProvider).watchAll());
