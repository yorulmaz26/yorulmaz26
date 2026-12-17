# Geri alma planı — 2.0.0

## İlke

Veri asla silinerek geri alınmaz. Her katman bağımsız geri alınabilir ve bulut tamamen kapatıldığında uygulama
1.1.0 davranışına döner.

## 1. Android uygulaması

| Durum | Eylem |
|---|---|
| Kademeli yayında çökme/hata artışı | Play Console'da kademeli yayını **durdur**. Yeni kurulumlar 1.1.0'da kalır. |
| 2.0.0 kurulmuş cihazlar | Play, sürüm düşürmeye izin vermez. **2.0.1** (daha yüksek versionCode) yayımlanır: ya düzeltme ya da `google-services.json` olmadan derlenerek bulut/Premium/AI kapatılır (yerel özellikler aynı kalır). |
| Veritabanı | Room v2 → v3 yalnızca **ek** tablo ve tetikleyici ekler; v2 tablolarına dokunmaz. Migration'dan önce otomatik DB yedeği alınır (`noBackupFilesDir/db-backups`, 2. aşama). v3 şeması 2.0.1'de de korunur; geri migration gerekmez. |
| Yedek dosyası | Biçim v2 değişmedi; 2.0.0 yedekleri 1.1.0'da da açılır. |

## 2. Cloud Functions

- Her dağıtımdan önce `git tag functions-<tarih>` atılır.
- Sorunlu sürümde: önceki etiketi checkout → `firebase deploy --only functions --project prod`.
- Acil durdurma: `aiGenerate` için `AI_MONTHLY_LIMIT=0` ile yeniden dağıtım (AI kapanır, uygulama "AI şu anda kullanılamıyor" der).
  `verifyPurchase` kapatılmaz (ödeme yapan kullanıcı yetkisini kaybeder); hata varsa önceki sürüme dönülür.

## 3. Güvenlik kuralları

- Kurallar depoda sürümlenir; geri almak için önceki sürüm `firebase deploy --only firestore:rules,storage --project prod`.
- Kural değişikliği önce staging'de `npm run test:rules` ile doğrulanmadan prod'a gönderilmez.

## 4. Veri modeli / API sözleşmesi

- Belge alanları yalnızca **eklenir**; ad değiştirme/silme yok. İstemci bilinmeyen alanları yok sayar.
- Callable sözleşmeleri (`docs/stage3/ARCHITECTURE.md` §6) geriye uyumlu genişletilir; kırıcı değişiklik yeni fonksiyon adıyla yapılır.
- Üretim verisine migration yazılmadan, sözleşme belgelenmeden ve bu plan güncellenmeden dokunulmaz.

## 5. Ödeme

- Yetki tek doğruluk kaynağı sunucudadır; istemci hatası Premium'u bozmaz. RTDN işleyicisi hata verirse Pub/Sub yeniden dener.
- Yanlış yetki verildiyse: kullanıcının `private/entitlement` belgesi Play'den yeniden doğrulanarak (verifyPurchase) düzeltilir.

## 6. İletişim

Kullanıcıya etki eden geri almada uygulama içi metin ve mağaza sürüm notu güncellenir; veri kaybı olmadığı açıkça belirtilir.
