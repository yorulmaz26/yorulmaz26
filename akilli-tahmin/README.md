# Akıllı Tahmin v6.3

Futbol maçları için olasılık tahmini ve seçim sistemi. **İki ana tahmin modeli** (MODEL A, MODEL B),
**üç seçim modu** (En Güvenilir, En Avantajlı, **Dengeli** — varsayılan), Tahmin Kalite Kapısı, bağımsız
denetim, Tahmin Başarı Merkezi ve Canlı Gol Radar (MODEL A ve MODEL B > **%90**).

> Tahminler olasılık tahminidir. Yüksek isabet oranı veya pozitif beklenen değer **kazanç garantisi
> değildir.** Güvenilir seçim bulunmayan maçlarda sistem zorla tahmin üretmez. 18 yaş altı kullanamaz.

Belgeler: [`docs/MASTER_PROMPT_v6.3.md`](docs/MASTER_PROMPT_v6.3.md) (talimat) ·
[`docs/MIMARI.md`](docs/MIMARI.md) · [`docs/API.md`](docs/API.md) ·
[`docs/GELISTIRME_PLANI.md`](docs/GELISTIRME_PLANI.md) (66 aşama) ·
[`docs/VARSAYIMLAR.md`](docs/VARSAYIMLAR.md) (v6.2 bulunamadı, radar %90, sentetik veri).

## Hızlı başlangıç

```bash
cd akilli-tahmin
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python -m akilli_tahmin demo --db demo.sqlite3     # ~3-4 dk, ~300 MB: 4 sentetik lig + kronolojik geriye dönük test
.venv/bin/python -m akilli_tahmin serve --db demo.sqlite3    # http://127.0.0.1:8000
.venv/bin/python -m pytest -q                                # testler
```

### Windows (komut yazmadan)

