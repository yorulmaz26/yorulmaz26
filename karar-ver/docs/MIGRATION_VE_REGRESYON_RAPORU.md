# Migration ve regresyon test raporu — 1.1.0 (2. aşama)

Ortam: JDK 17, Gradle 8.14.3, AGP 8.13.2, Robolectric 4.16 (API 35; bildirim testi API 32).
Komut: `./gradlew :domain:test :app:testDebugUnitTest :app:lintRelease :app:assembleRelease` → **BAŞARILI**.

| Kontrol | Sonuç |
|---|---|
| Domain birim testleri | 21 / 21 ✅ |
| Uygulama testleri (Robolectric: Room, ViewModel, Compose UI) | 42 / 42 ✅ (ekran görüntüsü testi dahil) |
| Lint (release) | 0 hata; uyarılar yalnızca daha yeni bağımlılık sürümleri ve “adım adım” ifadesi |
| Release APK | ✅ (~1.9 MB, R8 küçültme açık) |

## 1 → 2 veritabanı migration'ı

`MIGRATION_1_2` yıkıcı değildir: yalnızca `ALTER TABLE ... ADD COLUMN` ve yeni tablolar (`pros_cons`, `templates`,
`template_items`) içerir. `fallbackToDestructiveMigration` **kullanılmaz**.

`MigrationTest` (Room `MigrationTestHelper`, 1.json → 2.json):

| Test | Doğrulanan |
|---|---|
| `migrate1To2_validatesSchema` | Taşınan şema, Room'un 2. sürüm için beklediği şemayla birebir aynı (tablolar, sütunlar, varsayılanlar, indeksler, FK) |
| `migrate1To2_keepsAllMvpRecords` | MVP verisi (karşılaştırma + puanlar + sonuç + not + son seçim, çark sonucu olan hızlı seçim, sonuçsuz taslak) taşındıktan sonra uygulamanın repository'siyle okunur: 3 kayıt aynı sırada; not, son seçim, seçenekler, ölçüt ağırlıkları, sonuçlar korunur; eksik puan eksik kalır; sonucu/son seçimi olan kayıtlar `DECIDED` (decidedAt = updatedAt), taslak `OPEN`; tüm kategoriler `OTHER` |

## 2. aşama kabul testleri

| Kabul ölçütü | Test |
|---|---|
| Eski kayıtlar güncelleme sonrası görünür | `MigrationTest` |
| Şablon oluşturma / düzenleme / silme / çoğaltma | `TemplateRepositoryTest` (4 test) + `Phase2UiTest.createDuplicateAndUseTemplate` (arayüzden oluştur → çoğalt → kullan, seçenekler Hızlı Seçim'e gelir) |
| Hassasiyet analizi hesapları | `SensitivityAnalysisTest` (domain) + `Phase2UiTest.compareShowsChartTableAndSensitivity` (grafik, tablo, hassasiyet kartı görünür) |
| Artı/eksi uçtan uca | `Phase2UiTest.prosConsEndToEnd` (ana sayfa → maddeler → karşılaştır → lider → kaydet → veritabanında doğru) + `Phase2LogicTest.prosConsRoundTripAndShare` + `ProsConsTest` |
| Karar günlüğü uçtan uca | `Phase2UiTest.journalWithNotificationsOffStillSavesReminder` (durum, sonuç notu, 30 gün hatırlatma, kaydet) + `Phase2LogicTest.journalSchedulesAndCancelsReminder` (planla / kaldır / karar silinince iptal) |
| Bildirim izni reddedilince çökme yok, hatırlatma uygulama içinde görünür | `journalWithNotificationsOffStillSavesReminder` (bildirimler kapalı → bilgi notu, hatırlatma yine kaydedilir), `notificationWithoutPermissionIsSkippedWithoutCrash` (API 35, izin yok → `show` false döner), `dueReviewAppearsOnHomeAndOpensDetail` (zamanı gelen değerlendirme ana sayfada, dokununca detaya gider) |
| Paylaşımda özel notlar varsayılan olarak dışarıda | `Phase2LogicTest.shareTextExcludesPrivateNotesByDefault` (karar notu, sonuç notu ve ölçüt gerekçesi yok; anahtar açılınca notlar eklenir) |
| Geçmiş filtreleri ve istatistik | `historyFiltersCombine`, `statsAreSimpleCounts` (yorum/başarı puanı yok, yalnız sayım) |

## Regresyon (1. aşama)

1. aşamanın tüm testleri (Hızlı Seçim, Evet/Hayır, Karşılaştırma, Geçmiş, Ayarlar, onboarding, döndürme, küçük ekran /
büyük yazı, koyu tema, erişilebilirlik etiketleri, süreç ölümü sonrası geri yükleme) yeniden çalıştırıldı: **hepsi geçti**.
Değişiklikler: `DecisionRepositoryTest` yeni `OptionDraft`/`CriterionDraft` imzasına uyarlandı; “Tüm verilerimi sil”
testi artık şablon silme adımını da içeren sırayı bekliyor (davranış aynı).

## Elle doğrulanması gerekenler (gerçek cihaz)

- 1.0.0 kurulu cihaza 1.1.0'ı üstüne kurup kayıtların görünmesi (`adb install -r`).
- Android 13+ cihazda bildirim izni isteği; reddetme ve sonradan Ayarlar'dan geri alma.
- Hatırlatmanın cihaz yeniden başlatıldıktan sonra da gelmesi (WorkManager kalıcı planlama).
- Paylaşım menüsünün metin ve görsel ile açılması.
