import 'package:drift/drift.dart';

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

  // ── V2 (şema 2) ──
  TextColumn get avoidedColors =>
      text().withDefault(const Constant('[]'))(); // JSON namedColors anahtarları
  TextColumn get favoriteMaterials => text().withDefault(const Constant('[]'))();
  TextColumn get avoidedMaterials => text().withDefault(const Constant('[]'))();
  /// Beden sistemi: EU/UK/US/TR (marka bedeni ayrıca BodySizes'ta).
  TextColumn get sizeSystem => text().nullable()();
  TextColumn get lengthUnit => text().withDefault(const Constant('cm'))(); // cm/in
  TextColumn get weightUnit => text().withDefault(const Constant('kg'))(); // kg/lb
  TextColumn get temperatureUnit =>
      text().withDefault(const Constant('c'))(); // c/f
  TextColumn get country => text().nullable()(); // ISO 3166-1 alpha-2
  /// Elle seçilen şehir (konum izni olmadan hava durumu için).
  TextColumn get homeCity => text().nullable()();
  /// Yalnız açık geri bildirimlerden öğrenme (kapalıysa sıralama kişiselleşmez).
  BoolColumn get learningEnabled =>
      boolean().withDefault(const Constant(true))();
  /// Kombin rengi/etkinlik kurallarının esnekliği: strict/relaxed.
  TextColumn get ruleStrictness =>
      text().withDefault(const Constant('strict'))();
}

class Wardrobes extends Table with Syncable {
  TextColumn get name => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();
  // ── V2 ──
  TextColumn get kind =>
      text().withDefault(const Constant('closet'))(); // closet/home/storage
  TextColumn get note => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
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
  // ── V2 ──
  TextColumn get material => text().nullable()();
  /// Kullanıcının doğruladığı bakım sembolleri (JSON anahtar listesi).
  TextColumn get careSymbols => text().withDefault(const Constant('[]'))();
  TextColumn get careNote => text().nullable()();
  /// Arşivlenme nedeni: season/inactive/disposal.
  TextColumn get archiveReason => text().nullable()();
  TextColumn get sizeSystem => text().nullable()();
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
  // ── V2 ──
  TextColumn get occasion => text().nullable()();
  TextColumn get mood => text().nullable()();
  /// Sıralanmış parça kimliklerinin özeti: benzer/aynı set tespiti.
  TextColumn get pieceHash => text().nullable()();
  /// Kaynak kombin (yenileme/yeniden oluşturma).
  TextColumn get parentOutfitId => text().nullable()();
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
  // ── V2 ──
  TextColumn get occasion => text().nullable()();
  /// Plan yapılırken görülen hava özeti (sağlayıcı, veri zamanı dahil).
  TextColumn get weatherSnapshot => text().nullable()();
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


// ═════════════════════════ V2 tabloları (şema 2) ═════════════════════════

/// Öneri geri bildirimi: yalnız kullanıcının açık beğeni/ret işaretleri.
class SuggestionFeedbacks extends Table with Syncable {
  TextColumn get pieceHash => text()();
  TextColumn get garmentIds => text().withDefault(const Constant('[]'))();
  TextColumn get verdict => text()(); // like/dislike
  TextColumn get reason => text().nullable()(); // color/occasion/weather/style/other
  TextColumn get context => text().withDefault(const Constant('{}'))(); // JSON
}

class Trips extends Table with Syncable {
  TextColumn get name => text()();
  TextColumn get destination => text().withDefault(const Constant(''))();
  TextColumn get startDate => text()(); // yyyy-MM-dd
  TextColumn get endDate => text()();
  TextColumn get kind => text()(); // beach/business/city/camping/ski
  BoolColumn get laundryAvailable =>
      boolean().withDefault(const Constant(false))();
  TextColumn get activities => text().withDefault(const Constant('[]'))();
  /// Hava: manuel koşullar veya sağlayıcı özeti (JSON).
  TextColumn get conditions => text().withDefault(const Constant('{}'))();
  IntColumn get luggageLimitGrams => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('planned'))();
}

class PackingItems extends Table with Syncable {
  TextColumn get tripId => text()();
  TextColumn get garmentId => text().nullable()();
  TextColumn get label => text().withDefault(const Constant(''))();
  TextColumn get kind =>
      text().withDefault(const Constant('garment'))(); // garment/essential/manual
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get dayDate => text().nullable()();
  BoolColumn get packed => boolean().withDefault(const Constant(false))();
  /// Yalnız kullanıcının girdiği ağırlık (gram); bilinmiyorsa null.
  IntColumn get weightGrams => integer().nullable()();
  BoolColumn get usedOnTrip => boolean().withDefault(const Constant(false))();
}

