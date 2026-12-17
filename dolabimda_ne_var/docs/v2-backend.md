# V2 backend (Cloud Functions) — kurulum, durum ve sınırlar

Kaynak: `firebase/functions` (TypeScript, Node 22, firebase-functions v2,
firebase-admin, bölge `europe-west1`). Veri modeli ve kurallar için
`docs/v2-cloud-model.md` tek kaynaktır.

Depoda **hiçbir anahtar yoktur**. AI anahtarı yalnızca Secret Manager'da,
Play doğrulaması fonksiyonun varsayılan servis hesabıyla (ADC) yapılır.

## Fonksiyonlar

| Fonksiyon | Tür | Kimlik bilgisi olmadan |
|---|---|---|
| `verifyPurchase`, `restorePurchases` | callable | `failed-precondition: billing_not_configured` |
| `playRtdn` | Pub/Sub (`play-rtdn`), yeniden denemeli | token bağlı değilse işlem yapmaz |
| `styleChat` | callable | rıza yoksa `ai_consent_required`; sağlayıcı yoksa `unavailable: ai_not_configured` (kota harcanmaz) |
| `createTryOnJob`, `cancelTryOnJob`, `deleteTryOnResult` | callable | `unavailable: tryon_not_configured` (iş ve kota oluşmaz) |
| `processTryOnJob` | Firestore tetikleyici | — |
| `sweepTryOnJobs` | 15 dk zamanlanmış: takılan işler → `failed` + kota iadesi; süresi dolan sonuçlar silinir | — |
| `weatherForecast` | callable, Open-Meteo (anahtarsız) | `WEATHER_PROVIDER` varsayılan boş → `weather_not_configured`; ticari lisans alınınca `open-meteo` yapılır |
| `createFamily`, `inviteMember`, `acceptInvitation`, `revokeInvitation`, `removeMember`, `transferOwnership`, `leaveFamily`, `setCoupleConsent` | callable | çalışır |
| `closeExpiredPolls` (10 dk), `onPollClosed` | zamanlanmış / tetikleyici | çalışır |
| `deleteAccount` | callable, son 5 dk içinde giriş zorunlu | çalışır |
| `refreshCapabilities` (admin claim), `refreshCapabilitiesDaily` | callable / günlük | çalışır |

Tüm callable'lar `enforceAppCheck` ile korunur (`ENFORCE_APP_CHECK`, varsayılan
`true`; yalnızca `functions/.env.local` emülatörde kapatır).

## Parametreler ve gizli anahtarlar

`firebase/functions/.env.<projectId>` (gizli olmayan) dosyasına yazılır;
dağıtımda CLI eksikleri sorar.

| Ad | Tür | Açıklama |
|---|---|---|
| `PLAY_PACKAGE_NAME` | string | Android paket adı (`com.magiclumos.dolabimda_ne_var`) |
| `PREMIUM_PRODUCT_IDS` | string | Premium veren abonelik ürün kimlikleri, virgülle |
| `AI_PROVIDER` | string | `anthropic` veya boş (kapalı) |
| `AI_MODEL` | string | Sağlayıcının model kimliği; boşsa AI kapalı |
| `AI_API_KEY` | **secret** | `firebase functions:secrets:set AI_API_KEY` |
| `AI_RATE_PER_MINUTE` | int | Kullanıcı başı dakikalık istek sınırı (varsayılan 6) |
| `TRYON_PROVIDER` | string | Sanal deneme bağdaştırıcısının adı; **depoda bağdaştırıcı yok** |
| `TRYON_RETENTION_DAYS` | int | Sonuç görselinin saklanma süresi (varsayılan 7 gün) |
| `TRYON_TIMEOUT_MINUTES` | int | İş zaman aşımı (varsayılan 10) |
| `WEATHER_PROVIDER` | string | `open-meteo` veya boş (kapalı) |
| `ENFORCE_APP_CHECK` | bool | Varsayılan `true` |

Kota değerleri `config/quotas` belgesinden okunur (yönetici yazar); belge
yoksa koddaki güvenli varsayılanlar kullanılır:

| Özellik | Ücretsiz (gün/ay) | Premium (gün/ay) |
|---|---|---|
| `chat` | 5 / 30 | 40 / 600 |
| `tryOn` | 1 / 3 | 5 / 40 |
| `recognition` | 10 / 60 | 60 / 1200 |

Cihaz içi ücretsiz işlemler sunucu kotası tüketmez. Premium yalnızca
`users/{uid}/entitlements` içindeki, sunucunun yazdığı, süresi geçmemiş
`active == true` kayıtlardan belirlenir.

