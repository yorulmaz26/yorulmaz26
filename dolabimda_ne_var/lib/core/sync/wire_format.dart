/// Bulut (Firestore) belge biçimi: tüm alan adları camelCase'dir
/// (`owner_id → ownerId`), yerel Drift sütunları snake_case'dir.
/// Kurallar `id, ownerId, revision, opId, updatedAt, deletedAt` alanlarını
/// zorunlu tutar; `updatedAt` sunucu zamanıdır ve adaptör tarafından konur.
library;

String snakeToCamel(String s) {
  final parts = s.split('_');
  return parts.first +
      parts.skip(1).map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1)).join();
}

String camelToSnake(String s) => s.replaceAllMapped(
    RegExp(r'[A-Z]'), (m) => '_${m.group(0)!.toLowerCase()}');

/// Yerel satır → bulut alanları (zaman ve sunucu alanları adaptörde eklenir).
Map<String, Object?> toWire(Map<String, Object?> local, {required String opId}) => {
      for (final e in local.entries)
        if (e.key != 'updated_at') snakeToCamel(e.key): e.value,
      'opId': opId,
    };

/// Bulut alanları → yerel satır biçimi. `opId` yerel sütun değildir.
Map<String, Object?> fromWire(Map<String, Object?> wire) => {
      for (final e in wire.entries)
        if (e.key != 'opId') camelToSnake(e.key): e.value,
    };
