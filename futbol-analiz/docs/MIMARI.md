# Mimari — Çift Modelli Futbol Olasılık ve Örüntü Analiz Sistemi

## 0. İlkeler

1. **Gerçek veri ya da hiç.** Kaynağı olmayan değişken uydurulmaz; eksikler açıkça işaretlenir.
2. **Zaman içinde nokta (point-in-time).** Bir maç için yapılan her hesap yalnızca o maçın
   *analiz anında* bilinen veriyi kullanır. Geçmiş testlerde bu kural kodla zorlanır ve testlerle denetlenir.
3. **Ağırlıklar öğrenilir, varsayılmaz.** Model bileşenlerinin ve Model B kaynaklarının katkısı
   geçmiş verideki örneklem dışı tahminlerden öğrenilir. Bir kaynağın katkısı sıfır çıkabilir.
4. **Örüntü ≠ kesinlik.** Oran örüntüleri çoklu test düzeltmesinden ve sonraki dönemde
   bağımsız doğrulamadan geçmedikçe "güvenilir" sayılmaz. Hiçbir çıktı kesin sonuç iddia etmez.
5. **İki model bağımsız test edilir.** Model A oranları hiçbir aşamada görmez (kodla yalıtılmıştır).

## 1. Bileşenler

```
            ┌───────────────────── Veri toplama (ingest/) ─────────────────────┐
            │ football-data.co.uk  │ API-Football* │ Open-Meteo* │ xG CSV*      │
            └──────────┬───────────────────────────────────────────────────────┘
                       ▼
                PostgreSQL (db/)  — maçlar, istatistikler, oranlar (şirket/piyasa/zaman), çalıştırma kayıtları
                       │
          ┌────────────┴──────────────┐
          ▼                           ▼
  features/ (zaman içinde nokta)   odds/ (Tarihsel Oran Araştırma Motoru — Model B'nin alt bileşeni)
  Elo, form 5/10/20, iç/dış,        marj arındırma, oran profili, B1–B9 analizleri,
  sxG/xG, dinlenme, yoğunluk, H2H   örüntü keşfi + FDR + bağımsız doğrulama, kNN benzerlik, kümeleme
          │                           │
          ▼                           │
  MODEL A (model_a/)                  │
  Poisson, Dixon-Coles, LightGBM →    │
  öğrenilen stacking → kalibrasyon →  │
  1X2 / skor matrisi / AÜ / KG        │
          │                           │
          └────────────┬──────────────┘
                       ▼
               MODEL B (model_b/)
   girdiler: Model A olasılıkları, piyasa (marjsız), kNN dağılımı, doğrulanmış örüntüler
   öğrenilen çok sınıflı lojistik birleştirici (örneklem dışı tahminlerle eğitilir)
                       │
          ┌────────────┴─────────────┐
          ▼                          ▼
  backtest/ + evaluation/       service/ + api/ (FastAPI)  →  frontend (Next.js)  →  mobile (Capacitor APK)
  walk-forward, Brier, LogLoss,      maç analizi, karşılaştırma,      koyu tema, Türkçe
  RPS, kalibrasyon, anlamlılık       snapshot dışa aktarma
```
`*` = bağlayıcı hazır, kaynak şu an erişilemiyor (bkz. VERI_KAYNAKLARI.md).

## 2. Analiz anı ve iki çalışma modu

Oranlar maç öncesi farklı anlarda bilinir. Model B ve piyasa referansı iki modda değerlendirilir:

| Mod | Analiz anı | Kullanılabilen oranlar | Tarihsel kapsam |
|---|---|---|---|
| `early` (Erken analiz) | Erken oranların toplandığı an (maçtan 1–4 gün önce) | yalnızca erken oranlar | 2005/06– (ana ligler) |
| `closing` (Kapanış analizi) | Başlama düdüğünden hemen önce | erken + kapanış oranları ve hareket | 2012/13– (ana liglerde 2012/13–2018/19 yalnızca Pinnacle kapanışı, 2019/20– çok şirketli kapanış); ek ligler 2012– |

