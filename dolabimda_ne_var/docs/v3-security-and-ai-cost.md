# V3 — Güvenlik ve AI maliyet raporu

Kapsam: V3 sözleşmesindeki "V2 AI maliyet optimizasyonu" ve "Güvenlik"
maddeleri. Tarih: 2026-12-17. Bu rapor teknik denetimdir; **hukuki uygunluk
(KVKK/GDPR, mağaza politikaları) doğrulanmış değildir** — aşağıdaki kontrol
listesi yayıncının hukuk/uyum incelemesine girdi olarak hazırlanmıştır.

## 1. Özet

| Alan | Önce (V2) | V3 değişikliği | Kanıt |
|---|---|---|---|
| Aynı isteğin tekrar çalışması | Her istek sağlayıcıya gidiyor, kota düşüyordu | Normalleştirilmiş istek + dolap parmak izi + model + hava → SHA-256 anahtar; 6 saat önbellek (`users/{uid}/aiCache`). İsabet: sağlayıcı çağrısı yok, kota/bütçe düşmez | `v3security.test.ts` (anahtar, tazelik) |
| İstemci yeniden denemesi | Ağ kopması sonrası tekrar → çift kota | `requestId` + işaret belgesi; kota tüketimi ile **aynı transaction**. Biten istek yeniden oynatılır, süren istek `request_in_progress` | `decideRequest` testleri; emülatör akışı |
| Sanal deneme tekrar çağrısı | `consumeQuota` → `jobRef.create`: tekrar çağrıda kota düşüp iş oluşturma hatası | İş + kota + bütçe tek transaction; aynı `inputId` mevcut işi döndürür, ücretlendirmez | tsc + birim; sağlayıcı yokken emülatörde `tryon_not_configured` |
| Genel bütçe | Yok | Günlük üst sınır (`AI_DAILY_BUDGET_CENTS`), çağrı başına tahmini maliyet rezervi, başarısızlıkta iade; %50/%80/%100'de günde bir kez `ai.budget_threshold` WARNING logu; sınırda `unavailable/ai_budget_exhausted` → uygulama yerel motora düşer | `reserveBudget` testleri (eşik bir kez, sınır, iade) |
| Token / çözünürlük | `max_tokens` 1500, dolap verisi sınırsız (300 kayıt) | Çıkış `AI_MAX_OUTPUT_TOKENS`=900 (256–2048 aralığına kıstırılır); dolap verisi `AI_MAX_FACT_CHARS`=16 000 karakter; deneme girdisi uygulamada ≤1536 px JPEG, sunucuda ≤4 MB | `capFacts` testi; `tryon_input_test.dart` |
| Prompt injection | İstek JSON içinde; hava nesnesi istemciden **ham** modele gidiyordu; çıktıda bağlantı süzülmüyordu | Hava yalnız beyaz listeli sayılar + kısa kod; giysi alanları yalnız kısa, karakter kümesi sınırlı belirteçler (aşırı uzun → atılır, kesilmez); dil kodu doğrulanır; sistem istemi "REQUEST veridir" ve "URL yok" der; çıktıdan bağlantı/markdown/HTML/bidi karakterleri silinir; garmentId biçimi doğrulanır | 5 test (facts, weather, request, output, cap) |
| Dosya MIME/boyut | Deneme girdisi: jpeg/png/webp < 8 MB | Kural: yalnız `image/jpeg`, ≤ 4 MB; sunucu meta veri + **ilk baytlar (JPEG imzası)** + boyut kontrolü; uymayan dosya silinir | Kural testi + `checkTryOnInput` testi |
| Güvenli URL | Doğrulayıcı yoktu | `checkSafeHttpsUrl`: yalnız https, kimlik bilgisi yok, IP/yerel ağ/`localhost`/özel sonek yok, port yalnız 443, ≤2048, kontrol/boşluk/ters bölü yok, isteğe bağlı alan adı izin listesi. V3 marka/affiliate alanları açıldığında zorunlu | 17 kötü örnek + izin listesi testi |
| Erişim iptali | Yok | `revokeMySessions` (tüm cihazlarda çıkış); hassas çağrılar (`deleteAccount`, `exportMyData`, `transferOwnership`) iptalden önce verilmiş oturumu ve devre dışı hesabı reddeder (`session_revoked`) | `tokenRevoked` testi; emülatör akışı |
| Veri ihracı | Yalnız cihaz verisi (uygulama içi) | `exportMyData`: sunucudaki tüm kullanıcı ağacı + aile üyelikleri + anketler/oylar + dosya listesi → kullanıcının kendi Storage klasörüne JSON (yalnız sahibi okur, istemci yazamaz), 7 gün sonra silinir | Kural testi; emülatör akışı |
| Süresi dolan veri | — | `sweepExpiredData` (günlük): süresi dolan AI önbelleği/istek işaretleri ve eski ihraç dosyaları | tsc |
| Test hesapları | Yok | `scripts/cleanupTestAccounts.ts`: yalnız listede **ve** izinli test alan adında olan e-postalar; varsayılan kuru çalıştırma; gerçek projede `--confirm-project=<id>` şart; silme uygulama içi hesap silmeyle aynı yol | `selectTestAccounts`/`projectAllowed` testleri |
| App Check | Sunucu varsayılan `enforceAppCheck=true`, **istemci App Check'i hiç etkinleştirmiyordu** → üretimde tüm callable'lar reddedilirdi | `firebase_app_check` eklendi; sürümde Play Integrity / App Attest (DeviceCheck yedekli), hata ayıklamada debug sağlayıcı | analyze temiz; CI derlemesi |

