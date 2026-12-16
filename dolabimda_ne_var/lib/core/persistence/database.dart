import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Tüm kayıtların ortak alanları: UUID kimlik, sahiplik, UTC zaman damgaları,
/// yumuşak silme (tombstone) ve revizyon (V2 senkron çakışma çözümü için).
mixin Syncable on Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Hesap/sahiplik başına tercihler (stil profili, görünüm, favori renkler).
class UserPrefs extends Table with Syncable {
  TextColumn get genderPref => text().nullable()(); // female/male/neutral/null
  TextColumn get lookProfile => text().nullable()();
  TextColumn get lookDensity => text().nullable()();
  TextColumn get styleTags => text().withDefault(const Constant('[]'))(); // JSON
  TextColumn get favoriteColors =>
      text().withDefault(const Constant('[]'))(); // JSON hex listesi
  TextColumn get topSize => text().nullable()();
  TextColumn get bottomSize => text().nullable()();
  TextColumn get shoeSize => text().nullable()();
  TextColumn get currency => text().withDefault(const Constant('TRY'))();
}

class Wardrobes extends Table with Syncable {
  TextColumn get name => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();
}

/// Kategoriler: yerleşik (builtinKey dolu) veya kullanıcı tanımlı (name dolu).
class Categories extends Table with Syncable {
  TextColumn get parentId => text().nullable()();
  TextColumn get builtinKey => text().nullable()();
  TextColumn get name => text().nullable()();
  TextColumn get slot => text()(); // top/bottom/onePiece/outer/shoes/accessory/bag/other
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

class Garments extends Table with Syncable {
  TextColumn get wardrobeId => text()();
  TextColumn get categoryId => text()();
  TextColumn get subcategoryId => text().nullable()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get colors => text().withDefault(const Constant('[]'))(); // JSON
  TextColumn get pattern => text().nullable()();
  TextColumn get brand => text().nullable()();
  TextColumn get size => text().nullable()();
  TextColumn get seasons => text().withDefault(const Constant('[]'))(); // JSON
  TextColumn get occasions => text().withDefault(const Constant('[]'))(); // JSON
  IntColumn get priceMinor => integer().nullable()();
  TextColumn get currency => text().nullable()(); // ISO 4217
  TextColumn get purchaseDate => text().nullable()(); // yerel gün yyyy-MM-dd
  TextColumn get status =>
      text().withDefault(const Constant('clean'))(); // clean/dirty/laundry/repair
  TextColumn get location => text().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  BoolColumn get noPhoto => boolean().withDefault(const Constant(false))();
}

/// Fotoğraflar dosya olarak saklanır; DB yalnızca göreli yol ve metadata tutar.
class GarmentPhotos extends Table with Syncable {
  TextColumn get garmentId => text()();
  TextColumn get filePath => text()(); // uygulama belgeler dizinine göreli
  TextColumn get thumbPath => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get bytes => integer()();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(true))();
  BoolColumn get backgroundRemoved =>
      boolean().withDefault(const Constant(false))();
  TextColumn get contentHash => text().nullable()(); // mükerrer önleme
}

class Outfits extends Table with Syncable {
  TextColumn get name => text().withDefault(const Constant(''))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  TextColumn get source =>
      text().withDefault(const Constant('manual'))(); // manual/suggested/copy
  TextColumn get seasons => text().withDefault(const Constant('[]'))();
}

/// Kombin parçası. Kıyafet silinse bile geçmiş bozulmasın diye anlık görüntü
/// (snapshot) saklanır.
class OutfitItems extends Table with Syncable {
  TextColumn get outfitId => text()();
  TextColumn get garmentId => text().nullable()();
  TextColumn get slot => text()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  TextColumn get snapshot => text().withDefault(const Constant('{}'))(); // JSON
}

class CalendarPlans extends Table with Syncable {
  TextColumn get outfitId => text().nullable()();
  /// Yerel takvim günü (yyyy-MM-dd). Saat dilimi değişse de gün kaymaz.
  TextColumn get localDate => text()();
  TextColumn get status =>
      text().withDefault(const Constant('planned'))(); // planned/worn
  DateTimeColumn get remindAtUtc => dateTime().nullable()();
  IntColumn get notificationId => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get outfitSnapshot => text().withDefault(const Constant('{}'))();
}

