// Büyük gardırop performans ölçümü (V3).
//
// Gerçek depo (repository) yöntemleriyle, dosya tabanlı bir SQLite
// veritabanında uygulamanın sıcak sorgularını ölçer. Normal test koşusunda
// küçük bir boyutla (duman testi) çalışır; tam ölçüm için:
//
//   flutter test test/perf/wardrobe_benchmark_test.dart \
//     --dart-define=BENCH_SIZES=500,2000,5000 --dart-define=BENCH_RUNS=7 \
//     --dart-define=BENCH_OUT=build/bench.json
//
// Sonuçlar (medyan ms) konsola ve BENCH_OUT verilirse JSON dosyasına yazılır.
// Ölçüm bir geliştirme makinesinde/CI kapsayıcısında yapılır; gerçek telefon
// ölçümü ayrıca elle yapılmalıdır (docs/v3-performance-report.md).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/core/sync/sync_engine.dart';
import 'package:dolabimda_ne_var/features/calendar/data/calendar_repository.dart';
import 'package:dolabimda_ne_var/features/home/data/home_summary.dart';
import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/stats/domain/advanced_stats.dart';
import 'package:dolabimda_ne_var/features/stats/domain/stats_calculator.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_v2_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/presentation/v2/capsule_screen.dart'
    show slotMapOf;
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _sizesDef = String.fromEnvironment('BENCH_SIZES', defaultValue: '200');
const _runs = int.fromEnvironment('BENCH_RUNS', defaultValue: 3);
const _out = String.fromEnvironment('BENCH_OUT');

const owner = 'uid-bench';
const other = 'uid-other';
final today = DateTime(2026, 6, 15, 9);
DateTime clock() => today;

/// Uzak depo bu ölçümde kullanılmaz (yalnız yerel tarama ölçülür).
class _NoRemote implements RemoteSyncStore {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnsupportedError('remote');
}

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Gerçekçi dağılımlı veri: n kıyafet (%80 fotoğraflı), kıyafet başına
/// ortalama 6 giyilme (2 yıla yayılmış), n/4 kombin (3–4 parça), 2 yıllık
/// günlük takvim planı; ayrıca başka bir kullanıcının yarı boyutlu verisi.
Future<void> seed(AppDatabase db, int n) async {
  final rnd = Random(42);
  for (final who in [owner, other]) {
    final count = who == owner ? n : n ~/ 2;
    final w = WardrobeRepository(db, who, clock);
    final wardrobeId = await w.ensureSeed();
    final cats = (await w.categories()).where((c) => c.parentId == null).toList();
    final subs = (await w.categories()).where((c) => c.parentId != null).toList();
    final now = today.toUtc();
    final gIds = <String>[];
    await db.batch((b) {
      for (var i = 0; i < count; i++) {
        final id = '$who-g$i';
        gIds.add(id);
        final cat = cats[rnd.nextInt(cats.length)];
        final sub = subs.where((s) => s.parentId == cat.id).toList();
        final created = now.subtract(Duration(minutes: i * 37));
        b.insert(
            db.garments,
            GarmentsCompanion.insert(
              id: id,
              ownerId: who,
              createdAt: created,
              updatedAt: created,
              wardrobeId: wardrobeId,
              categoryId: cat.id,
              subcategoryId: Value(sub.isEmpty ? null : sub[rnd.nextInt(sub.length)].id),
              name: Value('Kıyafet $i ${['İpek', 'Şal', 'Gömlek', 'Ceket', 'Étole'][i % 5]}'),
              colors: Value('["#${(rnd.nextInt(0xFFFFFF)).toRadixString(16).padLeft(6, '0')}"]'),
              brand: Value(i % 3 == 0 ? 'Marka ${i % 40}' : null),
              seasons: Value(const ['["spring"]', '["summer"]', '["winter","autumn"]', '[]'][i % 4]),
              priceMinor: Value(i % 2 == 0 ? 1000 + rnd.nextInt(200000) : null),
              currency: Value(i % 2 == 0 ? 'TRY' : null),
              favorite: Value(i % 11 == 0),
              archived: Value(i % 17 == 0),
              noPhoto: Value(i % 5 == 0),
            ));
        if (i % 5 != 0) {
          b.insert(
              db.garmentPhotos,
              GarmentPhotosCompanion.insert(
                id: '$id-p',
                ownerId: who,
                createdAt: created,
                updatedAt: created,
                garmentId: id,
                filePath: 'photos/$who/$id.jpg',
                thumbPath: 'photos/$who/${id}_t.jpg',
                width: 1536,
                height: 2048,
                bytes: 300000,
              ));
        }
        // Giyilme: ortalama 6, 0–12 arası.
        final wears = rnd.nextInt(13);
        for (var k = 0; k < wears; k++) {
          final d = today.subtract(Duration(days: rnd.nextInt(730)));
          b.insert(
              db.wearEvents,
              WearEventsCompanion.insert(
                id: '$id-w$k',
                ownerId: who,
                createdAt: now,
                updatedAt: now,
                garmentId: id,
                localDate: _day(d),
                wornAtUtc: d.toUtc(),
                dedupeKey: '$id-w$k',
              ));
        }
      }
      final outfits = count ~/ 4;
      for (var o = 0; o < outfits; o++) {
        final oid = '$who-o$o';
        final created = now.subtract(Duration(hours: o * 5));
        b.insert(
            db.outfits,
            OutfitsCompanion.insert(
                id: oid,
                ownerId: who,
                createdAt: created,
                updatedAt: created,
                name: Value('Kombin $o')));
        final pieces = 3 + (o % 2);
        for (var p = 0; p < pieces; p++) {
          b.insert(
              db.outfitItems,
              OutfitItemsCompanion.insert(
                id: '$oid-i$p',
                ownerId: who,
                createdAt: created,
                updatedAt: created,
                outfitId: oid,
                garmentId: Value(gIds[rnd.nextInt(gIds.length)]),
                slot: const ['top', 'bottom', 'shoes', 'outerwear'][p],
                position: Value(p),
              ));
        }
      }
      // Son 2 yılın her günü için bir plan (bugünden 60 gün sonrasına dek).
      for (var d = -730; d <= 60; d++) {
        final day = today.add(Duration(days: d));
        b.insert(
            db.calendarPlans,
            CalendarPlansCompanion.insert(
              id: '$who-c$d',
              ownerId: who,
              createdAt: now,
              updatedAt: now,
              outfitId: Value(outfits == 0 ? null : '$who-o${rnd.nextInt(outfits)}'),
              localDate: _day(day),
              status: Value(d < 0 ? 'worn' : 'planned'),
            ));
      }
    });
  }
}

