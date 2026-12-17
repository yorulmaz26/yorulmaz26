# V3 veritabanı migration ve geri alma (rollback)

## Şema sürümleri

| Ürün sürümü | `schemaVersion` | Değişiklik | Anlık görüntü |
|---|---|---|---|
| V1 (1.0.0+1) | 1 | Temel tablolar | `drift_schemas/app/drift_schema_v1.json` |
| V2 (2.0.0+2) | 2 | Yeni tablolar + varsayılanlı sütunlar (`_v1ToV2`) | `drift_schemas/app/schema_v2.sql` |
| V3 (3.0.0+3) | 3 | **Yalnızca 8 indeks** (`_v2ToV3`, `CREATE INDEX IF NOT EXISTS`); tablo/sütun değişikliği yok | `drift_schemas/app/schema_v3.sql` |

Kod: `lib/core/persistence/database.dart` (`onUpgrade`: `if (from < 2)
_v1ToV2; if (from < 3) _v2ToV3`). Adımlar sırayla ve tek seferlik çalışır;
V1 kullanıcısı doğrudan V3'e geçer.

## Test kanıtı (`flutter test test/drift` — 12/12)

| Senaryo | Doğrulanan | Dosya |
|---|---|---|
| V1 → V3 doğrudan | Kıyafet, fotoğraf yolu, kombin, plan, giyilme verisi aynı; indeksler oluşur; şema sıfırdan kurulumla aynı | `test/drift/v3_migration_test.dart` |
| V2 → V3 doğrudan | V2 verisi ve bölgesel tercihler (para birimi, beden sistemi, birimler, ülke), seyahat, senkron kuyruğu korunur; ikinci açılışta geçiş tekrar çalışmaz | aynı |
| Geri alma (V3 → V2 uygulaması → tekrar V3) | V2 uygulamasının yazdığı kayıt ve önceki veri korunur; indeks adımı güvenle yeniden çalışır | aynı |
| İndeks kullanımı | Sıcak sorgular `EXPLAIN QUERY PLAN` ile indeks kullanır | aynı |
| V1 → güncel (gerçek V1 SQL'i) | Kayıt/giyilme sayıları, fotoğraf yolları | `test/drift/v1_to_v2_migration_test.dart` |

Dil ayarı cihaz tercihlerinde (`SharedPreferences`) tutulur; veritabanı
geçişinden etkilenmez. Kullanıcı verisi dil değişiminden bağımsızdır.

## Geri alma planı

### Uygulama (Android)
- Play Console sürüm düşürmeye izin vermez; geri alma = **daha yüksek
  sürüm koduyla** önceki kodu yeniden yayınlamaktır (ör. V2 kodu + `3.0.1+4`).
- Bu durumda V2 kodu `schemaVersion = 2` ile açılır, V3 indeksleri kalır.
  SQLite fazladan indekslerle sorunsuz çalışır; veri kaybı yoktur (test
  edildi). İleri sürüme tekrar geçişte indeksler `IF NOT EXISTS` ile atlanır.
- Kullanıcı uygulamayı kaldırıp eski APK kurarsa yerel veri zaten silinir;
  bulut senkronu açıksa veri buluttan geri gelir.

### Sunucu (Firebase)
- Fonksiyonlar: önceki sürüm etiketinden `firebase deploy --only functions`.
  V3 fonksiyonlarının istek biçimi V2 ile uyumludur (yeni `requestId`
  alanı isteğe bağlı; `inputId` V2'de de vardı). Not: V3 sunucusu App Check
  ister; V2 istemcisi App Check göndermez (V2 hiç dağıtılmadığı için pratikte
  etkisi yok, ama V2 istemcisine geri dönülürse `ENFORCE_APP_CHECK=false`
  geçici olarak gerekir).
- Kurallar: `firestore.rules` / `storage.rules` önceki commit'ten dağıtılır.
  V3 kural değişiklikleri: try-on girdisi yalnız JPEG ≤ 4 MB (daha kısıtlayıcı) ve
  sahibin kendi `users/{uid}/exports/` dışa aktarım dosyasını okuyabilmesi
  (yazma yalnız backend).
- İndeksler: Firestore indeksleri silinmeden önce ilgili sorguların
  kaldırıldığından emin olun.
- `config/capabilities` ile bir özellik anında kapatılabilir (istemci dürüst
  "Geçici olarak kullanılamıyor" gösterir) — kod geri almadan önce ilk adım.

### Kontrol listesi
1. Sorunu `config/capabilities` ile izole et.
2. Gerekirse sunucu kodunu önceki sürüme dağıt.
3. İstemci sorunu ise önceki kodu daha yüksek sürüm koduyla iç test
   kanalına, sonra kademeli yayına çıkar.
4. `flutter test test/drift` ve emülatör akış testlerini geri alınan kodda
   çalıştır.
