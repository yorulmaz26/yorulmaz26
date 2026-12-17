# 3. aşama — mimari, veri akışı ve API sözleşmesi

> Durum etiketleri: **[kod+test]** bu depoda uygulandı ve otomatik testli · **[kod]** uygulandı, gerçek servis/cihaz
> testi bekliyor · **[sizde]** sizin hesabınız/konsolunuz gerektirir (Firebase, Play Console, AI sağlayıcı anahtarı).

## 1. İlkeler (değişmez)

1. Uygulama hesap olmadan, çevrimdışı ve ücretsiz olarak 1. ve 2. aşamadaki her şeyi yapmaya devam eder.
2. Bulut varsayılan olarak **kapalı**; açık onayla, Google hesabıyla girişten sonra açılır.
3. AI varsayılan olarak **kapalı**; veri türü başına ayrı onay (başlık / metin / ruh hâli); yalnızca onaylanan alanlar gönderilir.
   Fotoğraf/ses/video bu sürümde AI'ya hiç gönderilmez.
4. Premium bittiğinde yerel veriye erişim hiç kısıtlanmaz; buluttaki veri silinmez, yalnızca yeni yükleme durur.
5. Mobil uygulamada sır yok: AI anahtarı ve Play servis hesabı yalnızca Cloud Functions'ta (Secret Manager).

## 2. Teknoloji seçimi ve gerekçe

| İhtiyaç | Seçim | Neden |
|---|---|---|
| Kimlik | Firebase Authentication + **Google ile giriş** (Credential Manager) | Parola saklamayız; kurtarma/2FA Google'da. E-posta+parola: sıfırlama, sızıntı, kaba kuvvet yükü getirir. |
| Meta veri | Cloud Firestore (europe-west1) | Kullanıcı başına alt koleksiyon + güvenlik kuralları ile izolasyon; çevrimdışı önbellek; ekip zaten kullanıyor. |
| Dosya | Cloud Storage for Firebase | Devam ettirilebilir yükleme (session URI), kural tabanlı erişim, Google yönetimli at-rest şifreleme (AES-256). |
| Sunucu mantığı | Cloud Functions 2. nesil (Node 22, TypeScript) | Satın alma doğrulama, RTDN, AI vekili, hesap silme. Tek kod tabanı; mikroservis yok. |
| Ödeme | Google Play Billing Library 9 + Play Developer API (subscriptionsv2) | Play'in zorunlu tuttuğu yol; doğrulama sunucuda. |
| AI | Anthropic Claude API, yalnızca Cloud Function üzerinden | Anahtar istemcide değil; kota, önbellek, zaman aşımı sunucuda. |

Ortamlar: `bugun-ne-oldu-staging` ve `bugun-ne-oldu-prod` (iki ayrı Firebase projesi) **[sizde]**. Kodda proje kimliği yoktur;
Android tarafı `google-services.json` dosyası varsa bulutu etkinleştirir, yoksa bulut menüsü "yapılandırılmadı" der.

## 3. Veri akışı

```
                     (yalnızca onayla, TLS 1.2+)
 Cihaz (Room + dosyalar) ──► Firestore  users/{uid}/...        ◄── kurallar: request.auth.uid == uid
        │                ──► Storage    users/{uid}/media/...  ◄── kurallar: sahip + tür + boyut + kota
        │                ──► Functions  verifyPurchase / aiGenerate / deleteAccount (callable, App Check önerilir)
        │                                   │            │
        │                                   │            └──► Claude API (yalnızca seçilen kayıt metinleri)
        │                                   └──► Play Developer API (satın alma doğrulama/onay)
 Google Play ──RTDN (Pub/Sub)──► Functions playRtdn ──► users/{uid}/private/entitlement
```

Telemetri (isteğe bağlı, varsayılan kapalı): yalnızca sabit olay adları (içerik yok) → Firebase Analytics; çökme raporu → Crashlytics.

## 4. Firestore veri modeli

| Yol | Yazan | İçerik |
|---|---|---|
| `users/{uid}` | istemci | `createdAt`, `cloudEnabledAt` |
| `users/{uid}/entries/{entryId}` | istemci | başlık, metin, `highlight`, `entryDate` (yyyy-MM-dd), `mood`, `isFavorite`, `createdAt`, `updatedAt`, `rev`, `deleted`, `serverUpdatedAt`, `media[]` (id, type, mime, durationMs, sizeBytes, file, thumb, order) |
| `users/{uid}/capsules/{id}` | istemci | kapsül alanları + `rev`, `deleted`, `serverUpdatedAt` |
| `users/{uid}/events/{id}`, `categories/{id}`, `links/{eventId_entryId}` | istemci | aynı desen |
| `users/{uid}/private/entitlement` | **yalnızca Functions** | `premium`, `state`, `productId`, `expiryTime`, `autoRenewing`, `quotaBytes` |
| `users/{uid}/private/usage` | **yalnızca Functions** | `storageBytes`, `aiMonth`, `aiCount` |
| `purchaseTokens/{sha256(token)}` | **yalnızca Functions** | `uid` — bir satın almanın tek hesaba bağlanması |

