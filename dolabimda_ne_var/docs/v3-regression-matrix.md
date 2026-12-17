# V3 regresyon matrisi

Tam matris: 6 dil × sade/detaylı × açık/koyu/sistem × misafir/üye/Premium ×
çevrimiçi/çevrimdışı = **216** kombinasyon.

## Otomatik kısım (her CI çalışmasında)

| Test | Ne kapsar | Dosya |
|---|---|---|
| All-pairs matris | 216 kombinasyonun **her ikili değer çiftini** en az bir kez kapsayan deterministik alt küme (18 satır; kapsama testle doğrulanır). Her satırda: beş sabit sekme + Takvim taşmasız ve hatasız açılır; alt menü seçili dilde; Stil Dünyası her durumda Yakında; çevrimdışıyken senkron ve sanal deneme dürüstçe "Geçici olarak kullanılamıyor"; çevrimiçiyken değil; V2 yerel modülü (kapsül) Yakında'ya düşmez | `test/regression/v3_matrix_test.dart` |
| Dar ekran | 320 dp'de 6 dil × 2 görünüm için ana sekmeler, Stil Dünyası, Ayarlar taşmasız | aynı dosya |
| Golden | 4 görünüm profili × açık/koyu ana ekranlar, 6 dil ana ekran, nötr palet açılış ve Destek (açık/koyu), Stil Dünyası tasarım ekranları | `test/goldens/` |
| Büyük yazı | 320 dp + 2.0 yazı ölçeği taşmasız | `test/goldens/screens_golden_test.dart` |
| Dil bütünlüğü | 6 ARB aynı anahtar kümesi, boş çeviri yok, yer tutucular eşit, anahtar tablosu güncel | `test/core/l10n_test.dart` + CI adımı |
| Arama/sıralama | Türkçe İ/ı, Almanca ß, Fransızca/İspanyolca aksanlar | `test/core/text_fold_test.dart` |
| Tarih/para | 6 dilde gün adı, ondalık/binlik ayırıcı, dil değişince para birimi/tutar değişmez | `test/core/locale_format_test.dart` |
| Migration | v1→güncel, v2→güncel veri korunması | `test/drift/` |
| Senkron, aile, AI, Billing | birim + widget + sahte backend | `test/core`, `test/features/cloud`, `test/features/ai_billing` |
| Kurallar ve fonksiyonlar | emülatör | `firebase/rules-tests`, `firebase/functions` |
| Android entegrasyon | emülatörde uçtan uca akış | `integration_test/` (CI) |

Bu matris ilk çalıştırmada gerçek bir hata buldu (es/detailed/360 dp kart
taşması); düzeltildi (`docs/v3-known-gaps.md` D2).

## Manuel kısım (gerçek cihaz; yayın öncesi doldurulacak)

Sonuç sütunu bu ortamda doldurulamaz (gerçek cihaz yok); boş bırakılmıştır.
Uydurma sonuç yazılmaz.

| # | Senaryo | Cihaz | Sonuç |
|---|---|---|---|
| M1 | İlk kurulum, cihaz dili desteklenmiyor (ör. Japonca) → İngilizce önerilir | Orta segment Android | |
| M2 | Dil değiştir → açık ekran ve gezinme korunur; uygulamayı kapat/aç → dil korunur | — | |
| M3 | Uçak modunda kıyafet ekle, kombin oluştur, takvime planla; ağ gelince senkron (bulut açıksa) | — | |
| M4 | 1000+ kıyafetli dolapta kaydırma akıcılığı (DevTools frame grafiği) | Düşük segment Android | |
| M5 | Fotoğraf seçici ile 20 fotoğraf toplu ekleme; işlem sırasında uygulamayı arka plana al → kaldığı yerden devam | — | |
| M6 | Hatırlatma izni reddi → uygulama bildirim göndermez, ayarlardan açılabilir; kanal adı seçili dilde | Android 13+ | |
| M7 | Misafir → üye dönüşümü, çakışma çözümü | — | |
| M8 | Premium satın alma (Play test kartı), iptal, grace, iade → hak sunucudan | Play iç test kanalı | |
| M9 | Hesap silme (uygulama içi) ve dışa aktarma | — | |
| M10 | TalkBack ile beş sekme, kıyafet ekleme ve Yakında ekranı duyuruları | — | |
| M11 | Sistem yazı boyutu en büyük + ekran yakınlaştırma | — | |
| M12 | Koyu tema + sistem teması geçişi uygulama açıkken | — | |
| M13 | iOS: derleme, izinler, StoreKit (macOS/Xcode varsa) | iPhone | |
