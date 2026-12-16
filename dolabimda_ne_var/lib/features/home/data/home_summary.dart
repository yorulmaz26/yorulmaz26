import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';

/// Ana sayfa için salt-okunur plan özeti.
class DayPlanSummary {
  const DayPlanSummary({
    required this.dateKey,
    required this.planId,
    required this.outfitId,
    required this.outfitName,
    required this.worn,
    required this.thumbs,
  });
  final String dateKey;
  final String planId;
  final String? outfitId;
  final String outfitName;
  final bool worn;

  /// Kombin parçalarının göreli küçük resim yolları (null = görselsiz).
  final List<String?> thumbs;
}

class HomeSummaryReader {
  HomeSummaryReader(this.db, this.ownerId);
  final AppDatabase db;
  final String ownerId;

  /// [from]..[to] (dahil) yerel günlerinin planları. Her gün için ilk plan.
  Stream<Map<String, DayPlanSummary>> watchRange(String from, String to) {
    final q = db.select(db.calendarPlans)
      ..where((p) =>
          p.ownerId.equals(ownerId) &
          p.deletedAt.isNull() &
          p.localDate.isBetweenValues(from, to))
      ..orderBy([(p) => OrderingTerm.asc(p.createdAt)]);
    return q.watch().asyncMap((plans) async {
      final out = <String, DayPlanSummary>{};
      for (final p in plans) {
        final existing = out[p.localDate];
        // Aynı günde giyilmiş plan öncelikli.
        if (existing != null && (existing.worn || p.status != 'worn')) continue;
        out[p.localDate] = await _summary(p);
      }
      return out;
    });
  }

  Future<DayPlanSummary> _summary(CalendarPlan p) async {
    var name = '';
    final thumbs = <String?>[];
    final snap = decodeMap(p.outfitSnapshot);
    if (p.outfitId != null) {
      final o = await (db.select(db.outfits)
            ..where((o) => o.id.equals(p.outfitId!) & o.ownerId.equals(ownerId)))
          .getSingleOrNull();
      name = o?.name ?? '';
      final items = await (db.select(db.outfitItems)
            ..where((i) => i.outfitId.equals(p.outfitId!) & i.deletedAt.isNull())
            ..orderBy([(i) => OrderingTerm.asc(i.position)])
            ..limit(4))
          .get();
      for (final i in items) {
        String? thumb;
        if (i.garmentId != null) {
          final ph = await (db.select(db.garmentPhotos)
                ..where((g) =>
                    g.garmentId.equals(i.garmentId!) &
                    g.isPrimary.equals(true) &
                    g.deletedAt.isNull())
                ..limit(1))
              .getSingleOrNull();
          thumb = ph?.thumbPath;
        }
        thumb ??= decodeMap(i.snapshot)['thumbPath'] as String?;
        thumbs.add(thumb);
      }
    }
    if (name.isEmpty) name = (snap['name'] as String?) ?? '';
    return DayPlanSummary(
      dateKey: p.localDate,
      planId: p.id,
      outfitId: p.outfitId,
      outfitName: name,
      worn: p.status == 'worn',
      thumbs: thumbs,
    );
  }

  Stream<int> watchUnreadCount() {
    final c = db.inboxNotifications.id.count();
    final q = db.selectOnly(db.inboxNotifications)
      ..addColumns([c])
      ..where(db.inboxNotifications.ownerId.equals(ownerId) &
          db.inboxNotifications.deletedAt.isNull() &
          db.inboxNotifications.readAt.isNull());
    return q.watchSingle().map((r) => r.read(c) ?? 0);
  }
}

final homeSummaryReaderProvider = Provider<HomeSummaryReader>((ref) =>
    HomeSummaryReader(ref.watch(databaseProvider), ref.watch(ownerIdProvider)));

/// Bu haftanın (Pazartesi–Pazar) yerel gün anahtarları.
List<String> weekKeys(DateTime today) {
  final monday = DateTime(today.year, today.month, today.day)
      .subtract(Duration(days: today.weekday - 1));
  return [
    for (var i = 0; i < 7; i++)
      localDateKey(DateTime(monday.year, monday.month, monday.day + i))
  ];
}

final homeWeekPlansProvider = StreamProvider<Map<String, DayPlanSummary>>((ref) {
  final keys = weekKeys(ref.watch(clockProvider)());
  return ref.watch(homeSummaryReaderProvider).watchRange(keys.first, keys.last);
});

final unreadCountProvider = StreamProvider<int>(
    (ref) => ref.watch(homeSummaryReaderProvider).watchUnreadCount());
