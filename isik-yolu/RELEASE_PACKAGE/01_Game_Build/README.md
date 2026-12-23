# Derleme çıktıları — Prismway (Işık Yolu) 1.9.0 (versionCode 13)

**Paket adı (applicationId):** `com.magiclumossoftware.prismway` (23.12.2026'da `com.isikyolu.game` yerine).
Play'e ilk yüklemeden sonra bu ad bir daha değiştirilemez.

| Dosya | Boyut | SHA-256 | Durum |
|---|---|---|---|
| `APK/Prismway-IsikYolu-1.9.0-test.apk` | 3,02 MB (3.017.560 bayt) | `698c967edaefeece5ddcb3e0f9096baba0e14b0e6eac0f9e5bc88d387dd85ca9` | Test APK'sı. R8 ile küçültülmüş release derlemesi, **debug anahtarıyla** imzalı. Telefona doğrudan kurulabilir. Satın alma, Play'den kurulmadığı için bu APK'da çalışmaz ("Satın alma şu an kullanılamıyor"). |
| `AAB/Prismway-IsikYolu-1.9.0-upload-signed-test-ads.aab` | 5,55 MB (5.549.223 bayt) | `c162f1e02e85e8835c5f3d0b115eeda484759dd124f48f081b0cd379de8df3c8` | **Play Console'a yüklenecek AAB.** Yeni yükleme anahtarıyla imzalı (sertifika aşağıda). Reklamlar **test** kimlikleri: dahili/kapalı test için. |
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

## Yükleme anahtarı (yeni paket için yeni anahtar)

23.12.2026'da oluşturuldu: PKCS12, RSA 4096, takma ad `upload`, `CN=Magic Lumos Software, O=Magic Lumos Software,
C=TR`, geçerlilik 10.05.2054'e kadar.
- Sertifika SHA-256: `9A:93:06:9C:89:3E:34:21:7B:5C:E3:44:DC:01:12:4E:FF:7A:15:A6:F0:D0:F7:A7:36:DF:60:F8:7C:66:E1:7B`
- Sertifika SHA-1: `13:E8:D7:FA:D7:0C:E5:D8:25:ED:72:B6:04:5F:B4:F4:59:89:EC:89`

**Anahtar ve şifresi bu depoda ve bu klasörde yoktur.** Yalnızca sahibine verilen teslim zipinde
(`Prismway_PlayConsole_1.9.0.zip` › `02_IMZA_ANAHTARI_GIZLI/`) bulunur.

1.8.0'ın `com.isikyolu.game` için oluşturulan eski anahtarı bu yeni paket için kullanılmaz. Play Console'da yeni
paket adı **yeni bir uygulama** olarak oluşturulur; ilk AAB'yi yüklediğinde bu yükleme anahtarı kaydolur.

Sonraki sürümleri aynı anahtarla imzala (adımlar `Prismway_Guncelleme_Rehberi.docx` içinde):

```
# 1) ~/.gradle/gradle.properties (proje klasörüne değil)
uploadStoreFile=/home/<kullanıcı>/magiclumos-prismway-upload.jks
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