## Yetenek belgesi (`config/capabilities`)

Uygulama bulut özelliklerinin görünürlüğünü bu belgeden okur:
`{ai, tryOn, billing, weather, cloudSync, family, polls, updatedAt}`.
Değerler **gerçek yapılandırmadan** hesaplanır (`src/lib/capabilities.ts`).
Sağlayıcısı olmayan bayrak asla `true` olmaz:

- `ai`: `AI_PROVIDER` desteklenen bir sağlayıcı **ve** `AI_MODEL` dolu **ve** `AI_API_KEY` mevcut.
- `billing`: `PLAY_PACKAGE_NAME` **ve** en az bir `PREMIUM_PRODUCT_IDS`.
- `tryOn`: `TRYON_PROVIDER` depoda gerçekten bulunan bir bağdaştırıcıya karşılık geliyor (şu an hiçbiri yok, yani hep `false`).
- `weather`: `WEATHER_PROVIDER` bulunan bir bağdaştırıcı (`open-meteo`).
- `cloudSync`, `family`, `polls`: fonksiyonlar dağıtılmışsa `true`.

Yazma yolları:
1. Dağıtımdan sonra: `cd firebase/functions && npm run capabilities -- <projectId>`
   (ADC; parametreleri `.env`/`.env.<projectId>`'den, anahtarın varlığını Secret
   Manager'dan, dağıtımı Cloud Functions API'den okur).
2. `refreshCapabilities` callable (yalnız `admin: true` custom claim).
3. `refreshCapabilitiesDaily`: canlı parametrelerle günde bir kez yeniden yazar.

## Kurulum adımları

1. Blaze planı, Firestore (yerel bölge), Storage, Authentication, App Check
   (Play Integrity / App Attest) etkin.
2. `cd firebase/functions && npm ci && npm test`.
3. `.env.<projectId>` dosyasını yukarıdaki tabloyla doldur; AI kullanılacaksa
   `firebase functions:secrets:set AI_API_KEY`.
4. `cd firebase && firebase deploy --only functions,firestore,storage`.
5. `npm run capabilities -- <projectId>`.

### Google Play Billing

1. Play Console → Monetize → Subscriptions: aylık/yıllık ürünleri oluştur;
   kimlikleri `PREMIUM_PRODUCT_IDS`'e yaz. **Fiyatlar mağazadan okunur;** kodda fiyat yok.
2. Play Console → Users and permissions: fonksiyonların servis hesabına
   (`<project>@appspot.gserviceaccount.com` veya Functions'ın çalışma hesabı)
   "View financial data" ve "Manage orders and subscriptions" yetkisini ver.
3. Google Cloud'da **Google Play Android Developer API**'yi etkinleştir.
4. RTDN: Pub/Sub konusu `play-rtdn` oluştur; `google-play-developer-notifications@system.gserviceaccount.com`
   hesabına Publisher yetkisi ver; Play Console → Monetization setup'ta konuyu gir.
5. İstemci, satın alma tokenını `verifyPurchase`'e gönderir. Sunucu durumu
   doğrular, gerekiyorsa acknowledge eder ve token'ı tek bir hesaba bağlar
   (`purchaseTokens/{sha256}`): başka hesapta kullanılan token reddedilir.

Durum eşlemesi: `ACTIVE`/`IN_GRACE_PERIOD` → erişim var; `CANCELED` → süre
sonuna kadar erişim var; `ON_HOLD`, `PAUSED`, `PENDING`, `EXPIRED`, iade/iptal
(`SUBSCRIPTION_REVOKED`, voided purchase) → erişim yok. Premium kapanınca
kayıtlar silinmez; yalnızca yeni ücretli işlem durur.

### AI sağlayıcısı

`AI_PROVIDER=anthropic` için Messages API kullanılır. Gönderilen veri en az
düzeydedir: kullanıcının metni, dil ve silinmemiş kıyafetlerin yalnızca
`id/kategori/renk/mevsim/desen/malzeme` alanları (fotoğraf, not, fiyat yok).
Dolap verisi JSON veri bloğu olarak gönderilir; sistem talimatı veri içindeki
talimatların uygulanmamasını söyler. Model çıktısı şema ile doğrulanır,
kullanıcıya ait olmayan her `garmentId` atılır; geçersiz çıktıda bir kez yeniden
denenir, sonra `local_fallback` döner ve kota iade edilir. Sağlayıcının veri
işleme/saklama koşulları (eğitimde kullanmama, saklama süresi) hesabı açan
tarafından sözleşmede doğrulanmalıdır; bu depo bunu doğrulamış sayılmaz.

### Sanal deneme

Depoda sağlayıcı bağdaştırıcısı **yoktur**. Sözleşmeli bir sağlayıcı seçildiğinde
`src/tryon.ts` içindeki `adapters` eşlemesine `TryOnProvider` uygulaması eklenir
ve `src/scripts/capabilities.ts` içindeki `TRYON_ADAPTERS` listesi güncellenir
(bir test bu iki listenin eşleştiğini denetler). O zamana kadar özellik kapalıdır.

### Hava durumu ve lisans

Open-Meteo anahtarsızdır. **Ücretsiz katmanı ticari olmayan kullanım içindir;**
ticari yayında Open-Meteo'nun ücretli API planı (veya başka bir sağlayıcı)
gerekir. Konum ~0.1° (≈11 km) yuvarlanır; önbellek anahtarı yuvarlanmış konum
ve gündür (3 saat). Şehir adı yalnızca geokodlama için iletilir.

## Hesap silme ve saklama

`deleteAccount` (son 5 dk içinde giriş): çalışan deneme işleri iptal →
sahip olunan aileler (paylaşımlar, davetler ve dosyalarla) silinir, diğer
ailelerde üyelik ve paylaşımlar kaldırılır → kendi anketleri (oylar ve sonuçlarla)
ve başka anketlerdeki oyları silinir → satın alma token bağları silinir →
`users/{uid}` ağacı ve `users/{uid}/` Storage önekleri silinir → en son Auth
kaydı silinir (yarıda kalırsa kullanıcı tekrar deneyebilir).

Saklama istisnaları:
- Google Play sipariş ve abonelik kayıtları Google'da kalır (mağaza
  sorumluluğu); iptal kullanıcı tarafından Play'de yapılır.
