# Karar Ver — Backend

Karar Ver (Magic Lumos Software) Android uygulamasının üretim arka ucu. Sözleşme: [`../docs/api/API.md`](../docs/api/API.md)
(normatif), makine okunur hâli: [`openapi.yaml`](openapi.yaml).

Yığın: Node 22, TypeScript (strict, ESM), Fastify 5, PostgreSQL 16 (`pg`), zod, jose (HS256 JWT),
google-auth-library (Google Sign-In, Play Developer API, Pub/Sub OIDC), `@anthropic-ai/sdk`, pino, prom-client, vitest.

## Dizin yapısı

```
src/
  app.ts            Fastify uygulaması (enjekte edilen Deps ile; testler sahte bağımlılık verir)
  server.ts         Gerçek bağımlılıkları ortam değişkenlerinden kurar, dinler, saatlik bakım işi
  config.ts         Ortam değişkenlerinin zod ile doğrulanması (hatalıysa açılışta durur)
  deps.ts           Deps / Clock / GoogleIdVerifier / PubSubVerifier arayüzleri
  auth/             JWT, yenileme belirteci döndürme + yeniden kullanım tespiti, Google doğrulayıcıları
  sync/             Senkron servis (iyimser eşzamanlılık, AES-256-GCM, imleç)
  billing/          Play subscriptionsv2 istemcisi, durum eşleme, yetki hesabı, RTDN
  ai/               AiClient arayüzü, AnthropicAiClient, sistem istemi, risk ön denetimi, kota, yerelleştirilmiş metinler
  routes/           HTTP uçları
  crypto/           HMAC (pepper) özetleri, veri şifreleme
  db/               Havuz, migration çalıştırıcı, anahtar döndürme sonrası yeniden şifreleme
migrations/         NNN_ad.sql (schema_migrations tablosunda izlenir)
test/               vitest (gerçek PostgreSQL 16 ile)
```

## Kurulum ve çalıştırma

```bash
cd backend
npm ci
cp .env.example .env        # değerleri doldurun (aşağıdaki tablo)
npm run build               # tsc → dist/
npm run migrate             # DATABASE_URL'deki veritabanına migration uygular (idempotent)
npm start                   # node dist/server.js
```

Docker ile yerel yığın (API + PostgreSQL):

```bash
cp .env.example .env   # DATABASE_URL compose içinde ezilir
docker compose up --build
curl http://127.0.0.1:8080/healthz
```

`migrate` servisi bir kez çalışır, ardından `api` başlar. İmaj çok aşamalıdır, `node:22-slim`, root olmayan `node` kullanıcısıyla çalışır.

### Testler

```bash
npm test          # vitest run
npm run typecheck # src + test tür denetimi
```

Test global kurulumu `TEST_DATABASE_URL` tanımlı değilse `/usr/lib/postgresql/16/bin` altındaki `initdb`/`pg_ctl` ile geçici
bir küme başlatır (boş bir port, geçici dizin, root olarak çalışılıyorsa `postgres` kullanıcısıyla), `karar_test`
veritabanını oluşturur, migration'ları uygular ve sonunda kümeyi durdurup siler. Farklı bir ikili dizini için `PG_BIN`,
var olan bir veritabanı için `TEST_DATABASE_URL=postgres://...` verin (testler tabloları temizlemez; boş/atılabilir bir DB kullanın).
Testler Google, Play veya Anthropic'e **ağ çağrısı yapmaz**; hepsi sahte uygulamalarla (ve `AnthropicAiClient` için `vi.mock` ile) çalışır.

## Ortam değişkenleri

