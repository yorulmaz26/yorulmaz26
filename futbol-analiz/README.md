# Çift Modelli Futbol Olasılık ve Örüntü Analiz Sistemi

Aynı karşılaşmayı iki bağımsız yöntemle değerlendiren, gerçek verilerle çalışan ve geriye dönük
testlerle ölçülen bir futbol olasılık sistemi.

| | MODEL A — İstatistiksel Analiz | MODEL B — İstatistik + Oran Örüntüsü |
|---|---|---|
| Girdi | Yalnızca futbol verisi (sonuç, şut, xG/sxG, Elo, form, dinlenme, H2H …). **Oran görmez.** | Model A + Tarihsel Bahis Oranları Araştırma Motoru (marjsız piyasa olasılıkları, benzer tarihsel maçlar, yalnızca bağımsız holdout'ta çoklu test düzeltmesiyle doğrulanan oran örüntüleri — gerçek veride şu an 0) |
| Yöntem | Poisson, Dixon-Coles, LightGBM → öğrenilen stacking → kalibrasyon → IPF uyumlu skor matrisi | Kaynakların öğrenilen logaritmik havuzlaması (ağırlıklar geçmiş örneklem dışı tahminlerden) |
| Çıktı | 1/X/2, en olası skorlar, Alt/Üst 1.5–3.5, KG; belirsizlik düzeyi ve %90 aralık (yalnızca Dixon-Coles parametre belirsizliği; toplam belirsizlik daha geniştir) | 1/X/2, Üst 2.5 ve KG öğrenilmiş birleştirmeden; skor matrisi ve Alt/Üst 1.5/3.5 Model A'nın skor matrisinin bu olasılıklara uyarlanmasıdır (IPF). Ayrı belirsizlik aralığı hesaplanmaz. Ek olarak benzer maçlar, oran değişim grafiği, örüntüler ve istatistiksel testleri, bu lig/mod için geriye dönük doğrulama bağlamı |

> **Uyarı:** Sistem olasılık tahmini üretir; kesin sonuç iddia etmez ve bahis tavsiyesi değildir.
> Oran örüntüleri geçmişte gözlenen istatistiksel ilişkilerdir, gelecekte tekrar etmeyebilir.

## Belgeler

* [docs/MIMARI.md](docs/MIMARI.md) — iki modelin mimarisi, zaman içinde nokta kuralları
* [docs/VERI_KAYNAKLARI.md](docs/VERI_KAYNAKLARI.md) — hangi değişken hangi kaynaktan, hangileri **yok**, lisans notları
* [docs/VERITABANI.md](docs/VERITABANI.md) — PostgreSQL şeması
* [docs/DOGRULAMA.md](docs/DOGRULAMA.md) — geriye dönük test protokolü, metrikler, çoklu test kontrolü
* [docs/API.md](docs/API.md) — FastAPI sözleşmesi, statik anlık görüntü ve günlük veri paketi biçimi
* [docs/GUNCELLEME.md](docs/GUNCELLEME.md) — günlük otomatik veri güncellemesi (GitHub Actions → uygulama)
* [mobile/README.md](mobile/README.md) — Android APK

## Dizinler

```
backend/   Python 3.11+ · FastAPI · PostgreSQL · NumPy/SciPy/pandas · scikit-learn · LightGBM
  futbol_analiz/
    ingest/      football-data.co.uk (etkin), API-Football, Open-Meteo, xG CSV (bağlayıcılar)
    db/          şema ve upsert yardımcıları
    data/        veritabanı → pandas yükleyici (ortak sözleşme)
    features/    zaman içinde nokta özellikler (Elo, form, sxG/xG, dinlenme, H2H, stil)
    model_a/     Poisson, Dixon-Coles, LightGBM, stacking, kalibrasyon, skor matrisi
    odds/        Tarihsel Oran Araştırma Motoru (Model B'nin alt bileşeni)
    model_b/     öğrenilen birleştirici
    backtest/    walk-forward test, A / B / piyasa karşılaştırması
    evaluation/  Brier, Log Loss, RPS, ECE, kalibrasyon, bootstrap
    service/     analiz yükü ve anlık görüntü dışa aktarımı
    api/         FastAPI
frontend/  Next.js + Tailwind (koyu tema, Türkçe, statik dışa aktarım)
mobile/    Capacitor Android (APK)
```

## Hızlı başlangıç (yerel)

```bash
# 1) PostgreSQL 16 (ör. docker compose up -d db) ve Python bağımlılıkları
cd backend && pip install -r requirements.txt
export FA_DATABASE_URL=postgresql+psycopg://postgres@localhost:5432/futbol

# 2) Tüm hat: veri indir → özellikler → Model A OOS → oran araştırması → oran OOS → Model B testi → canlı modeller
python -m futbol_analiz run-all            # 4 çekirdekte yaklaşık 1–1,5 saat (Model A OOS ~25 dk, oran motoru ~20 dk)

# 3) API (ya da: python -m futbol_analiz serve)
uvicorn futbol_analiz.api.app:app --host 0.0.0.0 --port 8000

# 4) Arayüz
cd ../frontend && npm ci && NEXT_PUBLIC_API_BASE=http://localhost:8000 npm run dev
```

Docker ile: `docker compose up -d` ve ardından `docker compose run --rm api python -m futbol_analiz run-all`.

### Komutlar (`python -m futbol_analiz <komut>`)

| Komut | Ne yapar |
|---|---|
| `init-db` | Tabloları oluşturur |
| `ingest` | football-data.co.uk geçmiş sezonlar + güncel sezon + fikstür dosyalarını indirir ve yükler |
| `collect-odds` | Yalnızca güncel sezon ve fikstür oranlarını toplar (zaman damgalı `collected` anlık kayıtları) |
| `refresh` | Hızlı yenileme: `collect-odds` → özellikler → canlı oran profilleri (gelecek maçlar için; cron ile 3 saatte bir) |
| `features` | Zaman içinde nokta özellik tablosu (Elo ayarı yalnızca 2008 öncesi veriyle) |
| `model-a-oos` | Model A walk-forward örneklem dışı tahminleri (`--time-budget` ile parça parça) |
| `odds-research` | Tarihsel Oran Araştırma Motoru: B1–B9, marj yöntemleri, örüntü keşfi + BH-FDR + holdout doğrulaması |
| `odds-oos` | Piyasa / benzer maç / örüntü kaynaklarının walk-forward örneklem dışı çıktıları |
| `model-b-backtest` | Model A, Model B ve piyasa referansının karşılaştırmalı geriye dönük testi (`backtest.json`) |
| `train-live` | Güncel verilerle canlı Model A, oran motoru ve Model B birleştiricisi |
| `analyze <maç_id> [--mode early\|closing]` | Tek maç analizi (API yanıtının aynısı) |
| `export-snapshot --out <dizin>` | APK / sunucusuz mod için statik anlık görüntü |
| `pack-bundle --snapshot <dizin> --out <yayın dizini>` | Anlık görüntüyü uygulamanın indirdiği pakete çevirir (`manifest.json` + `bundles/`) |
| `daily-update --snapshot-out <dizin> --publish-dir <dizin> [--full]` | Günlük hat (CI): veri toplama → özellikler → [tam hat] → canlı modeller → anlık görüntü → paket |
| `collect-api-football`, `collect-weather`, `import-xg`, `import-venues` | Ek kaynak bağlayıcıları (bkz. docs/VERI_KAYNAKLARI.md) |
| `serve` | FastAPI sunucusu |

Önerilen işletim: `refresh` 3 saatte bir, `train-live` haftada bir, `run-all --skip-ingest` ayda bir.
`refresh` yalnızca gelecek maçları günceller: `refresh` ile sonucu yüklenen yeni oynanmış maçların örneklem dışı
tahmini bir sonraki `model-a-oos`/`odds-oos` (ya da `run-all`) çalıştırmasına kadar yoktur; bu sürede API o maç
için 503 ve "son model-a-oos çalıştırmasından sonra oynandı" gerekçesi döner, maç listesinde `has_analysis: false`
görünür. Geriye dönük test de yalnızca tam yeniden çalıştırmada güncellenir. `run-all --leagues` yalnızca veri
toplama ve anlık görüntüyü daraltır; modeller ve geriye dönük test veritabanındaki tüm liglerle çalışır.
Çalışan API sunucusu model dosyaları değiştiğinde onları kendiliğinden yeniden yükler (dosyalar atomik yazılır;
yeniden yükleme başarısız olursa önceki modellerle hizmet sürer).

## Günlük otomatik güncelleme

Uygulamanın verisi sunucu gerekmeden her gün güncellenir: GitHub Actions iş akışı
(`.github/workflows/futbol-analiz-veri.yml`) her sabah football-data.co.uk'tan yeni sonuç ve oranları toplar,
canlı modelleri yeniden eğitir (Pazartesi günleri örneklem dışı tahminleri ve geriye dönük testi de yeniden üretir),
anlık görüntüyü paketler ve herkese açık `futbol-analiz-veri` dalında yayımlar. Uygulama paketi kendiliğinden
indirir, SHA-256 ile doğrular ve kullanır; **Ayarlar › Güncellemeler**'den elle de güncellenebilir. Yayın anahtarı
tanımlıysa yeni APK sürümleri GitHub sürümü olarak yayımlanır ve uygulamada bildirilir. Etkinleştirme, elle
tetikleme, gizlilik ve sorun giderme: [docs/GUNCELLEME.md](docs/GUNCELLEME.md).

## Gerçek veriyle ilk sonuçlar (6 Aralık 2026 itibarıyla)

Veri: football-data.co.uk — 38 lig, 229.389 maç, 3,6 milyon oran satırı. Tüm değerler örneklem dışıdır
(her tahmin yalnızca o maçın katmanından önceki veriyle eğitilmiş modellerden gelir). A / B / piyasa
karşılaştırması ve örüntüler arayüzdeki **Doğrulama** ve **Örüntüler** sayfalarında; protokol `docs/DOGRULAMA.md`.

**Model A (oransız), 2009/10–2026/27, 196.202 maç, 1X2** (kaynak: `backend/data/artifacts/model_a_report.json`
`evaluation.overall`; bu bileşen tablosu arayüzde gösterilmez, Doğrulama sayfası yalnızca A/B/piyasa ortak kümesini verir):

| | Log Loss | Brier | RPS | ECE |
|---|---|---|---|---|
| Lig taban oranları | 1,0713 | 0,6478 | 0,2271 | 0,0041 |
| Poisson | 1,0223 | 0,6129 | 0,2102 | 0,0115 |
| Dixon-Coles | 1,0219 | 0,6128 | 0,2102 | 0,0069 |
| LightGBM | 1,0170 | 0,6095 | 0,2087 | 0,0048 |
| **Model A (stacking)** | **1,0166** | **0,6092** | **0,2086** | **0,0022** |

**Model A / Model B / piyasa referansı, aynı maçlar, 1X2:**

| Mod | Dönem, n | Model A | Model B | Piyasa (marjsız) |
|---|---|---|---|---|
| Erken analiz | 2012/13–2026/27, 110.667 | 1,0124 | 1,0022 | 1,0023 |
| Kapanış analizi | 2016/17–2026/27, 126.105 | 1,0148 | 0,9986 | 0,9987 |

(Log Loss; Brier, RPS, isabet ve kalibrasyon eğrileri `backtest.json` / Doğrulama sayfasında.)

**Dürüst yorum:**
* Model B, Model A'dan belirgin ve anlamlı biçimde iyidir (log-loss −0,010 / −0,016), fakat bu kazancın
  neredeyse tamamı **marjsız piyasa olasılığından** gelir. Model B'nin piyasa referansına göre ek katkısı erken
  modda −0,000097 (istatistiksel olarak anlamlı ama pratikte ihmal edilebilir), kapanış modunda −0,000025 (anlamlı değil).
* Tarihsel benzer maçlar ve oran örüntüleri, piyasanın zaten fiyatladığının ötesinde pratikte anlamlı bir öngörü
  gücü göstermedi. Erken modda 10.536 aday örüntü testinden 178'i BH-FDR sonrası anlamlı çıktı (beklenen yanlış
  keşif ≈ 8,9). Bağımsız holdout döneminde (2024/25–2025/26) bunların yalnızca **10/178'i düzeltmesiz p < 0,05**
  verdi — hiçbir gerçek etki olmasaydı beklenen ≈ **8,9**; aynı yönde etki 82/178 (%46). Holdout'ta da BH
  düzeltmesi uygulandığından **doğrulanan örüntü sayısı 0**'dır (kapanış modunda 19.154 testte keşifte bile anlamlı
  aday yok). Katman bazında bakıldığında örüntüler 2014/15–2022/23 holdout dönemlerinde toplu olarak şanstan fazla
  tekrarlanmıştı (ör. 100 adaydan 38'i, beklenen 5) fakat hiçbiri tek başına düzeltmeyi geçecek kadar güçlü değildi
  ve son üç katmanda tekrar şans düzeyine indi; bu eski zayıf örüntüleri kullanmanın bile Model B'ye katkısı
  6·10⁻⁷ log-loss idi (ayrıntı: docs/DOGRULAMA.md §4). Sıfır denetimleri: kesin sıfırda (sonuçlar marjsız
  olasılıklardan yeniden örneklenir) keşifte 0 anlamlı; olasılığa bağlı kalibrasyonu koruyan karıştırma
  denetiminde 71 anlamlı, 0 doğrulanan.
* Üst/Alt 2.5'te Model B piyasanın çok az gerisinde (erken: +0,00015), KG'de erken modda Model A'dan çok az kötü
  (+0,00017; Holm p 0,028), kapanış modunda fark Holm düzeltmesi sonrası anlamlı değil (+0,000088); hepsi pratikte
  ihmal edilebilir büyüklüktedir ve raporlarda gizlenmez. Model B'nin Model A'dan her piyasada iyi olduğu varsayılmaz.
* Alt/Üst 1.5–3.5 ve kesin skor olasılıkları (IPF'li Dixon-Coles matrisinden) da sınandı: Model B her üçünde
  Model A'dan, Model A ham Dixon-Coles'tan ve lig taban frekansından anlamlı biçimde iyidir (ör. kesin skor log-loss,
  erken: B 2,871, A 2,882, ham DC 2,893, lig tabanı 2,971). **En olası skor maçların yalnızca ≈ %13'ünde tutar**
  (ilk üç skor ≈ %34) — tek skor tahmini doğası gereği çoğunlukla tutmaz. Model A'nın en olası skora verdiği
  olasılık tutma oranıyla uyumlu; Model B kapanış modunda hafif aşırı güvenli (+0,28 puan, GA +0,09 … +0,47).
  Tekil skorlarda küçük sistematik sapmalar var (0-0 ≈ 0,5 puan fazla; 1-0, 2-1, 2-2 0,2–0,5 puan az tahmin).
  Piyasa referansı yoktur (kaynakta bu pazarların oranı yok). Ayrıntı: docs/DOGRULAMA.md §3.
* Oran kullanmayan Model A, piyasanın 0,010–0,016 log-loss gerisindedir; sakatlık, kadro ve gerçek xG verisi
  olmadan bu beklenen bir sonuçtur (bkz. docs/VERI_KAYNAKLARI.md).

## Bilinen sınırlamalar

* Sakatlık / ceza / ilk 11, hava durumu ve geçmiş sezonlar için gerçek xG kaynakları bu kurulumda yapılandırılmadı
  (veritabanında durum "denetlenmedi"); modeller bu değişkenleri **içermez** ve her analizde "Kullanılamayan
  değişkenler" olarak listelenir. Gerçek xG'nin hangi lig/sezonlarda olduğu veriden okunur; bugünkü veride yalnızca 2026/27 ana lig dosyalarında var
  (EC, SC1–SC3 hariç).
* Hücum verimliliği yalnızca isabet oranıyla yaklaşık temsil edilir; Asya handikapı oranları toplanır ama
  kullanılmaz.
* football-data.co.uk gerçek açılış oranı ve oran zaman serisi yayınlamaz: "erken" oranlar maçtan 1–4 gün önce
  toplanan oranlardır; grafikte geçmiş maçlar için yalnızca erken ve kapanış noktaları vardır. Gelecek maçlar için
  sistemin kendi toplayıcısı (`collect-odds`/`refresh`) zaman damgalı noktalar ekler.
* KG (karşılıklı gol) için kaynakta bahis oranı yoktur.
* Kupa ve Avrupa maçları kaynakta olmadığından dinlenme/yoğunluk yalnızca lig maçlarından hesaplanır.
