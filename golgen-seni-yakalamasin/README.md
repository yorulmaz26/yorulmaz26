# Gölgen Seni Yakalamasın

Tek parmakla oynanan, dikey (9:16) 2D refleks ve hayatta kalma oyunu. Neon ışıklı karanlık bir dünyada
beyaz geometrik karakterini sürükle; **gölgen birkaç saniye önceki hareketlerini birebir tekrar eder.**
Hem neon engellerden hem de kendi geçmişinden kaçmalısın.

- **Platform:** Android 8.0+ (API 26–35). Çekirdek mantık platformdan bağımsız saf Java olduğu için iOS'a taşınabilir.
- **Teknoloji:** Android Studio projesi, **saf Java**; oyun motoru kendi yazımımız, tek harici kütüphane reklam için Google AdMob (+UMP). Kendi 2D motoru (Canvas + Choreographer, donanım hızlandırmalı).
- **İnternet gerekmez** (yalnızca reklamlar için kullanılır), sunucu yok. Tüm görseller ve sesler kodla üretilir (lisans gerektiren üçüncü taraf varlık yok).

> Not: İstekte Unity 2D belirtilmişti; talimatın sonunda "Android Studio Java olarak" istendiği ve bu ortamda
> Unity bulunmadığı için proje Android Studio + Java ile geliştirildi. Unity'deki ScriptableObject, prefab ve
> object pooling kavramlarının karşılıkları aşağıda belirtilmiştir.

## Ekran görüntüleri
Android 14 emülatöründe (Pixel 6) otomatik testler sırasında çekildi; her CI çalışmasında yenilenir.

| Ana menü | Oynanış | Duraklatma | Oyun sonu |
|---|---|---|---|
| <img src="docs/ekranlar/03_ana_menu.png" width="200"> | <img src="docs/ekranlar/05_oyun_ortasi.png" width="200"> | <img src="docs/ekranlar/06_duraklatma.png" width="200"> | <img src="docs/ekranlar/07_oyun_sonu.png" width="200"> |
| **Karakterler** | **Günlük görevler** | **Görev modu** | **Ayarlar** |
| <img src="docs/ekranlar/08_karakterler.png" width="200"> | <img src="docs/ekranlar/10_gunluk_gorevler.png" width="200"> | <img src="docs/ekranlar/11_gorev_modu.png" width="200"> | <img src="docs/ekranlar/15_ayarlar.png" width="200"> |

## Açma ve derleme

1. Android Studio'da **File › Open** ile `golgen-seni-yakalamasin/` klasörünü açın (depo kökünü değil).
2. Gradle senkronizasyonu bitince ▶ **Run 'app'**.

Komut satırından:

```bash
cd golgen-seni-yakalamasin
./gradlew testDebugUnitTest      # birim testleri
./gradlew assembleDebug          # app/build/outputs/apk/debug/app-debug.apk
./gradlew assembleRelease        # R8 ile küçültülmüş APK (debug anahtarıyla imzalı)
```

Hazır APK: GitHub Actions her push'ta APK'yı derler, emülatörde test eder ve **Releases** sayfasına
`golgen-v1.0.0-b<N>` etiketiyle yükler (ayrıca `golgen-apk` artefaktı).

> Play Store'a yüklemek için kendi keystore'unuzu oluşturup `app/build.gradle` içindeki `release` imzasını değiştirin.

## Oynanış

