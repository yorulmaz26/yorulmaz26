# Karar Ver — Magic Lumos Software

Android için hızlı, anlaşılır ve güvenilir karar destek uygulaması. İki yaklaşımı tek üründe birleştirir:

1. **Şansa bırak** — Hızlı Seçim (çark / animasyonsuz) ve Evet/Hayır. Her seçenek eşit şansa sahiptir.
2. **Ölçütlerle değerlendir** — Kararını Karşılaştır: ölçüt × önem ağırlığı × puan, şeffaf döküm.

> Bu klasör depodaki Kuaförüm Cepte uygulamasından **bağımsız** bir Gradle projesidir; onun dosyalarına dokunmaz.

## Sürüm durumu

| Aşama | İçerik | Durum |
|---|---|---|
| 1 — MVP | Hızlı Seçim, Evet/Hayır, Karşılaştırma, Geçmiş, Ayarlar, Onboarding, çevrimdışı, Room v1 | ✅ |

## Derleme ve çalıştırma

Gereksinimler: Android Studio (Narwhal 2025.1+) veya JDK 17+ ve Android SDK 36.

```bash
cd karar-ver
./gradlew :app:assembleDebug          # debug APK → app/build/outputs/apk/debug/
./gradlew :domain:test :app:testDebugUnitTest   # birim + Robolectric UI testleri
./gradlew :app:lintRelease :app:assembleRelease  # lint + release APK
```

