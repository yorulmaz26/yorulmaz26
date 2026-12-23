# Derleme çıktıları — Prismway (Işık Yolu) 1.9.0 (versionCode 13)

**Paket adı (applicationId):** `com.magiclumossoftware.prismway` (23.12.2026'da `com.isikyolu.game` yerine).
Play'e ilk yüklemeden sonra bu ad bir daha değiştirilemez.

| Dosya | Boyut | SHA-256 | Durum |
|---|---|---|---|
| `APK/Prismway-IsikYolu-1.9.0-test.apk` | 3,02 MB (3.017.560 bayt) | `698c967edaefeece5ddcb3e0f9096baba0e14b0e6eac0f9e5bc88d387dd85ca9` | Test APK'sı. R8 ile küçültülmüş release derlemesi, **debug anahtarıyla** imzalı. Telefona doğrudan kurulabilir. Satın alma, Play'den kurulmadığı için bu APK'da çalışmaz ("Satın alma şu an kullanılamıyor"). |
| `AAB/Prismway-IsikYolu-1.9.0-upload-signed-test-ads.aab` | 5,55 MB (5.549.208 bayt) | `5da868e4bcadd0182d44fbe16c9f9d3338dc0c4358e769af535e00837bd707d4` | **Play Console'a yüklenecek AAB.** Mevcut yükleme anahtarıyla imzalı (sertifika aşağıda). Reklamlar **test** kimlikleri: dahili/kapalı test için. |
| `AAB/Prismway-IsikYolu-1.9.0-debug-signed.aab` | 5,55 MB (5.548.384 bayt) | `ab31926475ef1a7edae02ac6c1d83b4f9bfa4d4698d1f1fbca0bcb15f47cd974` | Play biçiminde paket, ama **debug anahtarıyla imzalı**. **Play Console'a yüklenmemeli.** |

## Doğrulananlar (23.12.2026)

- **Kimlik:** `aapt2 dump badging` → `package: name='com.magiclumossoftware.prismway' versionCode='13'
  versionName='1.9.0'`, targetSdk 36, minSdk 26. `apksigner verify` ve `jarsigner -verify` başarılı.
- **İzinler** (`aapt2 dump permissions`): VIBRATE, INTERNET, ACCESS_NETWORK_STATE, AD_ID, ACCESS_ADSERVICES_AD_ID /
  ATTRIBUTION / TOPICS, **com.android.vending.BILLING** (yeni, Faturalandırma Kitaplığı), WAKE_LOCK,
  FOREGROUND_SERVICE ve androidx'in iç izni. Konum, kişiler, depolama gibi izin yok.
- **16 KB:** yerel (.so) kütüphane yok. `zipalign -c -P 16 4` başarılı.
- **Uygulama içi satın alma:** Google Play Faturalandırma Kitaplığı 9.2.1. Ürün kimlikleri `remove_ads` (tüketilmeyen)
  ve `lives_refill` (tüketilebilir). Ürünler Play Console'da oluşturulmadan oyunda fiyat görünmez.
- **Reklam kimlikleri:** test kimlikleri (Google'ın resmî test reklam birimleri). Gerçek kimlikler verilmedi.
- **Gizlilik adresi:** `https://yorulmaz26.github.io/yorulmaz26/prismway/privacy/` (satın alma bölümüyle güncellendi,
  23.12.2026'da 7 sayfa da HTTP 200).
- **Testler:** 169 test, 0 hata, 4 atlandı (`./gradlew :engine:test :app:testDebugUnitTest`).

## Yükleme anahtarı

Sahibinin 16.12.2026'da oluşturulan mevcut anahtarı kullanıldı (`prismway-upload.jks`, PKCS12, RSA 4096, takma ad
`upload`, `CN=Magic Lumos Software, O=Magic Lumos Software`, geçerlilik 02.05.2054'e kadar).
- Sertifika SHA-256: `D2:CA:4F:6B:AC:E1:6F:F6:1C:E5:FB:56:4D:3A:67:2E:00:9B:4D:1F:B6:20:BB:24:80:46:0A:27:17:FA:31:AA`
- Sertifika SHA-1: `AB:D9:A5:91:DF:EA:CF:4C:39:D0:56:32:A2:A6:4D:48:52:BB:54:21`

**Anahtar ve şifresi bu depoda ve bu klasörde yoktur.** Yalnızca sahibinde ve teslim zipinde
(`Prismway_PlayConsole_1.9.0.zip` › `02_IMZA_ANAHTARI_GIZLI/`) bulunur.

Paket adı değiştiği için Play Console'da **yeni bir uygulama** oluşturulur; ilk AAB'yi yüklediğinde bu anahtar o
uygulamanın yükleme anahtarı olarak kaydolur.

Sonraki sürümleri aynı anahtarla imzala (adımlar `Prismway_Guncelleme_Rehberi.docx` içinde):

```
# 1) ~/.gradle/gradle.properties (proje klasörüne değil)
uploadStoreFile=/home/<kullanıcı>/prismway-upload.jks
uploadStorePassword=<şifre>
uploadKeyAlias=upload
uploadKeyPassword=<şifre>
admobAppId=ca-app-pub-…~…        # gerçek AdMob kimlikleri (dördü birlikte)
admobBanner=ca-app-pub-…/…
admobInterstitial=ca-app-pub-…/…
admobRewarded=ca-app-pub-…/…
# isteğe bağlı: playLicenseKey=<Play Console › Para kazanma kurulumu › Lisanslama'daki Base64 anahtar>

# 2) app/build.gradle içinde versionCode'u 1 artır (13 → 14 …), versionName'i değiştir
# 3) derle
./gradlew :app:bundleRelease
# → app/build/outputs/bundle/release/app-release.aab
```
