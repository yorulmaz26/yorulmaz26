# Tasarım sistemi sözleşmesi (V1 → V3 değişmez)

Kaynak kod: `lib/core/design_system/` · Makine okunabilir tokenlar: [`design-tokens.json`](design-tokens.json) (koddan üretilir, testle doğrulanır) · Rota/özellik haritası: [`route-manifest.json`](route-manifest.json).

> Kural: Sonraki sürümlerde yeniden tasarım, menü taşıma, ikon değiştirme, kart boyutu değiştirme veya navigasyon yeniden yazma yapılmaz. Yalnızca tasarım hatası, erişilebilirlik, işletim sistemi uyumu veya güvenlik gerektirdiğinde düzeltme yapılır ve gerekçesi [`design-decisions.md`](design-decisions.md) dosyasına kaydedilir.

## Bileşenler

| Bileşen | Dosya | Not |
|---|---|---|
| `AppTheme`, `AppTypography` | `app_theme.dart` | Material 3; sistem yazı ölçeğine uyumlu (sabit ölçek yok) |
| `AppTokens` (ThemeExtension), `AppPalette(s)`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppMotion` | `app_tokens.dart` | Renk ve ölçüler widget içine sabit yazılmaz |
| `AppIcon` | `app_icon.dart` | İkon tokenı → ikon; tokenlar kalıcı |
| `AppScaffold`, `AppCard`, `AppButton`, `AppTextField`, `SectionHeader`, `FeatureCard`, `ComingSoonBadge` | `components.dart` | |
| `LoadingState`, `EmptyState`, `ErrorState`, `OfflineState`, `PermissionState`, `TemporarilyUnavailableState` | `components.dart` | Her modülde aynı durum görünümleri |
| `ComingSoonScreen`, `FeatureGate` | `coming_soon_screen.dart` | Yakında ekranı ve rota kapısı |
| `GarmentImage` | `features/wardrobe/presentation/widgets/garment_image.dart` | Placeholder/yükleme/dolu aynı geometri (3:4) |

## Görünüm profilleri

Görünüm profili (`LookProfile`) ve yoğunluk (`LookDensity`) **cinsiyetten bağımsız** olarak Profil › Ayarlar › Tema ve görünüm'den değiştirilir. Cinsiyet seçimi isteğe bağlıdır ve yalnızca varsayılan görünümü önerir; hiçbir kategori kapatılmaz. Beş sekme, rotalar ve iş kuralları tüm profillerde aynıdır.

| Profil | Arka plan | Birincil | Vurgu | Metin |
|---|---|---|---|---|
| Kadın odaklı (feminine) | ivory `#FAF7F2` | pudra `#D9A8AE` (yüzey/konteyner), erişilebilir koyu türevi `#8A4A53` (buton/metin) | şampanya `#B89560` (süs), metin türevi `#6F5428` | `#302B2B` |
| Erkek odaklı (masculine) | kırık beyaz `#F7F8FA` | lacivert `#14243A` | mavi-yeşil `#287C80`, metin türevi `#1F6A6E` | `#14243A` / antrasit `#303A46` |
| Nötr (neutral) | `#F8F7F5` | `#3B4A52` | `#287C80` | `#22262A` |

Her profilin koyu teması vardır. Açık tema varsayılandır; sistem/koyu seçenekleri Ayarlar'dadır.

- **Detaylı** (kadın profilinde varsayılan önerilir): görsel zengin kartlar, alt kategori çipleri, kart açıklamaları.
- **Sade** (erkek profilinde varsayılan önerilir): hızlı eylemler, özet odaklı, yalnız ana kategoriler (alt kategoriler filtre ekranında erişilebilir).

### Kontrast düzeltmeleri

Belgedeki marka renklerinden bazıları metin için WCAG AA (4.5:1) sağlamaz (ör. pudra #D9A8AE ivory üzerinde ≈1.9:1, şampanya #B89560 ≈2.6:1). Bu nedenle marka renkleri **yüzey/vurgu** olarak korunmuş, metin ve buton için aynı tondan koyulaştırılmış erişilebilir türevler eklenmiştir. Tüm paletlerdeki metin/arka plan çiftleri `test/core/design_tokens_test.dart` ile ≥ 4.5:1 olarak doğrulanır; gerçek oranlar `design-tokens.json › palettes.*.contrast` alanındadır.

## Ölçüler

- 8 dp grid; varsayılan yatay ekran boşluğu 16 dp.
- Kart yarıçapları 12 / 16 / 24 dp.
- En az 48 × 48 dp dokunma alanı (tüm butonlar, ikon butonları, çipler).
- Kıyafet fotoğraf kartı **3:4**, kombin önizleme **4:5**, gönderi medyası 4:5. Placeholder, yükleme ve dolu kart aynı geometridedir.
- Araç kartı (`FeatureCard`) yüksekliği 112 dp; aktif, Yakında ve geçici kapalı durumlarında **aynı ölçü**.
- Izgara sütun sayısı ekran genişliğine göre `AppSizes.gridColumns` ile hesaplanır (2–6).
- İçerik en fazla 840 dp genişlikte ortalanır (tablet).
- Yatay taşma yoktur; 320 dp genişlik ve 2.0 yazı ölçeğinde widget testleri vardır.

## Hareket

İnce animasyonlar (150/250 ms). Ayarlar › Azaltılmış hareket veya sistemin "animasyonları kaldır" ayarı açıkken sayfa geçişleri ve süreler sıfırlanır.

## Yakında (ComingSoon) durumu

- Kullanılamayan modül aynı uygulama çerçevesinde açılır: modül ikonu, adı, kısa fayda açıklaması, **"Yakında"** etiketi, sabit metin *"Bu özellik gelecek güncellemede kullanıma açılacak."*, geri dön ve isteğe bağlı **yalnızca yerel** ilgi kaydı.
- Aktifmiş gibi davranan form, sahte sonuç, boş sayfa, kilitli ödeme veya kesin tarih vaadi yoktur.
- Yakında kartı (`ComingSoonBadge`, nötr yüzey) ile Premium durumu farklıdır; Yakında özelliğe abonelik satılmaz (V1'de Premium da Yakında'dır).
- Ekran açıldığında ekran okuyucuya modül adı + "Yakında geliyor" duyurulur. Üyelik olmadan görülebilir.
- Teknik/servis kesintisinde "Yakında" değil `TemporarilyUnavailableState` / `OfflineState` / `ErrorState` gösterilir.

## Erişilebilirlik

Başlıklar `Semantics(header: true)`; görseller anlamlı etiketli; ikon butonlarında tooltip; canlı bölge duyuruları (hata, yükleniyor, Yakında); büyük metin (sistem ölçeği); TalkBack; klavye ve geri tuşu (her sekmenin kendi yığını, aktif sekmeye tekrar dokunma köke döner).

## Golden referanslar

`test/goldens/` altında; ekran görüntüleri `docs/baseline/v1/` dizinine kopyalanır. Kadın/erkek/nötr × sade/detaylı × açık/koyu kombinasyonları. V2/V3 öncesi-sonrası aynı aktif ekranlar bu referanslarla karşılaştırılır. Güncelleme: `flutter test test/goldens --update-goldens` (yalnızca bilinçli, gerekçeli tasarım düzeltmesinde).
