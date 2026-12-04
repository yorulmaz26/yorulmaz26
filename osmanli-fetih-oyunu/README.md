# Kuruluştan Fethe – Osmanlı Harita Fetih Oyunu

Osmanlı Beyliği'nin kuruluşundan (1299) İstanbul'un fethine (1453) kadar olan dönemi anlatan, tarayıcıda çalışan eğitim oyunu (TÜBİTAK projesi).

Komutan piyonu harita üzerinde tarih sırasıyla 18 durağı dolaşır. Her durakta bir savaş (ya da barış/mühür) animasyonu oynar, ardından bir **ferman** açılır ve soru sorar. Doğru cevapta toprak fethedilir, harita o yılın haritasına dönüşür. Bir durakta 3 soru da yanlış cevaplanırsa sefer yarım kalır.

- **İki zorluk:** *Kolay* modda soru 4 şıkla sorulur (`1`–`4` tuşları da çalışır), puanın yarısı alınır. *Zor* modda cevap yazılır; takılan oyuncu "Şıkları göster" ile şıklara geçebilir, o soruda puanın yarısını alır.
- **Soru havuzu:** Her durakta 6 soru vardır; her oyunda bunlardan rastgele 3'ü, karışık sırayla sorulur. Toplam 108 yazılı/şıklı soru, 13 harita ve 9 sıralama sorusu.
- **Kaynaklar:** Her sorunun bilgisi TDV İslâm Ansiklopedisi'nin ilgili maddesinden kontrol edildi ve sorunun `src` alanına yazıldı. Bütün liste oyundaki **Hakkında** ekranındadır. Tarihi tartışmalı bilgiler soru yapılmadı. Yine de sorular sınıfta kullanılmadan önce bir tarih öğretmenine kontrol ettirilmelidir.
- **Öğrendiklerin:** Oyun bitince (ya da sefer yarım kalınca) yanlış cevaplanan soruların doğru cevapları ve kısa açıklamaları listelenir.
- **Soru türleri:** Yazılı/şıklı sorular, **haritada işaretleme** (oyuncu haritada doğru yere dokunur) ve **sıralama** (olayları eskiden yeniye dizme). Bir durakta en fazla bir harita ve bir sıralama sorusu gelir.
- **Öğrenci adı ve sınıfı:** Ana menüde yazılır. Testler, rapor, şeref defteri ve rozetler bu ada göre tutulur.
- **Ön test / son test:** Ana menüdeki *Ön / Son Test* düğmesi. İki testte de aynı 10 soru sorulur (`data/stages.js` sonundaki `ASSESS` listesi), test sırasında doğru cevap gösterilmez. Son testten sonra ön testle karşılaştırma görünür.
- **Öğretmen ekranı:** Bütün test ve oyun sonuçları, ön/son test ortalamaları. *CSV İndir* düğmesi Excel'de açılan bir dosya verir (Türkçe Excel için `;` ayraçlı, UTF-8).
- **Rapor:** Oyun bitince (ya da sefer yarım kalınca) *Rapor* düğmesi; puan, dönemlere göre başarı, tekrar edilmesi gereken konular. *Yazdır / PDF* ile çıktı alınır.
- **Kalıcı kayıt:** Oyun her duraktan önce kaydedilir; tarayıcı kapansa da ana menüdeki *Devam Et* ile sürer.
- **Tekrar modu:** Oyunda yanlış yapılan yazılı/şıklı sorular öğrenci adına kaydedilir. Ana menüdeki *Tekrar* düğmesindeki sayı bunları gösterir. Savaş ve harita olmadan şıklı tekrar yapılır, doğru bilinen soru listeden çıkar. Ayrıca seçilen dönemden 10 soruluk karışık tekrar yapılabilir. "Öğrendiklerin" ekranındaki *Bu Soruları Tekrar Et* düğmesi de buraya götürür.
- **Ansiklopedi:** Kişiler, savaşlar, devletler/beylikler ve şehirler için kısa bilgi kartları (`data/ansiklopedi.js`). Arama kutusu Türkçe harflere duyarsızdır; her kartta oyundaki durak yılı ve TDV kaynak bağlantısı vardır.
- **Şeref defteri ve rozetler:** En yüksek 10 puan ve 10 rozet (Kuruluş Beyi, Rumeli Akıncısı, Fatih, Harita Ustası, Gelişim...).
- **Fetret Devri (1406):** Artık bu durakta da 6 soru var (savaş animasyonu olmadan).
- **Ayarlar:** Ses, müzik, soruları sesli okuma (tarayıcının Türkçe sesiyle; Windows'ta "Tolga"), yazı boyutu (3 kademe), renk körlüğüne uygun renkler (doğru mavi, yanlış turuncu; şıklarda ✔/✖ işareti), can sistemi.
- **Tablet ve telefon:** Dokunmatik ekranda düğmeler büyür; telefon dikey tutulunca "yatay çevir" uyarısı çıkar.

**Veriler nerede durur?** Bütün sonuçlar yalnızca o bilgisayardaki o tarayıcıda (localStorage) tutulur, internete gönderilmez. Başka bilgisayardaki sonuçlar görünmez; her bilgisayardan ayrı CSV indirilip Excel'de birleştirilebilir. Tarayıcı geçmişi/site verileri silinirse sonuçlar da silinir; düzenli CSV indirmeniz önerilir.
- **Müzik:** Ana menüde ney tarzı bir taksim, seferde mehter tarzı bir yürüyüş, zaferde kısa bir mehter nidası çalar. Hepsi bu proje için bilgisayarla bestelenip sentezlendi (bkz. `assets/sfx/BENIOKU.txt`).

## Nasıl açılır?

`index.html` dosyasına **çift tıklayın**. İnternet gerekmez. 19 harita `assets/maps/` klasöründe hazırdır.

Derleme adımı, framework, npm, CDN ya da internetten yüklenen font yoktur (EB Garamond yazı tipi `assets/fonts/` içinde gömülüdür). Bütün dosyalar sıradan `<script>` etiketleriyle yüklenir, bu yüzden `file://` üzerinden çalışır. Chromium ile denendi; güncel Chrome, Edge ve Firefox'ta çalışması beklenir.

**Klavye:** `Enter` cevap gönderir ya da "Devam/Fethet" düğmesine basar, `Esc` ana menüye döner (giriş animasyonunda `Esc`, `Enter` ya da "Geç" animasyonu atlar).

## Giriş animasyonu ve efektler

- **Giriş:** "Başla"ya basınca harita hemen gelmez. Yaklaşık 10 saniyelik bir giriş oynar: gün batımında sancaklı ordu yürür, mehter davulu ve boru çalar, "M.S. 1299 · Söğüt" yazıları çıkar, iki kılıç çarpışır, tuğra parlar, "KURULUŞTAN FETHE" başlığı iner ve iki kanatlı kapı açılarak harita görünür. Sağ alttaki **Geç** düğmesiyle atlanabilir. Bilgisayarda "hareketi azalt" ayarı açıksa giriş oynamaz. Kayıtlı oyuna "Devam Et" ile dönüldüğünde de gösterilmez.
- **Yürüyüş:** komutanın arkasında toz bulutu, denizde kadırganın arkasında dalga izi.
- **Savaş:** "SAVAŞ!" yazısı, iki yönden ok yağmuru, kılıç çarpışması, kıvılcım ve duman. İstanbul'da (1453) "KUŞATMA!" yazısı ve toplar ateşlenir.
- **Fetih:** şok dalgası ve haritada "FETHEDİLDİ" (barışla katılan yerlerde "BARIŞLA KATILDI") mührü.
- **Cevaplar:** doğruda ekran kenarı altın renginde, yanlışta kırmızı parlar ve ekran sarsılır (renk körü modunda mavi/turuncu).
- **Yenilgi:** haklar bitince duman yükselir, harita kararır.
- **Zafer:** "İSTANBUL FETHEDİLDİ" mührü ve havai fişekler.
- **Ana menü:** arka planda süzülen korlar.

Bütün sesler `js/audio.js` içinde sentezlenir; giriş animasyonu `js/intro.js` dosyasındadır.

## Telefon düzeni

Ekran yüksekliği 520 pikselden az olan yatay ekranlarda (telefonlar) oyun otomatik olarak kompakt düzene geçer; bilgisayar düzeni değişmez:

- Harita ekran genişliğini doldurur ve kamera komutanı takip eder. Harita sorularında haritanın tamamı gösterilir.
- Yıl, puan ve düğmeler haritanın köşelerinde küçük plakalar olarak durur; alttaki zaman çizelgesi incelir.
- Fermanın rulo çubukları incelir, tuğra gizlenir; soru ve şıklar büyük ve okunur kalır.
- Menü ve diğer ekranlar sıkılaşır, sığmayan içerik kaydırılır.

## Android uygulaması (APK)

`android/` klasörü, oyunu tam ekran ve yatay açan küçük bir Android kabuğudur (Android 7.0 ve üstü). Oyun dosyaları derleme sırasında APK'nın içine kopyalanır; internet gerekmez. Tarayıcıda olmayan şeyleri kabuk sağlar:

- Sesli okuma telefonun kendi Türkçe sesiyle yapılır (Ayarlar → Google Konuşma Hizmetleri'nde Türkçe yüklü olmalıdır).
- Öğretmen ekranındaki CSV dosyası telefonun **İndirilenler** klasörüne kaydedilir; rapor ekranındaki **Yazdır** Android'in yazdırma / PDF'ye kaydetme penceresini açar.
- Telefonun **Geri** tuşu ana menüye döner (oyun sırasında onay sorar); ana menüde çıkışı sorar.
- Kaynak bağlantıları telefonun tarayıcısında açılır.

APK'yı yeniden üretmek için JDK 17+, Gradle 8.9+ ve Android SDK (platform 34, build-tools 34.0.0) gerekir:

```
ANDROID_HOME=/android/sdk KF_KEYSTORE=/yol/anahtar.jks KF_KEYSTORE_PASS=şifre araclar/apk_yap.sh
```

Uygulamayı telefona yeniden kurmadan güncelleyebilmek için her sürüm **aynı imza anahtarıyla** imzalanmalıdır. Anahtar dosyası (`.jks`) depoya konmaz; güvenli bir yerde saklayın. Farklı anahtarla imzalanmış sürüm kurulamaz; eskisini kaldırmak gerekir ve bu da telefondaki sonuçları siler (önce öğretmen ekranından CSV alın).

## Haritalar

Oyun, `Osmanli_Haritalari_Bolum1` ve `Bolum2` zip'lerindeki `1_Osmanli_Serisi` haritalarını kullanır. Hepsi `assets/maps/` klasöründedir:

```
assets/maps/osmanli_1299.png
assets/maps/osmanli_1326.png
…
assets/maps/osmanli_1453.png
```

`Bolum3` zip'indeki eski denemeler (`2_Eski_Denemeler`) ve Balkan haritası (`3_Balkan_Denemesi`) oyunda kullanılmaz.

Haritalar 1536×1024 piksel olmalıdır. Haritalar fethedilen şehirlerin sancaklarını zaten gösterdiği için oyunun diktiği sancak yalnızca fetih anında görünür. Bir sonraki sefer başlayınca kalkar ve yeni haritanın kendi sancakları kalır. Bir harita dosyası bulunamazsa oyun durmaz. Onun yerine parşömen renkli, durak noktalarını gösteren bir **yedek harita** çizer ve üzerine "Harita dosyası bulunamadı: …" yazar. Bu sayede hangi dosyanın eksik olduğu hemen görülür. (Eksik harita için tarayıcı konsolunda `ERR_FILE_NOT_FOUND` uyarısı da görünür. Haritalar yerine konunca bu uyarı kaybolur.)

## Klasör yapısı

```
osmanli-fetih-oyunu/
├── index.html
├── css/style.css
├── js/
│   ├── main.js     oyun döngüsü, durum makinesi, HUD, zaman çizelgesi, debug modu
│   ├── map.js      harita katmanları, letterbox ölçekleme, dairesel geçiş, sancaklar
│   ├── pawn.js     komutan piyonu ve yürüyüş (denizde kadırga)
│   ├── battle.js   kılıç / mühür / yenilgi animasyonu, ok yağmuru, top, duman, fetih mührü, havai fişek
│   ├── intro.js    "Başla"dan sonraki giriş animasyonu, menüdeki korlar
│   ├── ferman.js   soru penceresi (yazılı, şıklı, harita, sıralama)
│   ├── answer.js   cevap normalleştirme ve karşılaştırma (+ birim testleri)
│   ├── audio.js    Web Audio ile sentez sesler, müzik, sessize alma
│   ├── store.js    kalıcı veriler: öğrenci, ayarlar, kayıtlı oyun, sonuçlar, rozetler, CSV
│   ├── assess.js   ön test / son test
│   ├── practice.js tekrar modu
│   ├── encyclopedia.js ansiklopedi ekranı
│   └── speech.js   soruları sesli okuma
├── data/stages.js  duraklar, koordinatlar, sorular, CONFIG, ön/son test listesi (ASSESS)
├── data/ansiklopedi.js  ansiklopedi maddeleri (ENCYCLOPEDIA)
├── araclar/        muzik_uret.py (müzikler), word_belgesi.js (soru/ansiklopedi Word belgesi), apk_yap.sh (Android APK)
├── android/        Android uygulama kabuğu (WebView)
├── belgeler/       Sorular_ve_Ansiklopedi.docx
└── assets/
    ├── maps/       harita PNG'leri (osmanli_1299.png … osmanli_1453.png)
    ├── img/        yapay zekâ ile üretilmiş görseller (arka planı temizlenmiş PNG):
    │               piyon, kadirga, kilic, sancak (yeşil hilalli), muhur, tugra (altın tuğra), rulo (ferman çubuğu),
    │               baris_belgesi, rumeli_isareti, buton_yesil/kirmizi, madalyon_yesil/kirmizi
    │               parsomen.jpg (kâğıt dokusu), menu_arka_plan.jpg, zafer_arka_plan.jpg, yenilgi_arka_plan.jpg
    │               kurdele (üst şerit), plaka (yıl/puan çerçevesi), damga_yesil/kirmizi (Doğru/Yanlış),
    │               cizelge_cubuk + durak_bos/gecildi/kaybedildi/simdiki (alttaki zaman çizelgesi)
    ├── sfx/        muzik_menu.mp3, muzik_sefer.mp3, muzik_zafer.mp3 (özgün müzikler)
    └── fonts/      EB Garamond (SIL Open Font License)
```

## Ayarlar (`data/stages.js` → `CONFIG`)

| Ayar | Varsayılan | Açıklama |
|---|---|---|
| `questionsPerStage` | `3` | Bir durakta sorulacak en fazla soru (havuzdan rastgele seçilir) |
| `shuffleQuestions` | `true` | `false` verilirse sorular havuzdaki sırayla sorulur |
| `mode` | `"perStage"` | `"perStage"`: her durakta 3 hak. `"global"`: bütün oyun boyunca toplam 3 can |
| `marchSpeed` | `180` | Piyon hızı (harita pikseli/saniye) |
| `battleMs` | `1900` | Savaş animasyonu süresi (ok yağmuru, kılıçlar, mühür) |
| `transitionMs` | `1800` | Harita geçişi süresi |
| `infoCardMs` | `6000` | Bilgi kartının kendiliğinden kapanma süresi |
| `bannerMs` | `900` | Yürüyüşten önce üst şeridin bekleme süresi |
| `wrongDelayMs` | `0` | `0`: yanlış cevaptan sonra "Sıradaki Soru" düğmesi beklenir. Örneğin `2500` verilirse 2,5 sn sonra kendiliğinden geçer |
| `volume` | `0.25` | Efekt ses düzeyi (0–1) |
| `music` | `true` | Arka plan müziği açık/kapalı |
| `musicVolume` | `0.5` | Müzik ses düzeyi (0–1) |

Puanlama: ilk denemede 100, ikincide 60, üçüncüde 30. Kolay modda ya da şık ipucu kullanılınca puanın yarısı alınır.

Zorluk menüden seçilir ve tarayıcıda hatırlanır. Adres çubuğuyla da verilebilir: `index.html?diff=zor` ya da `?diff=kolay`.

## Yeni soru nasıl eklenir?

`data/stages.js` içinde ilgili durağın `questions` dizisine bir nesne ekleyin:

```js
{ q: "Soru metni?", a: "Ekranda gösterilecek doğru cevap", answers: ["kabul edilen yazim 1", "yazim 2"],
  choices: ["yanlış şık 1", "yanlış şık 2", "yanlış şık 3"],
  why: "Kısa açıklama (cevaptan sonra ve Öğrendiklerin ekranında görünür)",
  src: "https://islamansiklopedisi.org.tr/..." }
```

- `answers`: kabul edilen bütün yazımlar. Büyük/küçük harf, Türkçe karakter (ç, ğ, ı, ö, ş, ü, â, î, û) ve noktalama önemli değildir; "orhan" ile "Orhan" aynıdır.
- "bey, beyi, gazi, paşa, sultan, han, savaşı, savaş, muharebesi, ovası, kalesi, nehri, boğazı, şehri" kelimeleri iki taraftan da çıkarılır. "Orhan Gazi", "orhan bey" ve "Orhan" aynı sayılır.
- Roma rakamları ve sıra sayıları sayıya çevrilir: "II. Murad", "2. Murad", "ikinci Murad" → `2 murad`. Sayılı cevapları bu biçimde yazın (`"2 murad"`).
- 5 karakterden uzun cevaplarda en fazla 1 harf hatası kabul edilir. Sayılar ise tam tutmalıdır ("II. Murad" yazan, "I. Murad" cevabını almaz).
- `choices`: Kolay mod için 3 yanlış şık. Doğru şık `a` alanından alınır, şıklar her seferinde karışır. Doğru cevapla aynı türde olsun (kişi ise kişi, yıl ise yıl). Şık yoksa soru Kolay modda da yazılı sorulur.
- `why`: Kısa açıklama. Yoksa durağın `info` metni gösterilir.
- `src`: Bilginin kontrol edildiği kaynak. Oyunda görünmez; öğretmen kontrolü içindir.
- `?test=1` adresiyle açılan test panelinde, doğru cevabı kabul eden bir yanlış şık ya da eksik şık varsa uyarı çıkar.
- `a` alanı isteğe bağlıdır. Yoksa `answers` dizisinin ilk elemanı gösterilir.

Bir durakta `questionsPerStage` sayısından fazla soru varsa her oyunda bunlardan rastgele seçilir. Havuzu büyüttükçe oyun tekrar oynandığında daha az tekrar eder.

**Harita sorusu** eklemek için (`at`: doğru yerin harita koordinatı, `r`: kabul yarıçapı; koordinatı `D` geliştirici modunda haritaya tıklayarak bulun):

```js
{ type: "map", q: "Bursa haritada nerede?", a: "Bursa", at: {x: 522, y: 308}, r: 75, why: "…", src: "…" }
```

**Sıralama sorusu** (en az 3 olay, yılları farklı olmalı; oyun maddeleri karıştırır):

```js
{ type: "order", q: "Bu olayları eskiden yeniye doğru sırala.",
  items: [{t: "Bursa'nın fethi", y: 1326}, {t: "Çirmen Savaşı", y: 1371}, {t: "I. Kosova Savaşı", y: 1389}], why: "…", src: "…" }
```

**Ön/son test soruları** `data/stages.js` sonundaki `ASSESS` listesindedir: `[yıl, "sorunun başlangıcı"]`. Soru o durağın havuzundan bulunur ve şıkları olmalıdır. `?test=1` paneli bulunamayan soruları bildirir.

Yeni bir **durak** eklemek için `STAGES` dizisine aynı yapıda bir nesne ekleyin ve haritasını `assets/maps/` klasörüne koyun. İsteğe bağlı alanlar:
- `march`: yürüyüşte üst şeritte görünen yazı (örn. `"Bursa'ya sefer"`)
- `lost`: bu durakta kaybedilen eski durakların yılları. Sancakları haritadan kalkar (1402 Ankara'da `[1397, 1400]`).
- `type`: `"battle"` (kılıç), `"peace"` (mühür), `"defeat"` (kırılan kılıç), `"interlude"` (sorusuz ara sahne)

## Koordinatlar geliştirici moduyla nasıl ayarlanır?

1. Oyunu açın ve **`D`** tuşuna basın (ya da adresin sonuna `?debug=1` ekleyin). Sol altta sarı bir kutu çıkar.
2. Bütün durakların yolları ve hedefleri renkli çizgilerle haritanın üstünde görünür. Kesikli çizgiler deniz bölümleridir.
3. Haritada bir noktaya **tıklayın**. 1536×1024 uzayındaki koordinat sarı kutuda ve tarayıcı konsolunda (`F12`) `{x: 522, y: 308}` biçiminde yazar. Tarayıcı izin verirse panoya da kopyalanır.
4. Bu değeri `data/stages.js` içindeki `target` ya da `path` alanına yazın, sayfayı yenileyin (`F5`).
5. Soru sorulurken **`N`** tuşu soruyu atlar ve bir sonraki durağa geçer (yalnızca geliştirici modunda; cevap kutusu boşken çalışır).

Ek geliştirici kısayolları:
- `index.html?stage=1402` → oyuna doğrudan o yılın durağından başlar (`?stage=11` gibi sıra numarası da olur).
- `index.html?test=1` → cevap kontrolünün birim testlerini ve veri kontrolünü bir tabloda gösterir.
- Bir duraktan geçerken `path` içinde `{x, y, sea: true}` olan noktaya giden bölüm denizdir; piyon orada kadırgaya dönüşür.
- Harita dışında kalan Rumeli savaşları (Çirmen, Kosova, Çamurlu) haritanın sol kenarındaki ahşap **"Rumeli"** tabelasında (x=36, y=132) yapılır. Haritalarda bu ok olmadığı için tabelayı oyun kendisi koyar (`assets/img/rumeli_isareti.png`). Yerini değiştirmek isterseniz hem `data/stages.js` içindeki üç durağın `target` değerini hem de `js/map.js` içindeki `RUMELI` değerini güncelleyin.
- Anadolu ile Rumeli arasındaki seferlerde piyon Gelibolu'dan (x=50, y=235) Karesi kıyısına (x=190, y=320) kadırgayla geçer.

## Ekran boyutları

Oyun alanı her zaman 1536×1024 koordinatlarında çizilir ve ekrana orantılı sığdırılır. Geniş ekranlarda (16:9) yıl ve puan göstergeleri yan boşluklara yerleşir. Dar ekranlarda (4:3 tablet) üstte ince bir şerit olur. 1280×720, 1366×768, 1920×1080 ve 1024×768 boyutlarında denendi.

## Görselleri değiştirmek

`assets/img/` içindeki bir görseli aynı adla yenisiyle değiştirmeniz yeterlidir. Kod değişmez. Yeni görsellerin arka planı gerçekten saydam olmalı (PNG, alfa kanallı). Yapay zekâ araçlarının çoğu "saydam" arka planı gri-beyaz dama deseni olarak boyar. Bu durumda arka planı bir arka plan silme aracıyla temizleyin. Görsel üretim komutları `gorsel-promptlari/` klasöründedir.

Ferman rulosu (`rulo.png`), üst kurdele (`kurdele.png`), yıl/puan çerçevesi (`plaka.png`) ve zaman çizelgesi çubuğu (`cizelge_cubuk.png`) esneyen görsellerdir: uçları ve köşeleri sabit kalır, ortaları gereken genişliğe uzar. Bunları değiştirirken süsleri uçlarda/köşelerde tutun, ortayı düz bırakın.
