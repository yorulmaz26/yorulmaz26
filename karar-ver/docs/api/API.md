# Karar Ver Backend API — v1 sözleşmesi

Temel URL: `https://api.<alan-adı>/v1` (yalnızca HTTPS/TLS 1.2+; TLS ters vekil sunucuda sonlanır).
Tüm gövdeler `application/json; charset=utf-8`. Zaman damgaları epoch **milisaniye** (number).
Kimliği doğrulanmış uçlar `Authorization: Bearer <accessToken>` ister. İstemci her istekte
`X-App-Version: <versionCode>` ve `X-Platform: android` gönderir.

## Hata biçimi
```json
{ "error": { "code": "consent_required", "message": "insan okunur, kişisel veri içermez" } }
```
Kodlar: `bad_request`(400) `unauthorized`(401) `token_expired`(401) `forbidden`(403) `consent_required`(403)
`entitlement_required`(403) `not_found`(404) `conflict`(409) `payload_too_large`(413) `upgrade_required`(426)
`rate_limited`(429, `Retry-After` başlığı) `upstream_unavailable`(503) `internal`(500).

## Yapılandırma ve sürüm uyumluluğu
- `GET /v1/config?versionCode=<n>` (kimlik gerekmez) →
  `{ "minSupportedVersionCode": 3, "latestVersionCode": 3, "policyVersion": "2026-12", "flags": { "cloudSync": true, "ai": true, "billing": true } }`
  `versionCode < minSupportedVersionCode` ise diğer tüm uçlar `426 upgrade_required` döner.

## Kimlik doğrulama (isteğe bağlı hesap; misafir kullanım hesapsız sürer)
- `POST /v1/auth/google` `{ "idToken": "<Google ID token>" }` → `Session`
  Sunucu ID token'ı Google anahtarlarıyla doğrular (aud = yapılandırılmış web client ID, `email_verified`).
  Kullanıcı yoksa oluşturulur. E-posta saklanmaz; yalnızca Google `sub` değerinin SHA-256 + pepper özeti saklanır.
- `POST /v1/auth/refresh` `{ "refreshToken": "..." }` → `Session` (yenileme belirteci **her seferinde döner/değişir**;
  eski belirteç yeniden kullanılırsa tüm oturum ailesi iptal edilir ve güvenlik olayı yazılır → 401).
- `POST /v1/auth/logout` `{ "refreshToken": "..." }` → 204 (oturum ailesini iptal eder).

`Session`:
```json
{ "accessToken": "jwt", "accessTokenExpiresAt": 1765000000000, "refreshToken": "opaque",
  "refreshTokenExpiresAt": 1767600000000, "user": { "id": "uuid", "createdAt": 1765000000000 } }
```
Erişim belirteci 15 dk, yenileme belirteci 30 gün (kayan).

## Hesap
- `GET /v1/me` → `{ "id", "createdAt", "consents": Consents, "entitlement": Entitlement }`
- `PUT /v1/me/consents` `{ "cloudSync"?: bool, "ai"?: bool, "policyVersion": "2026-12" }` → `Consents`
  `Consents = { "cloudSync": bool, "ai": bool, "updatedAt": number }`. Her değişiklik zaman ve politika sürümüyle kayıt altına alınır.
  `cloudSync` false yapılınca sunucudaki tüm senkron verisi **silinir**.
- `GET /v1/me/export` → kullanıcıya ait tüm sunucu verisi (KVKK erişim hakkı): hesap, onay geçmişi, senkron belgeleri (çözülmüş), satın alma kayıtları.
- `DELETE /v1/me` → 204. Hesap, oturumlar, onaylar, senkron belgeleri, satın alma bağlantıları ve AI kullanım sayaçları **kalıcı** silinir.
  Google Play aboneliği otomatik iptal edilmez; istemci kullanıcıyı Play abonelik yönetimine yönlendirir.

## Bulut senkronizasyonu (yalnızca `cloudSync` onayıyla; aksi hâlde 403 consent_required)
Koleksiyonlar: `decisions`, `templates`. Belge kimliği istemcide üretilen UUID'dir. `payload` istemcinin opak JSON nesnesidir
(en çok 256 KB); sunucuda AES-256-GCM ile şifrelenerek saklanır (anahtar kimliği ile döndürülebilir).

