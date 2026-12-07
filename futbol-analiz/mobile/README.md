# Çift Model Futbol — Android uygulaması (APK)

Next.js arayüzünün statik çıktısı (`frontend/out`) [Capacitor](https://capacitorjs.com/) ile bir Android
uygulamasına paketlenir. Uygulama iki veri modunda çalışır (bkz. [docs/MIMARI.md §8](../docs/MIMARI.md)):

1. **Canlı** — Ayarlar sayfasında girdiğiniz sunucudaki API'den (ör. `http://192.168.1.20:8000`) veri çeker.
2. **Anlık görüntü** — gerçek veriyle üretilmiş JSON paketi; sunucu olmadan incelenebilir. Paket APK'ya
   gömülebilir ve uygulama onu **her gün kendiliğinden günceller**: GitHub Actions'ın yayımladığı günlük paketi
   indirir, doğrular ve kullanır ([docs/GUNCELLEME.md](../docs/GUNCELLEME.md)). Paketin üretim tarihi arayüzde
   açıkça gösterilir ([docs/API.md §9](../docs/API.md)).

| | |
|---|---|
| Uygulama kimliği | `com.ciftmodel.futbol` |
| Ad | Çift Model Futbol |
| Capacitor | 8.3.8 (`@capacitor/app`, `@capacitor/splash-screen`) |
| Android | minSdk 24 (Android 7.0) · targetSdk/compileSdk 36 |
| Araç zinciri | Android Gradle Plugin 8.13.0 · Gradle 8.14.3 (wrapper) · JDK 21 |

> **Neden Capacitor 8?** En güncel sürüm 9.x'in CLI'ı Node.js 24 ister (`engines: node >= 24`, çalışırken
> denetler); proje ve CI Node.js 22 kullandığı için hâlâ bakımı süren 8.3.x hattı seçildi. 9.x'e geçiş için
> Node 24 + `npx cap migrate` gerekir (9.x: compileSdk/targetSdk 37, minSdk 26, AGP 9.4, Gradle 9.8).

## Gereksinimler

* **Node.js 22+** ve npm 10+
* **JDK 21** (ör. Temurin 21) — `java -version` 21 göstermeli
* **Android SDK**: `platforms;android-36`, `build-tools;35.0.0` ve `platform-tools`
  (`ANDROID_HOME` ortam değişkeni; tanımlı değilse betik `/opt/android-sdk` dener)
  ```bash
  sdkmanager --sdk_root="$ANDROID_HOME" "platform-tools" "platforms;android-36" "build-tools;35.0.0"
  ```
* İnternet: ilk derlemede Gradle dağıtımı (services.gradle.org → github.com sürüm dosyaları) ve bağımlılıklar
  (maven.google.com, repo1.maven.org) indirilir.

## APK derleme

```bash
cd futbol-analiz/mobile
./build-apk.sh
```

Betik sırasıyla şunları yapar:

1. `../frontend` içinde `npm ci && npm run build` (statik çıktı `frontend/out`) — `--skip-web` ile atlanır,
2. `frontend/out` → `mobile/www` (her seferinde temizlenerek; `frontend/out` hiç değiştirilmez),
3. `--snapshot <dizin>` verildiyse içeriği `www/snapshot/` altına kopyalar,
4. gerekirse `npm ci` (mobile) ve `npx cap sync android`,
5. `./gradlew assembleDebug` (yayın anahtarı verildiyse `assembleRelease`),
6. APK'yı `dist/cift-model-futbol-<sürüm>-debug.apk` olarak kopyalar ve yanına `.sha256` yazar.

Sürüm `mobile/package.json` içindeki `version` alanından gelir (`versionName`); `versionCode` =
`major*10000 + minor*100 + patch` (ör. 0.2.0 → 200). Yeni bir sürüm yayımlarken `version`'ı
`frontend/package.json` ile **birlikte** artırın: uygulamanın gösterdiği ve yeni sürüm bildirimiyle karşılaştırdığı
sürüm frontend'inkidir.

Seçenekler:

| Seçenek | Açıklama |
|---|---|
| `--skip-web` | Frontend derlemesini atla, mevcut `frontend/out` kullanılır |
| `--web-dir <dizin>` | `frontend/out` yerine başka bir statik dizini paketle |
| `--snapshot <dizin>` | Anlık görüntüyü göm (aşağıya bakın) |
| `FA_GRADLE_ARGS="--offline"` | Gradle'a ek argümanlar |

İlk derleme (Gradle ve bağımlılık indirmeleri dahil) birkaç dakika sürer; sonrakiler önbellekten daha hızlıdır.
Android Studio ile çalışmak için `npx cap sync android` sonrası `android/` dizinini açın.
Yerel birim testleri: `cd android && ANDROID_HOME=/opt/android-sdk ./gradlew testDebugUnitTest`.

**Sayfa yolları:** Capacitor'ın yerel sunucusu uzantısız her yola kök `index.html`'i döndürür. Next.js statik
çıktısı ise her sayfayı ayrı dosyaya yazar (`trailingSlash: true` → `/mac/` = `mac/index.html`). Tam sayfa
yüklemelerinin (yenileme, `location.assign`) doğru sayfayı açması için `MainActivity`, uzantısız istekleri
varsa ilgili `…/index.html` (ya da `….html`) dosyasına yönlendirir (`StaticExportWebViewClient`); yoksa
Capacitor'ın varsayılan davranışı sürer.

## Anlık görüntü ile derleme (sunucusuz mod)

Önce backend'de gerçek veriden anlık görüntü üretin, sonra APK'ya gömün:

```bash
# backend (veritabanı ve eğitilmiş modeller hazır olmalı)
cd futbol-analiz/backend
python -m futbol_analiz export-snapshot --out /tmp/fa-snapshot

# APK
cd ../mobile
./build-apk.sh --snapshot /tmp/fa-snapshot
```

Betik `meta.json`'ın varlığını ve `data_mode = "snapshot"` olduğunu denetler, üretim tarihini yazdırır.
Anlık görüntü yalnızca `mobile/www` kopyasına eklenir; `frontend/out` kirlenmez. Gömülü anlık görüntü derleme
anının verisidir ve yalnızca başlangıç noktasıdır: otomatik güncelleme açıkken (varsayılan) uygulama daha yeni
günlük paketi indirir ve onu kullanır. Gömülü anlık görüntü olmadan derlenen APK (ör. CI) veriyi ilk açılışta indirir.

## Veri güncellemeleri

Uygulamadaki **Ayarlar › Güncellemeler** kartı:

* **Verileri otomatik güncelle** (varsayılan açık): açılışta ve uygulama yeniden öne geldiğinde, son denetimden
  20 saat geçtiyse günlük paketi sessizce denetler, daha yeniyse indirir, boyut + SHA-256 ile doğrular ve kurar.
* **Şimdi güncelle**: elle denetim (ilerleme: indiriliyor %, doğrulanıyor, açılıyor, kaydediliyor).
* **Gömülü veriye dön**: indirilen paketi siler (gömülü anlık görüntüsü olmayan derlemede veri, sonraki güncellemeye
  kadar gösterilemez).
* **Gelişmiş: güncelleme adresi**: manifest adresi; varsayılan
  `https://raw.githubusercontent.com/yorulmaz26/yorulmaz26/futbol-analiz-veri/manifest.json`. Derlemede
  `NEXT_PUBLIC_UPDATE_URL` ortam değişkeniyle değiştirilebilir (CI bunu derlendiği deponun adresiyle verir).
* Yeni bir APK sürümü yayımlandığında kartta **Yeni uygulama sürümü** bildirimi ve indirme bağlantısı görünür.

Uygulama güncellemeleri için internet gerekir (her güncelleme ≈ 9 MB); indirilen veri cihazda (IndexedDB) saklanır
ve çevrimdışı da kullanılır. Veri üretimi, yayın ve sorun giderme: [docs/GUNCELLEME.md](../docs/GUNCELLEME.md).

## Telefona yükleme

1. APK'yı telefona aktarın (USB, bulut sürücü, e-posta …) ya da USB hata ayıklama açıkken:
   `adb install -r dist/cift-model-futbol-<sürüm>-debug.apk`
2. Dosyayı telefonda açın. İlk seferde Android **"bilinmeyen uygulamaları yükleme"** izni ister:
   *Ayarlar → Uygulamalar → (APK'yı açtığınız uygulama, ör. Dosyalar/Chrome) → Bilinmeyen uygulamaları yükle → İzin ver*.
3. Play Protect uyarısı çıkarsa "Yine de yükle" seçeneğiyle devam edin (uygulama mağaza dışından yüklendiği için).

## Uygulamada sunucu adresi (canlı mod)

1. Bilgisayarda API'yi tüm ağ arabirimlerinde başlatın:
   `uvicorn futbol_analiz.api.app:app --host 0.0.0.0 --port 8000`
   (ya da `python -m futbol_analiz serve`).
2. Bilgisayarın yerel IP'sini bulun (Linux/macOS: `ip addr` / `ifconfig`, Windows: `ipconfig`), ör. `192.168.1.20`.
3. Telefon aynı Wi-Fi ağındayken uygulamada **Ayarlar** sayfasını açın, sunucu adresine
   `http://192.168.1.20:8000` yazıp kaydedin.

Notlar:
* Uygulama düz HTTP'ye (cleartext) izin verir (`network_security_config.xml`, `server.cleartext`,
  `android.allowMixedContent`); bu, yerel ağdaki sunucu içindir. İnternete açık bir sunucu için HTTPS kullanın.
* Uygulamanın web kökeni `https://localhost`'tur. API'de `FA_CORS_ORIGINS` ile köken kısıtladıysanız
  `https://localhost` değerini ekleyin (varsayılan `*` ise ek ayar gerekmez).
* Bilgisayarın güvenlik duvarı 8000 numaralı porta gelen bağlantılara izin vermelidir.

## İmzalama

* Varsayılan çıktı **debug anahtarıyla imzalı** bir APK'dır; kişisel kullanım ve test içindir.
* Android, bir uygulamanın güncellemesini **yalnızca aynı anahtarla imzalanmışsa** kabul eder. Debug anahtarı
  her makinede farklıdır (`~/.android/debug.keystore`; GitHub Actions'ta her çalıştırmada yenidir). Farklı bir
  makinede derlenmiş APK'yı yüklemeden önce eski uygulamayı kaldırmanız gerekir (yerel ayarlar silinir).
* Kalıcı imza, uygulama içi güncelleme ve **Play Store** için bir yayın (release) anahtarı oluşturun ve depoya
  **koymayın**. Yardımcı betik anahtarı depo dışında üretir (depo içine yazmayı reddeder) ve GitHub Actions için
  gereken dört gizli değişkeni (`FA_KEYSTORE_BASE64`, `FA_KEYSTORE_PASSWORD`, `FA_KEY_ALIAS`, `FA_KEY_PASSWORD`)
  yazdırır:
  ```bash
  ./scripts/make-release-keystore.sh      # → ~/anahtarlar/cift-model-futbol-release.jks (-o ile değiştirilebilir)
  FA_KEYSTORE_PATH=~/anahtarlar/cift-model-futbol-release.jks FA_KEYSTORE_PASSWORD=… FA_KEY_ALIAS=fa \
          ./build-apk.sh          # → dist/cift-model-futbol-<sürüm>-release.apk
  ```
  Elle de oluşturulabilir: `keytool -genkeypair -v -keystore <depo dışı yol>.jks -alias fa -keyalg RSA -keysize 4096 -validity 10000`.
  `FA_KEY_PASSWORD` verilmezse anahtar deposu şifresi kullanılır. Anahtarı ve şifreleri yedekleyin: kaybolursa
  aynı uygulamaya güncelleme yayımlanamaz. Play Store yükleme için genellikle AAB istenir
  (`cd android && ./gradlew bundleRelease`).

## Sürekli entegrasyon

`.github/workflows/futbol-analiz-apk.yml`, `futbol-analiz/**` değişikliklerinde ve elle tetiklemede
(workflow_dispatch) frontend'i derleyip bir APK üretir ve **Actions → çalıştırma → Artifacts** altında
`cift-model-futbol-apk` olarak yükler. Bu APK'ya anlık görüntü gömülmez: uygulama ilk açılışta verileri
`futbol-analiz-veri` dalındaki manifestten (`NEXT_PUBLIC_UPDATE_URL`) indirir; canlı sunucu modu isteğe bağlıdır.

`FA_KEYSTORE_BASE64` (`base64 -w0 anahtar.jks`), `FA_KEYSTORE_PASSWORD`, `FA_KEY_ALIAS` ve isteğe bağlı
`FA_KEY_PASSWORD` gizli değişkenleri tanımlanırsa (bkz. `scripts/make-release-keystore.sh`) imzalı release APK
üretilir; çalıştırma varsayılan daldaysa APK ve `.sha256` dosyası ayrıca **`futbol-analiz-v<sürüm>`** GitHub
sürümü olarak yayımlanır ("en son sürüm" olarak işaretlenmez). Günlük veri iş akışı bu sürümü manifestte
duyurur ve uygulama yeni sürümü bildirir. Yayımlanmış bir sürümün APK'sı **değiştirilmez**: aynı sürüm zaten APK
ile yayımlanmışsa sürüm adımı bir bildirimle atlanır (derlemeler bayt bayt aynı olmadığından yeniden derlenen
APK'nın SHA-256'sı farklıdır ve manifestteki özet yanlış olurdu); yeni bir APK yayımlamak için `version`'ı
`mobile/package.json` ve `frontend/package.json` içinde birlikte artırın. Sürüm var ama APK'sı yoksa (ör. yarıda
kalmış bir çalıştırma) dosyalar eklenir. Ayrıntılar: `docs/GUNCELLEME.md` §6. Gizli değişkenler yoksa APK her
çalıştırmada farklı bir debug anahtarıyla imzalanır: önceki bir kurulumun üzerine yüklenemez, önce eski
uygulamayı kaldırın.

## Dizin yapısı

```
mobile/
  build-apk.sh             derleme betiği
  capacitor.config.json    appId, webDir=www, cleartext, allowMixedContent, koyu tema
  package.json             sürüm (tek kaynak) ve Capacitor bağımlılıkları
  scripts/generate_assets.py  ikon ve açılış ekranı üreticisi (Pillow)
  scripts/make-release-keystore.sh  yayın anahtarı + GitHub gizli değişkenleri (depo dışına yazar)
  android/                 Capacitor Android projesi (kaynak; derleme çıktıları git dışında)
  www/                     derleme sırasında kopyalanan web içeriği (git dışında)
  dist/                    üretilen APK'lar ve sha256 (git dışında)
```

İkon ve açılış ekranı özgün, marka/arma içermeyen basit bir tasarımdır (koyu zemin, 1/X/2 olasılık
çubukları ve top). Değiştirmek için `scripts/generate_assets.py`'yi düzenleyip `python3 scripts/generate_assets.py`
çalıştırın.
