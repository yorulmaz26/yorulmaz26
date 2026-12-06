# Veritabanı şeması (PostgreSQL 16)

Tanım: `backend/futbol_analiz/db/schema.py` (SQLAlchemy Core). `python -m futbol_analiz init-db` tabloları
oluşturur ve sabit sözlükleri (ligler, bahis şirketleri, veri kaynakları) doldurur.

```
data_sources ─┐                leagues ──< matches >── teams (home/away) ──< team_aliases
ingest_runs   │                               │  │                         └── venues
              │                               │  └──< match_stats (1:1)
              └── (source_code alanları) ──── │
bookmakers ──< odds_quotes >──────────────────┘
                 injuries, lineups, weather ──> matches
model_runs ──< predictions >── matches
backtest_runs, research_runs ──< odds_patterns
```

## Ana tablolar

| Tablo | Amaç | Önemli alanlar |
|---|---|---|
| `data_sources` | Kaynak kaydı, lisans notu, atıf, erişilebilirlik durumu | `code`, `status` (active / unavailable / not_configured), `status_detail`, `license_note`, `attribution` |
| `ingest_runs` | Her veri toplama çalıştırması | `source_code`, `started_at`, `finished_at`, `status`, `stats` (JSON: dosya, satır, atlanan satır nedenleri) |
| `leagues` | Lig sözlüğü | `code` (football-data kodu), `tier`, `kind` (main/extra), `calendar_year` |
| `teams` | Takım (ülke + kaynak adı benzersiz) | `name`, `country` |
| `team_aliases` | Başka kaynaklardaki adlar / dış kimlikler | `source_code`, `alias`, `external_id` |
| `matches` | Maç (oynanmış veya planlanmış) | `source_key` (benzersiz), `league_id`, `season`, `match_date`, `kickoff_local` (İngiltere saati), `kickoff_utc`, `status`, skorlar, `referee` |
| `match_stats` | Maç istatistikleri | şut, isabetli şut, faul, korner, kart, **`h_xg`/`a_xg` yalnızca gerçek xG** |
| `bookmakers` | Şirket sözlüğü | `code` (B365, PS, AVG, MAX, BFE …), `kind` (bookmaker / exchange / aggregate) |
| `odds_quotes` | **Her oran: hangi şirket, hangi piyasa, hangi zaman** | `match_id`, `bookmaker_id`, `market` (1X2 / OU / AH / BTTS), `line` (2.5, −0.75 …), `phase` (early / closing / collected / opening), `captured_at` (bilinen toplama zamanı), `o1`/`ox`/`o2`, `source_code` |
| `injuries`, `lineups`, `weather`, `venues` | İsteğe bağlı kaynaklar (şu an boş) | bkz. VERI_KAYNAKLARI.md §2 |
| `model_runs`, `predictions` | Eğitilmiş modeller ve kaydedilmiş tahminler | `model` (A / B / MARKET), `mode` (early / closing), olasılıklar, `payload` |
| `backtest_runs`, `research_runs`, `odds_patterns` | Geriye dönük test ve oran araştırması çıktıları | örüntü: keşif/holdout pencereleri, n, gözlenen, beklenen, etki, p, q (BH), durum |

### `odds_quotes` satır biçimi

| market | o1 | ox | o2 | line |
|---|---|---|---|---|
| 1X2 | ev | beraberlik | deplasman | 0 |
| OU | üst | — | alt | gol çizgisi (2.5) |
| AH | ev | — | deplasman | ev sahibi handikabı |
| BTTS | var | — | yok | 0 |

`phase` değerleri:
* `early` — football-data "kapanış öncesi" oran (hafta sonu maçları için Cuma, hafta içi için Salı toplanır). Gerçek açılış oranı **değildir**.
* `closing` — kapanış oranı: ana liglerde 2012/13–2018/19 yalnızca Pinnacle, 2019/20'den itibaren çok şirketli
  (+ piyasa ortalaması/maksimumu); ek liglerde tüm dönem (piyasa ortalaması/maksimumu).
* `collected` — sistemin `collect-odds` toplayıcısının zaman damgalı anlık görüntüsü (`captured_at` dolu). Değişmeyen ardışık görüntüler silinir.
  Yalnızca başlama saatinden önce alınanlar yazılır; bu kural eklenmeden önce yazılmış başlama sonrası satırlar
  (2026-12-06 itibarıyla 294 toplanmış satırın 181'i) veritabanında durur ama analizde ve oran grafiğinde gösterilmez.
* `opening` — gerçek açılış oranı veren bir kaynak eklenirse kullanılmak üzere ayrıldı.

Benzersizlik: `(match_id, bookmaker_id, market, line, snap_key)`; `snap_key = phase` ya da `collected@<UTC zaman>`.

## Analiz katmanındaki türetilmiş tablolar (Parquet)

Modelleme için veritabanı tabloları `data/loader.py` ile pandas tablolarına çevrilir ve
`data/cache/*.parquet` olarak önbelleğe alınır (veritabanı parmak izi değişince yenilenir):

* `load_matches()` — maç başına bir satır; sonuç kodu `y` (0 ev, 1 beraberlik, 2 deplasman).
* `load_odds_wide()` — maç başına seçili şirketlerin (AVG, MAX, PS, B365, BFE) erken/kapanış 1X2 ve Alt/Üst 2.5
  oranları, piyasa handikabı, bireysel şirket sayısı ve şirketler arası yayılım.

Model çıktıları `data/artifacts/` altında: `features.parquet`, `model_a_oos.parquet`,
`odds_oos_{early,closing}.parquet`, `model_b_oos_{mode}.parquet`, `backtest.json`, `research_{mode}.json`,
canlı model dosyaları (`*.joblib`).