Future<double> _median(Future<void> Function() op, int runs) async {
  await op(); // ısınma
  final times = <double>[];
  for (var i = 0; i < runs; i++) {
    final sw = Stopwatch()..start();
    await op();
    times.add(sw.elapsedMicroseconds / 1000);
  }
  times.sort();
  return times[times.length ~/ 2];
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final sizes = _sizesDef.split(',').map((s) => int.parse(s.trim())).toList();
  final results = <String, Map<String, double>>{};

  for (final n in sizes) {
    test('benchmark n=$n', () async {
      final dir = Directory.systemTemp.createTempSync('dnv_bench_');
      final db = AppDatabase(NativeDatabase(File('${dir.path}/b.sqlite')));
      addTearDown(() async {
        await db.close();
        dir.deleteSync(recursive: true);
      });
      final seedSw = Stopwatch()..start();
      await seed(db, n);
      final seedMs = seedSw.elapsedMilliseconds.toDouble();

      final w = WardrobeRepository(db, owner, clock);
      final w2 = WardrobeV2Repository(db, owner, clock, w);
      final o = OutfitRepository(db, owner, clock);
      final c = CalendarRepository(db, owner, clock, NoopLocalNotifications());
      final h = HomeSummaryReader(db, owner);
      final cats = await w.categories();
      final names = {for (final x in cats) x.id: x.customName ?? x.builtinKey ?? x.id};
      final all = await w.all(includeArchived: true);
      final someId = all[all.length ~/ 2].id;
      final someOutfit = '$owner-o${n ~/ 8}';
      final tops = cats.firstWhere((x) => x.parentId == null).id;

      final r = <String, double>{'seed_ms': seedMs};
      r['wardrobe_list'] = await _median(() => w.watchAll().first, _runs);
      r['wardrobe_filter_search'] = await _median(() async {
        final l = await w.all();
        WardrobeRepository.applyFilter(
            l, GarmentFilter(categoryId: tops, query: 'ipek'),
            categoryNames: names);
      }, _runs);
      r['garment_detail'] = await _median(() => w.byId(someId), _runs);
      r['outfit_list'] = await _median(() => o.all(), _runs);
      r['outfit_detail'] = await _median(() => o.byId(someOutfit), _runs);
      r['calendar_month'] = await _median(
          () => c.range(_day(DateTime(2026, 6, 1)), _day(DateTime(2026, 6, 30))),
          _runs);
      r['calendar_day'] = await _median(() => c.planForDay(_day(today)), _runs);
      r['home_week'] = await _median(
          () => h
              .watchRange(_day(today), _day(today.add(const Duration(days: 6))))
              .first,
          _runs);
      r['stats_basic'] = await _median(() async {
        StatsCalculator.compute(await w.all());
      }, _runs);
      r['stats_advanced'] = await _median(() async {
        final g = await w.all();
        final wears = await w2.wears();
        computeHealthScore(g, wears, slotMapOf(cats), today: today);
        wearsByCategory(g, wears);
        monthlyWears(wears, today: today);
      }, _runs);
      r['sync_full_scan'] = await _median(() async {
        final e = SyncEngine(
            db: db,
            remote: _NoRemote(),
            state: MemorySyncStateStore(),
            ownerId: owner,
            clock: clock);
        await e.scanLocalChanges();
        await db.delete(db.syncQueue).go();
      }, max(1, _runs ~/ 2));
      r['batch_add_50'] = await _median(() async {
        await db.transaction(() async {
          for (var i = 0; i < 50; i++) {
            await w.create(GarmentModel(
                id: '',
                wardrobeId: '',
                categoryId: tops,
                name: 'Yeni $i',
                noPhoto: true));
          }
        });
      }, _runs);

      expect(all.length, n);
      results['n=$n'] = r;
      // ignore: avoid_print
      print('BENCH n=$n ${jsonEncode(r)}');
    }, timeout: const Timeout(Duration(minutes: 30)));
  }

  tearDownAll(() {
    if (_out.isNotEmpty) {
      File(_out)
        ..createSync(recursive: true)
        ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(results));
    }
  });
}
