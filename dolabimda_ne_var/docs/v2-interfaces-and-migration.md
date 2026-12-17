# V2'de bağlanacak servisler: arayüzler ve migration planı

V1'de tasarım, rotalar, ekran iskeletleri ve servis sözleşmeleri sabitlenmiştir. V2'de **yalnızca** servis/veri bağlantısı eklenir ve `lib/app/screen_map.dart` eşlemesine yeni ekranlar eklenip `FeatureDef.implementedIn` güncellenir; rota adları, deep link'ler, menü sırası ve kart ölçüleri değişmez.

## Etkinleştirme mekanizması

1. Özelliğin kodu yazılır ve `featureDefs` içinde `implementedIn: 2` yapılır.
2. `kCurrentProductVersion = 2` ile yayınlanır. Sunucu bayrağı (`RemoteFlags.enabled`) yalnızca kodu bulunan özelliği erken açabilir; `RemoteFlags.disabled` kesinti durumunda `temporarilyUnavailable` gösterir (Yakında değil).
3. Uzak yapılandırma başarısızsa güvenli yerel varsayılanlar (`RemoteFlags.empty`) kullanılır.
4. Golden testler: V1 referanslarıyla aynı aktif ekranlar karşılaştırılır.

## Servis arayüzleri (V2)

| Arayüz | V1 durumu | V2 uygulaması |
|---|---|---|
| `AuthService` (`core/auth`) | Firebase Auth — aktif | Aynı; App Check eklenir |
| `SyncService` (yeni, `core/network`) | Yok; tablolarda `revision`, `deleted_at`, `owner_id` hazır | Firestore `users/{uid}/…` ile çift yönlü senkron; `SyncQueue`/`Conflict` tabloları; son yazan kazanır değil, alan bazlı birleştirme + kullanıcıya çakışma ekranı |
| `PhotoCloudStore` | Yok; fotoğraflar yerelde, `content_hash` hazır | Storage `users/{uid}/photos/` (kural hazır), yalnızca kullanıcı bulut onayı verdiyse |
| `WeatherProvider` | Yok | Arayüz: `Future<Forecast> forecast(LatLng? approx, DateTime day)`; sağlayıcı backend üzerinden (anahtar sunucuda), konum isteğe bağlı/yaklaşık |
| `AiStylistService` | Yok | Cloud Functions/Cloud Run proxy; kullanıcıya ait fotoğraf/dolap verisi yalnızca **AI onayı** ile ve en az alanla gönderilir; `AIUsage` kota tablosu; API anahtarı yalnızca sunucuda |
| `TryOnService` | Yok (Yakında) | Sunucu taraflı model; Premium kota; çocuk/aile alt profillerinde kapalı |
| `BillingService` | Yok (Premium Yakında) | Google Play Billing / StoreKit; **sunucu tarafı hak doğrulama** (`SubscriptionEntitlement`); takipçi/beğeni/oy satın alınamaz |
| `PushService` | Yok (yalnız yerel bildirim) | FCM; izin yalnızca ihtiyaç anında |
| `SocialRepository` (`features/style_world/data`) | `DisabledSocialRepository` — her çağrı hata verir | Firestore + Functions; public/private sınırı; moderasyon kuyruğu |

## Veritabanı migration planı (şema 1 → 2)

Yeni tablolar (V2): `family_members`, `invitations`, `style_profiles`, `suggestion_feedback`, `trips`, `packing_items`, `inspirations`, `polls`, `votes`, `analyses`, `subscription_entitlements`, `ai_usage`, `sync_queue`, `sync_conflicts`, `journal_entries`, `body_sizes`, `challenges`, `disposal_records`, `garment_locations`.

Mevcut tablolara eklemeler (hepsi nullable veya varsayılanlı; veri kaybı yok):
- `garments.location_id` (nullable) — çoklu fiziksel konum; mevcut `location` metni korunur ve ilk açılışta konum kaydına dönüştürülür.
- `garments.member_id` (nullable) — aile üyesi; boşsa hesabın kendisi.
- `wardrobes.member_id` (nullable).
- `calendar_plans.weather_snapshot` (JSON, varsayılan `{}`).
- `outfits.mood`, `outfits.occasion` (nullable).

Adımlar (uygulandı):
1. `schemaVersion = 2`; `onUpgrade` içinde `_v1ToV2`: yeni sütunlar `addColumn`, 22 yeni tablo `createTable`, ardından indeksler.
2. Şema anlık görüntüsü: `drift_schemas/app/schema_v2.sql` (canlı `sqlite_master` ile birebir karşılaştırılır; güncellemek için `UPDATE_SCHEMA=1 flutter test test/drift/schema_migration_test.dart`). `drift_dev make-migrations` bu ortamda takıldığı için SQL anlık görüntüsü kullanılır.
3. `test/drift/v1_to_v2_migration_test.dart`: `drift_schema_v1.json` içindeki gerçek V1 SQL'iyle ham bir V1 veritabanı kurulur ve V1 verisi eklenir. Ardından V2 ile açılır ve şunlar doğrulanır:
   - kayıtlar, giyilme sayıları ve fotoğraf yolları korunur;
   - varsayılanlar uygulanır;
   - geçirilen şema, sıfırdan kurulan şemayla aynıdır;
   - geçiş tekrar çalışmaz;
   - tek oy kısıtı uygulanır.
4. Senkron ilk yükleme: yerel `owner_id = uid` satırları yalnız `cloud_backup` rızasıyla buluta gider. Misafir verisi aktarılmadan buluta gönderilmez.
5. Geri dönüş / yedek planı:
   - Geçiş yalnız ekleme yapar (sütun ve tablo ekler, silmez).
   - V1 istemcisi V2 veritabanını açmaz (sürüm düşürme desteklenmez).
   - Kullanıcı güncellemeden önce Profil › Gizlilik › dışa aktarma ile yedek alabilir; V2'de bu dosya `/wardrobe/import` ile geri yüklenir.

Gerçekleşen tablo listesi `database.dart` içindedir. Plandaki `style_profiles`
ve `garment_locations` ayrı tablolar yerine şu şekilde uygulandı:

- `user_prefs` V2 sütunları;
- `wardrobes` (`kind`: dolap, ev veya saklama).

## Bulut veri modeli (V2, özet)

```
users/{uid}                       hesap belgesi (locale, consents, schemaVersion)
users/{uid}/wardrobes/{id}
users/{uid}/garments/{id}         ownerId == uid zorunlu
users/{uid}/outfits/{id}
users/{uid}/plans/{id}
posts/{postId}                    yalnız backend yazar; okuma: public + approved
posts/{postId}/likes/{uid}        idempotent (belge kimliği = uid)
```

Kurallar `firebase/firestore.rules` içinde deny-by-default olarak hazırdır ve `firebase/rules-tests` ile test edilir.

## Stil Dünyası (V2) yayın kapısı

Topluluk kuralları, yaş kontrolü, çocuk/aile alt profillerinde sosyal paylaşım ve sanal deneme kapalı, şikâyet/engelleme, otomatik + insan moderasyon kuyruğu, itiraz/kaldırma, moderatör RBAC ve denetim kaydı, kademeli yaptırım tamamlanmadan ve mağaza UGC koşulları sağlanmadan Stil Dünyası **açılmaz**. Direkt mesajlaşma kapsam dışıdır.
