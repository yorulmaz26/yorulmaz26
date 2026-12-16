# Yerel veritabanı şeması (Drift/SQLite) — şema 1 (V1)

Kaynak: `lib/core/persistence/database.dart` · Kayıtlı döküm: `drift_schemas/app/drift_schema_v1.json` · Test: `test/drift/schema_migration_test.dart`

## Genel kurallar

- Her tabloda ortak alanlar (`Syncable`): `id` (UUID v4, birincil anahtar), `owner_id`, `created_at`, `updated_at` (UTC), `deleted_at` (yumuşak silme/tombstone), `revision` (V2 senkron çakışma çözümü).
- `owner_id`: oturum açmış kullanıcının Firebase UID'si veya cihazın misafir kimliği (`guest-<uuid>`). **Tüm sorgular owner_id ile sınırlandırılır**; farklı hesaplar arasında veri sızmaz. Yerleşik kategoriler `system` sahiplidir.
- Para: `*_minor` (kuruş/cent, tamsayı) + ISO 4217 `currency`. Fiyat bilinmiyorsa `NULL` (toplamlara dahil edilmez).
- Tarih: anlık olaylar UTC `DateTime`; takvim günleri **yerel gün anahtarı** `yyyy-MM-dd` (`local_date`) — saat dilimi değişse de plan günü kaymaz.
- Fotoğraflar dosya olarak uygulama belgeler dizininde (`photos/<owner>/<uuid>.jpg` + `_t.jpg` küçük resim); veritabanında yalnızca **göreli yol**, boyut, bayt ve `content_hash` (SHA-256, mükerrer önleme). EXIF (konum dahil) kayıt sırasında temizlenir.
- JSON alanları (`colors`, `seasons`, `occasions`, `snapshot`, `draft`…) metin olarak saklanır.
- Tarih/saat değerleri ISO-8601 metin olarak saklanır (`store_date_time_values_as_text`).

## Tablolar

| Tablo | Amaç | Önemli alanlar |
|---|---|---|
| `user_prefs` | Sahip başına stil profili | gender_pref, look_profile, look_density, style_tags, favorite_colors, top/bottom/shoe_size, currency |
| `wardrobes` | Dolap (V1'de tek varsayılan) | name, is_default |
| `categories` | Yerleşik (`builtin_key`) ve özel (`name`) kategoriler | parent_id, slot (top/bottom/onePiece/outer/shoes/accessory), sort_order |
| `garments` | Kıyafet | wardrobe_id, category_id, subcategory_id, name, colors, pattern, brand, size, seasons, occasions, price_minor, currency, purchase_date, status (clean/dirty/laundry/repair), location, favorite, note, archived, no_photo |
| `garment_photos` | Fotoğraf metadata | garment_id, file_path, thumb_path, width, height, bytes, is_primary, background_removed, content_hash |
| `outfits` | Kombin | name, favorite, note, source (manual/suggested/copy), seasons |
| `outfit_items` | Kombin parçası | outfit_id, garment_id (nullable), slot, position, **snapshot** (silinen kıyafet geçmişi bozmasın) |
| `calendar_plans` | Takvim planı | outfit_id, local_date, status (planned/worn), remind_at_utc, notification_id, outfit_snapshot |
| `wear_events` | Giyilme kaydı | garment_id, outfit_id, plan_id, local_date, worn_at_utc, **dedupe_key UNIQUE** (aynı onayın tekrarı mükerrer üretmez) |
| `shopping_items` | Alışveriş listesi | name, kind (need/want), category_id, est_price_minor, currency, priority, note, bought, bought_at, transferred_garment_id |
| `care_events` | Durum geçiş/bakım günlüğü | garment_id, from_status, to_status, at_utc |
| `notification_preferences` | Yerel hatırlatma tercihi | channel, enabled, minute_of_day |
| `inbox_notifications` | Uygulama içi bildirim merkezi | kind, title_key, body_key, args, route, read_at |
| `import_queue_items` | Toplu ekleme kuyruğu (uygulama kapanınca devam) | batch_id, source_path, status, draft, error, position |

İndeksler: `idx_garments_owner`, `idx_photos_garment`, `idx_outfit_items_outfit`, `idx_plans_owner_date`, `idx_wear_garment`, `idx_shopping_owner`.

## Giyilme sayısı

Giyilme sayısı alan olarak tutulmaz; `wear_events` üzerinden hesaplanır. `dedupe_key` biçimleri:
- Plan onayı: `plan:<planId>:<garmentId>`
- Plansız "bugün giydim": `outfit:<outfitId>:<yyyy-MM-dd>:<garmentId>`

## Silme

- Kıyafet silme yumuşaktır (`deleted_at`). Kombin parçaları silme anındaki anlık görüntüyü taşıdığından geçmiş bozulmaz; kombinlerde kullanılan kıyafetin küçük resmi korunur, büyük fotoğraf dosyası silinir.
- "Yerel veriyi sil" sahibin tüm satırlarını ve `photos/<owner>` dizinini kalıcı olarak siler.

## Migration

`schemaVersion = 1`. Her şema değişikliğinde: `schemaVersion` artırılır → `dart run drift_dev make-migrations` → `onUpgrade` adımları yazılır → üretilen adım adım migration testleri çalıştırılır. Planlanan V2 tabloları ve adımları: [`v2-interfaces-and-migration.md`](v2-interfaces-and-migration.md).
