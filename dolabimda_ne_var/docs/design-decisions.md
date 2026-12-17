# Tasarım kararları ve düzeltme kayıtları

Sonraki sürümlerde tasarımda yapılan her zorunlu düzeltme (erişilebilirlik, OS uyumu, güvenlik, tasarım hatası) buraya gerekçesiyle eklenir.

| Tarih | Sürüm | Karar | Gerekçe |
|---|---|---|---|
| 2026-12-16 | V1 | Pudra (#D9A8AE) ve şampanya (#B89560) metin/buton rengi olarak kullanılmaz; aynı tonların koyu türevleri (#8A4A53, #6F5428) eklendi. | WCAG AA 4.5:1 kontrast. Marka renkleri yüzey/vurgu olarak korunur. |
| 2026-12-16 | V1 | Mavi-yeşil vurgu #287C80, beyaz üzerinde metin olarak 4.5:1'i sınırda sağladığından metin için #1F6A6E türevi kullanılır. | Kontrast payı. |
| 2026-12-16 | V1 | Üçüncü bir **nötr** palet tanımlandı (varsayılan). | Belge "sade, detaylı ve nötr görünüm tercihi cinsiyetten bağımsız" diyor; cinsiyet seçmeyen kullanıcı için tarafsız varsayılan. |
| 2026-12-16 | V1 | Takvim, Kombinler sekmesinin içinde "Kombinler / Takvim" bölümlü kontrolüyle açılır; `/calendar` rotaları Kombinler sekme yığınına aittir. | "Kombinler › Takvim alt sekmesi" ve "mevcut /calendar rotaları korunur" şartı. |
| 2026-12-16 | V1 | Açılış ve hesap ekranları (`/splash`, `/welcome/*`, `/onboarding*`, `/auth/*`) alt menü dışında tam ekran açılır. | Odaklı akış; alt menü sırası değişmez. |
| 2026-12-16 | V1 | Kart yerleşimi ve ölçülerini sabitlemek için V1'e ek, belgelenmiş rotalar eklendi: `/wardrobe/item/:id/edit`, `/outfits/:id/edit`, `/shopping/add`, `/shopping/item/:id`, `/profile/account`, `/profile/permissions`, `/profile/support`, `/profile/appearance`, açılış rotaları. | Belgedeki "giriş, kayıt, doğrulama, parola sıfırlama, profil, izinler, hesap silme, destek, gizlilik ve tema ekranları" için kalıcı rota. Belgedeki hiçbir rota değiştirilmedi. |
| 2026-12-17 | V2 sonrası | Nötr (varsayılan) palet krem #FAF6EE / antrasit #302D2A / altın #B58A4A olarak güncellendi; altın yalnız dekor. Uygulama ikonu ve açılış onaylı ClosetNexa görsel paketiyle değişti. | Kullanıcının onayladığı marka görsel paketi ("Kullan, ikonu uyarla"). Kadın/erkek paletleri, kart ölçüleri, sekmeler ve rotalar değişmedi; kontrast testleri geçti. |
| 2026-12-17 | V3 | Araç kartında etiket iki satıra kayarsa açıklama satırı gizlenir (kart ölçüsü aynı). | Tasarım hatası: 360 dp'de uzun İspanyolca/Almanca etikette 16 px taşma (V3 regresyon matrisi). |
| 2026-12-17 | V3 | Destek ekranında yayıncı adresi tanımlı değilse e-posta düğmesi yerine dürüst not gösterilir. | "Uydurma URL/adres üretme" şartı; varsayılan adres V1'de yayıncı tarafından verilmemişti. |
| 2026-12-17 | V3 | Stil Dünyası altına `/style-world/global` (Global keşfet ayarları) rotası **Yakında** olarak eklendi. | V3 sözleşmesindeki "global keşfet ayarları" kalıcı rota kimliği; moderasyon/sağlayıcı olmadan açılmaz. |
| Paket 01 fotoğrafları (açılış, tanıtım, hesap) | `assets/photos/` altında 800–1280 px JPEG (toplam ~730 KB); `BrandPhoto` oranı korur, yüksekliği ekranın %20–42'siyle sınırlar, ekran okuyucudan gizler, dosya yüklenemezse yer kaplamaz. Görsellerde yazı yok; metin 6 dilde uygulamada. | Küçük ekranda formu itmemesi ve APK'yı şişirmemesi için. Golden: `test/goldens/photos/` (360dp, açık/koyu). |
