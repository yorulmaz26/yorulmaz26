import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/network/weather/weather_provider.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/domain/outfit_models.dart';

enum PlanStatus { planned, worn }

/// Takvim planı – UI'nin izlediği tipli model.
class PlanView {
  const PlanView({
    required this.id,
    required this.dateKey,
    required this.status,
    this.outfitId,
    this.outfit,
    this.snapshotName = '',
    this.snapshotItems = const [],
    this.remindAtLocal,
    this.note,
  });

  final String id;

  /// Yerel gün (yyyy-MM-dd). Saat dilimi değişse de kaymaz.
  final String dateKey;
  final PlanStatus status;
  final String? outfitId;

  /// Kombin hâlâ varsa canlı görünümü; silinmişse null (anlık görüntü kullanılır).
  final OutfitView? outfit;
  final String snapshotName;
  final List<OutfitSnapshot> snapshotItems;
  final DateTime? remindAtLocal;
  final String? note;

  bool get worn => status == PlanStatus.worn;
  bool get outfitRemoved => outfit == null;
  String get displayName => outfit?.name ?? snapshotName;
}

class PlanWornException implements Exception {
  const PlanWornException();
}

enum ReminderResult { scheduled, cancelled, permissionDenied, inPast }

/// 31 bitlik kararlı bildirim kimliği (FNV-1a).
int notificationIdFor(String planId) {
  var h = 0x811c9dc5;
  for (final c in planId.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h & 0x7FFFFFFF;
}

/// Takvim ve giyilme kayıtları. Tüm sorgular [ownerId] ile sınırlıdır.
class CalendarRepository {
  CalendarRepository(this.db, this.ownerId, this.now, this.notifications);

  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;
  final LocalNotifications notifications;

  DateTime get _utc => now().toUtc();
  OutfitRepository get _outfits => OutfitRepository(db, ownerId, now);

  Stream<void> _changes() => db
      .customSelect('SELECT 1', readsFrom: {
        db.calendarPlans,
        db.outfits,
        db.outfitItems,
        db.garments,
        db.wearEvents,
      })
      .watch()
      .map((_) {});

  Future<List<PlanView>> _load(String fromKey, String toKey,
      {String? onlyId}) async {
    final rows = await (db.select(db.calendarPlans)
          ..where((p) =>
              p.ownerId.equals(ownerId) &
              p.deletedAt.isNull() &
              (onlyId == null
                  ? p.localDate.isBetweenValues(fromKey, toKey)
                  : p.id.equals(onlyId)))
          ..orderBy([(p) => OrderingTerm.asc(p.localDate)]))
        .get();
    if (rows.isEmpty) return const [];
    final outfits = {
      for (final o in await _outfits.byIds({for (final p in rows) ?p.outfitId}))
        o.id: o
    };
    return rows.map((p) {
      final snap = decodeMap(p.outfitSnapshot);
      return PlanView(
        id: p.id,
        dateKey: p.localDate,
        status: p.status == 'worn' ? PlanStatus.worn : PlanStatus.planned,
        outfitId: p.outfitId,
        outfit: p.outfitId == null ? null : outfits[p.outfitId],
        snapshotName: (snap['name'] as String?) ?? '',
        snapshotItems: [
          for (final i in (snap['items'] as List?) ?? const [])
            if (i is Map<String, dynamic>) OutfitSnapshot.fromJson(i)
        ],
        remindAtLocal: p.remindAtUtc?.toLocal(),
        note: p.note,
      );
    }).toList();
  }

  Stream<List<PlanView>> watchRange(String fromKey, String toKey) =>
      _changes().asyncMap((_) => _load(fromKey, toKey));

  Future<List<PlanView>> range(String fromKey, String toKey) =>
      _load(fromKey, toKey);

  Stream<PlanView?> watchDay(String dateKey) =>
      watchRange(dateKey, dateKey).map((l) => l.firstOrNull);

  Future<PlanView?> planForDay(String dateKey) async =>
      (await _load(dateKey, dateKey)).firstOrNull;

  /// V2: plana öneri bağlamı (etkinlik) ve o an görülen hava özeti eklenir.
  /// Kombin değişmez.
  Future<void> setPlanContext(String planId,
      {String? occasion, WeatherReport? weather}) async {
    final p = await _row(planId);
    if (p == null) return;
    await (db.update(db.calendarPlans)..where((x) => x.id.equals(planId)))
        .write(CalendarPlansCompanion(
      occasion: Value(occasion),
      weatherSnapshot: Value(weather?.toSnapshot()),
      updatedAt: Value(_utc),
    ));
  }

  /// Plan yapılırken kaydedilen hava özeti.
  Future<WeatherReport?> planWeather(String planId) async =>
      WeatherReport.fromSnapshot((await _row(planId))?.weatherSnapshot);

  Future<PlanView?> planById(String id) async =>
      (await _load('', '', onlyId: id)).firstOrNull;

  Future<CalendarPlan?> _row(String planId) => (db.select(db.calendarPlans)
        ..where((p) =>
            p.id.equals(planId) & p.ownerId.equals(ownerId) & p.deletedAt.isNull()))
      .getSingleOrNull();

  Future<String> _snapshotOf(String outfitId) async {
    final o = await _outfits.byId(outfitId);
    if (o == null) throw StateError('Kombin bulunamadı');
    return jsonEncode({
      'name': o.name,
      'items': [
        for (final i in o.ordered)
          OutfitSnapshot(
            name: i.name,
            categoryId: i.categoryId,
            slot: i.slot,
            colors: i.colors,
            thumbPath: i.thumbPath,
          ).toJson()
      ],
    });
  }

  /// Günü planlar (gün başına bir plan). Plan varsa kombini değiştirilir.
  /// Giyildi onaylı plan değiştirilemez ([PlanWornException]).
  Future<String> planOutfit(String dateKey, String outfitId) async {
    if (!isValidLocalDateKey(dateKey)) {
      throw ArgumentError('Geçersiz gün: $dateKey');
    }
    final existing = await (db.select(db.calendarPlans)
          ..where((p) =>
              p.ownerId.equals(ownerId) &
              p.localDate.equals(dateKey) &
              p.deletedAt.isNull()))
        .getSingleOrNull();
    if (existing != null) {
      await changeOutfit(existing.id, outfitId);
      return existing.id;
    }
    final id = newId();
    await db.into(db.calendarPlans).insert(CalendarPlansCompanion.insert(
          id: id,
          ownerId: ownerId,
          createdAt: _utc,
          updatedAt: _utc,
          localDate: dateKey,
          outfitId: Value(outfitId),
          outfitSnapshot: Value(await _snapshotOf(outfitId)),
        ));
    return id;
  }

  Future<void> changeOutfit(String planId, String outfitId) async {
    final p = await _row(planId);
    if (p == null) throw StateError('Plan bulunamadı');
    if (p.status == 'worn') throw const PlanWornException();
    await (db.update(db.calendarPlans)..where((x) => x.id.equals(planId)))
        .write(CalendarPlansCompanion(
      outfitId: Value(outfitId),
      outfitSnapshot: Value(await _snapshotOf(outfitId)),
      updatedAt: Value(_utc),
      revision: Value(p.revision + 1),
    ));
  }

  /// Planı kaldırır. Giyildiyse giyilme kayıtları da geri alınır; hatırlatma
  /// iptal edilir.
  Future<void> removePlan(String planId) async {
    final p = await _row(planId);
    if (p == null) return;
    if (p.status == 'worn') await undoWorn(planId);
    if (p.notificationId != null) await notifications.cancel(p.notificationId!);
    await (db.update(db.calendarPlans)..where((x) => x.id.equals(planId)))
        .write(CalendarPlansCompanion(
            deletedAt: Value(_utc), updatedAt: Value(_utc)));
  }

  Future<void> _wear(String dedupeKey, String garmentId, String? outfitId,
      String? planId, String dateKey) {
    return db.into(db.wearEvents).insert(
          WearEventsCompanion.insert(
            id: newId(),
            ownerId: ownerId,
            createdAt: _utc,
            updatedAt: _utc,
            garmentId: garmentId,
            outfitId: Value(outfitId),
            planId: Value(planId),
            localDate: dateKey,
            wornAtUtc: _utc,
            dedupeKey: dedupeKey,
          ),
          // Aynı onay tekrarlanırsa yeni kayıt oluşmaz; geri alınmış kayıt
          // yeniden etkinleşir (idempotent).
          onConflict: DoUpdate(
            (old) => WearEventsCompanion(
              deletedAt: const Value(null),
              updatedAt: Value(_utc),
            ),
            target: [db.wearEvents.dedupeKey],
          ),
        );
  }

  /// "Giyildi" onayı: kombindeki her mevcut kıyafet için tek bir giyilme kaydı.
  /// Kaç kez çağrılırsa çağrılsın kıyafet başına bir kayıt olur.
  Future<void> confirmWorn(String planId) async {
    final p = await _row(planId);
    if (p == null) throw StateError('Plan bulunamadı');
    final outfit = p.outfitId == null ? null : await _outfits.byId(p.outfitId!);
    await db.transaction(() async {
      for (final i in outfit?.items ?? const <OutfitItemView>[]) {
        if (i.removed) continue;
        await _wear('plan:$planId:${i.garmentId}', i.garmentId!, p.outfitId,
            planId, p.localDate);
      }
      await (db.update(db.calendarPlans)..where((x) => x.id.equals(planId)))
          .write(CalendarPlansCompanion(
              status: const Value('worn'), updatedAt: Value(_utc)));
    });
  }

  /// Giyildi onayını geri alır (kayıtlar yumuşak silinir, sayaçlar düşer).
  Future<void> undoWorn(String planId) async {
    await db.transaction(() async {
      await (db.update(db.wearEvents)
            ..where((w) => w.planId.equals(planId) & w.ownerId.equals(ownerId)))
          .write(WearEventsCompanion(
              deletedAt: Value(_utc), updatedAt: Value(_utc)));
      await (db.update(db.calendarPlans)
            ..where((x) => x.id.equals(planId) & x.ownerId.equals(ownerId)))
          .write(CalendarPlansCompanion(
              status: const Value('planned'), updatedAt: Value(_utc)));
    });
  }

  /// Plansız "bugün giydim". O gün aynı kombin planlıysa plan onaylanır
  /// (çift sayım olmaz).
  Future<void> markOutfitWorn(String outfitId, String dateKey) async {
    final plan = await (db.select(db.calendarPlans)
          ..where((p) =>
              p.ownerId.equals(ownerId) &
              p.localDate.equals(dateKey) &
              p.outfitId.equals(outfitId) &
              p.deletedAt.isNull()))
        .getSingleOrNull();
    if (plan != null) return confirmWorn(plan.id);
    final outfit = await _outfits.byId(outfitId);
    if (outfit == null) throw StateError('Kombin bulunamadı');
    await db.transaction(() async {
      for (final i in outfit.items) {
        if (i.removed) continue;
        await _wear('outfit:$outfitId:$dateKey:${i.garmentId}', i.garmentId!,
            outfitId, null, dateKey);
      }
    });
  }

  Future<void> unmarkOutfitWorn(String outfitId, String dateKey) async {
    await (db.update(db.wearEvents)
          ..where((w) =>
              w.ownerId.equals(ownerId) &
              w.outfitId.equals(outfitId) &
              w.localDate.equals(dateKey) &
              w.planId.isNull()))
        .write(WearEventsCompanion(deletedAt: Value(_utc), updatedAt: Value(_utc)));
  }

  /// Kombinin giyildiği yerel günler (yeniden eskiye).
  Stream<List<String>> watchOutfitWearDates(String outfitId) {
    final q = db.selectOnly(db.wearEvents, distinct: true)
      ..addColumns([db.wearEvents.localDate])
      ..where(db.wearEvents.ownerId.equals(ownerId) &
          db.wearEvents.outfitId.equals(outfitId) &
          db.wearEvents.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(db.wearEvents.localDate)]);
    return q.watch().map(
        (rows) => rows.map((r) => r.read(db.wearEvents.localDate)!).toList());
  }

  /// Son [days] gün içinde giyilen kombinlerin parça setleri (tekrar engeli).
  Future<List<Set<String>>> recentlyWornSets(DateTime today,
      {int days = 7}) async {
    final from = localDateKey(today.subtract(Duration(days: days)));
    final to = localDateKey(today);
    final rows = await (db.select(db.wearEvents)
          ..where((w) =>
              w.ownerId.equals(ownerId) &
              w.deletedAt.isNull() &
              w.localDate.isBetweenValues(from, to)))
        .get();
    final groups = <String, Set<String>>{};
    for (final w in rows) {
      final key = w.planId ?? '${w.outfitId}:${w.localDate}';
      groups.putIfAbsent(key, () => {}).add(w.garmentId);
    }
    return groups.values.toList();
  }

  /// Plan hatırlatması. İzin yalnızca kullanıcı hatırlatmayı açtığında istenir.
  Future<ReminderResult> setReminder(
    String planId, {
    required DateTime? localTime,
    required String title,
    required String body,
  }) async {
    final p = await _row(planId);
    if (p == null) throw StateError('Plan bulunamadı');
    final nid = notificationIdFor(planId);
    if (localTime == null) {
      await notifications.cancel(p.notificationId ?? nid);
      await (db.update(db.calendarPlans)..where((x) => x.id.equals(planId)))
          .write(CalendarPlansCompanion(
        remindAtUtc: const Value(null),
        notificationId: const Value(null),
        updatedAt: Value(_utc),
      ));
      return ReminderResult.cancelled;
    }
    if (!localTime.isAfter(now())) return ReminderResult.inPast;
    var permitted = await notifications.isPermitted();
    if (!permitted) permitted = await notifications.requestPermission();
    if (!permitted) return ReminderResult.permissionDenied;
    final ok = await notifications.scheduleOnce(
      id: nid,
      localTime: localTime,
      title: title,
      body: body,
      payload: '/calendar/day/${p.localDate}',
    );
    if (!ok) return ReminderResult.permissionDenied;
    await (db.update(db.calendarPlans)..where((x) => x.id.equals(planId)))
        .write(CalendarPlansCompanion(
      remindAtUtc: Value(localTime.toUtc()),
      notificationId: Value(nid),
      updatedAt: Value(_utc),
    ));
    return ReminderResult.scheduled;
  }
}

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepository(
    ref.watch(databaseProvider),
    ref.watch(ownerIdProvider),
    ref.watch(clockProvider),
    ref.watch(localNotificationsProvider),
  );
});