| Değişken | Zorunlu | Açıklama |
|---|---|---|
| `DATABASE_URL` | evet | `postgres://…` (üretimde `?sslmode=require`) |
| `JWT_SECRET` | evet | ≥ 32 bayt; erişim JWT'si HS256 imzası |
| `JWT_ISSUER` / `JWT_AUDIENCE` | hayır | Varsayılan `karar-ver-api` / `karar-ver-android` |
| `SUB_PEPPER` | evet | ≥ 32 bayt; Google `sub`, yenileme belirteci, satın alma belirteci ve IP için HMAC-SHA-256 anahtarı. **Değiştirilirse tüm kullanıcılar "yeni" görünür** — döndürülemez, gizli tutun |
| `DATA_KEYS` | evet | `k1:<base64 32 bayt>,k2:<…>` senkron yükü şifreleme anahtarları |
| `DATA_KEY_ACTIVE` | evet | Yeni yazımlarda kullanılan anahtar kimliği (`DATA_KEYS` içinde olmalı) |
| `GOOGLE_WEB_CLIENT_ID` | evet | Android'in `serverClientId` olarak kullandığı **Web** OAuth istemci kimliği (ID token `aud`) |
| `PLAY_PACKAGE_NAME` | evet | `com.magiclumos.kararver` |
| `PLAY_SERVICE_ACCOUNT_JSON` | hayır | Hizmet hesabı JSON dosya yolu **veya** JSON'un kendisi. Yoksa faturalandırma uçları `503 upstream_unavailable` |
| `RTDN_AUDIENCE` | evet | Pub/Sub push aboneliğinde ayarlanan OIDC audience (ör. `https://api.<alan>/v1/billing/rtdn`) |
| `RTDN_SERVICE_ACCOUNT_EMAIL` | evet | Push aboneliğinin OIDC belirtecini imzalayan hizmet hesabı e-postası |
| `ANTHROPIC_API_KEY` | hayır | Yalnızca sunucuda. Yoksa AI ucu `503` |
| `AI_MODEL` | hayır | Varsayılan `claude-opus-5-5` |
| `METRICS_TOKEN` | evet | ≥ 16 karakter; `GET /metrics` için Bearer |
| `MIN_SUPPORTED_VERSION_CODE` | evet | Altındaki `X-App-Version` → 426 |
| `LATEST_VERSION_CODE` | evet | `/v1/config` içinde döner |
| `POLICY_VERSION` | evet | Güncel gizlilik politikası sürümü (ör. `2026-12`) |
| `FEATURE_CLOUD_SYNC` / `FEATURE_AI` / `FEATURE_BILLING` | hayır | `true`/`false` (varsayılan `true`). Kapalıysa ilgili uçlar `503` |
| `TRUST_PROXY` | hayır | `false` (vars.), `true`, atlama sayısı (`1`) veya IP/CIDR listesi. İstemci IP'si (hız sınırı) buna göre belirlenir |
| `HOST` / `PORT` / `LOG_LEVEL` / `NODE_ENV` | hayır | `0.0.0.0` / `8080` / `info` / `production` |

### Android istemcisinin bilmesi gerekenler

Ortam değişkeni değil ama istemciyle **eşleşmesi gereken** değerler:
- `GOOGLE_WEB_CLIENT_ID` → Credential Manager / Google ID isteğinde `serverClientId` olarak aynı Web istemci kimliği.
- `PLAY_PACKAGE_NAME` ve ürün kimliği `karar_ver_premium` (temel planlar `monthly`, `yearly`) Play Console ile aynı olmalı.
- `POLICY_VERSION` → istemci `PUT /v1/me/consents` gövdesinde gösterdiği politika sürümünü gönderir (`/v1/config.policyVersion`).
- `MIN_SUPPORTED_VERSION_CODE` / `LATEST_VERSION_CODE` → `versionCode` ile karşılaştırılır; istemci her istekte `X-App-Version` göndermeli.
- Telemetri izin listesi: `app_open`, `decision_saved{type: QUICK_PICK|YES_NO|COMPARE|PROS_CONS}`,
  `template_used{kind: QUICK_PICK|COMPARE|PROS_CONS}`, `ai_requested{task}`, `sync_completed{result: success|conflict|error}`,
  `purchase_flow{step: view|start|success|pending|cancel|error}`. Başka ad/özellik → 400.

## Güvenlik ve gizlilik özeti

- Ham Google `sub`, ham yenileme belirteci ve ham satın alma belirteci **saklanmaz**; yalnızca alan ayrımlı HMAC-SHA-256 (pepper) özetleri.
  E-posta hiç okunmaz/saklanmaz.
- Erişim belirteci: HS256 JWT (`iss`, `aud`, `sub`, `iat`, `exp`, `jti`), 15 dk. Her istekte kullanıcının hâlâ var olduğu da denetlenir
  (hesap silinince eski belirteçler hemen 401).
- Yenileme belirteci: 30 gün kayan, her kullanımda döner. Döndürülmüş/iptal edilmiş belirteç tekrar kullanılırsa **tüm aile iptal edilir**,
  `security_events`'e `refresh_token_reuse` yazılır, 401 döner.
- Senkron yükleri AES-256-GCM ile şifrelenir; AAD = `user_id|collection|id|version` (satırlar arası kopyalama çözülemez).
- Loglarda yalnızca yöntem, rota şablonu, durum, süre ve istek kimliği bulunur. Gövde/başlık/sorgu loglanmaz; pino redaksiyonu
  ve hata serileştiricisi ek savunmadır. AI içerikleri hiçbir yerde saklanmaz/loglanmaz (testle doğrulanır).
