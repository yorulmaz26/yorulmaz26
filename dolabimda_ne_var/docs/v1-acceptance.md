# V1 kabul kapısı ve test sonuçları

Sürüm: **1.0.0+1**. Etiket: `dolabimda-v1.0.0`. Kapsam: sözleşmedeki "Güçlü ilk yayın" (V1).
V2 başlatılmamıştır. V2/V3 rotaları `ComingSoonScreen` gösterir (bkz. `modules.md`).

## Bu ortamda çalıştırılan doğrulamalar

| Adım | Sonuç |
|---|---|
| `flutter analyze` | ✅ Sorun yok |
| `flutter test` (birim + widget + akış + golden + manifest + şema) | ✅ **207/207 geçti** |
| Golden referansları (10 ekran × 4 görünüm + Stil Dünyası) | ✅ Üretildi, `docs/baseline/v1/` |
| Dar ekran (320 dp) + 2.0 yazı ölçeği taşma testi | ✅ |
| Tasarım belirteçleri: 6 palet WCAG AA (≥ 4.5:1) | ✅ |
| Drift şema anlık görüntüsü / geçiş testi | ✅ |
| Firestore + Storage güvenlik kuralları (Firebase emülatörü, `firebase/rules-tests`) | ✅ 9/9 |
| `integration_test/app_test.dart` senaryoları, host VM'de (sahte yollarla) | ✅ 7/7 |

Test dağılımı: `test/core` (yönlendirici, belirteçler, özellik kaydı, l10n, para/tarih),
`test/drift`, `test/manifests`, `test/features/*` (wardrobe, outfits, calendar, onboarding,
auth, home, notifications, shopping, stats, profile), `test/goldens`.

## Bu ortamda ÇALIŞTIRILAMAYAN adımlar (açıkça)

| Adım | Neden | Nerede çalışır |
|---|---|---|
| Android release APK/AAB derlemesi | Bu oturumun ağı `dl.google.com`'u (Android SDK) engelliyor | GitHub Actions: `.github/workflows/dolabimda-flutter.yml` → `android` işi; çıktılar artifact olarak yüklenir |
| Cihaz/emülatörde entegrasyon testleri | Emülatör yok | Aynı iş akışındaki `integration` işi (API 34 emülatör) veya `flutter test integration_test -d <cihaz>` |
| Gerçek Firebase ile e-posta doğrulama / Google girişi | Depoda gerçek Firebase yapılandırması yok (bilinçli) | `docs/firebase-setup.md` adımlarından sonra elle |
| iOS derlemesi | macOS gerekir | İş akışında elle tetiklenen `ios` işi (imzasız) |
| Play Console yüklemesi | Yayın imza anahtarı ve hesap gerekir | `DNV_KEYSTORE_*` gizli değişkenleri tanımlanınca AAB yayın anahtarıyla imzalanır |

İmza anahtarı tanımlı değilse CI, AAB'yi **debug anahtarıyla** imzalar ve uyarı verir. O dosya Play Console'a yüklenemez.

## Yayın öncesi elle kontrol listesi

- [ ] `env/prod.json` (`env/prod.example.json`'dan) gerçek Firebase değerleriyle; `google-services.json` / `GoogleService-Info.plist` eklendi
- [ ] Firebase Auth: E-posta/Parola ve Google açık; SHA-1/SHA-256 Firebase'e girildi
- [ ] `firebase deploy --only firestore:rules,storage` yapıldı
- [ ] Gerçek cihazda: misafir → kayıt → doğrulama e-postası → aktarım iletişim kutusu → veriler hesapta
- [ ] Hesap silme (yakın tarihli giriş ister) ve "yerel verileri sil"
- [ ] Bildirim izni reddedildiğinde hatırlatma kapalı kalır; izin verilince planlı hatırlatma gelir
- [ ] Android Photo Picker (genel galeri izni istenmez), kamera, kırpma, arka plan kaldırma
- [ ] 6 dil (tr, en, it, de, fr, es) göz kontrolü; uzun Almanca/Fransızca metinlerde kesilme yok
- [ ] Play veri güvenliği formu `privacy-and-play-console.md`'ye göre dolduruldu
- [ ] Mağaza metinleri ve ekran görüntüleri `store-listing.md`'ye göre

## Kapsam dışı (sözleşme gereği)

Fiş/garanti (madde 19) ve ana ekran widget'ı (madde 21) yoktur; bunlar için kart da gösterilmez.
Ödeme, yapay zekâ puanı ve sahte API yanıtı yoktur. Uygulama yasal uyumluluk iddiasında bulunmaz.

## Bilinen sınırlamalar

- Arka plan kaldırma ve etiket önerisi ML Kit ile cihazda çalışır. Model ilk kullanımda Google Play hizmetleri üzerinden inebilir; inemezse özellik "kullanılamıyor" der ve parça yine eklenebilir.
- Hesap verisi V1'de cihazda tutulur; bulut eşitleme V2'dedir (`v2-interfaces-and-migration.md`).
- Destek ekranı sürümü `kCurrentProductVersion` sabitinden gösterir.

## Bağımlılıklar ve lisanslar

Tam sürümler `pubspec.lock` dosyasındadır.

| Paket | Sürüm | Lisans |
|---|---|---|
| material_ui | 1.14.0 | BSD-3-Clause |
| flutter_riverpod | 3.5.0 | MIT |
| go_router | 18.2.1 | BSD-3-Clause |
| drift | 2.36.0 | MIT |
| drift_flutter | 0.3.1 | MIT |
| path_provider | 2.1.6 | BSD-3-Clause |
| path | 1.9.1 | BSD-3-Clause |
| uuid | 4.7.0 | MIT |
| intl | 0.20.3 | BSD-3-Clause |
| image | 4.13.1 | MIT |
| image_picker | 1.2.4 | Apache-2.0 |
| image_cropper | 14.0.0 | BSD-3-Clause |
| firebase_core | 5.3.0 | BSD-3-Clause |
| firebase_auth | 7.2.0 | BSD-3-Clause |
| google_sign_in | 7.2.0 | BSD-3-Clause |
| flutter_local_notifications | 23.2.0 | BSD-3-Clause |
| timezone | 0.11.2 | BSD-2-Clause |
| flutter_timezone | 5.1.1 | Apache-2.0 |
| shared_preferences | 2.5.6 | BSD-3-Clause |
| share_plus | 13.3.1 | BSD-3-Clause |
| google_mlkit_subject_segmentation | 0.3.2 | MIT |
| google_mlkit_image_labeling | 1.0.3 | MIT |
| collection | 1.19.1 | BSD-3-Clause |
| crypto | 3.0.8 | BSD-3-Clause |
| url_launcher | 6.3.3 | BSD-3-Clause |
