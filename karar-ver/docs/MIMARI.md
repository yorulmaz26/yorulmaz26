# Karar Ver 2.0 — Mimari (3. aşama)

> API sözleşmesi: [`api/API.md`](api/API.md) · OpenAPI: [`../backend/openapi.yaml`](../backend/openapi.yaml) ·
> Backend kurulum/dağıtım: [`../backend/README.md`](../backend/README.md)

## Temel ilke: önce çevrimdışı, bulut isteğe bağlı
- Uygulamanın tüm 1. ve 2. aşama özellikleri **hesapsız ve çevrimdışı** çalışır; hiçbiri Premium'a taşınmadı.
- `API_BASE_URL` boş derlenirse (varsayılan) `CloudContainer.api == null` olur: hiçbir ağ isteği yapılmaz,
  hesap/Premium/AI arayüzü hiç görünmez. Bu, testlerle doğrulanır (`guestNeverTouchesNetwork`, `aiNotConfiguredWhenNoBackend`).
- Hesap açık olsa bile bulut yedekleme, AI ve anonim istatistik **ayrı ayrı açık onay** gerektirir (varsayılan kapalı).

## Bileşenler
```
Android (Kotlin, Compose, MVVM)                         Backend (Node 22, TypeScript, Fastify 5, PostgreSQL 16)
┌──────────────────────────────┐   HTTPS (TLS)   ┌─────────────────────────────────────────────┐
│ ui/cloud  Account/Premium/AI │ ───────────────▶│ /v1/auth   Google ID token → oturum (JWT +   │
│ cloud/    ApiClient, Prefs,  │  Bearer JWT     │            döndürülen tek kullanımlık refresh)│
│           AccountRepository  │  X-App-Version  │ /v1/me     onaylar, dışa aktarım, hesap silme │
│ sync/     SyncEngine, Worker │                 │ /v1/sync   AES-256-GCM şifreli belgeler      │
│ billing/  Play Billing 9     │                 │ /v1/billing Play Developer API doğrulama, RTDN│
│ ai/       AiRepository       │                 │ /v1/ai     Anthropic Claude (sunucu anahtarı) │
│ telemetry/ izin listeli olay │                 │ /v1/telemetry günlük toplam sayaç           │
│ Room v3 + DataStore          │                 │ /healthz /readyz /metrics (token korumalı)  │
└──────────────────────────────┘                 └─────────────────────────────────────────────┘
        │ Credential Manager (Google ile giriş)            │ Google Play Developer API, Pub/Sub RTDN
        │ Google Play Billing                              │ Anthropic Messages API
```

## Android katmanları
| Paket | Sorumluluk |
|---|---|
| `cloud/ApiClient` | OkHttp; her istekte `X-App-Version`, `X-Platform`; erişim belirteci bitmeden 60 sn önce yeniler (tek mutex, eşzamanlı isteklerde tek yenileme); `token_expired` → bir kez yenile + tekrar dene; yenileme reddi → oturum silinir. Gövde loglanmaz. |
| `cloud/SessionStore` | Oturum belirteçleri AndroidKeyStore AES-256-GCM ile şifreli `SharedPreferences`'ta; Google yedeğine ve cihaz aktarımına dahil edilmez. |
| `cloud/CloudPrefs` | Kullanıcı kimliği (opak UUID), onaylar, yetki önbelleği, uzak yapılandırma, senkron imleci. E-posta/ad saklanmaz. |
| `cloud/AccountRepository` | Giriş, `/v1/me`, onaylar, çıkış, hesap silme, dışa aktarma, satın alma doğrulama; `hasFeature()` yetki kontrolü. |
| `sync/SyncEngine` | Çek → gönder; iyimser eşzamanlılık; çakışmada “ikisini de sakla”; silme/düzenleme → düzenleme korunur. |
| `sync/SyncWorker` | 6 saatte bir (ağ var + pil düşük değil), yalnızca onay + `advanced_sync` yetkisi varsa. |
| `billing/` | `BillingGateway` soyutlaması; `PlayBillingGateway` (Billing 9.2.1, bekleyen satın alma desteği, otomatik yeniden bağlanma). |
| `ai/AiRepository` | Engel nedenleri (yapılandırılmamış, uzaktan kapalı, giriş, Premium, onay) ve istek kırpma/sınırlama. |
| `ui/cloud/AiAssist` | Önizleme → gönder → öneri seç → ekle durum makinesi (`AiAssistController`). |
| `telemetry/` | İzin listeli anonim olaylar + içerik içermeyen çökme özeti; onay yoksa hiçbir şey gönderilmez. |
| `data/export/HistoryCsv` | Premium CSV dışa aktarımı (cihazda üretilir; CSV-injection önlemi). |

## Veri modeli (Room v3)
`MIGRATION_2_3`: `decisions` ve `templates` tablolarına `uuid` (benzersiz, istemci üretimi), `syncVersion`,
`syncedAt` eklendi; `sync_tombstones(collection, uuid, version)` tablosu. “Kirli” kayıt: `syncedAt IS NULL OR syncedAt != updatedAt`.
Mevcut kayıtlar göçte rastgele UUID alır; hiçbir veri silinmez (`MigrationTest.migrate2To3KeepsDataAndAddsUuids`).

## Senkronizasyon kuralları (sessiz veri kaybı yok)
| Durum | Sonuç |
|---|---|
| Yalnız yerel değişti | gönderilir (`baseVersion` = son bilinen sürüm) |
| Yalnız uzak değişti | yerel kayda uygulanır |
| İki tarafta düzenleme | sunucu sürümü kayda yazılır, yerel sürüm “(çakışma kopyası)” adıyla yeni kayıt olur ve gönderilir |
| Uzakta silindi, yerelde düzenlendi | düzenleme korunur ve geri gönderilir |
| Yerelde silindi, uzakta düzenlendi | düzenleme geri gelir (silme geri alınır) |
| Sunucuda belge yok (`server: null`) | silme düşürülür; düzenleme sürüm 0'dan yeniden gönderilir |
| Bağlantı kopması / 5xx | hiçbir yerel veri değişmez; kayıt kirli kalır; WorkManager üstel geri çekilme ile tekrar dener |
| Başka hesaba geçiş | senkron meta verisi sıfırlanır; yerel kayıtlar yeni hesaba sürüm 0'dan gönderilir, hesaplar karışmaz |
| Bulut onayı geri alındı | sunucu tüm senkron verisini siler; yerel kayıtlar korunur |

## Sürüm uyumluluğu ve özellik bayrakları
`GET /v1/config?versionCode=` → `minSupportedVersionCode`, `latestVersionCode`, `policyVersion`, `flags{cloudSync, ai, billing}`.
Desteklenmeyen sürüm 426 `upgrade_required` alır; uygulama yerel özelliklerle çalışmaya devam eder, bulut özellikleri
“güncelle” mesajı gösterir. Bayrak kapalıysa ilgili özellik arayüzde devre dışıdır (ör. `aiRemoteKillSwitch` testi).

## Gizli anahtarlar
Uygulamada **hiçbir API anahtarı yoktur**. Anthropic anahtarı, Play servis hesabı, JWT imza anahtarı ve veri
şifreleme anahtarları yalnızca backend ortam değişkenlerindedir (`backend/.env.example`). Uygulamaya derleme
sırasında yalnızca herkese açık değerler girer: `kararver.apiBaseUrl`, `kararver.googleWebClientId` (Gradle özelliği).
