# V2 test raporu

Ortam: Flutter 3.50.3, Node 22, Firebase Emulator Suite (yerel). Android
derlemesi ve emülatör entegrasyon testleri GitHub Actions'ta çalışır
(`.github/workflows/dolabimda-flutter.yml`).

| Paket | Komut | Sonuç |
|---|---|---|
| Flutter birim + widget + golden + akış | `flutter test` | **396 / 396 geçti** |
| Statik analiz | `flutter analyze` | Sorun yok |
| Firestore/Storage kuralları | `firebase/rules-tests: npm test` | **28 / 28 geçti** |
| Cloud Functions birim | `firebase/functions: npm test` | **35 / 35 geçti** |
| Cloud Functions akış (emülatör) | `npm run test:emulator` | 1 uçtan uca akış geçti |

## Kapsanan başlıklar (sözleşmedeki liste)

- **Migration:** gerçek V1 SQL'iyle kurulan veri V2'ye geçer. Kayıt sayıları, giyilme sayıları ve fotoğraf yolları korunur. Geçirilen şema, sıfırdan kurulan şemayla aynıdır; geçiş tekrar çalışmaz (`test/drift`).
- **Aday kombin geçerliliği, puanlama, tekrar azaltma (hash), kilit ve değiştir, tek parçadan beş kombin, öğrenme aç/kapa:** `test/features/outfits_v2`
- **Alışveriş analizi:** gerçek kombin sayısı, benzer parça ve bütçe uyarısı (`test/features/tools_v2`).
- **Valiz:** miktar hesabı (yıkama dahil), girilmeyen ağırlıklarla belirsizlik, dönüşte yalnız seçilen parçanın kirli işaretlenmesi.
- **Kullanım maliyeti, sağlık puanı formülü, kullanılmayan eşikleri, kapsül, görev ilerlemesi, içe aktarma tekrar önleme, dışa aktarma ve silmede yeni tablolar:** `test/features/wardrobe_v2`, `test/features/stats`
- **Kota ve hak doğrulama:** beklemede/iade/süresi dolmuş abonelik Premium vermez. Doğrulanmamış satın alma tamamlanmaz. Sunucuda transaction ile tüketim ve iade yapılır (functions).
- **Senkron:**
  - idempotency (aynı `opId`), revizyon ön koşulu;
  - iki cihaz çakışmasında alan bazlı birleştirme ve kullanıcı seçimi;
  - silme/düzenleme çakışması;
  - silinmiş kaydın dirilmemesi;
  - geri çekilme ve iptal;
  - başka sahibin verisinin reddi (`test/core/sync_engine_test.dart`, `test/features/cloud`).
- **Firebase Rules:**
  - başka kullanıcının dolabına erişim yok;
  - aile erişiminin kaldırılması;
  - çift kombininde iki onay;
  - tek oy, davetsiz oy ve kapalı ankete oy reddi;
  - anonim ankette sahibin tek tek oyları görememesi;
  - hak, kota ve deneme işine istemciden yazılamaması.
- **İzin reddi ve rıza:** rıza olmadan AI ve bulut çağrısı yapılmaz. Eski metin sürümüyle verilmiş onay geçersizdir.
- **AI yanlış kimlik:** sahibine ait olmayan kıyafet kimliği sunucuda ve istemcide atılır. Geçersiz yanıtta yerel motora dönülür.
- **Sağlayıcı hatası ve kota iadesi:** `*_not_configured` durumunda iş oluşmaz ve kota harcanmaz (functions + `test/features/ai_billing`).
- **Çocuk sınırları:** sanal deneme çocuk profilinde sunucuda reddedilir (functions).
- **Regresyon:** V1 rotaları, deep link'ler, menü sırası ve tema token'ları korunur. Golden farkları yalnızca "Yakında → çalışıyor" geçişi ve içerik değişimidir. Altı dil × ana sayfa golden'ları taşmasızdır.

## Yapılamayanlar (dürüst durum)

- Gerçek sağlayıcılarla staging uçtan uca testi yapılmadı. Yapılamayanlar:
  - Play Billing, AI anahtarı ve sanal deneme sağlayıcısı (kimlik bilgisi ya da sözleşme yok);
  - Firebase projesine dağıtım (yetki yok).
- Gerçek cihaz uyumluluk testi bu ortamda yapılamadı. Bunun yerine CI'de Android emülatöründe (API 34) entegrasyon testleri çalışır.
- Yük testi yapılmadı. Stil Dünyası kapalıdır.