- `POST /v1/sync/push` `{ "changes": [ { "collection": "decisions", "id": "uuid", "baseVersion": 0, "deleted": false, "payload": {…} } ] }`
  (en çok 100 değişiklik) →
  `{ "results": [ { "id": "uuid", "status": "applied", "version": 4, "updatedAt": n } |
                   { "id": "uuid", "status": "conflict", "server": Doc | null } ] }`
  `server: null`: istemci `baseVersion > 0` gönderdi ama sunucuda belge yok (mezar taşı 90 gün sonra temizlendi
  veya bulut verisi silindi). İstemci silmeyi düşürür; düzenlemeyi `baseVersion: 0` ile yeniden gönderir.
  Kural: `baseVersion` sunucudaki güncel sürüme eşitse uygulanır ve sürüm +1 olur. Yeni belge için `baseVersion` 0.
  Eşit değilse **hiçbir şey üzerine yazılmaz**, sunucu kopyası döner; çözüm istemcidedir (sessiz veri kaybı yok).
  Silme bir “mezar taşı”dır (`deleted: true`, `payload: null`), 90 gün tutulur.
- `GET /v1/sync/changes?since=<cursor>&limit=<≤500>` → `{ "changes": [Doc], "cursor": "opaque", "hasMore": bool }`
  `Doc = { "collection", "id", "version", "deleted", "updatedAt", "payload" | null }`. `since` boş → baştan.

## Faturalandırma (Google Play Billing; yetki sunucuda)
- `GET /v1/billing/products` → `{ "subscriptions": [ { "productId": "karar_ver_premium", "basePlans": ["monthly","yearly"] } ] }`
- `POST /v1/billing/verify` `{ "productId": "karar_ver_premium", "purchaseToken": "..." }` → `Entitlement`
  Sunucu Google Play Developer API `purchases.subscriptionsv2.get` ile doğrular, gerekirse `acknowledge` eder,
  belirteci kullanıcıya bağlar. Belirteç başka hesaba bağlıysa 409 conflict. Bekleyen ödeme → `state: "pending"`, yetki yok.
- `POST /v1/billing/rtdn` — Google Cloud Pub/Sub push (Real-time Developer Notifications). Google imzalı OIDC belirteci
  (`Authorization: Bearer`) doğrulanır; bildirim gelince abonelik Play API'den yeniden okunur. 204.

`Entitlement`:
```json
{ "premium": true, "state": "active|grace|on_hold|paused|pending|canceled|expired|none",
  "productId": "karar_ver_premium", "expiresAt": 1767600000000, "autoRenewing": true,
  "features": ["unlimited_templates","advanced_export","extra_themes","advanced_sync","ai_assist"] }
```
`premium` yalnızca `active`, `grace` ve (iptal edilmiş ama süresi dolmamış) `canceled` durumlarında true.

## AI yardımcısı (yalnızca kullanıcı açıkça istediğinde; `ai` onayı + `ai_assist` yetkisi)
- `POST /v1/ai/assist`
  ```json
  { "task": "options|pros_cons|criteria|summary", "locale": "tr",
    "input": { "title": "…", "options": ["…"], "criteria": ["…"], "notes": "…" } }
  ```
  → 
  ```json
  { "status": "ok|high_risk", "riskCategory": null|"medical|legal|financial|safety",
    "suggestions": [ { "text": "…", "kind": "option|pro|con|criterion|summary", "forOption": "…"|null, "reason": "…" } ],
    "uncertainty": "…", "disclaimer": "…", "model": "…" }
  ```
  Sunucu içeriği **kaydetmez/loglamaz**, yalnızca sayaç tutar. Yüksek riskli konularda `status: "high_risk"` döner:
  yalnızca bir uzmana sorulabilecek genel sorular/ölçütler önerilir, asla “en iyi seçenek” önerilmez.
  Hiçbir yanıt bir seçeneği “doğru karar” olarak belirtmez. Kota: kullanıcı başına dakikada 5, günde 50 (429).

## Telemetri (yalnızca kullanıcı onayıyla; hesapsız)
- `POST /v1/telemetry/events` `{ "installId": "rastgele uuid", "appVersion": 3, "events": [ { "name": "decision_saved", "props": { "type": "COMPARE" } } ] }` → 202
  Yalnızca izin listesindeki olay adları ve özellikler kabul edilir (başlık, seçenek, not **kabul edilmez**):
  `app_open`; `decision_saved{type: QUICK_PICK|YES_NO|COMPARE|PROS_CONS}`; `template_used{kind: QUICK_PICK|COMPARE|PROS_CONS}`;
  `ai_requested{task: options|pros_cons|criteria|summary}`; `sync_completed{result: success|conflict|error}`;
  `purchase_flow{step: view|start|success|pending|cancel|error}`. Listede olmayan olay → 400.
  sunucu yalnızca günlük toplam sayıları saklar, installId saklanmaz.
- `POST /v1/telemetry/errors` `{ "installId", "appVersion", "osApi", "errorType", "stackHash", "screen" }` → 202
  Hata mesajı/serbest metin kabul edilmez.

## İşletim
`GET /healthz` (canlılık), `GET /readyz` (veritabanı), `GET /metrics` (Prometheus; `METRICS_TOKEN` ile).
Hız sınırı: IP başına dakikada 120 istek; kimlik uçları IP başına dakikada 20.
