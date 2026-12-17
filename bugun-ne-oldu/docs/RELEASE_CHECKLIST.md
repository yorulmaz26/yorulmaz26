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

---

# 2. aşama güncellemesi (1.1.0 / versionCode 2)

| Madde | Durum |
|---|---|
| versionCode 2, versionName 1.1.0 | ✅ |
| Room şema v1 → v2 migration (5 sütun + 4 tablo), açılıştan önce otomatik DB yedeği (`noBackupFilesDir/db-backups`) | ✅ testli (`MigrationTest`); gerçek cihazda 1.0.0 → 1.1.0 güncellemesi ⏳ |
| Yeni izin yalnızca `RECORD_AUDIO` (+ `uses-feature microphone required=false`); INTERNET yok | ✅ birleşik release manifesti kontrol edildi |
| FileProvider (`.exports`) dışa kapalı, yalnızca `cache/exports/` | ✅ |
| R8 + kaynak daraltma ile `bundleRelease` (Media3, ExifInterface dahil) | ✅ yerelde başarılı (8,9 MB AAB, imzasız — `keystore.properties` sizde) |
| Yedek biçimi v2; 1.0.0 yedekleri okunur | ✅ testli (`BackupV2Test`) |
| Veri güvenliği formu: mikrofon notu | ⏳ PLAY_DATA_SAFETY.md'ye göre güncellenmeli |
| Gizlilik politikası (mikrofon, video, kapsül, PDF) | ⏳ PRIVACY_POLICY.md güncellendi, yayınlanmalı |
| Gerçek cihaz maddeleri | ⏳ TEST_REPORT.md › 2. aşama › elle doğrulanacaklar |

## Sürüm notu (tr-TR, Play için — 1.1.0, 500 karakter sınırına uygun)

Anıların artık daha canlı!
• Sesli günlük: anını sesinle kaydet.
• Video ekle: kısa videolarını kayıtlarına iliştir.
• Geçmişte Bugün: önceki yıllarda bugün neler yazdığını gör.
• Zaman kapsülü: geleceğe mektup bırak, günü gelince açılsın.
• Önemli olaylar: doğum günü, mezuniyet, taşınma… yıl dönümleriyle takvimde.
• İstatistikler: yazma alışkanlığına sakin bir bakış.
• PDF anı kitabı: bir ayın ya da yılın anılarını PDF yap, kaydet ya da paylaş.
Her şey yine yalnızca telefonunda.

## Mağaza açıklamasına eklenecek kısa metin (öneri)

Sesli günlük ve video ekleme isteğe bağlıdır; mikrofon yalnızca kayıt başlattığında kullanılır. Zaman kapsülleri açılış
gününe kadar kilitli kalır. PDF anı kitabı cihazında hazırlanır, yalnızca sen istersen paylaşılır. Hesap gerekmez, internet izni yoktur.

# 3. aşama güncellemesi (2.0.0 / versionCode 3)

| Madde | Durum |
|---|---|
| versionCode 3, versionName 2.0.0 | ✅ |
| Room v2 → v3 (yalnızca ek tablo/tetikleyici; migration öncesi otomatik yedek) | ✅ testli (`MigrationTest`) |
| Uygulamada API anahtarı/sır yok; AI anahtarı Secret Manager'da, ödeme doğrulaması sunucuda | ✅ (kod incelemesi; THREAT_MODEL.md) |
| Bulut/AI/telemetri varsayılan kapalı, açık onayla açılır | ✅ testli |
| Android 178/178, backend 34 + 14 kural + 4 entegrasyon | ✅ TEST_REPORT.md |
| `bundleRelease` (R8) | ✅ imzasız AAB, `google-services.json` olmadan |
| Firebase staging/prod projeleri, `google-services.json`, SHA-1/SHA-256 | ⏳ [sizde] — backend/README.md |
| Secret Manager: AI anahtarı; `firebase deploy --only functions,firestore:rules,storage` | ⏳ [sizde] |
| Play Console: `premium` aboneliği, `monthly`/`yearly` temel planları, RTDN (`play-rtdn`), servis hesabı yetkisi | ⏳ [sizde] |
| App Check (Play Integrity) kaydı | ⏳ [sizde] |
| Lisans test hesaplarıyla ödeme senaryoları | ⏳ [sizde] — TEST_REPORT.md › 3. aşama |
| Gizlilik politikası (2.0.0 taslağı) hukuki inceleme + yayın; hesap silme sayfası URL'si | ⏳ [sizde] |
| Veri güvenliği formu (PLAY_DATA_SAFETY.md › 2.0.0) | ⏳ [sizde] |
| Mağaza girişleri: en/de/fr/it/es başlık, açıklama, ekran görüntüleri; sürüm notları (stage3/RELEASE_NOTES.md) | ⏳ [sizde] |
| Çevirilerin anadil gözden geçirmesi | ⏳ önerilir |
| Kademeli yayın (%5 → %20 → %100) ve geri alma planı (stage3/ROLLBACK_PLAN.md) | ⏳ [sizde] |
