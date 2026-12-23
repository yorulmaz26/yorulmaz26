# Google Play yayın gereksinimleri — doğrulama

**Tarih:** 28 Kasım 2026 · **Güncelleme:** 23 Aralık 2026 · **Sürüm:** 1.9.0 (versionCode 13) · **Paket:** `com.magiclumossoftware.prismway`

**Resmî kaynaklar:** Bu oturumda, bu tarihte doğrudan indirilip okundu.
- developers.google.com/admob/android/privacy/play-data-disclosure (son güncelleme 26.11.2026)
- developers.google.com/admob/android/deprecation
- support.google.com/googleplay/android-developer/answer/11926878 (hedef API)
- …/answer/9866151 (mağaza görselleri)
- …/answer/9898842 (meta veri politikası)
- …/answer/10787469 (veri güvenliği)
- …/answer/13392821 (ön plan hizmeti)
- developer.android.com/guide/practices/page-sizes (16 KB)
- 23.12.2026: developer.android.com/google/play/billing/deprecation-faq, …/integrate, …/test, …/release-notes;
  support.google.com/googleplay/android-developer/answer/1153481 (uygulama içi ürün oluşturma), …/answer/14151465
  (yeni kişisel hesaplar için test şartı), …/answer/6135870 (satış raporları)

