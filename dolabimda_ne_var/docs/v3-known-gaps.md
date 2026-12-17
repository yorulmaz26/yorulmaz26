# V3 açık eksik listesi ve çözüm raporu

V3 sözleşmesi: "V2 tamamlanmamış özellikleri gizlice V3'e taşıma; ayrı açık
eksik listesi ve çözüm raporu oluştur." Bu belge o listedir. Hiçbir madde V3
kapsamında "tamamlandı" sayılmamıştır; her satırın neden açık kaldığı ve
kapanması için kimin ne yapması gerektiği yazılıdır.

## A. Kod hazır, dış sağlayıcı / yayıncı işlemi bekleyen (V2'den devreden)

| # | Konu | Uygulamadaki durum | Kapanması için | Sahip |
|---|---|---|---|---|
| A1 | Bulut yedekleme / senkron, aile, anket, çift kombini | Kod + kurallar + fonksiyonlar + testler hazır. `config/capabilities` boş olduğu için "Geçici olarak kullanılamıyor" | Firebase projesine `firebase deploy` (functions, rules, indexes), App Check, `config/capabilities` belgesinde ilgili yetenekleri açmak | Yayıncı |
| A2 | Stil sohbeti (AI) | Sunucu çağrısı + şema doğrulama + yerel kural motoru fallback hazır | AI sağlayıcı hesabı, anahtarın yalnız Secret Manager'a konması, `ai` yeteneği | Yayıncı |
| A3 | Sanal deneme | Akış, kota, çocuk profili reddi, kalite sınırı metni hazır | Sözleşmeli deneme sağlayıcısı + `tryOn` yeteneği; kalite/maliyet testi gerçek sağlayıcıyla | Yayıncı |
| A4 | Premium / Billing | Play Billing istemcisi + sunucu doğrulaması + hak matrisi hazır | Play Console'da abonelik ürünleri, servis hesabı, RTDN Pub/Sub, `billing` yeteneği | Yayıncı |
| A5 | Otomatik hava durumu | Sağlayıcı arayüzü hazır; varsayılan sağlayıcı boş (lisans) | Ticari kullanıma uygun lisanslı hava API'si seçimi | Yayıncı |
| A6 | Sunucu bildirimleri (FCM) | Yerel bildirimler çalışır; FCM tetikleyicileri tanımlı değil | Firebase projesi + bildirim içeriklerinin onayı | Yayıncı |

## B. Bilinçli olarak kapalı (güvenlik/yasal kapı)

| # | Konu | Neden kapalı | Açılma koşulu |
|---|---|---|---|
| B1 | Stil Dünyası (tüm sosyal rotalar) | Gerçek moderasyon işletimi, yaş kontrolü, mağaza UGC koşulları yok | İnsan moderasyon kuyruğu ve sorumlusu, topluluk kuralları, bölgesel destek; UGC gereksinimlerinin yayın anında resmi kaynaktan doğrulanması |
| B2 | Marka profilleri, affiliate, global keşfet ayarları (V3) | Doğrulanmış marka/sözleşmeli affiliate sağlayıcı yok; Stil Dünyası kapalı | B1 + gerçek iş ortağı + reklam/komisyon ifşası onayı. O zamana kadar "Yakında" (sahte marka/logo yok) |
| B3 | Kullanıcı içeriğinin isteğe bağlı çevirisi | Stil Dünyası kapalı; çeviri sağlayıcısı yok | B1 + çeviri sağlayıcısı; orijinal metin korunur, moderasyon sınırı değişmez |
| B4 | Kombini yeniden oluştur (/outfits/recreate) | Stil Dünyası remix'ine bağlı | B1 |

## C. Bu ortamda doğrulanamayan (ölçüm/test eksikleri)

| # | Konu | Durum | Gerekli |
|---|---|---|---|
| C1 | Gerçek cihaz performansı (orta/düşük donanım) | Kapsayıcıda dosya tabanlı SQLite benchmark'ı yapıldı (`docs/v3-performance-report.md`); telefon ölçümü yok | Orta ve düşük segment Android cihazda `flutter run --profile` + DevTools ile açılış, kaydırma ve bellek ölçümü |
| C2 | iOS derleme, StoreKit, izin testleri | iOS yapılandırması hazır; macOS/Xcode/hesap yok. iOS yayımlandığı iddia edilmez | macOS + Xcode + Apple geliştirici hesabı |
| C3 | Sosyal yük testi, CDN/cache | Stil Dünyası kapalı olduğu için anlamsız | B1 sonrası |
| C4 | Profesyonel dil denetimi / ASO testi | Çeviriler gözden geçirildi, otomatik denetimler var; anadil uzmanı denetimi yapılmadı | Her dil için anadil editörü; Play mağaza deneyleri |
| C5 | Hukuki uygunluk (KVKK/GDPR, UGC) | Kontrol listesi var; hukuki onay **iddia edilmez** | Hukuk danışmanı incelemesi |

## D. V3'te bulunan ve düzeltilen hatalar

| # | Hata | Kanıt | Düzeltme |
|---|---|---|---|
| D1 | Türkçe "İ" içeren kayıt "i" aramasında bulunmuyordu; aksanlı/özel harfler (é, ß, ñ) aramada ve ada göre sıralamada yanlış davranıyordu | `test/core/text_fold_test.dart` | `lib/core/util/text_fold.dart` ile dil bağımsız katlama; kullanıcı metni değişmez |
| D2 | Dar ekranda (360 dp) uzun İspanyolca/Almanca araç etiketi iki satıra kayınca kart 16 px taşıyordu | `test/regression/v3_matrix_test.dart` (es/detailed) | Kart ölçüsü sabit; etiket iki satıra kayarsa açıklama satırı gizlenir |
| D3 | Android bildirim kanalı adı sistem ayarlarında her dilde İngilizce görünüyordu | Kod incelemesi | Kanal adı/açıklaması uygulama diline göre (6 dil) |
| D4 | İtalyancada "Brand" çevrilmemişti | ARB denetimi | "Marca" |
| D5 | Kodu hazır olup sunucu bekleyen özellik kartları (stil asistanı, sanal deneme, anket, çift kombini…) "Yakında" rozeti gösteriyordu; sözleşme servis kesintisinde "Yakında" değil gerçek durumu ister | Kullanıcı cihaz ekran görüntüsü | Kart/satır rozeti gerçek durumu gösterir: "Şu an kapalı" (6 dil), Premium gerektiren "Premium", yalnızca yayınlanmamış olan "Yakında". Test: `test/core/availability_badge_test.dart` |

Performans ve güvenlik kollarında bulunan diğer maddeler ilgili raporlardadır:
`docs/v3-performance-report.md`, `docs/v3-security-and-ai-cost.md`.