Taslaklar senkronlanmaz. Silinen kayıt **tombstone** olarak kalır (`deleted=true`, içerik boşaltılır).

## 5. Senkron protokolü **[kod+test: motor; kod: Firebase uygulaması]**

- **Giden kutusu:** Room v3'te SQLite tetikleyicileri her ekleme/güncelleme/silmede `sync_outbox(entityType, entityId, op, changedAt)` satırı yazar.
  Uzaktan gelen değişiklik uygulanırken `sync_control.applying=1` olduğundan tetikleyiciler susar (yankı döngüsü yok).
- **Kimlik = UUID:** belge kimliği yerel kimlikle aynıdır → yeniden deneme aynı belgeye yazar, **çift kayıt oluşmaz** (idempotent).
- **Sürüm:** her belgede `rev`. İstemci, son senkronda gördüğü `baseRev` ile işlem (transaction) içinde yazar:
  uzak `rev == baseRev` → `rev+1` yazılır; değilse **çakışma**.
- **Çakışma:** sessiz kazanan yok. İki sürüm `sync_conflicts` tablosuna alınır; kullanıcı "Bendekini tut / Diğerini tut / İkisini de tut (kopya)"
  seçer. Yalnızca bir taraf silmişse ve diğer taraf düzenlemişse yine çakışma sayılır (düzenleme kaybolmaz).
- **Çekme:** her koleksiyon için `serverUpdatedAt > imleç`; imleç yalnızca toplu uygulama başarıyla bitince ilerler.
- **Medya:** dosya adı UUID → `users/{uid}/media/{ad}` yolu idempotent. Yükleme oturum URI'si `media_uploads` tablosunda saklanır;
  bağlantı kesilirse kalan kısımdan devam edilir. İndirme tembel ve eksik dosya için yapılır.
- **Tetikleme:** "Şimdi yedekle" (herkes), otomatik WorkManager senkronu (Premium; yalnızca ağ + pil düşük değil).

## 6. Callable fonksiyon sözleşmeleri (`backend/functions/src`)

| Fonksiyon | Girdi | Çıktı / hata |
|---|---|---|
| `verifyPurchase` | `{productId, purchaseToken}` | `{entitlement}`; `failed-precondition` (token başka hesapta), `invalid-argument` |
| `aiGenerate` | `{task: SUMMARY\|YEAR_SUMMARY\|SEARCH\|TITLES\|SPELLING, consentVersion, query?, entries:[{id,date,title,text,mood?}]}` | `{items:[{text, sourceIds[]}], model, remaining}`; `permission-denied` (Premium/onay yok), `resource-exhausted` (kota), `deadline-exceeded` |
| `deleteAccount` | `{}` | `{status:"DELETED"}` — Firestore alt ağacı + Storage + usage + Auth kullanıcısı silinir |
| `playRtdn` (Pub/Sub) | Play bildirimi | entitlement güncellenir |
| `onMediaFinalize/Delete` (Storage tetikleyici) | — | `usage.storageBytes` güncellenir |

## 7. Premium ve kota

| | Ücretsiz | Premium |
|---|---|---|
| Yerel günlük, medya, PDF, istatistik, yedek ZIP | ✅ sınırsız | ✅ |
| Bulut: elle yedekleme/geri yükleme | ✅ 1 GB | ✅ 50 GB |
| Otomatik senkron, cihazlar arası senkron | — | ✅ |
| AI özet/arama/başlık/yazım önerisi | — | ✅ ayda 60 istek |
| Premium temalar | — | ✅ (bitince klasik temaya döner) |

Ürün kimlikleri (Play Console'da aynen tanımlanmalı **[sizde]**): abonelik `premium`, temel planlar `monthly`, `yearly`.
Fiyatlar kodda yok; `ProductDetails`'tan gelir. Kota aşıldığında hiçbir şey silinmez; yalnızca yeni yükleme reddedilir.

## 8. Hesap silme ve saklama

Uygulama içi (Profilim › Bulut › Hesabı sil) ve web (`backend/hosting/delete-account.html`, Play'in zorunlu tuttuğu bağlantı).
Silme anında Firestore + Storage + Auth kaydı kaldırılır; Google Cloud yedeklerinden en geç 30 gün içinde düşer (Firestore PITR 7 gün).
Abonelik iptali Play'den yapılır; uygulama bağlantı verir. Yerel veriler hesap silinince **silinmez** (kullanıcı ayrıca silebilir).

## 9. Geri alma planı

- Room v2 → v3 yalnızca ek tablo/tetikleyici ekler; v2 verisi değişmez. Açılıştan önce otomatik DB yedeği (2. aşama altyapısı) alınır.
- Bulut kodu `CloudConfig.isConfigured == false` ise tümüyle devre dışı → `google-services.json` olmadan derlenen sürüm 2. aşamayla aynı davranır.
- Functions sürümlenir; sorunlu dağıtımda `firebase deploy --only functions` ile önceki etikete dönülür. Kurallar `firebase deploy --only firestore:rules,storage` ile geri alınır.
- Staging'de migration + kural + fonksiyon testi geçmeden prod'a dağıtım yapılmaz (CI işi).