| Mekanik | Uygulama |
|---|---|
| Tek parmak kontrol | Ekranın herhangi bir yerinde sürükleme; karakter parmağın **göreli** hareketini izler (parmak karakteri örtmez), azami hızla yumuşatılır. |
| Hareket kaydı | `MotionRecorder`: 120 Hz, oyun zamanı damgalı, sabit boyutlu halka tampon (tahsis yok). |
| Gölge | `Shadow` konumu her adımda kayıttan `t − gecikme` anına enterpolasyonla okunur → gerçek hareket geçmişi. |
| Duraklatma | Oyun zamanı yalnızca simülasyon adımında ilerler; duraklatınca kayıt da gölge de donar, gecikme bozulmaz. |
| Yeni gölgeler | Sonsuz modda 3, 20, 40, 62, 88. sn'de farklı gecikmelerle (3,0 / 4,6 / 2,3 / 6,0 / 3,7 sn); en fazla 5 gölge. |
| Kalkan | 1 darbe emer; 1 dakika kaybedilmezse +1 çarpma hakkına dönüşür ve kaybolur (en fazla 5 hak; hak doluyken kalkan kalır). |
| Uyarlanabilir müzik | `MusicEngine`: 7 şarkı × 4 katman; gölge sayısı arttıkça katman eklenir ve tempo artar. |
| Gölge belirmesi | Yeni gölge 1 sn boyunca daralan halka ile uyarır, bu sürede zararsızdır. |
| Engeller | Boşluklu duvar, nabız atan mayın, salınan blok, dönen lazer; türler zorlukla açılır. |
| Adil üretim | Duvar boşluğu ≥ 215 birim (karakter çapının ~3,8 katı); ardışık boşluklar arası kayma oyuncu hızına göre sınırlı; dönen lazerin bir yanında her zaman geçiş payı; engeller dikeyde aralıklı. |
| Zorluk | `DifficultyProfile`: kayma hızı, engel sıklığı ve boşluk genişliği 150 sn'de kademeli artar. |
| Can | Engel çarpması 1 can (3 can, 1,5 sn dokunulmazlık). **Gölge teması = anında oyun sonu.** |
| Skor | `süre×10 + elmas×25 + kıl payı kaçış×15`. |
| Kıl payı kaçış | Katı gölge çok yaklaşıp temas etmeden uzaklaşınca sayılır. |

### Modlar
- **Sonsuz Mod:** mümkün olduğunca uzun hayatta kal. Her 6 sn'de yeni **aşama** (`GameWorld.STAGE_SECONDS`). Her 10 aşamada harita, engeller, renkler ve müzik değişir;
  her 50 aşamada 5 sn süren **gölge avı** başlar (gölgeler yenir, sonra birer birer döner). Zorluk tavana ulaştıktan sonra da
  akış hızlanmaya devam eder (hiç bitmeyen artış). Rekor ve ilk 10 skor cihazda saklanır.