class Inspirations extends Table with Syncable {
  TextColumn get photoPath => text().nullable()();
  TextColumn get thumbPath => text().nullable()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get tags => text().withDefault(const Constant('[]'))();
  /// Kullanıcının doğruladığı parçalar: [{categoryId, color, pattern}].
  TextColumn get items => text().withDefault(const Constant('[]'))();
}

/// Stil günlüğü (varsayılan özel).
class JournalEntries extends Table with Syncable {
  TextColumn get localDate => text()();
  TextColumn get outfitId => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get thumbPath => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get mood => text().nullable()();
  TextColumn get outfitSnapshot => text().withDefault(const Constant('{}'))();
}

/// Beden ölçüleri ve marka/kategori bazlı beden geçmişi (isteğe bağlı).
class BodySizes extends Table with Syncable {
  TextColumn get memberId => text().nullable()(); // aile alt profili
  TextColumn get kind => text()(); // measurement/brandSize
  TextColumn get key => text()(); // chest/waist/hips/inseam/foot... veya kategori
  TextColumn get value => text()();
  TextColumn get unit => text().nullable()(); // cm/in
  TextColumn get system => text().nullable()(); // EU/UK/US/TR/brand
  TextColumn get brand => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get fit => text().nullable()(); // small/good/large
  TextColumn get note => text().nullable()();
}