1. python.org/downloads/windows adresinden **Python 3.13** kurun (en yeni sürüm 3.14 veya üstüyse listeden
   3.13'ü seçin; paketler 3.10–3.13 ile uyumludur). Kurulumun ilk ekranında "Add python.exe to PATH" işaretlenir.
2. Projeyi GitHub'dan ZIP olarak indirip "Tümünü ayıkla" ile açın.
3. `akilli-tahmin` klasöründeki **`kur.bat`** dosyasına çift tıklayın (ilk kurulum 10–20 dakika sürebilir;
   sonraki çalıştırmalar yalnızca günceller). Windows "bilgisayarınızı korudu" uyarısı verirse "Ek bilgi" →
   "Yine de çalıştır".
4. **`baslat.bat`** dosyasına çift tıklayın. İlk seferde API-Football anahtarı sorulur (Windows kullanıcı
   ayarlarına kaydedilir; boş bırakılırsa canlı radar kapalı çalışır). Tarayıcı `http://127.0.0.1:8000`
   adresini açar; pencere açık kaldığı sürece program çalışır.

Elle (cmd'de): `python -m venv .venv`, `.venv\Scripts\pip install -r requirements.txt`,
`.venv\Scripts\python -m akilli_tahmin kurulum --db gercek.sqlite3`,
`.venv\Scripts\python -m akilli_tahmin serve --db gercek.sqlite3`. Komutlar `>>>` ile başlayan Python
penceresine değil, cmd penceresine yazılır.

### Ücretsiz gerçek veri

```bash
.venv/bin/python -m akilli_tahmin real-data --db gercek.sqlite3      # varsayılan: T1,E0,SP1,I1,D1,F1; 3 sezon
.venv/bin/python -m akilli_tahmin real-data --db tr.sqlite3 --leagues T1   # yalnızca Süper Lig (~2 dk)
.venv/bin/python -m akilli_tahmin update-data --db gercek.sqlite3    # yeni sonuçlar ve yaklaşan maçlar (kurulumdaki ligler)
.venv/bin/python -m akilli_tahmin serve --db gercek.sqlite3          # veri 6 saatten eskiyse arka planda günceller
```

Kaynak: [football-data.co.uk](https://www.football-data.co.uk) ücretsiz dosyaları (21 organizasyonun 16'sı).
Site açılmazsa (ör. Türkiye'deki bazı bağlantılarda) aynı dosyalar `veri/football-data/` klasörünün GitHub
yansısından, o da olmazsa projedeki yerel kopyadan alınır; yansı her gün güncellenir.
İddaa oranı ve canlı maç verisi içermez (canlı veri: API-Football, aşağıda); oranların zamanı yaklaşık olduğu için güncel öneride yalnızca En
Güvenilir modu seçim yapabilir. Ayrıntılar ve Nesine/Maçkolik'in neden kullanılmadığı: `docs/VARSAYIMLAR.md` §7.

Demo **kurgusal takımlar ve sentetik oranlar** kullanır (`--market biased` varsayılan: favori–sürpriz
eğilimli piyasa; `--market efficient`: verimli piyasa, oranlı modlar seçim üretmez). Gerçek veri için:
`import-csv` (football-data.co.uk biçimi, yalnızca geçmiş test) ve bir veri sağlayıcı bağlantısı gerekir.

## Ne nerede

| Katman | Dosya |
|---|---|
| 21 organizasyon | `akilli_tahmin/leagues.py` |
| Marketler ve sonuçlandırma kuralları | `akilli_tahmin/domain/markets.py` |
| Veritabanı (selection_mode_* tabloları, değişmezlik tetikleyicileri) | `akilli_tahmin/db/schema.sql` |
| Geçmiş zaman veri erişimi | `akilli_tahmin/data/point_in_time.py` |
| MODEL A (yalnızca futbol verisi) | `akilli_tahmin/models/model_a.py`, `models/isolation.py` |
| MODEL B (OOF MODEL A + oran) | `akilli_tahmin/models/model_b.py` |
| Birleştirici (ortalama yok) | `akilli_tahmin/models/combiner.py` |
| Kalibrasyon, metrikler | `akilli_tahmin/calibration/` |
| Oran doğrulama, marj, EV | `akilli_tahmin/odds/odds.py` |
| 15 adımlı motor, Kalite Kapısı | `akilli_tahmin/selection/engine.py`, `selection/checks.py` |
| Üç seçim modu, kronolojik eşikler | `akilli_tahmin/selection/modes.py`, `selection/thresholds.py` |
| Bağımsız denetim | `akilli_tahmin/selection/audit.py` |
| Başarı Merkezi | `akilli_tahmin/performance/tracker.py` |
| Canlı Gol Radar | `akilli_tahmin/radar/live_goal_radar.py` |
| Son 15 Dakika Radarı, API-Football | `akilli_tahmin/radar/window_radar.py`, `data/api_football.py` |
| API ve arayüz | `akilli_tahmin/api/`, `akilli_tahmin/web/static/` |
| Geriye dönük test | `akilli_tahmin/backtest/walk_forward.py` |

## Seçim modları

| | En Güvenilir | En Avantajlı | Dengeli (varsayılan) |
|---|---|---|---|
| Oran gerekli | Hayır | Evet (doğrulanmış, güncel) | Evet |
| Ana ölçüt | Kalibre olasılığın alt sınırı | EV alt sınırı (EV = p × oran − 1) | Olasılık alt sınırı **ve** EV alt sınırı |
| Sıralama | Olasılık alt sınırı (ham olasılık değil) | EV alt sınırı | İhtiyatlı Kelly oranı |
| Eşikler | Kronolojik doğrulama | Kronolojik doğrulama | Kronolojik doğrulama |
| Olasılık alanı | p > 0,5 (gerçekleşmesi daha olası) | — | p > 0,5 |
| Kurulma koşulu | Doğrulamada isabet alt sınırı en yüksek, aşırı güven yok, bağımsız teyit | ROI %95 alt sınırı > 0, teyit diliminde getiri > 0 | En Avantajlı ile aynı + isabet alt sınırı ≥ pozitif EV havuzu |

Eşik ayarında bağımsız birim **maçtır**: bir maçın seçenekleri aynı sonuca bağlı olduğu için örneklem
sayısı ve güven aralıkları maç düzeyinde kümelenmiş hatayla hesaplanır. Eşikler doğrulama penceresinin ilk
2/3'ünde seçilir, son 1/3'te (bağımsız teyit dilimi) yeniden sınanır.

Modlar aynı moddan bağımsız değerlendirmeyi okur; mod değişimi MODEL A/B olasılıklarını değiştirmez.
Uygun seçim yoksa Dengeli modda **"Güvenilir ve avantajlı seçim bulunamadı."** gösterilir.

## Oranı elle girme ("Oran Gir" sayfası)

İddaa'da (veya başka bir sitede) gördüğünüz oranı girersiniz; sistem kendi olasılığıyla karşılaştırır:
başa baş oranı (1 ÷ olasılık), beklenen değer (EV = olasılık × oran − 1), belirsizlik altındaki ihtiyatlı EV,
"Avantajlı / Belirsiz / Avantajsız" sonucu ve üç modun bu oranla seçim yapıp yapmayacağı. Oran
"Elle girilen oran (kullanıcı)" olarak kaydedilir; İddaa'dan otomatik doğrulanmaz, karar kaydı oluşturmaz,
MODEL A'yı etkilemez. API: `GET /api/v1/manual-odds/options`, `POST /api/v1/manual-odds`,
`GET /api/v1/manual-odds/history`. Bu bir öneri değildir; pozitif EV kazanç garantisi değildir.

## Canlı Gol Radar

Hedef: kalan normal sürede en az bir gol. Alarm şartları: MODEL A > %90, MODEL B > %90 (kullanıcı talebiyle
%99'dan indirildi), en az 15 dk normal süre, ≤ 60 sn canlı veri ve oran, yeterli nadir olay kalibrasyonu,
Kalite Kapısı, bildirim izni, mükerrer alarm engeli. Seçim modları bu şartları değiştiremez.

## Son 15 Dakika Radarı (API-Football canlı veri)

İki pencere: **ilk yarının son 15 dakikası (31'–45+')** ve **maçın son 15 dakikası (76'–90+')**. Ücretsiz
API-Football planı günde 100 istekle sınırlı olduğundan istekler kapılıdır:

1. Maç öncesi MODEL A, canlı gol olasılığının eşiğe (**varsayılan ≥ %60**; kullanıcı kararıyla %90'dan indirildi) ulaşma şansını hesaplar; şans %1'in
   altındaysa o maç için **istek gönderilmez**.
2. Pencere başında tek istek (`/fixtures?live=…`) o anda oynanan bütün maçları getirir; MODEL A pencere
   olasılığı canlı skor, dakika ve kırmızı kartla hesaplanır.
3. Canlı oran (`/odds/live`) **yalnızca MODEL A eşiğe ulaşırsa** istenir; MODEL B hesaplanır.
4. Bildirim, Canlı Gol Radar'daki bütün şartlar (iki model ≥ eşik, kalibrasyon, Kalite Kapısı, izin, mükerrer
   engeli) sağlanınca verilir.

**Gerçekçi beklenti:** 15 dakikada gol olasılığı tipik maçta %35–%55'tir; %90 için ~10 gol beklentisi gerekir.
Bu yüzden %90 eşiğinde radar pratikte hiç istek göndermez; varsayılan eşik %60'tır. Eşik, Canlı Gol Radar
sayfasından değiştirilebilir; sayfa her eşikte kaç maç için istek gönderileceğini gösterir.

```bash
export API_FOOTBALL_KEY=...            # kendi bilgisayarınızda (anahtar hiçbir dosyaya yazılmaz)
.venv/bin/python -m akilli_tahmin serve --db gercek.sqlite3               # radar arka planda çalışır
.venv/bin/python -m akilli_tahmin window-radar --db gercek.sqlite3 --plan # yalnızca istek planı (istek yok)
```

Ayrıntılar: `docs/VARSAYIMLAR.md` §8, API: `docs/API.md` ("Son 15 Dakika Radarı").

## Android uygulaması (`android/`) — bilgisayarsız

Uygulama telefonda tek başına çalışır; bilgisayar gerekmez.

- **Maçlar:** tahminler her gün 06:43'te ve (kaynakta yeni maç varsa) 14:43'te (TSİ) GitHub Actions ile hesaplanır
  (`real-data` + `bulten`; iş dosyası varsayılan daldaki `.github/workflows/akilli-tahmin-bulten.yml`) ve
  `veri/bulten/bulten.json` olarak GitHub'a konur; uygulama bu dosyayı indirir (son bülten çevrimdışı da görünür).
  Kartlarda 1/X/2, 2,5 Üst, KG Var, ilk yarıda gol, son 15 dakika gol olasılıkları; "Tüm olasılıklar"da MODEL A /
  MODEL B ve kalibrasyon durumu. Sistem güvenilir seçim bulamadıysa bunu açıkça söyler.
- **Canlı Radar:** kullanıcının API-Football anahtarıyla, uygulama açıkken bölüm başlarında (31' ve 76') canlı
  veri istenir; MODEL A pencere olasılığı telefonda hesaplanır (`assets/radar.js`, Python ile aynı formüller).
  Günlük 100 istek sınırı ve 5 yedek korunur; olasılığı eşiğe çıkamayacak bölümler için istek gönderilmez.
  Bildirim yoktur: v6.3 kuralına göre bildirim için MODEL B ve kalibrasyon gerekir, telefonda MODEL B yoktur.
- **Güvenlik:** uygulama yalnızca `raw.githubusercontent.com` ve `v3.football.api-sports.io` adreslerine bağlanır.
  API anahtarı yalnızca telefonda saklanır ve yalnızca API-Football'a gönderilir.

Kurulum: APK'yı telefona yükleyin (bilinmeyen kaynaklara izin; Play Protect uyarısında "Yine de yükle"). Sürüm
1.0'ı (bilgisayara bağlanan) yüklediyseniz önce onu kaldırın.

Derleme: Android SDK 35, JDK 17+, Gradle 8.9+: `cd android && gradle assembleRelease`. İmza anahtarı
`android/keystore.properties` ile verilir (depoya eklenmez).

Bilgisayardan kullanım (isteğe bağlı) aynen sürer: `baslat.bat` ve `serve --lan` ile telefon tarayıcısından
eşleştirme koduyla bağlanılabilir (`api/pairing.py`).