- **Görev Modu — 500 bölüm, 100 harita:** 20 temel harita 5 kademede yeniden ziyaret edilir:
  **Klasik → II Gece → III Fırtına → IV Kabus → V Efsane**. Her kademede renkler kayar, haritaya yeni bir özellik eklenir
  (Kabus ve Efsane'de iki), imza engel değişir ve yeni bir engel türü katılır, gölgeler daha yakından takip eder;
  Efsane kademesinin harita sonlarında 2 can vardır. Zorluk 500 bölüm boyunca yavaş artar.
- **Bölüm yapısı (önceki 100 bölümlük tasarımın devamı):** her harita 5 bölümden oluşur; her bölüm **2 aşamalıdır**:
  1. aşamada **1 gölge** vardır, **20 yıldız** toplanınca 2. aşama başlar; 2. aşamada **2 gölge** vardır,
  20 yıldız daha toplanınca bölüm biter. Aynı haritanın 5 bölümünde imza engel sıklaşır, özellik güçlenir,
  gölgeler yaklaşır, yıldızlar seyrekleşir; 5. bölüm harita sonudur.
- **Bölüm canları:** ilk kurulumda **4 can**. Bölüme başlarken 1 can harcanır, bölüm kazanılırsa geri verilir
  (ölmek veya bölümden çıkmak canı götürür). Her **15 dakikada 1 can** yenilenir (en fazla 4); 60 elmasla anında doldurulabilir.
  **Saat hilesine karşı:** süre telefon saatinden değil, Android'in kullanıcı tarafından değiştirilemeyen monoton sayacından
  (`SystemClock.elapsedRealtime`, uyku dahil) ölçülür. Saati ileri almak can kazandırmaz, geri almak kaybettirmez; aynı açılışta
  saatle oynandığı tespit edilip kaydedilir. Telefon yeniden başlatılırsa (`BOOT_COUNT`) duvar saati kullanılır; saat geri
  alınmışsa yalnızca açılıştan beri geçen süre sayılır. Günlük ödüller (giriş serisi, günlük görevler, ödüllü video hakkı) de
  aynı güvenilir saatle hesaplanır: aynı açılışta tarihi ileri/geri almak yeni gün açmaz, görülen en ileri gün asla geri gitmez.
  Sunucu olmadığı için tamamen engellenemeyen tek durum: saati/tarihi ileri alıp telefonu **yeniden başlatmak**. Bu yolla her
  yeniden başlatmada en fazla **1 can** ve en fazla **bir yeni ödül günü** elde edilebilir (sonrasında saatle oynamak bir şey
  kazandırmaz).
  Bölüm içindeki 3 darbe hakkı ayrı bir şeydir (kalkan simgeleriyle gösterilir).
- **Taçlar (1500 adet):** her bölümde ♛ tamamla · ♛ hiç çarpmadan bitir · ♛ kombo hedefine ulaş.

Klasik kademedeki 20 temel harita:

| # | Harita | Arka plan efekti | İmza engel | Özellik |
|---|---|---|---|---|
| 1 | Neon Kapı | yıldızlar | mayın | klasik |
| 2 | Kristal Mağara | kıvılcım | salınan blok | klasik |
| 3 | Yağmurlu Şehir | yağmur | kayan boşluklu duvar | rüzgâr |
| 4 | Lav Çekirdeği | köz | meteor | meteor yağmuru |
| 5 | Buz Çölü | kar | kayan boşluklu duvar | buz (atalet) |
| 6 | Derin Okyanus | kabarcık | dönen çift top | karanlık |
| 7 | Sonbahar Ormanı | yaprak | dönen lazer | rüzgâr |
| 8 | Elektrik Santrali | kıvılcım | lazer kapı | klasik |
| 9 | Kum Fırtınası | kum | seken top | rüzgâr + meteor |
| 10 | Gece Pazarı | kıvılcım | dönen çift top | hızlı akış |
| 11 | Yıldız Tozu | yıldızlar | seken top | hızlı akış |
| 12 | Sis Bataklığı | toz | mayın | karanlık |
| 13 | Saat Kulesi | kıvılcım | dönen lazer | hızlı gölgeler |
| 14 | Kızıl Gezegen | toz | dönen lazer | meteor yağmuru |
| 15 | Ayna Labirenti | kıvılcım | kayan boşluklu duvar | dar geçit |
| 16 | Kuzey Işıkları | kar | dönen çift top | buz + karanlık |
| 17 | Volkan Zirvesi | köz | meteor | meteor + hızlı akış |
| 18 | Siber Ağ | kod yağmuru | lazer kapı | hızlı gölgeler + hızlı akış |
| 19 | Kara Delik | yıldızlar | dönen çift top | karanlık + çekim rüzgârı |
| 20 | Gölge Tahtı | köz | lazer kapı | karanlık + hızlı gölgeler + meteor + hızlı akış |

Engel türleri (9): boşluklu duvar, mayın, salınan blok, dönen lazer, **yanıp sönen lazer kapı** (önce uyarır),
**seken top**, **meteor** (ekranın üstünde uyarı işareti), **dönen çift top**, **kayan boşluklu duvar**.

Harita özellikleri: **rüzgâr** (sürekli itme), **buz** (atalet), **karanlık**, **meteor yağmuru**, **dar geçit** (kenarlar kapanır;
tüm engeller, yıldızlar ve elmaslar koridorun içinde doğar, gölgeler biraz daha geriden gelir), **hızlı akış**, **hızlı gölgeler**.
Dar geçit ile hızlı gölgeler aynı haritada birleşmez (denetimde bu ikilinin komşu bölümlerden 5–10 kat zor olduğu ölçüldü).
**Karanlık:** aydınlık alan akış hızıyla büyür ve hareket yönüne kayar (her hızda en az ~0,6 sn ileriyi gösterir).
Karanlık yıldızları, elmasları ve engellerin ayrıntısını gizler; ama tehlikenin yeri asla gizlenmez: gölge gözleri,
duvar/zikzak boşluk kenarları, kapı direkleri, süpürücü çerçevesi, nokta engellerin soluk çerçeveleri ve meteor uyarıları
karanlığın üstünde çizilir.

### Uzun süreli oynanış
- **Güçlendirmeler:** Kalkan (bir engel veya gölge temasını emer), Yavaş Zaman (dünya %55 hızda akar; gölge geçmişi bozulmaz),
  Mıknatıs (yakındaki elmasları çeker).
- **Kombo çarpanı:** ardışık elmas/kıl payı kaçışlar çarpanı x5'e kadar yükseltir; çarpma veya 4 sn boşluk sıfırlar.
- **Oyuncu seviyesi ve XP:** her oyun XP kazandırır, her seviye elmas ödülü verir.
- **7 günlük giriş serisi:** her gün artan ödül, 7. gün büyük ödül; gün kaçırılırsa seri sıfırlanır.
- **Günlük görevler:** 8 türden her gün 3 farklı görev (güçlendirme topla, görev bitir, kombo yap vb.), üç zorluk kademesi.
- **21 başarı** (20–400 elmas ödül), **12 karakter** (en pahalısı 2500 elmas).

### Ek özellikler
- Elmas toplama ve **12 karakter görünümü** — gölge de seçili şekli alır.
- Programatik **ses efektleri** (8 adet) ve döngüsel synthwave **arka plan müziği**.
- Ses / müzik / titreşim açma-kapama, ilerlemeyi sıfırlama (onaylı).
- İnteraktif **ilk açılış öğreticisi** (3 adım), Ayarlar'dan tekrar oynanabilir.
- Ekranlar arası yumuşak karartma geçişleri, buton basılma animasyonları, parçacıklar, ekran sarsıntısı.

## Açılış: Magic Lumos Software
Oyun, yapımcı **Magic Lumos Software** logosuyla açılır (`app/src/main/assets/magic_lumos_logo.jpg`). Animasyon oyunun mekaniğini
kullanır: karanlıkta karakter devre yolunda neon iz bırakarak ilerler, mor gölgesi geçmiş hareketlerini gecikmeli tekrar ederek
onu kovalar; karakter merkeze varınca "Lumos" ışığı patlar, gölge dağılır, genişleyen ışık halkası logoyu karanlıktan açığa
çıkarır ve yazının üzerinden ışık süzülür (≈7 sn, dokunarak geçilebilir).

## Reklamlar (Google AdMob)
Akışı bozmamak için reklamlar yalnızca doğal molalarda ve sınırlı sıklıkta gösterilir:

| Tür | Nerede | Kural |
|---|---|---|
| **Banner** | Yalnızca menüler: ana menü, görevler, karakterler, rekorlar, ayarlar, oyun sonu | Oyun, öğretici ve açılışta **asla**. Banner görünürken ekranın alt butonları banner'ın üstüne kayar (üst üste binmez). |
| **Geçiş reklamı (görsel/video)** | Oyun sonu ekranından çıkarken (Tekrar / Sonraki bölüm / Ana menü) | İlk 3 oyunda yok; en fazla **3 oyunda bir** ve iki reklam arası en az **150 sn**; 12 sn'den kısa oyunlar sayılmaz. Süre monoton saatle ölçülür. |
| **Ödüllü video** (isteğe bağlı) | Oyun sonu: *Video izle → bu oyundaki elmaslar ×2* · Görevler: *Video → +1 can* | Yalnızca oyuncu isterse; +1 can günde en fazla 3. Ödül video kapandıktan sonra verilir. |

- İnternet yoksa veya reklam yüklenemezse oyun reklamsız devam eder (yüklemeler artan aralıklarla yeniden denenir).
- AB/İngiltere kullanıcıları için Google **UMP** ile gizlilik onayı alınır; onay yoksa reklam istenmez. İçerik derecesi: PG.
- Varsayılan kimlikler Google'ın **test** kimlikleridir. Yayın için kendi AdMob kimliklerinizi verin:
  ```bash
  ./gradlew assembleRelease -PadmobAppId=ca-app-pub-XXXX~YYYY -PadmobBannerId=ca-app-pub-XXXX/1111 \
      -PadmobInterstitialId=ca-app-pub-XXXX/2222 -PadmobRewardedId=ca-app-pub-XXXX/3333
  ```
  (veya aynı anahtarları `gradle.properties` dosyasına yazın). Play Console'da "Reklam içerir" ve veri güvenliği formunda
  reklam kimliği kullanımını beyan edin.

## Ekranlar
Logo animasyonu · Açılış · Ana menü · Oynanış (HUD) · Duraklatma · Oyun sonu · Karakter seçimi · Görevler (Görev Modu / Günlük / Başarılar) · Rekorlar · Ayarlar · Öğretici.
Tüm metinler Türkçe. Renk paleti: Gece laciverti `#101827`, Neon mor `#6D5DFB`, Turkuaz `#20B8A6`, Altın `#D6AD60`, Beyaz `#FFFFFF`.

## Mimari

```
app/src/main/java/com/magiclumos/phantrail/
  MainActivity.java        Tam ekran, dikey, notch/safe-area, geri tuşu
  GameView.java            Choreographer döngüsü, ekran yöneticisi, geçişler, bildirimler, servisler
  core/                    ── Android'den bağımsız, birim testli oyun mantığı ──
    GameWorld.java         Sabit adımlı (1/120 sn) simülasyon: oyuncu, gölgeler, engeller, elmaslar, çarpışma
    MotionRecorder.java    Zaman damgalı hareket geçmişi (halka tampon + ikili arama + enterpolasyon)
    Shadow.java            Gecikmeli tekrar varlığı
    Pool.java              Nesne havuzu (engeller, elmaslar, gölgeler)
    DifficultyProfile.java Zorluk verisi  (ScriptableObject karşılığı)
    MissionDef/Missions    Görev seviyeleri verisi (ScriptableObject karşılığı)
    SkinDef/Skins          Karakter verisi (ScriptableObject karşılığı)
    DailyMissions, Achievements, Progress (kayıt modeli), KeyValueStore
    Synth.java             Ses efekti sentezi + WAV yazımı
    MusicEngine.java       Haritaya ve gölge sayısına göre uyarlanan müzik
  platform/                PrefsStore (SharedPreferences), SoundSystem (SoundPool + MediaPlayer), Haptics
  ui/                      Theme, Ui (çizim yardımcıları), Icons (vektör ikonlar), Button, Screen, WorldRenderer, Particles
  screens/                 10 ekran
```

**Performans:** oyun döngüsünde bellek tahsisi yok (havuzlar, önceden oluşturulan Paint/Path, önbelleğe alınmış
HUD metinleri, dokuya önceden işlenmiş ışıma), donanım hızlandırmalı Canvas, ekran yenilemesine senkron güncelleme
(60 Hz hedef; 90/120 Hz ekranlarda da sabit adımlı simülasyon aynı davranır). Farklı ekranlar için arayüz
1080×1920 tasarım birimine göre ölçeklenir; sistem çubukları ve kamera çentiği (safe area) hesaba katılır.

## Testler
- `app/src/test/...` — 79 JUnit testi (oyun döngüsünde bellek tahsisi olmadığını ölçen test dahil): gölge gecikme doğruluğu, duraklatmada zamanın donması, hareketsiz kalınca yakalanma,
  determinizm, çarpışmalar, elmas toplama, gölge sınırı, adil engel üretimi (botla 20 tohum), görev kazanma/kaybetme,
  kayıt sistemi gidiş-dönüş, satın alma, günlük görevler, ses sentezi ve WAV başlığı, 500 bölümün yapı/erişilebilirlik
  kuralları, can ve günlük ödül saat hilesi senaryoları, reklam sıklık kuralları.
- **Oynanabilirlik denetimi:** 500 bölümün her biri iki farklı bot (güçlü planlayıcı ve insan benzeri, kısa ufuklu) ile
  3'er tohumla oynatıldı: ikisi de **1500/1500** kazandı; karanlık bölümler ayrıca "yalnızca görüneni bilen" botla
  oynatıldı (450/450). Ayrıntı: test raporu.
- `tools/smoke_test.sh` — emülatörde uçtan uca test (CI): kurulum, öğretici, tüm menü butonları ve ekran geçişleri,
  oynanış, duraklatma, gölge yakalaması, satın alma, ayarların kaydı, uygulama yeniden açıldığında kalıcılık, çökme/ANR kontrolü
  ve ekran görüntüleri. Debug derlemede ekranlar dokunma hedeflerini `GolgenUI` etiketiyle loglar.

Sonuçlar: [`docs/TEST_RAPORU.md`](docs/TEST_RAPORU.md) · Derleme: [`docs/BUILD_RAPORU.md`](docs/BUILD_RAPORU.md)

> Oyunun adı veya logosu değişirse vitrin klipleri de yeniden çekilmelidir (commit mesajında `[vitrin]`): günlük ödül penceresinin arkasında menü logosu görünür.
