# Google Play — Veri güvenliği formu (önerilen yanıtlar)

**Hazırlanma:** 28 Kasım 2026 · **Güncelleme:** 23 Aralık 2026 (uygulama içi satın alma eklendi) · **Uygulama sürümü:** 1.9.0 (13) · **Paket:** `com.magiclumossoftware.prismway`

Bu yanıtlar tahmin değildir. İki kaynağa dayanır:
1. **Projenin gerçek bağımlılık analizi:** `./gradlew :app:dependencies --configuration releaseRuntimeClasspath`.
   - Doğrudan eklenen Google kütüphaneleri: **Google Mobile Ads SDK 25.5.0**
     (`com.google.android.gms:play-services-ads`), **User Messaging Platform 4.0.0**
     (`com.google.android.ump:user-messaging-platform`) ve **Google Play Faturalandırma Kitaplığı 9.2.1**
     (`com.android.billingclient:billing`, 1.9.0'da eklendi).
   - Diğerleri bunların getirdiği androidx ve Play services kütüphaneleri.
   - Oyunun kendi kodu ağa hiçbir veri göndermez: projede sunucu, analiz, çökme raporlama ya da hesap yok.
     Faturalandırma Kitaplığı cihazdaki Google Play Store uygulamasıyla konuşur; ödemeyi Google Play işler.
2. **Google'ın resmî açıklaması:**
   - https://developers.google.com/admob/android/privacy/play-data-disclosure
   - 28.11.2026'da okundu; sayfa SDK'nın son sürümü 25.5.0'ı anlatıyor ve 26.11.2026'da güncellenmiş.
3. **Play'in veri güvenliği yardım sayfası** (support.google.com/googleplay/android-developer/answer/10787469,
   23.12.2026'da okundu) ve **Android geliştirici rehberi** (developer.android.com/guide/topics/data/collect-share):
   - "Collect" = verinin uygulamadan kullanıcının cihazı dışına aktarılması. Yalnızca cihazda işlenen veri
     bildirilmez ("On-device access/processing … does not need to be disclosed").
   - Ödeme hizmetleri SSS'si: "If your app uses a payment service such as PayPal, Google Pay, Google Play's billing
     system, or similar services to complete payment transactions, you don't need to declare collection of the data
     that the payment service collects in connection with its processing of financial transactions, such as a credit
     card number, if the following conditions are met: Your app never accesses this information; and The payment
     service collects this information directly from the user, and collection is governed by that service's terms."
     Aynı yanıt, satın alma geçmişi gibi diğer finansal bilgilerin de ayrıca düşünülmesini istiyor (aşağıda §5).

> Geliştirici olarak forma vereceğin yanıtların sorumluluğu sende. Google da bunu açıkça belirtiyor. SDK sürümü
> değişirse yukarıdaki sayfayı yeniden kontrol et.

## 1. Genel sorular

| Soru | Yanıt | Gerekçe |
|---|---|---|
| Uygulamanız, gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu? | **Evet** | AdMob SDK verileri otomatik olarak toplar ve paylaşır. |
| Toplanan tüm kullanıcı verileri aktarım sırasında şifreleniyor mu? | **Evet** | Google: "All of the user data collected by Google Mobile Ads SDK is encrypted in transit using TLS." |
| Kullanıcıların verilerinin silinmesini isteyebileceği bir yol sağlıyor musunuz? | **Hayır** (oyunun sunucusu yok) | Oyunun kendi verisi yalnızca cihazdadır, "İlerlemeyi Sıfırla" ya da kaldırma siler. Google verileri için Google'ın kendi araçları geçerlidir. Formda bu durumu açıklama alanına yaz. |
| Hesap oluşturma | **Yok** | Uygulamada hesap yok. |

## 2. Veri türleri (AdMob SDK)

| Veri türü (Play formu) | Toplanıyor | Paylaşılıyor | Amaçlar | İsteğe bağlı mı? | Kaynak ifadesi |
|---|---|---|---|---|---|
| **Konum › Yaklaşık konum** | Evet | Evet | Reklam veya pazarlama, Analiz, Dolandırıcılığı önleme/güvenlik/uyumluluk | Hayır (zorunlu) | "Collects device's IP address, which may be used to estimate the general location of a device." Play: "Approximate location that is inferred, such as via IP address ... must be disclosed." |
| **Uygulama etkinliği › Uygulama etkileşimleri** | Evet | Evet | Reklam veya pazarlama, Analiz, Dolandırıcılığı önleme | Hayır | "Collects user product interactions ... including app launch, taps, and video views." |
| **Uygulama bilgileri ve performansı › Kilitlenme günlükleri** | Evet | Evet | Analiz, Dolandırıcılığı önleme | Hayır | "crash logs" |
| **Uygulama bilgileri ve performansı › Tanılama** | Evet | Evet | Analiz, Dolandırıcılığı önleme | Hayır | "app launch time, hang rate, and energy usage" |
| **Cihaz veya diğer kimlikler** | Evet | Evet | Reklam veya pazarlama, Analiz, Dolandırıcılığı önleme | Hayır (zorunlu): SDK uygulama grubu kimliğini her zaman toplar; kullanıcı reklam kimliğini Android ayarlarından sıfırlayabilir/silebilir | "Collects Android advertising (ad) ID, app set ID, and, if applicable, other identifiers related to signed-in accounts on the device." |

Toplanmayanlar: ad, e-posta, telefon, adres, kesin konum, kişiler, fotoğraf/video, ses, dosyalar, takvim, SMS,
arama geçmişi, sağlık, web tarama geçmişi; finans bilgileri için §5'e bak (kart gibi ödeme bilgilerini Google Play
toplar, oyun erişmez).
- Oyun bunları istemez.
- Manifestte bunlara ait izin yok. Birleşik manifestteki izinler `08_Test_Reports/Play_Requirements.md` içinde.

