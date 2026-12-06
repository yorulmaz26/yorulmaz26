# Çift Modelli Futbol Olasılık ve Örüntü Analiz Sistemi

Aynı karşılaşmayı iki bağımsız yöntemle değerlendiren, gerçek verilerle çalışan ve geriye dönük
testlerle ölçülen bir futbol olasılık sistemi.

| | MODEL A — İstatistiksel Analiz | MODEL B — İstatistik + Oran Örüntüsü |
|---|---|---|
| Girdi | Yalnızca futbol verisi (sonuç, şut, xG/sxG, Elo, form, dinlenme, H2H …). **Oran görmez.** | Model A + Tarihsel Bahis Oranları Araştırma Motoru (marjsız piyasa olasılıkları, benzer tarihsel maçlar, doğrulanmış oran örüntüleri) |
| Yöntem | Poisson, Dixon-Coles, LightGBM → öğrenilen stacking → kalibrasyon → IPF uyumlu skor matrisi | Kaynakların öğrenilen logaritmik havuzlaması (ağırlıklar geçmiş örneklem dışı tahminlerden) |
| Çıktı | 1/X/2, en olası skorlar, Alt/Üst 1.5–3.5, KG, belirsizlik | Aynı çıktılar + benzer maçlar, oran değişim grafiği, örüntüler ve istatistiksel testleri |

> **Uyarı:** Sistem olasılık tahmini üretir; kesin sonuç iddia etmez ve bahis tavsiyesi değildir.
> Oran örüntüleri geçmişte gözlenen istatistiksel ilişkilerdir, gelecekte tekrar etmeyebilir.

## Belgeler

* [docs/MIMARI.md](docs/MIMARI.md) — iki modelin mimarisi, zaman içinde nokta kuralları
* [docs/VERI_KAYNAKLARI.md](docs/VERI_KAYNAKLARI.md) — hangi değişken hangi kaynaktan, hangileri **yok**, lisans notları
* [docs/VERITABANI.md](docs/VERITABANI.md) — PostgreSQL şeması
* [docs/DOGRULAMA.md](docs/DOGRULAMA.md) — geriye dönük test protokolü, metrikler, çoklu test kontrolü
* [docs/API.md](docs/API.md) — FastAPI sözleşmesi ve statik anlık görüntü biçimi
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

# 2) Tüm hattı çalıştır: veri indir → özellikler → Model A OOS → oran araştırması → Model B testi → canlı modeller
python -m futbol_analiz run-all

# 3) API
uvicorn futbol_analiz.api.app:app --host 0.0.0.0 --port 8000

# 4) Arayüz
cd ../frontend && npm ci && NEXT_PUBLIC_API_BASE=http://localhost:8000 npm run dev
```

Docker ile: `docker compose up -d` ve ardından `docker compose run --rm api python -m futbol_analiz run-all`.

Gelecek maçların oranlarını zaman damgasıyla biriktirmek için toplayıcıyı düzenli çalıştırın
(ör. cron: `0 */3 * * * … python -m futbol_analiz collect-odds`).