- Güvenlik başlıkları (helmet; CSP `default-src 'none'`, HSTS, nosniff, `no-referrer`), `Cache-Control: no-store`, CORS yok.
- Gövde sınırı 4 MB (yük başına 256 KB, push başına 100 değişiklik); diğer uçlarda daha küçük sınırlar.
- Hız sınırı: IP başına 120/dk genel, `/v1/auth/*` için 20/dk (`/healthz`, `/readyz`, `/metrics`, `/v1/billing/rtdn` hariç).
  Sayaçlar süreç içi bellektedir; birden fazla kopya çalıştırırken etkin sınır kopya sayısıyla çarpılır (gerekirse Redis deposu eklenmeli).
- `DELETE /v1/me`: tek işlemde kullanıcı ve bağlı tüm satırlar (oturumlar, onaylar, onay geçmişi, senkron belgeleri, satın alma
  bağlantıları, AI sayaçları) silinir; kullanıcının eski güvenlik olaylarından IP özetleri temizlenir ve `user_id` NULL olur;
  `user_id` ve IP içermeyen bir `account_deleted` olayı yazılır.
- Saklama (saatlik bakım işi): mezar taşları 90 gün, süresi dolmuş/iptal edilmiş yenileme belirteçleri 30 gün, AI sayaçları 2 gün,
  güvenlik olayları 365 gün.

## Dağıtım notları

- **TLS**: Uygulama düz HTTP dinler; önüne TLS 1.2+ sonlandıran bir ters vekil/yük dengeleyici koyun (Cloud Run, GKE Ingress,
  nginx, Caddy vb.). `TRUST_PROXY`'yi vekil atlama sayısına/IP aralığına göre ayarlayın, aksi hâlde tüm istemciler aynı IP'den
  geliyormuş gibi hız sınırına takılır. Vekilde de gövde boyutunu ~4 MB ile sınırlayın.
- **Veritabanı**: Yönetilen PostgreSQL 16 (Cloud SQL, RDS, Azure Flexible vb.) — **depolamada şifreleme**, otomatik yedek +
  PITR, TLS bağlantı (`sslmode=require` / `verify-full`), uygulama için yalnızca kendi şemasına yetkili ayrı bir rol.
  Migration'ları dağıtım hattında, yeni sürüm trafiğe açılmadan önce bir kez çalıştırın (`node dist/db/migrate.js`;
  eşzamanlı çalıştırmalar advisory lock ile sıralanır).
- **Gizli bilgiler**: `JWT_SECRET`, `SUB_PEPPER`, `DATA_KEYS`, `METRICS_TOKEN`, `ANTHROPIC_API_KEY` ve Play hizmet hesabı
  JSON'u bir gizli bilgi yöneticisinde (GCP Secret Manager, AWS Secrets Manager, Vault) tutulmalı ve ortam değişkeni/dosya
  olarak enjekte edilmeli. `.env` asla commit edilmez. Anthropic anahtarı yalnızca sunucudadır; istemciye hiçbir zaman gönderilmez.
- **DATA_KEYS anahtar döndürme prosedürü**:
  1. Yeni anahtar üretin: `openssl rand -base64 32`.
  2. `DATA_KEYS=k1:<eski>,k2:<yeni>` ve `DATA_KEY_ACTIVE=k2` ile tüm kopyaları yeniden dağıtın (eski belgeler okunmaya devam eder,
     yeni yazımlar k2 ile şifrelenir).
  3. `npm run reencrypt` (`node dist/db/reencrypt.js`) ile kalan k1 belgelerini k2'ye taşıyın (sürüm/seq değişmez; istemciler etkilenmez).
  4. `SELECT count(*) FROM sync_docs WHERE key_id = 'k1' AND NOT deleted` 0 olduğunda (ve yedek saklama süresi dolduğunda)
     k1'i `DATA_KEYS`'ten çıkarın. Yedeklerden geri dönüş için eski anahtarları yedek saklama süresi boyunca güvenli biçimde arşivleyin.
- **Play Console hizmet hesabı**: Google Cloud'da bir hizmet hesabı oluşturun, *Google Play Android Developer API*'yi etkinleştirin,
  Play Console → Kullanıcılar ve izinler bölümünde hesabı davet edip uygulama için **"Finansal verileri görüntüle"** ve
  **"Siparişleri ve abonelikleri yönet"** izinlerini verin (doğrulama ve `acknowledge` için). JSON anahtarını gizli bilgi yöneticisine koyun.