/// (başlangıç, bitiş) yerel gün anahtarları aralığındaki planlar.
final plansInRangeProvider =
    StreamProvider.family<List<PlanView>, (String, String)>((ref, r) {
  return ref.watch(calendarRepositoryProvider).watchRange(r.$1, r.$2);
});

final dayPlanProvider =
    StreamProvider.family<PlanView?, String>((ref, dateKey) {
  return ref.watch(calendarRepositoryProvider).watchDay(dateKey);
});

/// Pazartesi başlangıçlı içinde bulunulan hafta (ISO).
(DateTime, DateTime) currentWeek(DateTime today) {
  final d = DateTime(today.year, today.month, today.day);
  final start = d.subtract(Duration(days: d.weekday - 1));
  return (start, start.add(const Duration(days: 6)));
}

/// Bu haftanın planları (ana sayfa haftalık özet kartı için).
final weekPlansProvider = StreamProvider<List<PlanView>>((ref) {
  final (s, e) = currentWeek(ref.watch(clockProvider)());
  return ref
      .watch(calendarRepositoryProvider)
      .watchRange(localDateKey(s), localDateKey(e));
});

/// Bugünün planı (ana sayfa "bugünün kombini" kartı için).
final todayPlanProvider = StreamProvider<PlanView?>((ref) {
  final today = localDateKey(ref.watch(clockProvider)());
  return ref.watch(calendarRepositoryProvider).watchDay(today);
});

final outfitWearDatesProvider =
    StreamProvider.family<List<String>, String>((ref, outfitId) {
  return ref.watch(calendarRepositoryProvider).watchOutfitWearDates(outfitId);
});
