import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';
import '../../../core/util/ids_and_dates.dart';
import '../domain/shopping_models.dart';

class ShoppingRepository {
  ShoppingRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  static ShoppingEntry map(ShoppingItem r) => ShoppingEntry(
        id: r.id,
        name: r.name,
        kind: ShoppingKind.parse(r.kind),
        categoryId: r.categoryId,
        estPriceMinor: r.estPriceMinor,
        currency: r.currency,
        priority: r.priority,
        note: r.note,
        bought: r.bought,
        boughtAt: r.boughtAt,
        transferredGarmentId: r.transferredGarmentId,
        createdAt: r.createdAt,
      );

  Stream<List<ShoppingEntry>> watchAll() => (db.select(db.shoppingItems)
        ..where((s) => s.ownerId.equals(ownerId) & s.deletedAt.isNull())
        ..orderBy([(s) => OrderingTerm.desc(s.createdAt)]))
      .watch()
      .map((rows) => rows.map(map).toList());

  Future<ShoppingEntry?> byId(String id) async {
    final r = await (db.select(db.shoppingItems)
          ..where((s) => s.id.equals(id) & s.ownerId.equals(ownerId) & s.deletedAt.isNull()))
        .getSingleOrNull();
    return r == null ? null : map(r);
  }

  ShoppingItemsCompanion _c(ShoppingEntry e) {
    final note = e.note?.trim();
    return ShoppingItemsCompanion(
      name: Value(e.name.trim()),
      kind: Value(e.kind.name),
      categoryId: Value(e.categoryId),
      estPriceMinor: Value(e.estPriceMinor),
      currency: Value(e.estPriceMinor == null ? null : e.currency),
      priority: Value(e.priority.clamp(1, 3)),
      note: Value(note == null || note.isEmpty ? null : note),
    );
  }

  Future<String> add(ShoppingEntry e) async {
    if (e.name.trim().isEmpty) throw ArgumentError('Ad zorunludur');
    final id = e.id.isEmpty ? newId() : e.id;
    final utc = now().toUtc();
    await db.into(db.shoppingItems).insert(_c(e).copyWith(
          id: Value(id),
          ownerId: Value(ownerId),
          createdAt: Value(utc),
          updatedAt: Value(utc),
        ));
    return id;
  }

  Future<void> update(ShoppingEntry e) async {
    if (e.name.trim().isEmpty) throw ArgumentError('Ad zorunludur');
    final cur = await (db.select(db.shoppingItems)
          ..where((s) => s.id.equals(e.id) & s.ownerId.equals(ownerId)))
        .getSingle();
    await (db.update(db.shoppingItems)
          ..where((s) => s.id.equals(e.id) & s.ownerId.equals(ownerId)))
        .write(_c(e).copyWith(
      updatedAt: Value(now().toUtc()),
      revision: Value(cur.revision + 1),
    ));
  }

  Future<void> setBought(String id, bool bought) =>
      (db.update(db.shoppingItems)
            ..where((s) => s.id.equals(id) & s.ownerId.equals(ownerId)))
          .write(ShoppingItemsCompanion(
        bought: Value(bought),
        boughtAt: Value(bought ? now().toUtc() : null),
        updatedAt: Value(now().toUtc()),
      ));

  Future<void> delete(String id) =>
      (db.update(db.shoppingItems)
            ..where((s) => s.id.equals(id) & s.ownerId.equals(ownerId)))
          .write(ShoppingItemsCompanion(
        deletedAt: Value(now().toUtc()),
        updatedAt: Value(now().toUtc()),
      ));

  /// Silmeyi geri alır (snackbar "Geri al").
  Future<void> restore(String id) =>
      (db.update(db.shoppingItems)
            ..where((s) => s.id.equals(id) & s.ownerId.equals(ownerId)))
          .write(const ShoppingItemsCompanion(deletedAt: Value(null)));
}

final shoppingRepositoryProvider = Provider<ShoppingRepository>((ref) =>
    ShoppingRepository(ref.watch(databaseProvider), ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final shoppingItemsProvider = StreamProvider<List<ShoppingEntry>>(
    (ref) => ref.watch(shoppingRepositoryProvider).watchAll());