/// Keşif görevleri (isteğe bağlı; ilerleme gerçek WearEvent'lerden).
class Challenges extends Table with Syncable {
  TextColumn get templateKey => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  IntColumn get target => integer()();
  IntColumn get progress => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get data => text().withDefault(const Constant('{}'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

/// Bağış/satış/tamir listeleri ve elden çıkarma geçmişi.
class DisposalRecords extends Table with Syncable {
  TextColumn get garmentId => text()();
  TextColumn get kind => text()(); // donate/sell/repair/discard
  TextColumn get status => text().withDefault(const Constant('listed'))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get doneAt => dateTime().nullable()();
  TextColumn get garmentSnapshot => text().withDefault(const Constant('{}'))();
}

class Capsules extends Table with Syncable {
  TextColumn get name => text()();
  IntColumn get targetOutfits => integer().withDefault(const Constant(10))();
  TextColumn get note => text().nullable()();
}

class CapsuleItems extends Table with Syncable {
  TextColumn get capsuleId => text()();
  TextColumn get garmentId => text()();
}

/// Aile/çift: üyeler ve roller. Çocuk profilleri yerel/özel alt profildir.
class FamilyMembers extends Table with Syncable {
  TextColumn get familyId => text()();
  TextColumn get uid => text().nullable()(); // yetişkin hesap; çocukta null
  TextColumn get displayName => text()();
  TextColumn get role => text()(); // owner/admin/member/viewer/child
  BoolColumn get isChild => boolean().withDefault(const Constant(false))();
  IntColumn get birthYear => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
}

class Invitations extends Table with Syncable {
  TextColumn get familyId => text()();
  TextColumn get codeHash => text()(); // davet kodunun özeti (kodun kendisi değil)
  TextColumn get role => text()();
  DateTimeColumn get expiresAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
}

/// "Hangisini giysem?" oylaması.
class Polls extends Table with Syncable {
  TextColumn get title => text()();
  DateTimeColumn get closesAt => dateTime()();
  BoolColumn get anonymous => boolean().withDefault(const Constant(true))();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get options => text().withDefault(const Constant('[]'))(); // snapshot
}

class Votes extends Table with Syncable {
  TextColumn get pollId => text()();
  TextColumn get optionId => text()();
  /// Oy veren anahtarı; (pollId, voterKey) benzersiz: tek oy.
  TextColumn get voterKey => text()();
}

/// Mağaza aboneliği hakları (sunucu doğrulamasının yerel önbelleği).
class SubscriptionEntitlements extends Table with Syncable {
  TextColumn get productId => text()();
  TextColumn get status => text()(); // active/grace/expired/pending/refunded
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get verifiedAt => dateTime().nullable()();
  TextColumn get source => text().withDefault(const Constant('play'))();
}

/// Sunucu AI kota durumu (yerel önbellek; yetkili kaynak sunucudur).
class AiUsages extends Table with Syncable {
  TextColumn get feature => text()(); // chat/recognize/suggest/try_on
  TextColumn get periodKey => text()(); // 2026-12
  IntColumn get used => integer().withDefault(const Constant(0))();
  IntColumn get quota => integer().withDefault(const Constant(0))();
  DateTimeColumn get resetsAt => dateTime().nullable()();
}

/// Senkron kuyruğu: idempotent işlem kimliği, tekrar deneme ve geri çekilme.
class SyncQueue extends Table with Syncable {
  TextColumn get entityTable => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()(); // upsert/delete
  TextColumn get opId => text().unique()();
  TextColumn get payload => text().withDefault(const Constant('{}'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
}

class SyncConflicts extends Table with Syncable {
  TextColumn get entityTable => text()();
  TextColumn get entityId => text()();
  TextColumn get localJson => text()();
  TextColumn get remoteJson => text()();
  TextColumn get fields => text().withDefault(const Constant('[]'))();
  TextColumn get status => text().withDefault(const Constant('open'))();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
}

/// Açık rızalar: bulut yedekleme, AI, sanal deneme, konum, öğrenme...
/// Rıza geri alındığında yeni işlem başlatılmaz.
class ConsentRecords extends Table with Syncable {
  TextColumn get kind => text()();
  BoolColumn get granted => boolean()();
  DateTimeColumn get atUtc => dateTime()();
  TextColumn get version => text().withDefault(const Constant('1'))();
}

/// Sanal deneme işleri (sağlayıcı olmadan oluşturulmaz).
class TryOnJobs extends Table with Syncable {
  TextColumn get garmentIds => text().withDefault(const Constant('[]'))();
  TextColumn get userPhotoPath => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('queued'))();
  TextColumn get providerJobId => text().nullable()();
  TextColumn get resultPath => text().nullable()();
  BoolColumn get quotaRefunded => boolean().withDefault(const Constant(false))();
  TextColumn get error => text().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
}

/// Stil sohbeti geçmişi (yerel).
class AiChatMessages extends Table with Syncable {
  TextColumn get role => text()(); // user/assistant/system
  TextColumn get body => text()();
  TextColumn get garmentIds => text().withDefault(const Constant('[]'))();
  TextColumn get status => text().withDefault(const Constant('ok'))();
}

/// Hava durumu önbelleği (sağlayıcı, veri zamanı ve yer bilgisiyle).
class WeatherCache extends Table with Syncable {
  TextColumn get placeKey => text()();
  TextColumn get localDate => text()();
  TextColumn get provider => text()();
  TextColumn get data => text()();
  DateTimeColumn get fetchedAt => dateTime()();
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
  // V2
  SuggestionFeedbacks,
  Trips,
  PackingItems,
  Inspirations,
  JournalEntries,
  BodySizes,
  Challenges,
  DisposalRecords,
  Capsules,
  CapsuleItems,
  FamilyMembers,
  Invitations,
  Polls,
  Votes,
  SubscriptionEntitlements,
  AiUsages,
  SyncQueue,
  SyncConflicts,
  ConsentRecords,
  TryOnJobs,
  AiChatMessages,
  WeatherCache,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  // Üretim veritabanını açmak için: database_open.dart → openAppDatabase().
  // (Bu dosya yalnız drift'e bağlıdır; şema araçları Flutter'ı çözümlemez.)

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (m, from, to) async {
          // Adım adım; her adım yalnız ekleme yapar (V1 verisi korunur).
          // Testler: test/drift/schema_migration_test.dart, test/drift/app/.
          if (from < 2) await _v1ToV2(m);
          if (from < 3) await _v2ToV3();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Şema 1 → 2: yeni tablolar + mevcut tablolara varsayılanlı sütunlar.
  Future<void> _v1ToV2(Migrator m) async {
    for (final c in <(TableInfo, GeneratedColumn)>[
      (userPrefs, userPrefs.avoidedColors),
      (userPrefs, userPrefs.favoriteMaterials),
      (userPrefs, userPrefs.avoidedMaterials),
      (userPrefs, userPrefs.sizeSystem),
      (userPrefs, userPrefs.lengthUnit),
      (userPrefs, userPrefs.weightUnit),
      (userPrefs, userPrefs.temperatureUnit),
      (userPrefs, userPrefs.country),
      (userPrefs, userPrefs.homeCity),
      (userPrefs, userPrefs.learningEnabled),
      (userPrefs, userPrefs.ruleStrictness),
      (wardrobes, wardrobes.kind),
      (wardrobes, wardrobes.note),
      (wardrobes, wardrobes.sortOrder),
      (garments, garments.material),
      (garments, garments.careSymbols),
      (garments, garments.careNote),
      (garments, garments.archiveReason),
      (garments, garments.sizeSystem),
      (outfits, outfits.occasion),
      (outfits, outfits.mood),
      (outfits, outfits.pieceHash),
      (outfits, outfits.parentOutfitId),
      (calendarPlans, calendarPlans.occasion),
      (calendarPlans, calendarPlans.weatherSnapshot),
    ]) {
      await m.addColumn(c.$1, c.$2);
    }
    for (final t in <TableInfo>[
      suggestionFeedbacks, trips, packingItems, inspirations, journalEntries,
      bodySizes, challenges, disposalRecords, capsules, capsuleItems,
      familyMembers, invitations, polls, votes, subscriptionEntitlements,
      aiUsages, syncQueue, syncConflicts, consentRecords, tryOnJobs,
      aiChatMessages, weatherCache,
    ]) {
      await m.createTable(t);
    }
    await _createIndexes();
  }

  /// Şema 2 → 3 (V3 performans): yalnız indeks eklenir; veri ve sütunlar
  /// değişmez. Ölçüm: test/perf/wardrobe_benchmark_test.dart,
  /// docs/v3-performance-report.md. Geri alma: indeksler DROP INDEX ile
  /// silinebilir (veri kaybı olmaz).
  Future<void> _v2ToV3() => _createIndexes();

  Future<void> _createIndexes() async {
    const stmts = [
      'CREATE INDEX IF NOT EXISTS idx_garments_owner ON garments(owner_id, deleted_at)',
      'CREATE INDEX IF NOT EXISTS idx_photos_garment ON garment_photos(garment_id)',
      'CREATE INDEX IF NOT EXISTS idx_outfit_items_outfit ON outfit_items(outfit_id)',
      'CREATE INDEX IF NOT EXISTS idx_plans_owner_date ON calendar_plans(owner_id, local_date)',
      'CREATE INDEX IF NOT EXISTS idx_wear_garment ON wear_events(garment_id)',
      'CREATE INDEX IF NOT EXISTS idx_shopping_owner ON shopping_items(owner_id)',
      // V2
      'CREATE INDEX IF NOT EXISTS idx_outfits_hash ON outfits(owner_id, piece_hash)',
      'CREATE INDEX IF NOT EXISTS idx_feedback_hash ON suggestion_feedbacks(owner_id, piece_hash)',
      'CREATE INDEX IF NOT EXISTS idx_packing_trip ON packing_items(trip_id)',
      'CREATE INDEX IF NOT EXISTS idx_journal_owner_date ON journal_entries(owner_id, local_date)',
      'CREATE INDEX IF NOT EXISTS idx_capsule_items ON capsule_items(capsule_id)',
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_vote_once ON votes(poll_id, voter_key)',
      'CREATE INDEX IF NOT EXISTS idx_sync_status ON sync_queue(status, next_attempt_at)',
      // V3 (şema 3): ölçülen sıcak yollar
      'CREATE INDEX IF NOT EXISTS idx_garments_owner_created ON garments(owner_id, deleted_at, created_at)',
      'CREATE INDEX IF NOT EXISTS idx_wear_owner_garment ON wear_events(owner_id, deleted_at, garment_id)',
      'CREATE INDEX IF NOT EXISTS idx_outfits_owner_updated ON outfits(owner_id, deleted_at, updated_at)',
      'CREATE INDEX IF NOT EXISTS idx_sync_entity ON sync_queue(entity_table, entity_id, status)',
      // Artımlı senkron taraması (owner_id = ? AND updated_at > ?)
      'CREATE INDEX IF NOT EXISTS idx_garments_sync ON garments(owner_id, updated_at)',
      'CREATE INDEX IF NOT EXISTS idx_wear_sync ON wear_events(owner_id, updated_at)',
      'CREATE INDEX IF NOT EXISTS idx_outfit_items_sync ON outfit_items(owner_id, updated_at)',
      'CREATE INDEX IF NOT EXISTS idx_plans_sync ON calendar_plans(owner_id, updated_at)',
    ];
    for (final s in stmts) {
      await customStatement(s);
    }
  }
}
