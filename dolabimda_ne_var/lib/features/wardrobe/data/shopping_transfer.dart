import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_providers.dart';
import '../../../core/persistence/database.dart';

/// Alışveriş listesinden dolaba aktarım: ön doldurma bilgisi ve aktarım sonrası
/// liste öğesinin "alındı" olarak işaretlenmesi. Sahiplik sınırlıdır.
class ShoppingTransfer {
  ShoppingTransfer(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  Future<ShoppingItem?> item(String id) =>
      (db.select(db.shoppingItems)..where(
            (s) =>
                s.id.equals(id) &
                s.ownerId.equals(ownerId) &
                s.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  Future<void> markTransferred(String shoppingId, String garmentId) async {
    final utc = now().toUtc();
    await (db.update(
      db.shoppingItems,
    )..where((s) => s.id.equals(shoppingId) & s.ownerId.equals(ownerId))).write(
      ShoppingItemsCompanion(
        bought: const Value(true),
        boughtAt: Value(utc),
        transferredGarmentId: Value(garmentId),
        updatedAt: Value(utc),
      ),
    );
  }

  /// Kullanıcının varsayılan para birimi (UserPrefs), yoksa TRY.
  Future<String> defaultCurrency() async {
    final row =
        await (db.select(db.userPrefs)
              ..where((u) => u.ownerId.equals(ownerId) & u.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    return row?.currency ?? 'TRY';
  }
}

final shoppingTransferProvider = Provider<ShoppingTransfer>(
  (ref) => ShoppingTransfer(
    ref.watch(databaseProvider),
    ref.watch(ownerIdProvider),
    ref.watch(clockProvider),
  ),
);