**Geçici işleme (ephemeral):** Play tanımına göre reklam profili oluşturmak için kullanılan veri geçici sayılamaz.
Bu nedenle yukarıdaki türler "geçici" olarak işaretlenmemeli.

**Android yedeklemesi:** Kayıt dosyası, dil seçimi ve satın alma durumu (`isik_yolu_magaza.xml`), kullanıcının cihazında Android yedeklemesi açıksa kullanıcının
kendi Google hesabındaki yedeğe girebilir (`data_extraction_rules.xml`). Play'in SSS'sine göre veri, kullanıcının kendi
bulut depolamasına o hizmetin koşullarıyla yükleniyor ve uygulama bu veriye erişmiyorsa "toplama" olarak
bildirilmesi gerekmez. Oyunun bu yedeğe erişimi yoktur. Gizlilik politikasında bu durum ayrıca açıklandı.

**Paylaşım istisnası:** Play'e göre birden çok müşteri için reklam profili oluşturan SDK "hizmet sağlayıcı"
sayılmaz. Bu yüzden veriler **paylaşılıyor** olarak işaretlenir.

## 3. Reklam kimliği beyanı (Play Console › Uygulama içeriği › Reklam kimliği)

- Uygulama reklam kimliği kullanıyor mu? **Evet.**
- Amaç: **Reklam veya pazarlama**, **Analiz** ve **Dolandırıcılığı önleme, güvenlik ve uyumluluk** (Google'ın AdMob
  açıklamasıyla aynı).
- Birleşik manifestte `com.google.android.gms.permission.AD_ID` izni var. Bu izin AdMob SDK'dan gelir ve
  `aapt2 dump permissions` ile doğrulandı.

## 4. Reklamlar beyanı

- "Uygulamanızda reklam var mı?" **Evet.**
- Biçimler: banner, geçiş reklamı, ödüllü video.
- Reklam içeriği uygulama kodunda en fazla "PG" ile sınırlandırıldı (`AdMobProvider`).

## 5. Uygulama içi satın alma (1.9.0 ile eklendi)

**Var.** Google Play Faturalandırma Kitaplığı 9.2.1 ile iki tek seferlik ürün:

| Ürün kimliği (Play Console) | Tür | Ne yapar |
|---|---|---|
| `remove_ads` | Tüketilmeyen (bir kez alınır) | Banner ve geçiş reklamlarını kaldırır; isteğe bağlı ödüllü videolar kalır |
| `lives_refill` | Tüketilebilir | Bütün canları doldurur (canlar doluysa saklanır, bitince kullanılır) |

Oyunun satın almalarla ilgili gerçek davranışı (kod: `app/.../billing/`):
- Ödeme ekranını Google Play gösterir; kart ve ödeme bilgilerine oyun hiç erişmez.
- Oyun cihazdaki Play Store uygulamasından ürün fiyatlarını ve satın alma bilgisini (ürün kimliği, satın alma durumu,
  satın alma kodu, imza) alır; satın almayı onaylar (`acknowledgePurchase`) ya da tüketir (`consumeAsync`).
- Satın alma durumu yalnızca cihazda saklanır (`isik_yolu_magaza.xml`, imzalı). Oyunun sunucusu yoktur; bu bilgiler
  geliştiriciye gönderilmez. (Kullanıcının kendi Android yedeğine girebilir; yukarıdaki yedekleme notu geçerli.)
- Play Console'daki sipariş ve satış raporlarını Google Play sağlar (sipariş numarası, ürün, tutar, ülke, bazı
  durumlarda şehir/posta kodu vb.). Bu, uygulamanın veri toplaması değil, Google'ın geliştiriciye raporlamasıdır;
  gizlilik politikasında ayrıca açıklandı.

**Önerilen veri güvenliği yanıtı:** Finansal bilgi türlerinin (Kullanıcı ödeme bilgileri, Satın alma geçmişi, Kredi
puanı, Diğer finansal bilgiler) hiçbiri **işaretlenmez**.
- Kullanıcı ödeme bilgileri: ödeme hizmeti istisnası (yukarıdaki SSS alıntısı): oyun erişmez, Google Play doğrudan
  toplar ve kendi koşulları geçerlidir.
- Satın alma geçmişi: oyun satın alma bilgisini cihaz dışına aktarmaz (yalnızca cihazda işler); Play'in tanımına göre
  "toplama" değildir.
- Not: Google'ın Faturalandırma Kitaplığı için ayrı bir veri güvenliği açıklama sayfası bu çalışmada bulunamadı
  (denenen `developer.android.com/google/play/billing/play-billing-library-data-safety` adresi 404 döndü). Bu yüzden
  yanıt, yukarıdaki resmî SSS ve tanımlara dayanır. Formu doldurmadan önce Play Console'un o anki yardım metnini
  yeniden kontrol et; ileride sunucu doğrulaması ya da satın alma analizi eklenirse **Satın alma geçmişi** beyan
  edilmelidir.

**Kitaplığın kendi teknik kayıtları (SDK analizi, 23.12.2026):**
- `billing-9.2.1` bağımlılık olarak Google Datatransport'u (`transport-api`, `transport-runtime`,
  `transport-backend-cct`) ve `play-services-location 19.0.0`'ı getiriyor (`./gradlew :app:dependencies`).
- Kitaplığın sınıflarında `TransportFactory` ve `CCTDestination` kullanımı var; yani kitaplık kendi olaylarını
  Google'ın kayıt altyapısına gönderebilir. Hangi alanların gönderildiğini Google yayımlamıyor; oyun bu kayıtlara
  hiçbir veri eklemez ve erişmez.
- Formdaki **Uygulama etkileşimleri** ve **Tanılama** türleri zaten (AdMob nedeniyle) "toplanıyor ve paylaşılıyor,
  amaç Analiz" olarak işaretli. Bu kayıtlar o türlere giriyorsa ayrıca yeni bir tür gerekmez. Google ileride
  Faturalandırma Kitaplığı için resmî bir veri açıklaması yayımlarsa ona göre güncelle.
- `play-services-location` kitaplığı konum izni eklemez; birleşik manifestte konum izni olmadığı `aapt2 dump
  permissions` ile doğrulandı (bkz. `08_Test_Reports/Play_Requirements.md`).
