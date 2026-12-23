# Gizlilik Politikası — Gölgen Seni Yakalamasın

> **Yürürlük tarihi:** 23 Aralık 2026 (önceki sürüm: 16 Aralık 2026)
> **Uygulama:** Gölgen Seni Yakalamasın (geçici İngilizce marka adı: "Doppelglow" — marka tescil araştırması devam ediyor)
> **Paket adı:** com.magiclumos.doppelglow — **Sürüm:** 1.2.0
> **Geliştirici:** Magic Lumos Software
> **İletişim:** magiclumossoftware@gmail.com


## 1. Özet

Gölgen Seni Yakalamasın, tek parmakla oynanan, çevrimdışı çalışabilen bir arcade oyunudur. Oyunda **hesap, giriş, sohbet, kullanıcı tarafından oluşturulan içerik veya konum izni yoktur.** Oyunun kendi kodu hiçbir kişisel veriyi toplamaz, sunucularımıza göndermez ve satmaz. Oyun ücretsizdir ve reklamlarla desteklenir; reklamlar Google'ın reklam hizmetleri (Google Mobile Ads SDK / AdMob) tarafından gösterilir ve bu hizmetler aşağıda açıklanan verileri işleyebilir. Oyun ayrıca **isteğe bağlı uygulama içi satın almalar** sunar (reklamsız sürüm ve can doldurma). Ödemeler tamamen **Google Play** tarafından işlenir; kart veya ödeme bilgilerinizi hiçbir zaman görmeyiz (bkz. Bölüm 5).

## 2. Toplamadığımız veriler

Magic Lumos Software, oyun aracılığıyla şunları **toplamaz**:

- Ad, e-posta, telefon numarası veya herhangi bir hesap bilgisi
- Hassas (GPS) konum bilgisi — oyun konum izni istemez
- Kişiler, fotoğraflar, dosyalar, mikrofon veya kamera verileri
- Mesajlar, sohbet içerikleri veya kullanıcı içerikleri
- Ödeme veya finansal bilgiler (kart, banka veya fatura bilgileriniz bize hiçbir zaman ulaşmaz; ödemeyi Google Play işler)

Oyunun kendi kodu hiçbir veriyi bize veya başka bir sunucuya göndermez. İnternet bağlantısı yalnızca reklam SDK'sı ve Google Play Faturalandırma kütüphanesi (satın alma yapılırken ve satın almalarınızın doğrulanması için) tarafından kullanılır.

## 3. Cihazda yerel olarak saklanan veriler

Oyun ilerlemeniz (ör. en yüksek skor, ayarlar, ses/titreşim tercihleri, günlük ödüllü reklam sayacı) ile satın alma durumunuz (reklamsız sürümün etkin olup olmadığı ve aynı satın almanın iki kez verilmesini önlemek için son satın alma jetonları) **yalnızca cihazınızda**, Android'in SharedPreferences mekanizmasıyla saklanır. Bu veriler bize gönderilmez.

Uygulamada Android Otomatik Yedekleme (`allowBackup=true`) açıktır. Bu nedenle, **cihazınızın yedekleme ayarlarına bağlı olarak** bu yerel oyun verileri, Android'in kendi yedekleme hizmeti tarafından Google hesabınıza yedeklenebilir. Bu yedekleme Google tarafından, sizin cihaz ayarlarınız doğrultusunda yapılır; Magic Lumos Software bu yedeklere erişemez. Yedeklemeyi Android ayarlarından (Ayarlar > Sistem/Google > Yedekleme) kapatabilirsiniz.

## 4. Reklamlar ve Google Mobile Ads SDK

Oyun, reklam göstermek için **Google Mobile Ads SDK (AdMob)** kullanır:

- **Banner reklamlar:** yalnızca menü ekranlarında,
- **Geçiş (interstitial) reklamları:** yalnızca oyun turları arasında, sıklık sınırlamasıyla,
- **Ödüllü video reklamlar:** tamamen isteğe bağlı; yalnızca siz seçerseniz (ör. +1 can) gösterilir.

Oynanış sırasında reklam gösterilmez. **Reklamsız sürümü** satın aldıysanız banner ve geçiş reklamları gösterilmez; isteğe bağlı ödüllü videolar yalnızca siz seçerseniz gösterilmeye devam eder. Bu nedenle reklam SDK'sı reklamsız sürümde de (ödüllü videolar için) başlatılır ve aşağıdaki verileri işleyebilir.

Google Mobile Ads SDK, reklamları göstermek, reklam performansını ölçmek, analiz yapmak ve dolandırıcılığı/kötüye kullanımı önlemek amacıyla aşağıdaki verileri **toplayabilir ve Google'a iletebilir**:

- **Cihaz veya diğer tanımlayıcılar:** Android reklam kimliği (Advertising ID), uygulama grubu kimliği (App Set ID) ve benzeri tanımlayıcılar
- **IP adresi:** yaklaşık konumun (ülke/şehir düzeyinde) tahmin edilmesi için kullanılabilir
- **Uygulama etkileşimleri:** reklam gösterimleri, reklama tıklamalar, uygulama açılışları gibi
- **Teşhis ve performans verileri:** çökme kayıtları, SDK performans ve hata bilgileri
- Cihaz modeli, işletim sistemi sürümü, dil, ağ türü gibi teknik bilgiler

Bu verilerin Google tarafından nasıl kullanıldığı hakkında ayrıntılı bilgi için:

- Google'ın, iş ortaklarının site ve uygulamalarını kullandığınızda verileri nasıl kullandığı: <https://policies.google.com/technologies/partner-sites>
- Google Gizlilik Politikası: <https://policies.google.com/privacy>

Uygulamanın talep ettiği ilgili izinler: `INTERNET`, `ACCESS_NETWORK_STATE` (reklam yüklemek için), `com.google.android.gms.permission.AD_ID` (reklam kimliği), `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS` (Android Privacy Sandbox reklam API'leri), `WAKE_LOCK` ve `FOREGROUND_SERVICE` (reklam SDK'sının içindeki WorkManager kütüphanesi tarafından arka plan görevleri için eklenir). Oyunun kendisi ayrıca `VIBRATE` izni ile titreşim geri bildirimi kullanır. Google Play Faturalandırma kütüphanesi satın alma için `com.android.vending.BILLING` iznini ekler.

## 5. Uygulama içi satın almalar — Google Play Faturalandırma

Oyun isteğe bağlı iki ürün sunar:

- **Reklamsız sürüm** (`remove_ads`, tek seferlik, kalıcı): banner ve geçiş reklamlarını kapatır.
- **Can doldurma** (`lives_refill`, tüketilebilir): Harita Modu canlarını hemen doldurur.

Satın almalar **Google Play Faturalandırma (Google Play Billing Library)** üzerinden yapılır. Ödeme, fatura ve iade işlemleri Google tarafından, **Google Play Hizmet Şartları** ve Google Gizlilik Politikası'na göre yürütülür. Google, satın alma işlemini yapmak için Google hesabınızı, ödeme yönteminizi ve satın alma geçmişinizi işler; bu bilgilerin hiçbiri Magic Lumos Software'e iletilmez.

Oyun, satın almanın tamamlandığını doğrulamak ve ürünü vermek için Google Play'den yalnızca şu bilgileri **cihazınızda** alır: ürün kimliği, satın alma durumu, satın alma jetonu (purchase token), sipariş kimliği ve Google'ın dijital imzası. Bu bilgiler bir sunucuya gönderilmez; yalnızca ürünün verilmesi, satın almanın onaylanması/tüketilmesi ve aynı satın almanın iki kez verilmemesi için kullanılır. Reklamsız sürüm, her açılışta Google Play'den kontrol edilir: yeni bir cihazda veya yeniden kurulumda aynı Google hesabıyla otomatik geri yüklenir (Ayarlar > "Satın alımları geri yükle" ile elle de yüklenebilir); iade edilirse kaldırılır.