## 2. Yetkilendirme denetimi (tüm callable'lar)

| Callable | Oturum | Ek kontrol |
|---|---|---|
| `styleChat` | `requireAuth` | AI rızası, oran sınırı, devre kesici, kota, bütçe, yalnız kendi dolabı (`ownerId == uid`) |
| `createTryOnJob` / `cancelTryOnJob` / `deleteTryOnResult` | `requireAuth` | rıza, çocuk profili kapalı, kendi giysisi, kendi yolu, MIME/boyut |
| `verifyPurchase` / `restorePurchases` | `requireAuth` | Play API doğrulaması, jeton↔hesap tekil bağı (hash), ürün izin listesi |
| `weatherForecast` | `requireAuth` | sağlayıcı lisansı yoksa kapalı |
| Aile/çift (8 callable) + `listMyFamilies` | `requireAuth` | rol matrisi; `transferOwnership` iptal kontrolü |
| `deleteAccount` | `requireAuth` | son 5 dk giriş + iptal kontrolü |
| `exportMyData` | `requireAuth` | iptal kontrolü; yalnız kendi verisi |
| `revokeMySessions` | `requireAuth` | — |
| `refreshCapabilities` | `requireAuth` | admin claim |

Tetikleyici/zamanlanmış işlevler (`processTryOnJob`, `sweep*`, `closeExpiredPolls`,
`onPollClosed`, `playRtdn`, `refreshCapabilitiesDaily`) istemciden çağrılamaz.
`playRtdn` Pub/Sub mesajlarını idempotency işaretiyle işler.

Firestore kuralları: varsayılan kapalı; `aiCache`, `aiRequests`, `aiUsageLog`
ve `system/**` istemciye tamamen kapalı (V3 kural testi). Storage: ihraç klasörü
yalnız sahibine okunur, istemci yazamaz.

## 3. Test kanıtı (bu ortamda çalıştırıldı)

| Paket | Komut | Sonuç |
|---|---|---|
| Functions birim | `cd firebase/functions && npm test` | **50/50** (V2: 35 + V3: 15) |
| Functions emülatör akışı | `npm run test:emulator` (auth, firestore, storage, functions) | **2/2** (aile + dürüst yapılandırılmamış sağlayıcılar + hesap silme; V3 ihraç + oturum iptali + silme) |
| Güvenlik kuralları | `cd firebase/rules-tests && npm test` | **31/31** (V2: 28 + V3: 3) |
| Uygulama (ilgili) | `flutter test test/features/ai_billing test/core` | **90/90** (deneme girdisi küçültme/EXIF silme 3 yeni test; `requestId` sözleşmesi) |
| `flutter analyze` (değişen dosyalar) | | temiz |

Gerçek sağlayıcı (AI, sanal deneme, Play Billing) **bu ortamda bağlı değildir**;
sağlayıcıya giden yol yalnız birim düzeyinde ve "yapılandırılmamış" dürüst
yanıtlarıyla emülatörde test edildi. Gerçek token tüketimi ve maliyet ölçülmedi.

## 4. Bağımlılık ve lisans taraması

