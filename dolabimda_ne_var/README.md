# ClosetNexa — Dolabımda Ne Var?

*Your Wardrobe. Your Style. Your World.* · *Senin Dolabın. Senin Tarzın. Senin Dünyan.*

Görünen ad: Türkçede **Dolabımda Ne Var? – ClosetNexa**, diğer dillerde **ClosetNexa**. Paket kimliği (`com.magiclumos.dolabimda_ne_var`) ve imza değişmez.

**Magic Lumos Software** · Flutter (Android öncelikli, iOS uyumlu) · Material 3 · Riverpod · GoRouter · Drift/SQLite · Firebase Authentication

Kişisel gardırop uygulaması: fotoğrafla kıyafet ekleme (tekli/toplu), dolap düzeni ve filtreleme, kombin oluşturma, kurallara dayalı temel kombin önerisi, takvim ve giyilme takibi, alışveriş listesi ve gardırop analizi. Üyelik (e-posta/parola + Google) ve çevrimdışı misafir modu.

## Çeviriler

Altı dil: tr, en, it, de, fr, es. Kaynak `lib/l10n/app_<dil>.arb` (şablon `app_en.arb`). Metin ekleyip değiştirdikten sonra:

```bash
flutter gen-l10n && dart run tool/gen_l10n_lookup.dart
```

Ekranlar sabit anahtarlarla (`context.tr('home.today_outfit')`) çalışır; her ARB girdisinin açıklaması `key: <anahtar>` biçimindedir. CI, üretilen dosyaların güncel olduğunu, bütün dillerin aynı anahtarlara ve yer tutuculara sahip olduğunu denetler. Cihaz dili desteklenmiyorsa İngilizce kullanılır; Ayarlar'da "Cihaz dili" seçeneği vardır.

V1 kapsamı ve kabul kapısı: [`docs/v1-acceptance.md`](docs/v1-acceptance.md)

## Hızlı başlangıç

```bash
# Flutter 3.50.x (stable) gerekir
flutter pub get
flutter run                                   # Firebase'siz: yalnızca misafir modu
flutter run --dart-define-from-file=env/dev.json   # Firebase/emülatör ile (bkz. docs/firebase-setup.md)
```

`env/*.example.json` dosyalarını kopyalayın (`env/dev.json`, `env/staging.json`, `env/prod.json`); bu dosyalar depoya eklenmez. Gizli anahtar içermezler.

## Test ve kalite

```bash
flutter analyze
flutter test                                   # birim + widget + akış + golden
flutter test test/goldens --update-goldens     # yalnızca bilinçli tasarım düzeltmesinde
flutter test test/manifests --dart-define=UPDATE_MANIFESTS=true   # token/rota manifestlerini yeniden üret
cd firebase/rules-tests && npm install && npm test                # Firestore/Storage kuralları (emülatör)
flutter test integration_test --dart-define-from-file=env/dev.json  # cihaz/emülatör gerekir
```

## Derleme

```bash
flutter build apk --release --dart-define-from-file=env/prod.json        # test APK
flutter build appbundle --release --dart-define-from-file=env/prod.json  # Play Console AAB
```

Yayın imzası: `android/key.properties.example` → `android/key.properties` (depoya eklenmez). Dosya yoksa release derlemesi debug anahtarıyla imzalanır ve Play Console'a yüklenemez.
CI: `.github/workflows/dolabimda-flutter.yml` (analiz, testler, APK + AAB artefaktları; imza ve ortam gizli değişkenlerden).

## Yapı

```
lib/
  app/                    Uygulama kökü ve ekran eşlemesi (featureId → ekran)
  core/
    design_system/        AppTheme, AppTokens, AppIcon, bileşenler, ComingSoonScreen, FeatureGate
    routing/              GoRouter: 5 sabit sekme (StatefulShellRoute), açılış yönlendirmesi
    flags/                FeatureRegistry: tek merkezi özellik/rota kaydı
    auth/                 AuthService sözleşmesi, Firebase uygulaması
    persistence/          Drift veritabanı (şema 1), cihaz tercihleri
    localization/         6 dil (tr, en, it, de, fr, es); kaynak lib/l10n/*.arb (gen-l10n)
    notifications/        Yerel bildirimler (izin yalnızca ihtiyaç anında)
    config/               Derleme zamanı ortam (dev/staging/prod)
  features/<featureId>/{presentation,domain,data}
    wardrobe, outfits, calendar, shopping, stats, home, notifications,
    onboarding, auth, profile, style_world (V1: yalnızca sözleşme + test-only tasarım)
test/                     birim, widget, akış, golden, manifest testleri
integration_test/         cihaz üzerinde uçtan uca akışlar
firebase/                 güvenlik kuralları, emülatör yapılandırması, kural testleri
docs/                     sözleşmeler ve yayın belgeleri
drift_schemas/            kayıtlı şema dökümleri (migration testleri için)
```

## Belgeler

| Belge | İçerik |
|---|---|
| [`docs/design-system.md`](docs/design-system.md) · [`design-tokens.json`](docs/design-tokens.json) | Tasarım sözleşmesi, paletler, kontrast, ölçüler |
| [`docs/route-manifest.json`](docs/route-manifest.json) · [`docs/modules.md`](docs/modules.md) | Özellik/rota haritası, modül ekran şablonları ve durumları |
| [`docs/database-schema.md`](docs/database-schema.md) | Yerel DB şeması |
| [`docs/suggestion-rules.md`](docs/suggestion-rules.md) | Temel kombin önerisi kuralları |
| [`docs/firebase-setup.md`](docs/firebase-setup.md) | Firebase kurulumu, ortamlar, emülatör, kurallar |
| [`docs/privacy-and-play-console.md`](docs/privacy-and-play-console.md) | Veri envanteri, veri güvenliği formu, Play kontrol listesi |
| [`docs/store-listing.md`](docs/store-listing.md) | 6 dilde mağaza metni ve ekran görüntüsü gereksinimleri |
| [`docs/v2-interfaces-and-migration.md`](docs/v2-interfaces-and-migration.md) | V2 servis arayüzleri ve migration planı |
| [`docs/design-decisions.md`](docs/design-decisions.md) | Tasarım kararları ve düzeltme kayıtları |
| [`docs/v1-acceptance.md`](docs/v1-acceptance.md) | Kabul kapısı, test sonuçları, çalıştırılamayan adımlar |
| [`docs/baseline/v1/`](docs/baseline/v1/) | V1 ekran referansları (golden) |

## Lisanslar

Kullanılan paketlerin sürümleri `pubspec.lock` dosyasındadır; lisans özeti [`docs/v1-acceptance.md`](docs/v1-acceptance.md#bağımlılıklar-ve-lisanslar) içinde. Uygulamada telifli örnek görsel yoktur; boş dolapta örnek kıyafet gösterilmez.