**İadeler:** İade talepleri Google Play üzerinden yapılır (Google Play'in iade politikası: <https://support.google.com/googleplay/answer/2479637>). Satın almayla ilgili sorularınız için bize de yazabilirsiniz: magiclumossoftware@gmail.com.

## 6. Onay (rıza) yönetimi — Google UMP

Avrupa Ekonomik Alanı (AEA), Birleşik Krallık ve İsviçre'deki kullanıcılar için oyun, **Google User Messaging Platform (UMP)** aracılığıyla bir onay formu gösterir. Bu form üzerinden kişiselleştirilmiş reklamlara ve ilgili veri işlemeye onay verebilir, reddedebilir veya tercihlerinizi yönetebilirsiniz. Onay vermezseniz Google, yürürlükteki kurallara uygun olarak kişiselleştirilmemiş veya sınırlı reklamlar gösterebilir. Tercihlerinizi daha sonra oyun içindeki gizlilik seçenekleri üzerinden (mevcutsa) veya uygulama verilerini temizleyerek yeniden belirleyebilirsiniz.

## 7. Reklam kimliğinizi sıfırlama veya silme

Android cihazınızda reklam kimliğinizi kontrol edebilirsiniz:

- **Android 12 ve üzeri:** Ayarlar > Gizlilik > Reklamlar (veya Ayarlar > Google > Reklamlar) > "Reklam kimliğini sil". Silindiğinde uygulamalara tanımlayıcı yerine sıfırlardan oluşan bir değer verilir.
- **Eski sürümler:** Ayarlar > Google > Reklamlar > "Reklam kimliğini sıfırla" ve/veya "İlgi alanına dayalı reklamları devre dışı bırak".

Menü adları cihaz üreticisine göre farklılık gösterebilir. Ayrıca reklam kişiselleştirme tercihlerinizi <https://myadcenter.google.com> adresinden yönetebilirsiniz.

## 8. Çocukların gizliliği

Oyun **13 yaş altındaki çocuklara yönelik değildir**; önerilen hedef kitle 13 yaş ve üzeridir. 13 yaş altındaki çocuklardan bilerek kişisel veri toplamıyoruz. Bir çocuğun oyunu kullanarak reklam SDK'sı üzerinden veri paylaştığını düşünüyorsanız lütfen magiclumossoftware@gmail.com adresinden bizimle iletişime geçin.

## 9. Veri saklama süresi

- **Yerel oyun verileri:** uygulamayı kaldırana veya uygulama verilerini temizleyene kadar cihazınızda kalır (varsa Android yedeğiniz, Google'ın yedekleme kurallarına tabidir).
- **Reklam SDK'sı verileri:** Google tarafından, Google'ın kendi saklama politikalarına göre saklanır. Magic Lumos Software bu verileri saklamaz.
- **Satın alma kayıtları:** Google Play tarafından (satın alma geçmişi, fatura ve yasal saklama yükümlülükleri) Google'ın politikalarına göre saklanır. Cihazdaki satın alma durumu, uygulama verileri silinince kaybolur; reklamsız sürüm Google Play'den geri yüklenebilir.

## 10. Verilerin silinmesi

Sunucularımızda size ait veri bulunmadığından, yerel verilerinizi şu yollarla silebilirsiniz (satın aldığınız reklamsız sürüm Google hesabınıza bağlı kalır ve geri yüklenebilir):

- Ayarlar > Uygulamalar > Gölgen Seni Yakalamasın > Depolama > "Verileri temizle", veya
- Uygulamayı kaldırmak.

Google'ın işlediği reklam verileri için reklam kimliğinizi silebilir/sıfırlayabilir (bkz. Bölüm 7) ve Google'ın gizlilik araçlarını kullanabilirsiniz.

## 11. Güvenlik

Oyunun kendisi veri iletmez. Reklam SDK'sının Google'a gönderdiği veriler, Google'ın beyanına göre aktarım sırasında şifrelenir (HTTPS/TLS). Cihazdaki yerel veriler Android'in uygulama korumalı alanı (sandbox) içinde saklanır. Hiçbir sistem %100 güvenli değildir; ancak makul önlemleri almaya özen gösteriyoruz.

## 12. Haklarınız — KVKK ve GDPR

**6698 sayılı Kişisel Verilerin Korunması Kanunu (KVKK)** kapsamında ve AEA/Birleşik Krallık kullanıcıları için **Genel Veri Koruma Tüzüğü (GDPR)** kapsamında şu haklara sahipsiniz:

- Kişisel verilerinizin işlenip işlenmediğini öğrenme ve bilgi talep etme,
- Verilerinize erişme, düzeltilmesini veya silinmesini isteme,
- İşlemenin kısıtlanmasını isteme ve işlemeye itiraz etme,
- Onayınızı istediğiniz zaman geri çekme (UMP formu veya cihaz ayarları üzerinden),
- Veri taşınabilirliği (GDPR),
- Yetkili denetim makamına şikâyette bulunma (Türkiye'de Kişisel Verileri Koruma Kurumu; AEA'da ilgili veri koruma otoritesi).

Kişiselleştirilmiş reklamlar için hukuki dayanak, ilgili bölgelerde UMP üzerinden alınan açık rızanızdır. Reklam SDK'sı tarafından toplanan verilere ilişkin talepler için Google'ın gizlilik araçlarını da kullanabilirsiniz. Magic Lumos Software'e yönelik talepler için: magiclumossoftware@gmail.com.

## 13. Değişiklikler

Bu politikayı zaman zaman güncelleyebiliriz. Güncel sürüm her zaman aynı web adresinde yayımlanır ve sayfanın başındaki yürürlük tarihi güncellenir. Önemli değişikliklerde makul ölçüde bilgilendirme yapılır.

## 14. İletişim

Magic Lumos Software
E-posta: magiclumossoftware@gmail.com