Android Studio'da `karar-ver/` klasörünü ayrı proje olarak açın.
Release imzası için `keystore.properties` (storeFile, storePassword, keyAlias, keyPassword) oluşturun;
dosya yoksa release APK yerel doğrulama amaçlı debug anahtarıyla imzalanır (Play'e yüklenemez).

`ROBOLECTRIC_REPO_URL` ortam değişkeni, Robolectric'in Android jar'larını indireceği Maven aynasını değiştirir (isteğe bağlı).

## Mimari

```
domain/   Saf Kotlin (Android bağımlılığı yok) — test edilebilir iş kuralları
  RandomSource / SecureRandomSource / SeededRandomSource   rastgelelik kaynağı (enjekte edilebilir)
  RandomPicker        eşit olasılıklı seçim, Evet/Hayır
  WeightedScoring     ağırlıklı puanlama, doğrulama, beraberlik
  WheelMath           çark açısı ↔ dilim indeksi
  OptionText          satır başına seçenek, Türkçe kurallı yinelenen tespiti
app/
  data/db             Room: entity'ler, DAO, veritabanı ve migration listesi
  data/repo           DecisionRepository (işlemler transaction içinde)
  data/settings       DataStore ayarları (tema, titreşim, ses, animasyon azaltma, onboarding)
  ui/…                Compose ekranları + ViewModel'ler (MVVM, StateFlow)
  AppContainer        el ile bağımlılık kurulumu (Hilt yerine; proje ölçeğine uygun, test dostu)
```

- **Rastgelelik**: Sonuç `SecureRandom` ile animasyondan *önce* belirlenir; çark yalnızca bu sonuca döner
  (`WheelMath.targetRotation`). Animasyonu azalt ayarında veya “Animasyonsuz seç” ile çark doğrudan sonuca atlar.
- **Puanlama**: toplam = Σ(puan × ağırlık). Eksik puanlar sıfır sayılmaz, hesaplama engellenir;
  eşitlikte “Berabere” gösterilir, zorla kazanan üretilmez. Sonuç ekranında döküm ve uyarı metni bulunur.
- **Çoklu dil**: Tüm metinler `res/values/strings.xml` içinde; sayılar `plurals`, tarihler cihaz yerel ayarıyla biçimlenir.

### Kullanılan sürümler

| | Sürüm |
|---|---|
| minSdk / target / compile | 26 / 36 / 36 |
| AGP / Gradle | 8.13.2 / 8.14.3 |
| Kotlin / KSP | 2.2.21 / 2.3.2 |
| Compose BOM | 2025.10.00 (Material 3) |
| Room / DataStore / Navigation | 2.8.5 / 1.1.7 / 2.9.5 |
| Robolectric | 4.16 |

minSdk 26: `java.time`, adaptive icon, etkin cihazların ~%97'si. Bu sürüm seti depodaki diğer uygulamayla
birlikte derlendiği doğrulanmış settir. Lint daha yeni sürümler bildiriyor (AGP 9.x, Kotlin 2.5, Compose BOM 2026.12);
AGP 9 geçişi ayrı bir iş olarak planlanmalıdır.

## Veri modeli (Room, şema v1)

| Tablo | Alanlar | İlişki / silme |
|---|---|---|
| `decisions` | id, title, type (QUICK_PICK/YES_NO/COMPARE), note, finalChoice, createdAt, updatedAt | kök |
| `decision_options` | id, decisionId, label, position | karar silinince CASCADE |
| `criteria` | id, decisionId, name, weight (1–5), position | karar silinince CASCADE |
| `option_scores` | optionId, criterionId, score (1–5) — PK (optionId, criterionId) | seçenek veya ölçüt silinince CASCADE |
| `decision_results` | id, decisionId, method (WHEEL/INSTANT/YES_NO/WEIGHTED), resultText, isTie, createdAt | karar silinince CASCADE |
| AppSettings (DataStore) | themeMode, haptics, sound, reduceMotion, onboardingDone | “Tüm verilerimi sil” ile sıfırlanır |

Tarihler epoch milisaniye. Şemalar `app/schemas/` altında dışa aktarılır; yıkıcı migration kullanılmaz,
her sürüm artışı `KararVerDatabase.MIGRATIONS` + migration testi gerektirir.

## Test raporu (1. aşama)

`./gradlew :domain:test :app:testDebugUnitTest` → **39 test, 0 hata** (JVM + Robolectric, API 35).

| Alan | Testler |
|---|---|
| Rastgele seçim | her seçenek ulaşılabilir; SecureRandom dağılımı ±%10 tekdüze; deterministik kaynakla beklenen indeks; <2 ve boş seçenek reddi; Evet/Hayır |
| Puanlama | ağırlıklı toplam, beraberlik, eksik puan ≠ 0, tek/boş seçenek, boş ad, geçersiz ağırlık, aralık dışı puan |
| Çark | 2–12 dilim × her indeks × farklı başlangıç: hedef açı doğru dilimde durur |
| Room | ekleme/güncelleme/sonuç geçmişi, karşılaştırma taslağı gidiş-dönüş, CASCADE silme, tümünü silme, veritabanı kapatılıp açılınca verinin korunması |
| ViewModel | yinelenen uyarısı ve onay, çoklu ekleme, düzenle/sil/sırala, animasyon bitmeden sonuç gösterilmemesi, kaydet→güncelle, SavedStateHandle ile süreç ölümü sonrası geri yükleme, karşılaştırmada girdi değişince eski sonucun geçersizleşmesi |
| Compose UI | onboarding → yöntem seçimi; Hızlı Seçim → sonuç → kaydet → geçmiş → onaylı silme → boş durum; Evet/Hayır; karşılaştırma eksik puan → sonuç + döküm; ayarlar tema/animasyon/tüm verileri sil; erişilebilirlik etiketleri; Activity yeniden oluşturma (döndürme); 320×480dp + yazı ölçeği 2.0; koyu tema |

Lint (release): 0 hata; uyarılar yalnızca daha yeni bağımlılık sürümleri ve “adım adım” ifadesi.

`ScreenshotTest` tasarım incelemesi için `app/build/screenshots/` altına PNG üretir.

## Bilinen sınırlamalar

- Bu ortamda KVM olmadığından Android emülatörü çalıştırılamadı; UI akışları Robolectric ile JVM'de doğrulandı.
  Yayın öncesi en az bir gerçek cihazda (ve TalkBack açıkken) elle kontrol gerekir — bkz. `docs/RELEASE_CHECKLIST.md`.
- Çark animasyonu sırasında ekran döndürülürse animasyon baştan oynar (sonuç değişmez).
- Yalnızca Türkçe metinler mevcut; mimari çoklu dile hazır.

Belgeler: [`docs/PLAY_STORE.md`](docs/PLAY_STORE.md) · [`docs/PRIVACY_POLICY.md`](docs/PRIVACY_POLICY.md) · [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md)
