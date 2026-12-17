# İlk yayın kontrol listesi (1.0.0 / versionCode 1)

| Madde | Durum |
|---|---|
| Uygulama adı "Bugün Ne Oldu?", paket `com.magiclumos.bugunneoldu` (debug: `.debug`) | ✅ |
| minSdk 26 · targetSdk/compileSdk 36 (Play: 31.08.2026 sonrası yeni uygulama/güncelleme için API 36) | ✅ |
| Uyarlanabilir + monokrom launcher simgesi, Android 12+ splash (core-splashscreen) | ✅ |
| İzinler en aza indirildi (bkz. PLAY_DATA_SAFETY.md); INTERNET izni yok | ✅ birleşik manifest kontrol edildi |
| Bildirim kanalı "Günlük hatırlatma", Android 13+ çalışma zamanı izni, ret durumu | ✅ testli |
| Fotoğraf erişimi: Photo Picker (READ_MEDIA_* izni yok) | ✅ |
| `allowBackup=false` + data_extraction_rules (bulut/cihaz aktarımı hariç) | ✅ |
| R8 küçültme + kaynak daraltma ile release derlemesi | ✅ `bundleRelease` başarılı |
| İmzalı AAB | ✅ geçici anahtarla imzalandı ve `jarsigner` ile doğrulandı — **gerçek yükleme anahtarı sizde** |
| Gizlilik politikası herkese açık URL | ⏳ `PRIVACY_POLICY.md` yayınlanmalı |
| Veri güvenliği formu | ⏳ `PLAY_DATA_SAFETY.md` taslağına göre doldurulmalı |
| Gerçek cihazda temiz kurulum + güncelleme senaryosu | ⏳ bkz. TEST_REPORT.md |
| Mağaza ekran görüntüleri | `app/build/ui-screenshots` (Robolectric) taslak olarak kullanılabilir; gerçek cihazdan alınması önerilir |

## Sürüm notu (tr-TR, Play için)

İlk sürüm! Günlerini yazı, fotoğraf ve ruh hâliyle kaydet; takvimde gez, anılarında ara, favorilerini işaretle.
Hesap gerekmez, her şey yalnızca telefonunda kalır. İsteğe bağlı günlük hatırlatma ve PIN/biyometrik kilit.
