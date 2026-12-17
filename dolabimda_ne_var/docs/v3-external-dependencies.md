# Yayıncının kontrol edeceği dış bağımlılıklar

Bu listedeki hiçbir hesap, anahtar veya URL depoda yoktur ve uydurulmamıştır.
Her madde, yayıncının kendi hesabıyla yapması gereken işlemdir.

| Bağımlılık | Ne gerekli | Nereye bağlanır | Yoksa uygulama ne yapar |
|---|---|---|---|
| Firebase projesi | Proje, Android/iOS uygulama kaydı, `google-services.json` / `GoogleService-Info.plist` (repo dışında, CI gizli değişkeni) | `--dart-define-from-file` ortam dosyası (`DNV_ENV_PROD_JSON`), `docs/firebase-setup.md` | Misafir ve yerel mod çalışır; hesap ekranları "servis yapılandırılmadı" gösterir |
| Firebase dağıtımı | `firebase deploy --only functions,firestore,storage` (europe-west1), App Check (Play Integrity), bütçe uyarısı | `firebase/` | Bulut özellikleri "Geçici olarak kullanılamıyor" |
| Sunucu yetenek bayrakları | `config/capabilities` belgesi (yalnız backend yazar) | Firestore | Hepsi kapalı varsayılır |
| AI sağlayıcı hesabı | API anahtarı yalnız Secret Manager'da | `firebase/functions` (`docs/v2-cost-and-providers.md`) | Stil sohbeti yerel kural motoruyla yanıtlar / kapalı |
| Sanal deneme sağlayıcısı | Sözleşme + anahtar (Secret Manager) | functions | Sanal deneme kapalı |
| Hava durumu API'si | Ticari kullanım lisansı olan sağlayıcı | `lib/core/network/weather/` provider arayüzü | Kullanıcı havayı elle girer |
| Google Play Console | Uygulama kaydı, imza (Play App Signing), abonelik ürünleri, servis hesabı, RTDN | `docs/privacy-and-play-console.md` | Premium "mağaza kullanılamıyor" |
| Yükleme anahtarı | Keystore (repo dışında; CI gizli değişkenleri) | `android/key.properties` (gitignore) | CI imzasız/debug imzalı test APK üretir |
| Destek e-postası | Gerçek, izlenen adres | `Env.supportEmail` (ortam dosyası) | Varsayılan adres değiştirilmeli |
| Gizlilik politikası ve hesap silme URL'leri | Yayıncının barındırdığı gerçek sayfalar | ortam dosyası + Play Console | Uygulama içi silme çalışır; web URL'si Play için zorunlu |
| Apple geliştirici hesabı + macOS | iOS derleme, StoreKit, TestFlight | `ios/` | iOS yayımlanmamıştır |
| Marka/isim tescili | Sicil ve mağaza araması | `docs/store/v3-global-listing.md` | Kontrol edilmedi |
| Moderasyon ekibi ve aracı | Stil Dünyası açılmadan önce | `docs/v3-known-gaps.md` B1 | Stil Dünyası kapalı kalır |