| Gereksinim | Resmî kural | Projedeki durum | Sonuç |
|---|---|---|---|
| Hedef API | 31 Ağustos 2026'dan beri yeni uygulamalar ve güncellemeler **Android 16 (API 36)** hedeflemeli | `targetSdk 36`, `compileSdk 36`, `minSdk 26` | TEST EDİLDİ |
| Android App Bundle | Yeni uygulamalar AAB ile yüklenir | `bundleRelease` ile `app-release.aab` üretildi (5,55 MB) | TEST EDİLDİ (imza: bkz. aşağı) |
| 64 bit | Yerel kod varsa 64 bit sürümü gerekir | APK/AAB'de hiç `.so` yok (yalnızca Java/Kotlin) | UYGULANAMAZ (yerel kod yok) |
| 16 KB sayfa boyutu | API 35+ hedefleyen uygulamalar 64 bit cihazlarda 16 KB'ı desteklemeli; 1 Şubat 2027'den sonra desteklemeyen güncellemeler yayınlanamaz. Yalnızca Java/Kotlin kullanan uygulama "zaten destekler" | Yerel kod yok. `zipalign -c -P 16 -v 4` → "Verification succesful" | TEST EDİLDİ |
| İzinler | Gereksiz izin olmamalı | Uygulamanın kendi izinleri: `VIBRATE`, `INTERNET`, `ACCESS_NETWORK_STATE`. Diğerleri SDK'ların birleşik manifestinden gelir: `AD_ID`, `ACCESS_ADSERVICES_*`, `WAKE_LOCK`, `FOREGROUND_SERVICE` (AdMob) ve `com.android.vending.BILLING` (Faturalandırma Kitaplığı). Konum, kamera, depolama, kişiler gibi izin **yok** | TAMAMLANDI |
| Ön plan hizmeti beyanı | API 34+ hedefleyen ve ön plan hizmeti **türü** kullanan uygulamalar beyan verir | Tür izni yok; WorkManager'ın türsüz `SystemForegroundService` hizmeti ve `FOREGROUND_SERVICE` izni SDK'dan gelir; oyun ön plan hizmeti başlatmaz | MANUEL KONTROL GEREKLİ (Play Console sorarsa "kullanılmıyor") |
| Gizlilik politikası | Zorunlu; herkese açık URL | 6 dilde metin hazır (`09_Privacy_And_Legal`). Oyun içinde Ayarlar > Gizlilik Politikası | TEST EDİLDİ: yayında https://yorulmaz26.github.io/yorulmaz26/prismway/privacy/ (satın alma bölümüyle; 7 sayfa HTTP 200, 23.12.2026) |
| Veri güvenliği | SDK verileri dahil beyan edilmeli | `Data_Safety_Form.md` (AdMob resmî tablosu + bağımlılık analizi) | TAMAMLANDI (Console'a girilmesi MANUEL) |
| Reklam beyanı | "Reklam içerir" | Evet: banner, geçiş, ödüllü video | MANUEL KONTROL GEREKLİ (Console) |
| Reklam kimliği | AD_ID izni olan uygulama beyan eder | Evet (reklam, analiz) | MANUEL KONTROL GEREKLİ (Console) |
| İçerik derecelendirmesi | IARC anketi | Önerilen yanıtlar: `Content_Rating_and_Audience.md` | MANUEL KONTROL GEREKLİ |
| Hedef kitle | Çocuklara yönelikse Aileler politikası | 13+ önerildi (kişiselleştirilmiş reklam) | MANUEL KONTROL GEREKLİ |
| SDK güncelliği | Kullanımdan kalkmış SDK'lar risklidir | Google Mobile Ads **25.5.0** = eski SDK'nın en son sürümü. v25 "Supported"; kullanımdan kalkma 30.06.2027, kapanış 30.06.2028. Google eski SDK'nın "bakım modunda" olduğunu, yeni özellikler için "GMA Next-Gen SDK"ya geçişi öneriyor. UMP 4.0.0 | TAMAMLANDI; Next-Gen geçişi 2027 ortasından önce planlanmalı |
| Uygulama içi satın alma / Billing | Dijital ürünler Google Play faturalandırmasıyla satılır; desteklenen kitaplık sürümü (v9 için yeni uygulama/güncelleme son tarihi 31.08.2028); satın alma 3 gün içinde onaylanmalı/tüketilmeli; `BILLING` izni | **Play Billing Library 9.2.1.** `remove_ads` onaylanır (`acknowledgePurchase`), `lives_refill` tüketilir (`consumeAsync`); yalnızca `PURCHASED` durumunda hak verilir, `PENDING` beklenir; açılışta ve geri dönüşte satın almalar sorgulanır; iade/iptal olursa reklamsız hak kaldırılır. `BILLING` izni manifestte | TEST EDİLDİ (sahte faturalandırmayla birim/arayüz testi); gerçek Play akışı MANUEL KONTROL GEREKLİ (lisans testçisi) |
| Sürüm kodu/adı | Her yüklemede artmalı | 12 → **13**, "1.8.0" → **"1.9.0"** | TAMAMLANDI |
| Paket adı / applicationId | İlk yüklemeden sonra değiştirilemez | Kullanıcının isteğiyle `com.isikyolu.game` → **`com.magiclumossoftware.prismway`** (Play'de yeni uygulama). Java paketleri ve `namespace` `com.isikyolu.game` olarak kaldı (Play'i etkilemez) | TAMAMLANDI (aapt2 ile doğrulandı) |
| İmza | Play App Signing; yükleme anahtarı geliştiricide | Gradle `uploadStoreFile` … ile kendi anahtarını kullanır. Verilmezse debug anahtarı (yalnızca test). Teslimde yeni yükleme anahtarıyla imzalı AAB var (anahtar depoda yok) | TAMAMLANDI (23.12.2026, yeni paket için yeni anahtar) |
| Uygulama adı | ≤ 30 karakter, emoji/büyük harf/"en iyi" yok | Mağaza başlıkları 20 karakter; `store_texts.py` denetimi geçti | TEST EDİLDİ |
| Kısa/uzun açıklama | 80 / 4000 karakter | En uzun: kısa 80/80, uzun 1.870 (fr) | TEST EDİLDİ |
| Simge | 512×512, 32 bit PNG (alfa), ≤ 1024 KB | `app_icon_512.png` | bkz. `Media_QA.md` |
| Öne çıkan görsel | 1024×500, JPEG ya da 24 bit PNG (alfa yok) | `feature_graphic_tr/en.png` | bkz. `Media_QA.md` |
| Telefon ekran görüntüleri | 2–8 adet; kenarlar 320–3840 px; uzun kenar ≤ 2,3 × kısa kenar. Oyunlarda öne çıkmak için en az 3 adet 9:16 (≥1080×1920), gerçek oyun deneyimi | Her dilde 8 adet 1080×1920; ilk üçü oynanış | bkz. `Media_QA.md` |
| Tablet ekran görüntüleri | En az 4; kenarlar 1080–7680 px | 7 inç 1200×1920, 10 inç 1600×2560, gerçek arayüz | bkz. `Media_QA.md` |
| Tanıtım videosu | YouTube URL'si; para kazanma kapalı; herkese açık/liste dışı; yaş kısıtlaması yok; yerleştirilebilir | MP4'ler hazır; yükleme senin hesabınla | ERİŞİM GEREKLİ (YouTube'a yükleme ve URL) |
| Mağaza görsellerinde yasak ifadeler | "Best, #1, Top, New, Free, Discount…" yok | Görsellerde ve metinlerde yok; sosyal medya CTA'ları yalnızca sosyal sürümlerde | TAMAMLANDI |

## İzinlerin kaynağı

`aapt2 dump permissions` (1.9.0 release APK, 23.12.2026):

```
VIBRATE, INTERNET, ACCESS_NETWORK_STATE                      ← uygulama (manifest)
com.google.android.gms.permission.AD_ID                      ← play-services-ads
ACCESS_ADSERVICES_AD_ID / _ATTRIBUTION / _TOPICS             ← play-services-ads (Privacy Sandbox)
com.android.vending.BILLING                                  ← billingclient:billing 9.2.1
WAKE_LOCK, FOREGROUND_SERVICE                                ← androidx.work (AdMob bağımlılığı)
com.magiclumossoftware.prismway.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION   ← androidx.core (imza düzeyi, iç kullanım)
```

SDK izinlerini `tools:node="remove"` ile kaldırmak reklam ölçümünü bozabileceği için dokunulmadı.

Faturalandırma Kitaplığı `play-services-location 19.0.0`'ı da getirir, ama konum izni eklemez (yukarıdaki liste).