Gelecek maçlar için football-data yalnızca erken oran yayınlar; bu yüzden canlı analiz
varsayılan olarak `early` modundadır. Sistem toplayıcısı zaman damgalı anlık görüntüleri
(`phase='collected'`) kaydeder ve bunlar oran grafiğinde gösterilir. Yalnızca başlama saatinden **önceki**
anlık görüntüler yazılır ve gösterilir (başlama sonrası fikstür verisi bayattır).

Model A her iki modda **aynıdır** (oran kullanmaz); yalnızca maç tarihinden önce oynanmış
maçların sonuçları/istatistikleriyle beslenir.

## 3. Zaman içinde nokta kuralları (sızıntı önleme)

* Bir maç `m` için takım özellikleri yalnızca `match_date < m.match_date` olan maçlardan hesaplanır
  (aynı gün oynanan diğer maçlar dahil edilmez).
* Elo, form, sxG regresyonu, lig ortalamaları: aynı kural.
* Dixon-Coles/Poisson parametreleri: tahmin edilen haftanın başlangıcından önceki maçlarla (haftalık yeniden uydurma).
* LightGBM, stacking, kalibratör, Model B birleştiricisi: test sezonundan **önceki** dönemin örneklem dışı tahminleriyle eğitilir.
* kNN indeksi: aylık kurulur; yalnızca ay başından önce oynanmış maçları içerir.
* Örüntü kaydı: keşif ve doğrulama penceresi test döneminden önce biter.
* `early` modunda hedef maçın kapanış oranı ve sonucu hiçbir hesapta kullanılmaz.
* Testler: gelecekteki satırlar bozulduğunda geçmiş özelliklerin değişmediği doğrulanır (`tests/features/test_features_leakage.py`).
* Elo parametreleri (k, ev avantajı, sezon gerilemesi, lig farkı) bir kez ve yalnızca 2008-07-01 öncesi maçlarla
  ayarlanır (ilk Model A değerlendirme katmanından önce); katman başına yeniden ayarlanmaz.

## 4. MODEL A — Futbol istatistik modeli

### 4.1 Özellikler (`features/`)
| Grup | Özellikler |
|---|---|
| Form | Son 5/10/20 maç: puan ort., atılan/yenilen gol ort., gol farkı, sxG/xG lehine-aleyhine, şut ve isabetli şut ort.; iç saha takımının yalnızca iç saha, deplasman takımının yalnızca deplasman maçlarındaki aynı ölçüler |
| Form değişimi | Son 5 ile son 20 arasındaki fark (trend) |
| Güç | Elo (maç öncesi), Elo farkı, lig içi Elo sırası; Dixon-Coles hücum/savunma (son uydurma) |
| Bağlam | Dinlenme günü (her iki takım), son 14 ve 30 gündeki maç sayısı, sezonun kaçıncı maçı, lig ev avantajı ve gol ortalaması (geçmiş) |
| Tarihsel | Son 6 kafa kafaya (H2H) sonuç dağılımı ve gol ortalaması |
| Stil eşleşmesi | Hücum şut hacmi × rakibin yediği şut hacmi, isabet oranı farkı, korner ve faul profilleri |
| Kullanılamayan | Sakatlık, ilk 11, oyuncu performansı, hava, saha durumu → kaynak gelirse `available=True` olur |
| Yaklaşık | **Hücum verimliliği** ayrı bir özellik değildir; yalnızca isabet oranı (isabetli şut / şut) ile yaklaşık temsil edilir (gol/şut ya da gol − xG gibi bir dönüşüm ölçüsü yok) |

### 4.2 Bileşenler (`model_a/`)
1. **Poisson (Maher)** — zaman ağırlıklı bağımsız Poisson; takım hücum/savunma + ev avantajı (lig bazında).
2. **Dixon-Coles** — aynı yapı + düşük skor düzeltmesi `ρ`; zaman azalması `ξ` geçmiş veride seçilir.
3. **LightGBM** — çok sınıflı (1X2) ve ikili (Üst 2.5, KG) sınıflandırıcılar; tüm ligler birlikte, lig özellikleriyle.
4. **Stacking + kalibrasyon** — bileşenlerin log-olasılıkları üzerinde düzenlileştirilmiş çok sınıflı lojistik
   regresyon (örneklem dışı tahminlerle). Ardından gerekirse sıcaklık ölçekleme. Kalibrasyon eğrileri ve ECE raporlanır.