/// Giyilme kaydı. `dedupeKey` benzersizdir: aynı onay tekrarlandığında
/// mükerrer kayıt oluşmaz (idempotency).
class WearEvents extends Table with Syncable {
  TextColumn get garmentId => text()();
  TextColumn get outfitId => text().nullable()();
  TextColumn get planId => text().nullable()();
  TextColumn get localDate => text()();
  DateTimeColumn get wornAtUtc => dateTime()();
  TextColumn get dedupeKey => text().unique()();
}

class ShoppingItems extends Table with Syncable {
  TextColumn get name => text()();
  TextColumn get kind => text().withDefault(const Constant('need'))(); // need/want
  TextColumn get categoryId => text().nullable()();
  IntColumn get estPriceMinor => integer().nullable()();
  TextColumn get currency => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(2))(); // 1 yüksek
  TextColumn get note => text().nullable()();
  BoolColumn get bought => boolean().withDefault(const Constant(false))();
  DateTimeColumn get boughtAt => dateTime().nullable()();
  TextColumn get transferredGarmentId => text().nullable()();
}

class CareEvents extends Table with Syncable {
  TextColumn get garmentId => text()();
  TextColumn get fromStatus => text()();
  TextColumn get toStatus => text()();
  DateTimeColumn get atUtc => dateTime()();
  TextColumn get note => text().nullable()();
}

class NotificationPreferences extends Table with Syncable {
  TextColumn get channel => text()(); // plan_reminder
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  IntColumn get minuteOfDay =>
      integer().withDefault(const Constant(8 * 60))(); // 08:00
}

/// Uygulama içi bildirim merkezi kayıtları (yerel).
class InboxNotifications extends Table with Syncable {
  TextColumn get kind => text()();
  TextColumn get titleKey => text()();
  TextColumn get bodyKey => text()();
  TextColumn get args => text().withDefault(const Constant('{}'))();
  TextColumn get route => text().nullable()();
  DateTimeColumn get readAt => dateTime().nullable()();
}

/// Toplu ekleme kuyruğu: uygulama kapansa bile kalınan yerden devam edilir.
class ImportQueueItems extends Table with Syncable {
  TextColumn get batchId => text()();
  TextColumn get sourcePath => text()(); // uygulama dizinine kopyalanmış geçici dosya
  TextColumn get status =>
      text().withDefault(const Constant('pending'))(); // pending/ready/saved/skipped/failed
  TextColumn get draft => text().withDefault(const Constant('{}'))(); // JSON
  TextColumn get error => text().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();
}

@DriftDatabase(tables: [
  UserPrefs,
  Wardrobes,
  Categories,
  Garments,
  GarmentPhotos,
  Outfits,
  OutfitItems,
  CalendarPlans,
  WearEvents,
  ShoppingItems,
  CareEvents,
  NotificationPreferences,
  InboxNotifications,
  ImportQueueItems,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Üretim veritabanı (uygulama destek dizininde, cihazda).
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'dolabimda_ne_var'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (m, from, to) async {
          // V2 migration adımları burada, sürüm sürüm eklenecek
          // (bkz. docs/v2-interfaces-and-migration.md). V1 = şema 1.
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexes() async {
    const stmts = [
      'CREATE INDEX IF NOT EXISTS idx_garments_owner ON garments(owner_id, deleted_at)',
      'CREATE INDEX IF NOT EXISTS idx_photos_garment ON garment_photos(garment_id)',
      'CREATE INDEX IF NOT EXISTS idx_outfit_items_outfit ON outfit_items(outfit_id)',
      'CREATE INDEX IF NOT EXISTS idx_plans_owner_date ON calendar_plans(owner_id, local_date)',
      'CREATE INDEX IF NOT EXISTS idx_wear_garment ON wear_events(garment_id)',
      'CREATE INDEX IF NOT EXISTS idx_shopping_owner ON shopping_items(owner_id)',
    ];
    for (final s in stmts) {
      await customStatement(s);
    }
  }
}