- **RTDN (Pub/Sub push)**:
  1. Bir Pub/Sub konusu oluşturun; `google-play-developer-notifications@system.gserviceaccount.com` hesabına konuda
     **Pub/Sub Publisher** rolü verin; Play Console → Para kazanma kurulumu → Gerçek zamanlı geliştirici bildirimlerinde konuyu girin ve
     "Test bildirimi gönder" ile deneyin (204 dönmeli).
  2. Bir **push** aboneliği oluşturun: uç nokta `https://api.<alan>/v1/billing/rtdn`, **kimlik doğrulamayı etkinleştir**,
     hizmet hesabı = `RTDN_SERVICE_ACCOUNT_EMAIL`, audience = `RTDN_AUDIENCE`. Pub/Sub hizmet aracısına
     (`service-<proje-no>@gcp-sa-pubsub.iam.gserviceaccount.com`) bu hizmet hesabı üzerinde **Service Account Token Creator** verin.
  3. Ölü mektup konusu ve üstel geri çekilmeli yeniden deneme önerilir. Uç, geçici hatalarda 500/503 döndürür (Pub/Sub yeniden dener);
     bozuk/başka paket/test mesajlarında 204 döndürür.
- **Ölçek**: Uygulama durumsuzdur (hız sınırı ve kota hariç; AI kotası veritabanındadır, hız sınırı bellektedir).

## İzleme ve uyarı önerileri

`GET /metrics` (Bearer `METRICS_TOKEN`) Prometheus formatında şunları sunar: `karar_http_requests_total{method,route,status}`,
`karar_http_request_duration_seconds`, `karar_ai_requests_total{outcome}`, `karar_billing_events_total{kind,outcome}`,
`karar_security_events_total{type}`, `karar_sync_changes_total{status}` ve Node süreç metrikleri.

Önerilen uyarılar:
- 5xx oranı > %1 (5 dk) veya `/readyz` başarısız.
- p95 gecikme > 1 sn (AI hariç), AI p95 > 30 sn.
- `karar_security_events_total{type="refresh_token_reuse"}` ani artış (belirteç hırsızlığı/istemci hatası),
  `rtdn_auth_failed` > 0 (yanlış yapılandırma veya sahte istek), `purchase_token_conflict` artışı.
- `karar_billing_events_total{kind="rtdn",outcome!~"updated|test"}` veya verify `upstream_unavailable` artışı; Pub/Sub
  `subscription/oldest_unacked_message_age` > 10 dk.
- `karar_ai_requests_total{outcome=~"upstream_.*"}` artışı; Anthropic harcama/kota panosu.
- Veritabanı: bağlantı doygunluğu, depolama, yedeklerin başarıyla alındığı.

## Uçtan uca doğrulama için gerçek kimlik bilgisi gerektirenler

Aşağıdakiler bu depoda **yalnızca sahte bağımlılıklarla** test edildi; üretime çıkmadan önce gerçek ortamda denenmelidir:
- **Google Sign-In** (`GoogleIdTokenVerifier`): gerçek bir Android ID token'ı ile `aud`, `iss`, `email_verified` doğrulaması.
- **Play Developer API** (`GooglePlayApi`): hizmet hesabı izinleri, `subscriptionsv2.get` yanıt biçimi, `:acknowledge` çağrısı,
  lisans test hesaplarıyla satın alma → bekleyen ödeme → yükseltme (`linkedPurchaseToken`) → iptal → süre dolumu akışları.
- **RTDN** (`GooglePubSubVerifier`): gerçek Pub/Sub push OIDC belirteci (audience/e-posta eşleşmesi) ve Play Console test bildirimi.
- **Anthropic** (`AnthropicAiClient`): gerçek anahtarla `claude-opus-5-5` üzerinde yapılandırılmış çıktı (`messages.parse` +
  `zodOutputFormat`), `effort: "low"` ile gecikme ve maliyet, Türkçe/diğer dillerde yanıt kalitesi, ret (`refusal`) davranışı.
  İstek oluşturma yalnızca sahte SDK ile birim testinde doğrulandı.
- **Docker imajı / compose**: bu ortamda Docker çalıştırılmadı; derleme ve çalıştırma ayrıca denenmeli.
- Yük/eşzamanlılık testleri (eşzamanlı push, çoklu kopya hız sınırı) yapılmadı.