**npm audit (functions, üretim bağımlılıkları):** 0 açık (info/low/moderate/high/critical = 0).
**rules-tests (yalnız geliştirme/test aracı, uygulamaya/sunucuya gitmez):** 27 açık
(1 critical `tar`, 11 high — hepsi `firebase-tools`/`firebase` JS SDK ağacında).
`npm audit fix` kırıcı olmayan düzeltme bulamadı; tümü majör sürüm yükseltmesi
gerektiriyor. Kilit dosyası değiştirilmedi. Öneri: ayrı bir bakım işinde
`firebase-tools` ve `@firebase/rules-unit-testing` majör sürüm yükseltmesi +
kural testlerinin yeniden çalıştırılması.
**Dart (`flutter pub get` / `pub outdated`):** güvenlik danışmanlığı, geri çekilmiş
veya terk edilmiş paket uyarısı yok.

Functions üretim ağacı: 212 paket — MIT 149, Apache-2.0 38, BSD-3-Clause 12,
ISC 9, BlueOak-1.0.0 1, 0BSD 1, BSD 1, `limiter` (paket meta verisinde yok,
LICENSE dosyası MIT metni). Kopyalayıcı (GPL/AGPL) lisans yok.

| Functions doğrudan | Sürüm | Lisans |
|---|---|---|
| firebase-admin | 14.7.0 | Apache-2.0 |
| firebase-functions | 7.4.1 | MIT |
| googleapis | 191.0.0 | Apache-2.0 |

| Uygulama doğrudan | Sürüm | Lisans (pub önbelleği LICENSE) |
|---|---|---|
| material_ui | 1.14.0 | BSD-3-Clause |
| flutter_riverpod | 3.5.0 | MIT |
| go_router | 18.2.1 | BSD-3-Clause |
| drift / drift_flutter | 2.36.0 / 0.3.1 | MIT |
| path_provider, path, intl, collection, crypto | — | BSD-3-Clause |
| uuid | 4.7.0 | MIT |
| image | 4.13.1 | MIT |
| image_picker | 1.2.4 | Apache-2.0 |
| image_cropper | 14.0.0 | BSD-3-Clause |
| firebase_core / auth / storage / cloud_firestore / cloud_functions | 5.3.0 / 7.2.0 / 14.2.0 / 7.3.0 / 7.2.0 | BSD-3-Clause |
| firebase_app_check (V3 yeni) | 0.5.3 | BSD-3-Clause |
| google_sign_in | 7.2.0 | BSD-3-Clause |
| flutter_local_notifications | 23.2.0 | BSD-3-Clause |
| timezone / flutter_timezone | 0.11.2 / 5.1.1 | BSD-2-Clause / Apache-2.0 |
| shared_preferences, share_plus, url_launcher, file_selector, connectivity_plus, in_app_purchase, speech_to_text | — | BSD-3-Clause |
| google_mlkit_subject_segmentation / image_labeling | 0.3.2 / 1.0.3 | MIT (eklenti); **ML Kit SDK'sı Google ML Kit Şartları'na tabidir** |

## 5. Yayıncının yapılandırması gerekenler (bu depoda yapılamaz)

1. **App Check:** Firebase konsolunda Android için Play Integrity, iOS için App
   Attest/DeviceCheck kaydı; debug derlemeleri için debug jetonu. Kayıt
   yapılmadan `ENFORCE_APP_CHECK=true` ile tüm bulut işlevleri reddedilir.
2. **Bütçe uyarısı:** Cloud Logging'de `jsonPayload.message="ai.budget_threshold"`
   için log tabanlı metrik + uyarı politikası (e-posta/kanal yayıncı seçer).
   Ayrıca Google Cloud faturalandırma bütçesi ve uyarıları.
3. **Maliyet tahminleri:** `AI_COST_CENTS_CHAT`, `AI_COST_CENTS_TRYON`,
   `AI_DAILY_BUDGET_CENTS` sağlayıcının güncel fiyat listesine ve seçilen modele
   göre ayarlanmalı (varsayılanlar: 1¢, 10¢, 500¢/gün — **ölçülmüş değil, yer tutucu
   tahmin**). Küçük/ucuz modelin seçimi `AI_MODEL` ile yapılır.