5. **Skor matrisi** — Dixon-Coles skor matrisi, IPF (iteratif oransal uydurma) ile nihai 1X2, Üst 2.5 ve KG
   olasılıklarına uyumlu hale getirilir; en olası skorlar, AÜ 1.5/2.5/3.5 ve KG buradan okunur.
6. **Belirsizlik** — bileşenler arası yayılım, Dixon-Coles parametre belirsizliği (Laplace yaklaşımı ile
   örneklenen λ'lar), takımların geçmiş maç sayısı ve eksik değişkenler → "düşük/orta/yüksek" belirsizlik.

## 5. MODEL B — İstatistik + Tarihsel Oran Örüntüsü

### 5.1 Tarihsel Bahis Oranları Araştırma Motoru (`odds/`, Model B'nin alt bileşeni)

**Marj (overround) ve arındırma** (`odds/margin.py`): `overround = Σ 1/o_i − 1`. Yöntemler:
çarpımsal (basit normalleştirme), toplamsal, **Shin**, **güç (power)**, **odds-ratio**. Hangi yöntemin
kullanılacağı geçmiş veride log-loss ile seçilir ve raporlanır.

**Oran profili** (`odds/profiles.py`): marjsız olasılıklar; ev/deplasman oran oranı, beraberlik oranının
ev-deplasman yayılımına göre konumu; marj; şirketler arası yayılım (maks/ort, std); Pinnacle–Bet365 farkı;
Üst 2.5 marjsız olasılığı; (kapanış modunda) erken→kapanış hareketi, ani hareket bayrağı.
**Asya handikapı (AH)** oranları veritabanına toplanır (`odds_quotes`, market `AH`) ama şu an hiçbir oran profili,
örüntü, kNN özelliği ya da Model B girdisinde kullanılmaz.

**Araştırmalar B1–B9** (`odds/research.py`) — her biri tablo + istatistiksel test + Türkçe bulgu cümlesi üretir:

| Kod | Soru | Yöntem |
|---|---|---|
| B1 | Oran aralıklarına göre sonuç dağılımı | Marjsız olasılık kovaları, Wilson GA, gözlenen vs beklenen, Poisson-binom z testi |
| B2 | Aynı/yakın oran kombinasyonlarında sonuç tekrarı | Yuvarlanmış (H,D,A) üçlüleri; sık tekrarlananlarda gözlenen vs beklenen; FDR |
| B3 | 1-X-2 oranlarının birbirine oranları | H/A oranı ve beraberlik konumu kovaları; beraberlik sıklığı vs beklenen |
| B4 | Erken→kapanış değişimi | Hareket kovaları; sonuç sıklığı hem erken hem kapanış olasılığıyla karşılaştırılır |
| B5 | Ani düşüş/yükseliş | Hareket dağılımının uç %5'i; sonuçlar vs kapanış beklentisi |
| B6 | Şirketler arası farklar | Her şirketin marjsız olasılıklarının log-loss/Brier'i aynı maçlarda; yayılım kovaları |
| B7 | Lig bazında hareket–sonuç ilişkisi | Lig × hareket kovası; heterojenlik testi |
| B8 | Benzer profillerin sezonlar arası tutarlılığı | Profil kümelerinde sezon bazında sapma; Cochran Q / ki-kare heterojenlik |
| B9 | Piyasa olasılığı vs gerçek sıklık | Kalibrasyon eğrisi (favori–sürpriz yanlılığı), lig ve yöntem bazında |

**Örüntü keşfi ve doğrulama** (`odds/patterns.py`):
* Aday örüntü = profil boyutlarının (tekli ve ikili) bir hücresi × bir sonuç (1, X, 2, Üst 2.5).
* Test: hücredeki gözlenen sonuç sayısı vs maçların kendi marjsız olasılıklarının toplamı
  (Poisson-binom, normal yaklaşım; küçük beklenen değerlerde kesin simülasyon).
* En az örnek: n ≥ 150 maç (daha azı "yetersiz örnek" olarak işaretlenir, asla güçlü örüntü sayılmaz).
* Çoklu test: keşif penceresindeki **tüm** testlerde Benjamini–Hochberg FDR (q < 0,05); Bonferroni de raporlanır.
* Bağımsız doğrulama: keşiften **sonraki** sezon(lar)da aynı yönde etki, etki ≥ keşif etkisinin %50'si ve holdout'a
  taşınan adaylar arasında **BH düzeltmeli q < 0,05** (tek yönlü). Gerçek veride (6 Aralık 2026): erken modda
  holdout'a taşınan 178 adayın 10'u düzeltmesiz p < 0,05 verdi (şans beklentisi ≈ 8,9) ve BH ile hiçbiri geçmedi;
  kapanış modunda keşifte anlamlı aday yok → **doğrulanan örüntü sayısı 0** — ayrıntı DOGRULAMA.md §4.
* Durumlar: `dogrulandi`, `dogrulanamadi`, `yetersiz_ornek`, `anlamsiz`. Yalnızca `dogrulandi` örüntüler Model B'ye girer.

**Benzer maç arama motoru** (`odds/similarity.py`, `odds/clustering.py`):
* Özellik vektörü: marjsız 1X2 (ve kapanış modunda kapanış + hareket), marj, şirket yayılımı, Üst 2.5 olasılığı,
  Elo farkı, lig gol ortalaması ve ev avantajı, lig seviyesi.
* Mesafe adayları: standartlaştırılmış Öklid, Mahalanobis, Hellinger (olasılık simpleksi) + Öklid (diğerleri).
  `k` ve mesafe, geçmişte örneklem dışı log-loss ile seçilir.
* Komşu dağılımı: mesafe çekirdeğiyle ağırlıklı sonuç sayıları; Dirichlet önseli (merkez = hedef maçın piyasa
  olasılığı, güç `α` öğrenilir) ile düzgünleştirilir; etkin örnek sayısı ve güven aralığı verilir.
* Sapma testi: komşuların gerçek sonuçları, komşuların kendi oranlarının ima ettiği olasılıklarla karşılaştırılır.
* Kümeleme: KMeans/GMM ile oran profili kümeleri (açıklayıcı; küme başına sonuç sapması).

### 5.2 Birleştirme (`model_b/combiner.py`)
Öğrenilen **logaritmik havuzlama**: `log p_B,c ∝ b_c + w_A·log p_A,c + w_piyasa·log p_piyasa,c + w_kNN·log p_kNN,c + γ·pat_c`.
`pat_c`, maça uyan doğrulanmış örüntülerin beklenen sapmalarının **ortalamasıdır** (iç içe hücreler — ör. "Serie B"
ve "seviye 2 & Serie B" — aynı maçları kapsadığı için toplam yerine ortalama). Bu seçim erken moddaki 2010–2026
katmanlarının örneklem dışı sonuçlarına bakılarak yapıldı (toplam log-loss'u bozdu, ortalama bozmadı); bu aralık
Model B'nin değerlendirme katmanlarını kapsadığı için tasarım düzeyinde bir ileriye bakıştır, ancak ablasyonda
örüntü teriminin etkisi ihmal edilebilir çıktı (DOGRULAMA.md §4). Ağırlıklar (w ≥ 0), sınıf sabitleri `b` ve `γ`, **yalnızca test katmanından önceki
katmanların örneklem dışı tahminleriyle** log-loss + küçük L2 cezasıyla (λ = 10⁻³) en küçüklenerek öğrenilir;
hiçbir ağırlık elle verilmez. kNN olasılığı olmayan maçlar için kNN'siz alt model ayrıca öğrenilir.
Üst 2.5 için aynı yapı ikili (logit) havuzlamayla; KG için kaynakta oran olmadığından `p_A` + `p_kNN`.
Not: kNN olasılıkları piyasa olasılığı merkezli Dirichlet önseliyle düzgünleştirildiğinden piyasa ve kNN
ağırlıkları birlikte yorumlanmalıdır. Model B'nin Model A'dan iyi olduğu varsayılmaz: sonuç geriye dönük testte ölçülür.

## 6. Geriye dönük test (`backtest/`, `evaluation/`)

* **Walk-forward, sezon bazında**: her test sezonu `s` için tüm bileşenler `s` başlangıcından önceki verilerle eğitilir;
  Dixon-Coles haftalık, kNN aylık yenilenir. Stacking ve birleştirici `s−1, s−2, …` sezonlarının örneklem dışı
  tahminleriyle eğitilir.
* **Karşılaştırılan modeller**: Model A, Model B, Piyasa referansı (yalnızca marjsız oranlar) — aynı maçlarda.
* **Metrikler**: Brier (çok sınıflı), Log Loss, RPS (sıralı olasılık skoru), isabet, ECE; Üst 2.5 ve KG için Brier/Log Loss.
* **Kalibrasyon**: güvenilirlik eğrileri (kova başına tahmin ort., gözlenen sıklık, Wilson GA).
* **Anlamlılık**: model farkları için lig × hafta blok bootstrap %95 GA ve Diebold–Mariano tipi eşleşik test;
  log-loss karşılaştırmaları ve ablasyonlar ayrı aileler olarak Holm ile düzeltilir.
* **Ablasyon**: B − kNN, B − örüntüler, B − piyasa → oran analizinin katkısı sayısal olarak raporlanır.
* Sonuç cümlesi otomatik ve koşullu üretilir (iyileşme / kötüleşme / ayırt edilemiyor; Holm p ile):
  "Model B, Model A'ya göre log-loss'u X düşürdü (%95 GA …; Holm p …); piyasaya göre …".
* Üst/Alt 1.5–3.5 ve kesin skor olasılıkları (IPF'li Dixon-Coles matrisi) `backtest/goal_markets.py` ile Model A,
  Model B, ham Dixon-Coles ve lig taban frekansına karşı değerlendirilir (log-loss, Brier, kalibrasyon; skor için en
  olası skorun tutma oranı, aşırı güven ve tekil skor kalibrasyonu). Piyasa referansı yoktur; ayrı bir Holm
  ailesidir (DOGRULAMA.md §3). `goal-eval` komutu bunu birleştiriciyi yeniden eğitmeden yeniler.

## 7. Genişletilebilirlik

* **Yeni veri kaynağı**: `ingest/` altında bir modül — HTTP için `ingest/http.py` (`Http.fetch_cached`), yazmak için
  `db/engine.py` `upsert()`; kaynak `db/engine.py` `SOURCES` listesine (lisans/atıf notuyla) eklenir ve durumu
  `set_source_status()` ile `data_sources` tablosuna yazılır. Örnek: `ingest/api_football.py`, `ingest/xg_import.py`.
* **Yeni Model A bileşeni**: `model_a/pipeline.py` içinde bileşenin örneklem dışı olasılıkları `comp_<ad>_{H,D,A}`
  sütunu olarak üretilir ve `model_a/stacking.py` `MultiStacker` bileşen listesine eklenir; stacking ağırlığı
  otomatik öğrenilir. Bileşen yalnızca `features/` çıktısını okur (oran tablolarına erişimi testle engellenir).
* **Yeni oran özelliği**: `odds/profiles.py` `build_profiles` içine bir sütun + `FEATURE_LABELS` etiketi; örüntü
  taraması için `odds/patterns.py` boyut listesine, kNN için `odds/similarity.py` özellik alt kümelerine eklenir.
* **Yeni Model B kaynağı**: `odds_oos_{mode}.parquet` içinde `<önek>_{H,D,A}` sütunu + `model_b/combiner.py`
  kaynak listesi; ağırlığı walk-forward birleştiricide öğrenilir ve ablasyonu otomatik raporlanır.

## 8. Dağıtım

* `docker-compose.yml`: PostgreSQL + FastAPI + Next.js.
* Mobil: Next.js statik çıktısı Capacitor ile Android APK'ya paketlenir. Uygulama iki veri modunda çalışır:
  (1) **Canlı** — kullanıcının girdiği sunucu adresindeki API; (2) **Anlık görüntü** — derleme anında gerçek veriyle
  üretilmiş, tarihi açıkça gösterilen JSON paketi (sunucu olmadan inceleme için).
