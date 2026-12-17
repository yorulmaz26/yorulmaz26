import 'dart:io';
import 'dart:typed_data';

import 'package:dolabimda_ne_var/core/network/weather/weather_provider.dart';
import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:dolabimda_ne_var/features/calendar/data/calendar_repository.dart';
import 'package:dolabimda_ne_var/features/calendar/data/journal_repository.dart';
import 'package:dolabimda_ne_var/features/calendar/domain/week_planner.dart';
import 'package:dolabimda_ne_var/features/outfits/data/daily_reminder.dart';
import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/advanced_engine.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/profile/data/notification_prefs_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/photo_pipeline.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

const owner = 'o1';
final now = DateTime(2026, 3, 10, 9); // Salı

GarmentModel g(String id, String cat, String color) => GarmentModel(
    id: id, wardrobeId: 'w', categoryId: cat, name: id, colors: [color], noPhoto: true);

void main() {
  final slots = {for (final c in builtinCategories) c.id: c.slot};

  group('haftalık plan önerisi', () {
    final wardrobe = [
      for (var i = 0; i < 4; i++) g('t$i', 'cat.tops', '#F5F5F2'),
      for (var i = 0; i < 4; i++) g('b$i', 'cat.bottoms', '#1F2A44'),
      g('s1', 'cat.shoes', '#1B1B1B'),
      g('s2', 'cat.shoes', '#F5F5F2'),
    ];
    AdvancedRequest req(String _) => AdvancedRequest(
        garments: wardrobe, slotOfCategory: slots, season: Season.spring);
    final days = ['2026-03-09', '2026-03-10', '2026-03-11', '2026-03-12', '2026-03-13'];

    test('planlı günlere dokunmaz, boş günlere öneri yapar', () {
      final p = proposeWeek(dayKeys: days, plannedDays: {'2026-03-10'}, requestFor: req);
      expect(p.containsKey('2026-03-10'), isFalse);
      expect(p.length, 4);
      expect(p.values.every((c) => c != null), isTrue);
    });

    test('gövde parçaları günler arasında mümkünse tekrar etmez; aynı set asla', () {
      final p = proposeWeek(dayKeys: days, plannedDays: const {}, requestFor: req);
      final sets = p.values.map((c) => c!.hash).toList();
      expect(sets.toSet().length, sets.length);
      final firstFour = p.values.take(4).map((c) => c!.inSlot(OutfitSlot.top)!.id).toList();
      expect(firstFour.toSet().length, 4);
    });

    test('parça yetmezse null döner (sahte dolgu yok)', () {
      AdvancedRequest tiny(String _) => AdvancedRequest(
          garments: [g('t', 'cat.tops', '#F5F5F2'), g('b', 'cat.bottoms', '#1F2A44')],
          slotOfCategory: slots,
          season: Season.spring);
      final p = proposeWeek(dayKeys: days.take(2).toList(), plannedDays: const {}, requestFor: tiny);
      expect(p.values.every((c) => c == null), isTrue);
    });
  });

  group('sabah bildirimi', () {
    test('bir sonraki tetikleme: bugün saat geçmediyse bugün, geçtiyse yarın', () {
      expect(DailyReminderService.nextFire(DateTime(2026, 3, 10, 7, 0), 8 * 60),
          DateTime(2026, 3, 10, 8, 0));
      expect(DailyReminderService.nextFire(DateTime(2026, 3, 10, 8, 0), 8 * 60),
          DateTime(2026, 3, 11, 8, 0));
      expect(DailyReminderService.nextFire(DateTime(2026, 12, 31, 23, 0), 7 * 60 + 30),
          DateTime(2027, 1, 1, 7, 30));
    });

    test('izin yoksa kapalı kalır; izinle kurulur ve iptal edilir', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final n = NoopLocalNotifications();
      final prefs = NotificationPrefsRepository(db, owner, () => now);
      final svc = DailyReminderService(prefs, n, () => now);
      expect(await svc.enable(8 * 60, title: 't', body: 'b'),
          DailyReminderResult.permissionDenied);
      expect((await prefs.watch(dailyStyleChannel).first).enabled, isFalse);
      n.permitted = true;
      expect(await svc.enable(8 * 60, title: 't', body: 'b'), DailyReminderResult.scheduled);
      expect(n.scheduled[dailyStyleNotificationId], DateTime(2026, 3, 11, 8));
      await svc.disable(8 * 60);
      expect(n.scheduled.containsKey(dailyStyleNotificationId), isFalse);
    });
  });

  group('elle hava', () {
    test('kaydet/güncelle; aynı gün tek kayıt; sınır dışı değer reddedilir', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final w = ManualWeatherProvider(db, owner, () => now);
      expect(await w.forDay('İstanbul', '2026-03-10'), isNull);
      await w.saveManual(city: 'İstanbul', dateKey: '2026-03-10', tempC: 9, precip: 'rain');
      await w.saveManual(city: ' istanbul ', dateKey: '2026-03-10', tempC: 11);
      final r = await w.forDay('İSTANBUL'.toLowerCase(), '2026-03-10');
      expect(r!.tempC, 11);
      expect(r.precip, 'none');
      expect(r.isManual, isTrue);
      expect(r.fetchedAt, now.toUtc());
      expect((await db.select(db.weatherCache).get()).length, 1);
      expect(() => w.saveManual(city: null, dateKey: '2026-03-10', tempC: 99),
          throwsArgumentError);
      // Başka sahibin kaydı görünmez.
      expect(await ManualWeatherProvider(db, 'other', () => now).forDay('istanbul', '2026-03-10'),
          isNull);
    });

    test('plan bağlamı: hava özeti saklanır, kombin değişmez', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final wr = WardrobeRepository(db, owner, () => now);
      await wr.ensureSeed();
      final t = await wr.create(const GarmentModel(id: '', wardrobeId: '', categoryId: 'cat.tops', noPhoto: true));
      final b = await wr.create(const GarmentModel(id: '', wardrobeId: '', categoryId: 'cat.bottoms', noPhoto: true));
      final oid = await OutfitRepository(db, owner, () => now).create(OutfitDraft(pieces: [
        DraftPiece(OutfitSlot.top, t),
        DraftPiece(OutfitSlot.bottom, b),
      ]));
      final cal = CalendarRepository(db, owner, () => now, NoopLocalNotifications());
      final pid = await cal.planOutfit('2026-03-10', oid);
      final rep = await ManualWeatherProvider(db, owner, () => now)
          .saveManual(city: 'Ankara', dateKey: '2026-03-10', tempC: 3);
      await cal.setPlanContext(pid, occasion: 'wedding', weather: rep);
      final back = await cal.planWeather(pid);
      expect(back!.tempC, 3);
      expect(back.placeLabel, 'Ankara');
      expect((await cal.planForDay('2026-03-10'))!.outfitId, oid);
    });
  });

  group('stil günlüğü', () {
    test('ekle, filtrele, sil (fotoğraf dosyası da silinir)', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final dir = Directory.systemTemp.createTempSync('journal_');
      final store = PhotoStore(
        filesDir: dir.path,
        ownerId: owner,
        processor: (r) async => ProcessedPhoto(
            jpeg: Uint8List.fromList([1, 2, 3]),
            thumb: Uint8List.fromList([4]),
            width: 1,
            height: 1,
            hash: 'h',
            dominantColors: const []),
      );
      final repo = JournalRepository(db, owner, () => now, store);
      expect(() => repo.add(dateKey: '2026-03-10'), throwsArgumentError);
      final staged = await store.stageBytes(Uint8List.fromList([9]));
      final id = await repo.add(dateKey: '2026-03-10', photo: staged, note: ' güzel gün ', mood: 'relaxed');
      await repo.add(dateKey: '2026-02-01', note: 'şubat');
      final all = await repo.all();
      expect(all.length, 2);
      expect(all.first.note, 'güzel gün');
      expect(all.where(const JournalFilter(withPhoto: true).matches).length, 1);
      expect(all.where(const JournalFilter(month: '2026-02').matches).single.note, 'şubat');
      expect(all.where(const JournalFilter(mood: 'relaxed').matches).length, 1);
      final file = File(store.absolute(staged.photo.filePath));
      expect(file.existsSync(), isTrue);
      await repo.delete(id);
      expect(file.existsSync(), isFalse);
      expect((await repo.all()).length, 1);
      // Başka sahibin günlüğü görünmez.
      expect(await JournalRepository(db, 'other', () => now, store).all(), isEmpty);
    });
  });
}
