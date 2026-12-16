import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/features/shopping/data/shopping_repository.dart';
import 'package:dolabimda_ne_var/features/shopping/domain/shopping_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  test('bütçe: bilinmeyen fiyatlar sayılır, toplam uydurulmaz, kuruş hassas',
      () {
    final b = ShoppingBudget.of(const [
      ShoppingEntry(id: '1', name: 'a', estPriceMinor: 19999, currency: 'TRY'),
      ShoppingEntry(id: '2', name: 'b', estPriceMinor: 1, currency: 'TRY'),
      ShoppingEntry(id: '3', name: 'c', estPriceMinor: 1050, currency: 'EUR'),
      ShoppingEntry(id: '4', name: 'd'),
      ShoppingEntry(id: '5', name: 'e', estPriceMinor: 500), // para birimi yok
      ShoppingEntry(
          id: '6', name: 'f', estPriceMinor: 99999, currency: 'TRY', bought: true),
    ]);
    expect(b.totalsByCurrency, {'TRY': 20000, 'EUR': 1050});
    expect(b.unknownPriceCount, 2);
    expect(b.openCount, 5);
    expect(b.hasAnyTotal, isTrue);
  });

  test('tamamen bilinmeyen fiyatlar: toplam yok', () {
    final b = ShoppingBudget.of(const [ShoppingEntry(id: '1', name: 'a')]);
    expect(b.hasAnyTotal, isFalse);
    expect(b.unknownPriceCount, 1);
  });

  test('sıralama: önce öncelik, alınanlar hariç', () {
    final l = sortOpen([
      ShoppingEntry(id: 'low', name: 'l', priority: 3, createdAt: DateTime(2026)),
      ShoppingEntry(id: 'hi', name: 'h', priority: 1, createdAt: DateTime(2026)),
      const ShoppingEntry(id: 'b', name: 'b', priority: 1, bought: true),
    ]);
    expect(l.map((e) => e.id), ['hi', 'low']);
  });

  group('depo', () {
    late AppDatabase db;
    setUp(() => db = memoryDb());
    tearDown(() => db.close());
    DateTime now() => DateTime(2026, 6, 1, 10);

    test('ekle/güncelle/alındı/sil/geri al ve sahip izolasyonu', () async {
      final a = ShoppingRepository(db, 'A', now);
      final b = ShoppingRepository(db, 'B', now);
      final id = await a.add(const ShoppingEntry(
          id: '', name: 'Bot', estPriceMinor: 250000, currency: 'TRY'));
      expect((await a.byId(id))!.name, 'Bot');
      expect(await b.byId(id), isNull);
      expect(await b.watchAll().first, isEmpty);
      final e = (await a.byId(id))!;
      await a.update(ShoppingEntry(
          id: id, name: 'Kışlık bot', estPriceMinor: e.estPriceMinor, currency: 'TRY'));
      expect((await a.byId(id))!.name, 'Kışlık bot');
      await a.setBought(id, true);
      expect((await a.byId(id))!.bought, isTrue);
      expect((await a.byId(id))!.boughtAt, isNotNull);
      await a.delete(id);
      expect(await a.watchAll().first, isEmpty);
      await a.restore(id);
      expect((await a.watchAll().first).single.id, id);
    });
  });
}