- `processedEvents` olay kimlikleri kişisel veri içermez, idempotency için tutulur.
- `weatherCache` kişiye bağlı değildir (yuvarlanmış konum + gün).
- Cloud Logging kayıtları yalnızca kimlik/kod içerir (içerik yok) ve projenin
  log saklama süresine tabidir.

Sanal deneme girdileri ve sonuçları `TRYON_RETENTION_DAYS` sonunda silinir;
kullanıcı `deleteTryOnResult` ile hemen silebilir.

## Maliyet kontrolleri

- Günlük + aylık kota, Firestore transaction ile (yarış yok); başarısız işlem iade.
- Kullanıcı başına dakikalık hız sınırı (`users/{uid}/usage/rate_chat`).
- Devre kesici: arka arkaya 5 sağlayıcı hatasında 5 dk kapanır (`system/aiBreaker`); istemci yerel motora döner.
- Çıktı sınırları: en fazla 1500 token, en çok 5 kombin, 300 kıyafet bağlamı.
- `maxInstances: 10`; deneme işleri 10 dk zaman aşımı.
- Faturalandırma uyarıları Google Cloud Budget üzerinden ayrıca kurulmalıdır.

## Gerekli Firestore dizinleri

- Koleksiyon grubu `tryOnJobs`: (`status` ASC, `createdAt` ASC) ve (`status` ASC, `expiresAt` ASC).
- `polls`: (`closed` ASC, `expiresAt` ASC).
- Koleksiyon grubu `votes`: `voterUid` tek alan (koleksiyon grubu kapsamı).

## Yalnız backend'in kullandığı koleksiyonlar

`purchaseTokens`, `processedEvents`, `invitations`, `weatherCache`, `system`,
`users/{uid}/usage`, `users/{uid}/aiUsageLog`, `polls/{id}/results`. İstemci
kuralları bunlara erişim vermemelidir.

## Testler

- `npm test`: 35 birim testi (kota tüketme/iade/sınırlar, abonelik durum eşlemesi,
  AI çıktı şeması ve yabancı ID filtreleme, davet token hash/süre, idempotency,
  anket sayımı, konum yuvarlama, hız sınırı/devre kesici, aile rolleri, yetenek
  bayrakları, hesap silme yeniden giriş penceresi, tüm fonksiyonların yüklenmesi).
- `npm run test:emulator`: Auth + Firestore + Storage + Functions emülatöründe
  uçtan uca akış: aile oluşturma → davet → kabul → tekrar kabul reddi → yetkisiz
  davet reddi → yapılandırılmamış sağlayıcıların dürüst hata kodları → üyenin
  ayrılması → hesap silme.
- Gerçek Play, AI ve deneme sağlayıcılarıyla staging uçtan uca testi kimlik
  bilgisi gerektirir ve bu ortamda yapılmamıştır.
