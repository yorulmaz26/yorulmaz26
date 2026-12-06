# Veri kaynakları ve erişilebilirlik

Bu belge, sistemin hangi değişkeni hangi gerçek kaynaktan aldığını, hangilerinin
şu an **alınamadığını** ve kullanım koşullarını kayıt altına alır. Kaynağı olmayan
hiçbir değişken uydurulmaz: modelde "yok" olarak işaretlenir ve arayüzde
"Veri yok" diye gösterilir.

Son erişim denetimi: 2026-12-06 (geliştirme ortamı).

## 1. Etkin kaynak: football-data.co.uk

| Ne | Ayrıntı |
|---|---|
| Adres | `https://www.football-data.co.uk/mmz4281/{SSYY}/{LIG}.csv` (ana ligler), `/new/{ULKE}.csv` (ek ligler), `/fixtures.csv`, `/new_league_fixtures.csv` (gelecek maçlar) |
| Kapsam | 22 ana lig (İngiltere 5, İskoçya 4, Almanya 2, İtalya 2, İspanya 2, Fransa 2, Hollanda, Belçika, Portekiz, **Türkiye Süper Lig**, Yunanistan); 16 ek lig (ARG, AUT, BRA, CHN, DNK, FIN, IRL, JPN, MEX, NOR, POL, ROU, RUS, SWE, SWZ, USA) |
| Sonuç | Tarih, saat (İngiltere saati), takımlar, ilk yarı ve maç sonu skoru, hakem (bazı liglerde) |
| Maç istatistikleri | Şut, isabetli şut, faul, korner, sarı/kırmızı kart (ana liglerde) |
| **Gerçek xG** | `HxG`, `AxG` — yalnızca **2026/27** sezonu dosyalarında ve **EC, SC1, SC2, SC3 hariç** ana liglerde var (bu dört ligin 2026/27 dosyalarında şut istatistiği var, xG sütunu yok). Önceki sezonlarda ve ek liglerde yok. |
| 1X2 oranları | Çok sayıda şirket (Bet365, Pinnacle, Bwin, William Hill, Interwetten, BetVictor, Betfair Exchange …) + piyasa ortalaması/maksimumu |
| Alt/Üst | Yalnızca **2.5 gol** çizgisi (Bet365, Pinnacle, piyasa ort./maks., Betfair Exchange) |
| Asya handikapı | Piyasa çizgisi ve fiyatları |
| Oran zamanı | **Erken (kapanış öncesi) oran**: hafta sonu maçları için Cuma öğleden sonra, hafta içi maçları için Salı öğleden sonra toplanır. **Kapanış oranı** (`…C…` sütunları): ana liglerde **2012/13–2018/19 yalnızca Pinnacle** kapanışı (`PSCH/PSCD/PSCA`), **2019/20'den beri çok şirketli** kapanış (+ piyasa ortalaması/maksimumu; 2026/27 dosyalarında Pinnacle kapanışı yok); ek liglerde yalnızca kapanış (piyasa ortalaması/maksimumu). |
| Lisans / koşul | Site verileri ücretsiz yayınlar; doğruluk garantisi vermez ve bahis tavsiyesi olmadığını belirtir (disclaimer.php). Ham dosyalar bu depoya **konmaz**; çalışma anında indirilir ve `data/raw/` altında yerel önbellekte tutulur. Kaynak, arayüzde ve API yanıtlarında atıfla gösterilir. İstekler arasında bekleme uygulanır, yalnızca değişen dosyalar yeniden indirilir. |

### Bu kaynağın sınırları (dürüst not)

* **Gerçek açılış oranı yoktur.** "Erken oran" piyasanın ilk açıldığı an değildir; maçtan
  1–4 gün önce toplanmış bir anlık görüntüdür. Sistem bunu her yerde "erken oran" diye adlandırır.
* Tarihsel **oran zaman serisi yoktur**: geçmiş maçlar için yalnızca iki nokta (erken, kapanış) vardır.
  Gelecek maçlar için sistemin zamanlanmış toplayıcısı (`collect-odds`, `refresh` içinde de çalışır) her
  çalıştığında oranları zaman damgasıyla kaydeder; böylece ileriye dönük gerçek bir zaman serisi birikir.
  Başlama saatinden sonra alınan anlık görüntüler yazılmaz (fikstür dosyası maç başladıktan sonra bayattır).
* **Asya handikapı** oranları toplanır ama şu an hiçbir analizde ya da Model B girdisinde kullanılmaz.
* **Karşılıklı gol (KG) piyasası oranı yoktur.** KG olasılığı yalnızca skor modelinden ve
  tarihsel benzer maçların gerçek KG sıklığından hesaplanır; KG için "piyasa" kaynağı boş kalır.
