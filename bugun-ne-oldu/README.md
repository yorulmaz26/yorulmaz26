# Bugün Ne Oldu?

> Bugün yaşadıkların, yarının en güzel anıları. — **Magic Lumos Software**

Kullanıcının günlük yaşantısını yazı, fotoğraf, tarih ve ruh hâliyle kaydettiği, hesap gerektirmeyen,
çevrimdışı (offline-first) kişisel dijital hafıza uygulaması. Bu klasör repodaki Kuaförüm Cepte projesinden
tamamen bağımsız bir Gradle projesidir.

## Aşama durumu

| Aşama | Kapsam | Durum |
|---|---|---|
| 1 — MVP / ilk yayın | Günlük (metin + fotoğraf + ruh hâli), takvim, Anılarım, arama/filtre, favori, hatırlatma, kilit, yedek | ✅ 1.0.0 (versionCode 1) |
| 2 — Zengin anılar | Sesli günlük, video, Geçmişte Bugün, zaman kapsülü, yaşam olayları, istatistikler, PDF anı kitabı, yedek biçimi v2 | ✅ Bu sürüm (1.1.0, versionCode 2) — elle cihaz testi bekleyen maddeler TEST_REPORT.md'de |
| 3 — Bulut, premium, AI, çoklu dil | İsteğe bağlı bulut yedek/senkron, Play Billing, onaylı AI, temalar, en/de/fr/it/es | ⏳ Başlanmadı |

Ayrıntılı teknik plan: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) · Test raporu: [`docs/TEST_REPORT.md`](docs/TEST_REPORT.md) ·
Yedek biçimi: [`docs/BACKUP_FORMAT.md`](docs/BACKUP_FORMAT.md) · Gizlilik politikası: [`docs/PRIVACY_POLICY.md`](docs/PRIVACY_POLICY.md) ·
Play veri güvenliği: [`docs/PLAY_DATA_SAFETY.md`](docs/PLAY_DATA_SAFETY.md) · Yayın listesi: [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md)

## Teknoloji

Kotlin 2.2 · Jetpack Compose (Material 3) · MVVM + Repository · Room 2.8 (+ Paging 3) · DataStore · Hilt ·
Navigation Compose (tip güvenli rotalar) · Coroutines/StateFlow · Coil 3 · Android Photo Picker · WorkManager ·
Android Keystore · AndroidX Biometric · Media3 ExoPlayer (ses/video oynatma) · MediaRecorder (AAC ses kaydı) ·
android.graphics.pdf.PdfDocument (PDF) · ExifInterface. minSdk 26, target/compileSdk 36 (Play'in 31 Ağustos 2026'dan itibaren
yeni uygulama ve güncellemeler için istediği seviye). Sürümler `gradle/libs.versions.toml` içinde.

## Derleme ve test

```bash
cd bugun-ne-oldu
./gradlew :app:assembleDebug            # debug APK
./gradlew :app:testDebugUnitTest        # 126 birim + Robolectric uçtan uca test (ekran görüntüleri: app/build/ui-screenshots)
./gradlew :app:connectedDebugAndroidTest # bağlı cihaz/emülatörde uçtan uca test
./gradlew :app:bundleRelease            # Play için AAB (keystore.properties varsa imzalı)
```

Robolectric, Android çalışma zamanını Maven Central'dan indirir; Maven Central'a erişimi kısıtlı ortamlarda
`ROBOLECTRIC_REPO_URL` ortam değişkeniyle bir ayna adresi verilebilir.

GitHub Actions: `.github/workflows/bugun-ne-oldu.yml` (birim testleri, AAB, emülatörde uçtan uca test).

## Sizden gerekenler

1. **Yükleme anahtarı**: `keystore.properties.example` → `keystore.properties` (repoya eklenmez). Play App Signing önerilir.
2. **Play Console**: uygulama kaydı (`com.magiclumos.bugunneoldu`), mağaza metinleri, ekran görüntüleri.
3. **Gizlilik politikası URL'si**: `docs/PRIVACY_POLICY.md` içeriğini herkese açık bir adreste yayınlayın.
4. **Gerçek cihaz testi**: `docs/TEST_REPORT.md` içindeki "elle doğrulanacaklar" listesi (2. aşama: mikrofon, gerçek
   video dosyaları, kapsül bildirimi zamanı, PDF'in farklı PDF okuyucularda görünümü, 1.0.0'dan güncelleme).