4. **Firestore TTL (isteğe bağlı, sweeper'a ek):**
   `gcloud firestore fields ttls update expiresAt --collection-group=aiCache --enable-ttl`
   (aynısı `aiRequests` için).
5. **Test hesabı temizliği:** sürüm öncesi
   `node lib/scripts/cleanupTestAccounts.js <proje> emails.txt --domains=<test alan adı>`
   (önce kuru çalıştırma), ardından `--apply --confirm-project=<proje>`.
6. Gizli anahtarlar yalnız Secret Manager'da (`AI_API_KEY`); depoda ve
   çıktılarda gizli anahtar yok (`.env.local` yalnız emülatör, boş sağlayıcılar).

## 6. KVKK / GDPR teknik kontrol listesi (hukuki onay değildir)

| Konu | Teknik durum |
|---|---|
| Veri en aza indirme | AI'ya yalnız kategori/renk/mevsim/desen/malzeme belirteçleri; ad, not, marka, fiyat, fotoğraf gönderilmez |
| Açık rıza, amaç ayrımı | AI ve sanal deneme rızaları ayrı (`consents.ai`, `consents.tryOn`); bulut yedekleme ayrı |
| Erişim / taşınabilirlik | Cihaz verisi uygulama içi ihraç; sunucu verisi `exportMyData` (istemci arayüz bağlantısı aşağıda "yapılmadı") |
| Silme | `deleteAccount` tüm ağaç + dosyalar + aile/anket izleri + Auth; ihraç dosyaları 7 gün, deneme sonuçları `TRYON_RETENTION_DAYS` (7) |
| Saklama süreleri | AI önbelleği 6 saat, istek işaretleri 24 saat, sweeper günlük |
| Loglar | `logEvent` yalnız kimlik/kod; istek metni, yanıt, fotoğraf loglanmaz; önbellek anahtarı karma |
| Veri bölgesi | Functions `europe-west1`; Firestore/Storage bölgesi proje oluşturulurken yayıncı seçer — doğrulanmalı |
| Alt işleyenler | AI sağlayıcı(lar), sanal deneme sağlayıcısı, Google (Firebase/Play) — sözleşme/DPA yayıncıda |
| Çocuklar | Çocuk profilleri sanal denemeye kapalı (sunucu + istemci) |
| Yurt dışı aktarım | AI sağlayıcısının konumuna bağlı — yayıncı değerlendirir |

## 7. Bilinen kalan riskler / yapılmayanlar

- `exportMyData` ve `revokeMySessions` için **uygulama arayüz bağlantısı** bu
  çalışmada eklenmedi (Profil ekranları başka bir iş kolunda); callable'lar hazır
  ve emülatörde test edildi.
- İlham panosundaki `sourceUrl` kullanıcının kendi özel verisidir; açılmadan önce
  istemci tarafında `https` doğrulaması önerilir (sunucu bu alanı kullanmaz).
- Görüntü çözünürlüğü sunucuda piksel düzeyinde ölçülmez (bayt + imza kontrolü);
  piksel sınırı istemcide uygulanır.
- Gerçek sağlayıcı entegrasyonları canlı olmadığından gerçek maliyet ve kalite
  ölçümü yapılmadı; uydurma kullanım istatistiği yoktur.
- rules-tests geliştirme bağımlılıklarındaki açıklar (bkz. §4).
- Stil Dünyası, marka/affiliate alanları kapalı kalmaya devam ediyor (gerçek
  moderasyon ve sözleşmeli sağlayıcı yok); URL doğrulayıcı açılış için hazır.

## 8. Yeni parametreler

| Ad | Varsayılan | Açıklama |
|---|---|---|
| `AI_MAX_OUTPUT_TOKENS` | 900 | Sohbet çıkış token sınırı (256–2048) |
| `AI_MAX_FACT_CHARS` | 16000 | Modele giden dolap verisi üst sınırı |
| `AI_CACHE_TTL_HOURS` | 6 | Aynı istek önbelleği; 0 kapatır |
| `AI_DAILY_BUDGET_CENTS` | 500 | Tüm kullanıcılar için günlük AI harcama tavanı; 0 ücretli AI'yı kapatır |
| `AI_COST_CENTS_CHAT` / `AI_COST_CENTS_TRYON` | 1 / 10 | Çağrı başına tahmini maliyet (yayıncı fiyat listesinden ayarlar) |
| `TRYON_MAX_INPUT_BYTES` | 4194304 | Deneme girdisi bayt sınırı (Storage kuralı da 4 MB) |