* Kupa ve Avrupa maçları yoktur; dinlenme süresi ve fikstür yoğunluğu **yalnızca lig maçlarından**
  hesaplanır (arayüzde belirtilir).

## 2. Hazır ama şu an çalışmayan kaynaklar

| Değişken | Kaynak (bağlayıcı yazıldı) | Durum (2026-12-06) |
|---|---|---|
| Sakatlık ve cezalı oyuncular | API-Football v3 `/injuries` | Veritabanında `unknown` (bu kurulumda toplayıcı çalıştırılmadı, `FA_API_FOOTBALL_KEY` tanımlı değil). Geliştirme sırasındaki elle denemede API `"Your account is suspended"` döndürdü; bu sonuç `data_sources` tablosuna yazılmadığı için arayüz durumu "Denetlenmedi" olarak gösterir. |
| İlk 11, diziliş, oyuncu puanları | API-Football v3 `/fixtures/lineups`, `/fixtures/players` | Aynı durum |
| Oran zaman serisi, KG oranları | API-Football v3 `/odds` (zaman damgalı) | Aynı durum |
| Hava durumu | Open-Meteo arşiv/tahmin API'si (`open-meteo.com`, CC BY 4.0) | Veritabanında `unknown` (toplayıcı çalıştırılmadı). Geliştirme ortamının ağ politikası bu adresi engelledi; ayrıca stadyum koordinatları dosyası (`data/venues.csv`) gerekir |
| Gerçek xG (geçmiş sezonlar) | Kullanıcının sağladığı CSV (`import-xg` komutu) | Veritabanında `unknown`; dosya verilmedi |

Arayüzdeki ve API'deki "kullanılamayan değişken" gerekçeleri sabit metin değildir: `data_sources` tablosundaki
kayıtlı duruma göre üretilir (`features/availability.py` `source_reason`). Bir erişim sorunu (askıya alınma,
engelleme) ancak bir toplayıcı onu `set_source_status()` ile kaydederse gösterilir.

Bu kaynaklar etkinleştiğinde ilgili özellikler otomatik olarak "mevcut" olur. Kaynak
olmadıkça model bu değişkenleri **kullanmaz** ve tahmin ekranında "Veri yok" görünür.

## 3. Türetilmiş (kaynaktan hesaplanan) değişkenler

Aşağıdakiler gerçek verilerden **hesaplanır**; dış kaynak gerektirmez:

* **Elo derecelendirmesi** — tüm lig maçları üzerinde sıralı hesap (ev avantajı ve gol farkı çarpanı ile).
* **Dixon-Coles / Poisson hücum-savunma güçleri** — zaman ağırlıklı en çok olabilirlik.
* **Form pencereleri** — son 5/10/20 maç; iç saha / deplasman ayrımı; puan, atılan/yenilen gol, şut.
* **Şut tabanlı gol beklentisi (sxG)** — xG olmayan maçlar için, *yalnızca geçmiş maçlarla* öğrenilen
  `gol ~ şut + isabetli şut` regresyonu. **Gerçek xG değildir**; arayüzde "şut tabanlı" diye etiketlenir.
  2026/27 maçlarında gerçek xG varsa o kullanılır.
* **Dinlenme süresi, fikstür yoğunluğu** — lig maçları arası gün sayısı, son 14/30 gündeki maç sayısı.
* **Taktiksel/stil eşleşmesi (yaklaşık)** — gerçek taktik veri yok; şut hacmi, isabet oranı, korner ve
  faul profillerinden hesaplanan "oyun profili" eşleşmesi. Arayüzde "istatistiksel stil" diye adlandırılır.
* **Marjdan arındırılmış piyasa olasılıkları** — çeşitli yöntemlerle (bkz. MIMARI.md).

## 4. Erişim denetimi yapılan diğer adresler

Geliştirme ortamında ağ politikası şu adresleri engelledi (bağlayıcı yazılmadı ya da
yalnızca isteğe bağlı bırakıldı): understat.com, fbref.com, clubelo.com, eloratings.net,
open-meteo.com, meteostat, sofascore, fotmob, transfermarkt, football-data.org API,
thesportsdb, openligadb. Kendi sunucunuzda bu adreslere erişim ve lisans izni varsa
`futbol_analiz/ingest/` altına yeni bir bağlayıcı eklemek yeterlidir (bkz. MIMARI.md §7).
