# V2 bulut veri modeli (Firestore / Storage / Functions)

Bu belge istemci (Flutter), güvenlik kuralları (`firebase/firestore.rules`,
`firebase/storage.rules`) ve sunucu fonksiyonları (`firebase/functions`) için
tek kaynaktır. Kurallar deny-by-default'tur; burada yazmayan yol kapalıdır.

## İlkeler

- Yerel Drift veritabanı birincil kaynaktır; bulut, kullanıcının **açık yedekleme
  onayı** (`users/{uid}.consents.cloudBackup == true`) varsa kullanılır.
- Her senkron belgesi: `id`, `ownerId` (= uid), `revision` (int, her yazımda
  artar), `updatedAt` (sunucu zamanı), `deletedAt` (tombstone, null olabilir),
  `opId` (idempotent işlem kimliği, son yazımın).
- İstemci belge **silemez**; silme tombstone ile yapılır (cihazlar arası
  dirilmeyi önler). Fiziksel silme yalnızca hesap silme fonksiyonundadır.
- Güncellemede `revision` kesinlikle artmalıdır (eski revizyon yazımı reddedilir →
  istemci çakışma akışına girer).
- Sayaç, hak (entitlement), kota, oy sayısı ve iş durumu istemciden yazılmaz.

## Yollar

| Yol | Okuma | Yazma |
|---|---|---|
| `users/{uid}` | sahip | sahip; alanlar: `locale, createdAt, updatedAt, consents, schemaVersion, sync` |
| `users/{uid}/{col}/{id}` (`col` ∈ senkron koleksiyonları) | sahip (doğrulanmış) | sahip; `ownerId == uid`, revizyon artışı, silme yok |
| `users/{uid}/entitlements/{productId}` | sahip | yalnız backend |
| `users/{uid}/usage/{periodKey}` | sahip | yalnız backend (transaction) |
| `users/{uid}/tryOnJobs/{jobId}` | sahip | yalnız backend |
| `families/{fid}` | üye | yalnız backend (davet/kabul/iptal fonksiyonları) |
| `families/{fid}/shared/{itemId}` | üye | oluşturma: üye ve `ownerId == uid`; silme: öğenin sahibi veya owner/admin; güncelleme yok |
| `invitations/{tokenHash}` | yok | yalnız backend |
| `polls/{pollId}` | sahip veya davetli | oluşturma: sahip (geçerli alanlar, 2–4 seçenek, gelecekte bitiş); kapatma: sahip (`closed=true` dışında alan değişmez) |
| `polls/{pollId}/votes/{voterUid}` | sahip veya oy veren (anonimse sahip göremez: `voterUid` belge kimliği yerine sayımlar backend tarafından özetlenir) | oluşturma: davetli, süre dolmamış, belge kimliği = uid (tek oy), geçerli seçenek; güncelleme/silme yok |
| `processedEvents/{eventId}` | yok | yalnız backend (webhook idempotency) |
| `posts/**` | public + approved | yalnız backend (Stil Dünyası kapalı) |

Senkron koleksiyonları: `wardrobes, garments, outfits, outfitItems, plans,
wearEvents, careEvents, shopping, trips, packingItems, inspirations, journal,
bodySizes, challenges, disposals, capsules, capsuleItems, feedback, prefs`.

`families/{fid}` alanları: `kind` (`family` | `couple`), `members` (uid → rol:
`owner|admin|member|viewer`), `consents` (uid → bool; çift kombininde her iki
yetişkinin onayı), `createdAt`. Çocuk profilleri buluta çıkmaz (yerel alt profil).

`polls/{pollId}` alanları: `ownerId, title, options[] (2–4; her biri
{outfitSnapshotId, label}), invitees[] (uid), anonymous (bool), expiresAt,
closed, createdAt`. Kişisel fotoğraf varsayılan olarak ankete eklenmez.

## Storage

| Yol | Kural |
|---|---|
| `users/{uid}/photos/{photoId}` | sahip; jpeg/png/webp; < 8 MB |
| `users/{uid}/tryon/{jobId}/input.jpg` | sahip yazar/okur (rıza ve kota backend'de denetlenir); < 8 MB |
| `users/{uid}/tryon/{jobId}/result.jpg` | sahip okur; yalnız backend yazar |
| `families/{fid}/shared/{photoId}` | aile üyesi okur; üye yazar (dosya adı `uid_` önekli) |

## Callable fonksiyonlar (`europe-west1`)

| Fonksiyon | Görev | Sağlayıcı yoksa |
|---|---|---|
| `verifyPurchase` | Play Developer API ile abonelik doğrulama, `entitlements` yazımı, acknowledge | `failed-precondition: billing_not_configured` |
| `playRtdn` (Pub/Sub) | Yenileme/iptal/iade/grace olayları, `processedEvents` ile idempotent | — |
| `styleChat` | AI rızası + kota (transaction) → sağlayıcı → JSON şema doğrulama → yalnız kullanıcıya ait garmentId | `unavailable: ai_not_configured`, kota iade |
| `createTryOnJob` / `cancelTryOnJob` | Rıza, çocuk profili engeli, kota, iş kuyruğu, timeout/iade | `unavailable: tryon_not_configured` |
| `weatherForecast` | Sunucu anahtarıyla hava sağlayıcısı, yaklaşık konum | `unavailable: weather_not_configured` |
| `createFamily`, `inviteMember`, `acceptInvitation`, `revokeInvitation`, `removeMember`, `leaveFamily`, `setCoupleConsent` | Aile/çift üyelik | — |
| `deleteAccount` | Yakın zamanda giriş zorunlu; Firestore + Storage + üyelikler + anketler + işler + Auth silme | — |

Kota değerleri `config/quotas` (Remote Config / Firestore yönetici belgesi)
üzerinden yönetilir; kod içindeki varsayılanlar yalnızca yedektir.
