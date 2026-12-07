# API sözleşmesi (FastAPI, `/api` öneki)

Tüm yanıtlar JSON'dur. Olasılıklar **0–1** aralığında ondalık sayıdır (arayüz yüzdeye çevirir).
Tarihler ISO-8601 (`YYYY-MM-DD`, zaman damgaları UTC `...Z`). Bilinmeyen/olmayan değerler `null`.
Statik anlık görüntü (APK) aynı şemayı `snapshot/` altındaki dosyalarla sunar (bkz. §9).

## 1. `GET /api/meta`
```json
{
  "app": "Çift Modelli Futbol Analiz", "version": "0.1.0",
  "data_mode": "live",                       // live | snapshot
  "generated_at": "2026-12-06T12:00:00Z",
  "data_cutoff": "2026-12-04",               // en son oynanmış maçın tarihi
  "models_trained_at": "2026-12-06T11:40:00Z",
  "sources": [{"code": "football-data", "name": "football-data.co.uk", "status": "active",
               "status_detail": "...", "attribution": "...", "license_note": "..."}],
  "disclaimer": "Bu sistem olasılık tahmini üretir; kesin sonuç iddia etmez. Bahis tavsiyesi değildir."
}
```

## 2. `GET /api/leagues`
```json
[{"code": "T1", "name": "Süper Lig", "country": "Türkiye", "tier": 1, "kind": "main",
  "n_matches": 6400, "first_season": "2005/06", "last_season": "2026/27",
  "has_stats": true, "has_xg": true, "has_closing_odds": true, "n_upcoming": 9}]
```

## 3. `GET /api/leagues/{code}/teams`
```json
[{"id": 101, "name": "Galatasaray", "n_matches": 700, "last_match_date": "2026-11-30",
  "elo": 1712.4, "n_upcoming": 1}]
```

## 4. `GET /api/matches?league=T1&team_id=101&status=upcoming|played&limit=50`
`status` varsayılanı `upcoming` (durumu `scheduled` olan, tarihi dünden sonraki maçlar). Oynanmış maçlar tarih azalan,
gelecek maçlar artan sıradadır.
```json
[{"id": 1656, "league_code": "E0", "league_name": "Premier Lig", "country": "İngiltere", "season": "2026/27",
  "date": "2026-12-05", "kickoff_utc": "2026-12-05T12:30:00Z",
  "home": {"id": 6, "name": "Chelsea"}, "away": {"id": 12, "name": "Liverpool"},
  "status": "scheduled", "score": null,          // oynanmışsa {"home": 2, "away": 1, "ht_home": 1, "ht_away": 0}
  "has_odds": true,
  "has_analysis": true,                          // bkz. aşağı
  "result_pending": true}]                       // başlama saati geçti, sonuç henüz kaynağa işlenmedi
```
`has_analysis`:
* **Canlı API:** oynanmış maçta `true` yalnızca maçın son `model-a-oos` çalıştırmasında örneklem dışı tahmini varsa;
  gelecek maçta `true` yalnızca özellik önbelleğinde (`features.parquet`) satırı varsa. Analiz servisi yüklenemezse
  (model dosyaları yok) **`null`** = bilinmiyor. Arayüz `false` olan maçı bağlantı yapmaz, `null` olanı yapar.
* **Anlık görüntü:** `true` yalnızca `analysis/{id}.json` (erken mod) dosyası yazıldıysa.

## 5. `GET /api/matches/{id}/analysis?mode=early|closing`
Ana analiz yükü.
* **Gelecek maç** (`analysis_basis: "live_model"`): tüm geçmiş veriyle eğitilmiş canlı modeller.
* **Oynanmış maç** (`analysis_basis: "walk_forward_oos"`): maçın sezonundan önce eğitilmiş modellerin örneklem dışı
  (walk-forward) çıktıları; gerçek sonuç yalnızca `match.score` alanında karşılaştırma için verilir.
* `mode=early`: yalnızca erken oranlar; kapanış oranı ve oran hareketi hiçbir hesaba girmez.
  `mode=closing`: erken + kapanış oranları ve erken→kapanış hareketi; yalnızca kapanış oranı yayımlanmış
  (oynanmış) maçlarda Model B üretir.

Hata kodları: `404` maç yok; `503` model dosyası eksik, maç için analiz üretilemiyor (ör. oynanmış maçın örneklem dışı
tahmini yok) ya da beklenmeyen sunucu hatası — hepsinde Türkçe `detail` metni.

Örnek (gerçek yanıttan kısaltıldı: E0, maç 1656, erken mod; `...` kısaltmadır):
```json
{
  "match": { ...§4 maç nesnesi... },
  "generated_at": "2026-12-06T14:53:16Z",
  "data_cutoff": "2026-12-04",
  "analysis_mode": "early",
  "analysis_basis": "live_model",                    // live_model | walk_forward_oos
  "mode_note": "Erken analiz: yalnızca erken oranlar kullanıldı; kapanış oranı ve oran hareketi hiçbir hesaba girmedi.",

  "model_a": {
    "probs": {"home": 0.2948, "draw": 0.2539, "away": 0.4513},
    "markets": {"over_1_5": 0.8357, "over_2_5": 0.6271, "over_3_5": 0.4058, "btts_yes": 0.6261},
    "expected_goals": {"home": 1.449, "away": 1.77},
    "top_scores": [{"score": "1-1", "home": 1, "away": 1, "p": 0.1032}],    // en olası 10 skor
    "score_matrix": [[...], ...],                    // satır = ev golü 0..6, sütun = deplasman golü 0..6
    "score_matrix_note": "Satır = ev sahibi golü 0..6, sütun = deplasman golü 0..6; ...",
    "ipf_residual": 0.0, "pA_source": "stack",
    "components": [
      {"key": "poisson", "label": "Poisson", "probs": {...},
       "extra": {"lambda_home": 1.577, "lambda_away": 1.69, "over_2_5": 0.634, "btts_yes": 0.6471}},
      {"key": "dixon_coles", "label": "Dixon-Coles", "probs": {...},
       "extra": {"rho": ..., "lambda_home": ..., "lambda_away": ..., "over_2_5": ..., "btts_yes": ..., "home_advantage_log": ...}},
      {"key": "lightgbm", "label": "LightGBM", "probs": {...}, "extra": {"over_2_5": ..., "btts_yes": ...}}
    ],
    "stacking": {"method": "Çok sınıflı lojistik stacking", "trained_on": "2008/09–2026/27 örneklem dışı tahminleri",
                 "n_train": 204012, "mode": "canlı",          // canlı | örneklem dışı (walk-forward)
                 "weights": [{"component": "poisson", "label": "Poisson", "weight": 0.2437, "coef": 0.2218}],
                 "weights_note": "...", "over25_weights": [...], "btts_weights": [...], "C": 1.0, "temperature": 1.0},
    "uncertainty": {"level": "orta",                 // düşük | orta | yüksek
                    "entropy": 1.0672, "component_spread": 0.0683,
                    "intervals": {"home": [0.2736, 0.3207], "draw": [0.2355, 0.265], "away": [0.4187, 0.4887],
                                  "over_2_5": [0.5989, 0.6576], "btts_yes": [0.6003, 0.6507]},
                    "interval_note": "%90 aralık: Dixon-Coles parametre belirsizliği (Laplace yaklaşımı) stacking modelinden geçirilerek hesaplandı; LightGBM sabit tutuldu.",
                    "notes": ["Sakatlık, ceza ve ilk 11 verisi yok; model bu değişkenleri içermiyor."]},
    "team_stats": {
      "home": {"id": 6, "name": "Chelsea", "elo": 1618.4, "elo_rank_in_league": 10, "n_teams_in_league": 20,
               "rest_days": 3, "matches_last_14d": 3, "matches_last_30d": 4,
               "density_note": "Dinlenme ve yoğunluk yalnızca lig maçlarından hesaplanır (kupa/Avrupa maçları kaynakta yok).",
               "n_matches_total": 811, "n_matches_in_league": 811, "last_match_date": "2026-12-02",
               "windows": [
                 {"window": "last5", "label": "Son 5", "n": 5, "w": 2, "d": 0, "l": 3, "points_avg": 1.2,
                  "gf_avg": 1.4, "ga_avg": 1.8, "xg_for_avg": 1.464, "xg_against_avg": 1.786,
                  "xg_kind": "gercek",       // gercek | sut_tabanli | yok
                  "xg_n_real": 5, "shots_avg": 15.2, "sot_avg": 6.0, "shots_against_avg": 12.2, "sot_against_avg": 4.8}
                 // last10, last20, venue10
               ],
               "form_string": "GMMMG",       // G=galibiyet, B=beraberlik, M=mağlubiyet (en yeni sağda)
               "trend": {"points_5_vs_20": 0.05, "label": "durağan"}},
      "away": {...}
    },
    "h2h": {"n": 6, "home_wins": ..., "draws": ..., "away_wins": ..., "goals_avg": ..., "matches": [...]},
    "style_matchup": [{"key": "...", "label": "...", "value": ..., "note": "..."}],
    "features_used": [{"key": "elo_diff", "label": "Elo farkı", "value": ...}],
    "unavailable": [   // nedenler veritabanındaki data_sources durumundan üretilir (sabit metin değildir)
      {"key": "injuries", "label": "Sakatlık / cezalı oyuncular",
       "reason": "API-Football: kaynak bu kurulumda denetlenmedi ya da yapılandırılmadı (...). Bu maç için sakatlık/ceza kaydı yok."},
      {"key": "lineups", ...}, {"key": "weather", ...}
      // gerçek xG'si olmayan maçlarda ayrıca {"key": "xg", ...}; hangi lig/sezonda gerçek xG olduğu veriden okunur
      // (bugünkü veride yalnızca 2026/27 ana ligleri; EC, SC1–SC3 ve ek liglerde hiç yok)
    ]
  },

  "model_b": {
    "probs": {"home": 0.2785, "draw": 0.2428, "away": 0.4787},
    "markets": {"over_1_5": 0.8365, "over_2_5": 0.6437, "over_3_5": 0.4127, "btts_yes": 0.6102},
    "expected_goals": {"home": 1.416, "away": 1.828},
    "top_scores": [...], "score_matrix": [[...]],
    "score_matrix_note": "Model A'nın Dixon-Coles skor matrisi, Model B'nin 1X2, Üst 2.5 ve KG olasılıklarına IPF ile uyduruldu. ...",
    "ipf_residual": 0.0,
    "markets_note": "KG (karşılıklı gol) için kaynakta bahis oranı yok; ... Üst 1.5 / Üst 3.5 ... uyarlanmış hâlinden okunur; bu iki piyasa ve skor olasılıkları geriye dönük testte Model A, ham Dixon-Coles ve lig taban frekansıyla karşılaştırılır (piyasa referansı yok ...).",
    "uncertainty_note": "Model B için ayrı bir belirsizlik aralığı hesaplanmıyor; Model A'nın aralıkları Model B'ye aktarılmaz. ...",
    "sources": [
      {"key": "model_a", "label": "Model A (istatistik)", "probs": {...}, "weight": 0.0154, "raw_weight": 0.016, "used": true},
      {"key": "market", "label": "Piyasa (marjsız)", "probs": {...}, "weight": 0.4785, "raw_weight": 0.4975, "used": true},
      {"key": "knn", "label": "Benzer tarihsel maçlar", "probs": {...}, "weight": 0.5061, "raw_weight": 0.5263, "used": true},
      // örüntüler olasılık değil sapma terimi olarak girer: weight yok, öğrenilmiş katsayı gamma ve gerçek etki var
      {"key": "patterns", "label": "Doğrulanmış oran örüntüleri", "probs": null, "weight": null,
       "gamma": 0.0204, "n_active": 0, "deviation": null,
       "effect": null,                 // uyan örüntü varsa {"home": .., "draw": .., "away": ..}: B'ye etkisi (olasılık farkı)
       "max_abs_effect": 0.0, "used": false, "note": "..."}
    ],
    "combiner": {"method": "Öğrenilmiş logaritmik havuzlama (çok sınıflı lojistik birleştirici)",
                 "submodel": "tam",              // tam | benzer maçlar olmadan
                 "trained_on": "2010/11–2026/27", "n_train": 126133, "trained_at": "2026-12-06T13:43:45Z",
                 "basis": "canlı",               // canlı | walk-forward
                 "coverage": "dogrulanmamis",    // yalnızca bu lig/mod geriye dönük testte yoksa
                 "note": "..."},
    "validation": {                              // backtest.json'dan; bu maça özgü değil
      "evaluated": true, "reason": "Bu lig erken modda geriye dönük testte değerlendirildi (2012/13–2026/27).",
      "league_kind": "main", "period": "2012/13–2026/27",
      "markets": [{"market": "1X2", "label": "1X2", "period": "2012/13–2026/27", "n": 110667,
                   "text": "Model B, Model A'dan daha iyi (log-loss farkı B − A -0,0102; belirgin etki); ..."},
                  {"market": "OU25", ...}, {"market": "BTTS", ...}],
      "ablation_note": "Geriye dönük testte benzer maçlar ve örüntülerin 'Model A + piyasa' varyantına ek katkısı 0,00012 log-loss ...",
      "scope_note": "..."},
    "market": {
      "phase": "early",
      "consensus": {"bookmaker": "MAX", "bookmaker_name": "Piyasa en yükseği", "method": "power",
                    "method_label": "Güç (power)", "overround": 0.02805,
                    "probs": {"home": 0.28461, "draw": 0.24399, "away": 0.4714},
                    "odds": {"home": 3.4, "draw": 3.95, "away": 2.08},
                    "selection_note": "Şirket ve marj yöntemi, maçın katmanından önceki verilerde log-loss ile seçildi."},
      "methods": [{"method": "multiplicative", "label": "Çarpımsal (normalleştirme)", "probs": {...}}],
      "bookmakers": [{"code": "AVG", "name": "Piyasa ortalaması", "phase": "early", "captured_at": null,
                      "odds": {"home": 3.26, "draw": 3.79, "away": 2.03}, "overround": 0.06321, "fair": {...}}],
      "ou25": {"odds": {"over": 1.54, "under": 2.7}, "probs": {"over": 0.64078, "under": 0.35922},
               "bookmaker": "MAX", "bookmaker_name": "Piyasa en yükseği", "method": "power", "phase": "early",
               "note": "Model B'nin Üst 2.5 piyasa girdisiyle aynı değer (...)."},
      "profile": [{"key": "fav_prob", "label": "Favori olasılığı", "value": 0.4714}],
      "n_bookmakers": 7, "n_aggregate_sources": 2,   // tek tek şirket sayısı ve toplu kaynak (AVG/MAX) sayısı
      "early_consensus": null,                       // kapanış modunda: {"probs": {...}, "bookmaker": "MAX", "method": "power"}
      "movement": null                               // kapanış modunda: {"bookmaker": "BFE", "probs_change": {...}, "magnitude": 0.054, "sharp": false}
    },
    "odds_history": {
      "note": "Geçmiş maçlarda yalnızca erken ve kapanış noktaları vardır; ...",
      "series": [{"bookmaker": "AVG", "name": "Piyasa ortalaması",
                  "points": [{"label": "Erken", "phase": "early", "captured_at": null, "home": 3.26, "draw": 3.79, "away": 2.03}]}]
      // toplayıcının zaman damgalı ("collected") noktaları yalnızca başlama saatinden öncekilerdir
    },
    "similar": {
      "n_candidates": 156987, "k": 50, "metric": "mahalanobis", "metric_label": "Mahalanobis",
      "kernel": "uniform", "alpha": 1600.0, "features": [...], "index_cutoff": "2026-12-01",
      "effective_n": 50.0, "mean_distance": 1.0829,
      "outcome_dist": {"home": 0.24, "draw": 0.16, "away": 0.6},
      "outcome_ci": {"home": [..], "draw": [..], "away": [..]},
      "implied_dist": {"home": 0.3138, "draw": 0.25082, "away": 0.43538},
      "smoothed": {"home": 0.28325, "draw": 0.24145, "away": 0.4753},   // Model B'ye giren (piyasaya doğru düzgünleştirilmiş)
      "smoothed_ci": {...},
      "deviation_test": {"chi2": 5.624, "df": 2, "p_value": 0.0601, "significant": false, "text": "..."},
      "over25_rate": 0.64, "over25_smoothed": 0.64076, "btts_rate": 0.58, "btts_smoothed": 0.53027,
      "score_dist": [{"score": "0-1", "home": 0, "away": 1, "p": 0.12}],
      "matches": [{"id": 799, "date": "2026-09-13", "league_code": "E0", "season": "2026/27",
                   "home": "Man United", "away": "Man City", "odds": {"home": 3.25, "draw": 4.0, "away": 2.15},
                   "closing_odds": null, "fair": {...}, "score": "0-1", "result": "A", "distance": 0.67989, "weight": 1.0}]  // en yakın 25
    },
    "cluster": {"id": 0, "label": "Deplasman favorisi", "n": 27394,
                "outcome_dist": {...}, "outcome_ci": {...}, "implied_dist": {...},
                "chi2": 15.33, "p_value": 0.00047, "over25_rate": 0.54058, "over25_implied": 0.54127,
                "center": {"p_H": .., "p_D": .., "p_A": .., "p_O25": ..}, "fit_end": "2026-07-01",
                "note": "Küme merkezleri 2026-07-01 öncesindeki oran profillerinden (sonuçlar kullanılmadan) öğrenildi; ..."},
    "patterns": [      // önce doğrulananlar, sonra bu maça uyanlar; en fazla 20 (bkz. patterns_meta)
      {"key": "p_O25[4]|outcome=D", "description": "Üst 2.5 olasılığı ≥ 0,55", "outcome": "D", "outcome_label": "Beraberlik",
       "summary": "Üst 2.5 olasılığı ≥ 0,55: beraberlik sonucu beklenenden seyrek — ...",
       "definition": {"conditions": [{"dim": "p_O25", "lo": 0.55, "hi": null}], "outcome": "D"},
       "n_discovery": 29849, "observed_rate": 0.2037, "expected_rate": 0.2158, "effect": -0.0122,
       "z": -5.147, "p_value": 2.6e-07, "q_value": 0.0004, "p_bonferroni": 0.0028,
       "holdout": {"n": 4568, "effect": 0.0119, "p_value": 0.976,
                   "q_value": 0.99,          // holdout aşamasında BH düzeltmeli q (eski ölçütle üretilmiş dosyalarda null)
                   "observed_rate": 0.2229, "expected_rate": 0.211},
       "expected_deviation": null, "status": "dogrulanamadi", "status_label": "Doğrulanamadı",
       "holdout_corrected": true,            // false olsaydı: durum, holdout'ta çoklu test düzeltmesi olmadan verilmiş (eski ölçüt)
       "applies": true, "used_in_model_b": false,
       "discovery_period": ["2005-07-29", "2024-06-30"], "holdout_period": ["2024-07-01", "2026-06-30"]}
    ],
    "patterns_meta": {"n_listed_total": 22, "n_applies": 12, "n_applies_validated": 0, "n_shown": 20,
                      "truncated": true, "max_items": 20,
                      "discovery_period": [...], "holdout_period": [...],
                      "holdout": {"holdout_corrected": true, "n_holdout_tested": 178, "n_holdout_p05": 10,
                                  "expected_chance_holdout": 8.9, "n_holdout_bh": 0, "min_holdout_q": 0.52,
                                  "holdout_same_direction": 82, "holdout_median_p": 0.54}},
    "explanation": ["Birleştiricide ağırlığın büyük bölümü piyasa kaynaklı bilgiye gitti (...). Benzer maç olasılığında komşu maçların payı yalnızca ≈ %3, ...", "..."]
  },
  "model_b_unavailable_reason": null,

  "comparison": {
    "diff": {"home": -0.0163, "draw": -0.0111, "away": 0.0274},   // B − A (olasılık farkı)
    "markets_diff": {"over_2_5": 0.0166, "btts_yes": -0.0159, "over_1_5": 0.0008, "over_3_5": 0.0069},
    "max_abs_diff": 0.0274,
    "agreement": "yüksek",                                         // yüksek | orta | düşük
    "summary": "İki model de en olası sonucu deplasman galibiyeti olarak görüyor; en büyük fark +2,7 puan (deplasman galibiyeti)."
  },
  "data_quality": {
    "score": 85.0, "level": "iyi",                                 // iyi | orta | zayıf
    "items": [   // key alanı tekildir (aynı anahtar birleştirilir)
      {"key": "history", "label": "Takım geçmişi", "status": "ok", "detail": "Ev: 811 maç, Deplasman: 811 maç (...)"},
      {"key": "stats", "label": "Maç istatistikleri (şut vb.)", "status": "ok", "detail": "Mevcut"},
      {"key": "xg", "label": "xG", "status": "ok", "detail": "Gerçek xG (kaynak verisi)"},
      {"key": "odds", "label": "Oranlar", "status": "ok", "detail": "7 şirketten erken oran + 2 toplu kaynak (piyasa ortalaması/en yüksek)"},
      {"key": "model_b", "label": "Model B", "status": "ok", "detail": "Hesaplandı; bu lig erken modda geriye dönük testte değerlendirildi (...)"},
      {"key": "similar", "label": "Benzer tarihsel maçlar", "status": "ok", "detail": "Etkin örnek sayısı ≈ 50"},
      {"key": "injuries", ...}, {"key": "lineups", ...}, {"key": "weather", ...}
      // ek liglerde ayrıca {"key": "league", "label": "Lig kapsamı", ...}
    ],
    "score_note": "Puan maçın kendi verisine dayanır (...; oranlar 25 — analiz modundan bağımsız —, ...)."
  },
  "disclaimer": "..."
}
```

`null` olma koşulları:

| Alan | Ne zaman `null` / boş |
|---|---|
| `model_b` | Seçilen modda oran profili ya da Model B tahmini yok: maçın hiç oranı yok; kapanış modunda gelecek maç ya da kapanış oranı yayımlanmamış; oynanmış maç geriye dönük değerlendirme penceresi dışında (erken < 2012/13, kapanış < 2016/17) ya da örneklem dışı Model B satırı yok; oynanmış ek lig maçının erken modu (ek liglerin geçmişinde erken oran yok). O zaman `model_b_unavailable_reason` doludur. |
| `model_b.similar`, `model_b.cluster` | Oran profili yok ya da benzer maç indeksi bu maçı kapsamıyor. |
| `model_b.market.early_consensus`, `movement` | Erken modda her zaman; kapanış modunda erken veya kapanış oranı yoksa. |
| `model_b.market.ou25` | Seçilen aşamada Üst/Alt 2.5 oranı yok. |
| `model_b.sources[patterns].effect` | Bu maça uyan doğrulanmış örüntü yok (etki 0). |
| `model_b.patterns_meta` | Örüntü kaydı yok (Model B yok). |
| `pattern.holdout.q_value` | Araştırma dosyası holdout'ta çoklu test düzeltmesi eklenmeden önce üretildi (`holdout_corrected: false`). |
| `model_a.team_stats.*.windows[].xg_*` | Pencerede şut verisi yok (ek ligler). |
| `match.has_analysis` | Canlı API'de analiz servisi yüklenemedi (bilinmiyor). |

## 6. `GET /api/backtest/summary`
```json
{
  "run_id": ..., "created_at": "...", "status": "ok",
  "config": {"modes": ["early", "closing"], "first_eval_fold": {"early": 2012, "closing": 2016},
             "test_seasons": {"early": ["2012/13", "...", "2026/27"], "closing": ["2016/17", "...", "2026/27"]},
             "leagues": null},
  "results": [
    {"mode": "early", "mode_label": "Erken analiz", "market": "1X2", "period": "2012/13–2026/27", "n": 110667,
     "models": [{"model": "A", "label": "Model A", "n": 110667, "brier": .., "logloss": 1.0124, "rps": .., "accuracy": .., "ece": ..},
                {"model": "B", ...}, {"model": "MARKET", "label": "Piyasa referansı", ...}],
     "comparisons": [{"a": "B", "b": "A", "metric": "logloss", "diff": -0.0102, "ci": [-0.0111, -0.0094],
                      "p_value": 8.8e-132,
                      "p_holm": 1.1e-130,          // yalnızca log-loss karşılaştırmaları: aile içi Holm düzeltmesi
                      "verdict": "Model B daha iyi",
                      "verdict_uncorrected": null}]}  // Holm kararı değiştirdiyse eski karar (ör. KG kapanış B−A)
  ],
  "calibration": [{"mode": "early", "model": "A", "market": "1X2", "outcome": "home",
                   "bins": [{"lo": 0.0, "hi": 0.1, "n": .., "mean_pred": .., "obs": .., "ci": [.., ..]}]}],
  "by_league": [{"league_code": "B1", "mode": "early", "n": 3882, "A": {"logloss": .., ...}, "B": {...}, "MARKET": {...}}],
  "by_season": [{"season": "2024/25", "mode": "early", "A": {...}, "B": {...}, "MARKET": {...}}],
  "ablation": [{"mode": "early", "variant": "no_patterns", "label": "B (örüntüler olmadan)", "n": 110667,
                "logloss": 1.00218, "diff_vs_B": 6.2e-07, "ci": [7.1e-08, 1.19e-06], "p_value": 0.0277,
                "p_holm": 0.111}],          // ablasyonlar ayrı bir Holm ailesi
  "combiner_weights": [{"mode": "early", "fold": 2012, "season": "2012/13", "n_train": 15466,
                        "weights": {"model_a": 0.0118, "market": 0.4777, "knn": 0.5105},
                        "pattern_gamma": -0.00016,   // örüntü sapma teriminin katsayısı (paylara katılmaz)
                        "over25_weights": {...}, "btts_weights": {...}}],
  "goal_markets": [{"mode": "early", "mode_label": "Erken analiz", "period": "2012/13–2026/27", "n": 110667,
     "markets": [
       {"market": "OU15", "label": "Alt/Üst 1.5", "base_rate": 0.75,
        "models": [{"model": "A", "label": "Model A", "n": 110667, "brier": 0.187, "logloss": 0.5595, "accuracy": .., "ece": 0.0044},
                   {"model": "B", ...}, {"model": "DC", "label": "Dixon-Coles (ham)", ...}, {"model": "TABAN", "label": "Lig taban frekansı", ...}],
        "comparisons": [{"a": "B", "b": "A", "metric": "logloss", "diff": -0.0012, "ci": [..], "p_value": .., "p_holm": ..,
                         "verdict": "Model B daha iyi"}, {"a": "A", "b": "DC", ...}, {"a": "A", "b": "TABAN", ...}],
        "calibration": {"A": [{"lo": .., "hi": .., "n": .., "mean_pred": .., "obs": .., "ci": [..]}], "B": [...]}},
       {"market": "OU35", ...},
       {"market": "SCORE", "label": "Kesin skor", "n_clipped": 1,   // 10'dan fazla gollü, sınıra kırpılan maç sayısı
        "models": [{"model": "A", "label": "Model A", "n": 110667, "logloss": 2.882, "top1_accuracy": 0.130,
                    "top3_hit": 0.337, "mean_p_actual": 0.073, "mean_top1_p": 0.1296,
                    "top1_ece": 0.0029,                                   // eşit doluluklu 10 kova
                    "top1_gap": {"diff": -0.00054, "ci": [-0.0026, 0.0015], "p_value": 0.6}},  // ort. olasılık − tutma
                   ...],
        "comparisons": [...],
        "calibration": {"A": [...], "B": [...]},   // en olası skorun olasılığı vs gerçekleşme; eşit doluluklu kovalar
        "cells": {"A": [{"score": "1-1", "mean_pred": 0.1208, "obs": 0.1227, "diff": -0.0019, "ci": [-0.004, 0.0],
                         "p_value": ..}, ...], "B": [...]},   // en sık 8 skor; diff = tahmin − gözlenen (blok bootstrap GA)
        "calibration_note": "...", "cells_note": "..."}],
     "note": "Ü1.5/Ü3.5 ve skor olasılıkları ... IPF ... Piyasa referansı yok ..."}],
  "conclusion": ["ANA SONUÇ — Erken analiz: ...", "Erken analiz — 1X2 (...): ... (%95 GA: ...; Holm p <0,001; anlamlı; belirgin etki). ...",
                 "Erken analiz — Kesin skor (110667 maç): log-loss A 2,8820, B 2,8711, ..."]
}
```
Anlamlılık kararı: %95 GA 0'ı dışlamalı **ve** Holm düzeltmeli p < 0,05 olmalı. GA anlamlı ama Holm p ≥ 0,05 ise
karar "Anlamlı fark yok (Holm düzeltmesi sonrası)" olur ve düzeltmesiz karar `verdict_uncorrected` alanında kalır.
`goal_markets`: Üst/Alt 1.5–3.5 ve kesin skor olasılıklarının (IPF'li Dixon-Coles matrisi) değerlendirmesi; kaynaklar
`A`, `B`, `DC` (ham Dixon-Coles), `TABAN` (ligin önceki sezonlarındaki skor frekansı). Bu pazarlarda piyasa referansı
yoktur. Gol pazarı karşılaştırmaları ayrı bir Holm ailesidir. Eski bir `backtest.json`'da alan yoksa
`python -m futbol_analiz goal-eval` birleştiriciyi yeniden eğitmeden ekler.

## 7. `GET /api/research/summary?mode=early|closing`
```json
{
  "run_id": 4, "created_at": "2026-12-06T12:37:10Z", "mode": "early", "mode_label": "Erken analiz",
  "periods": {"discovery": ["2005-07-29", "2024-06-30"], "holdout": ["2024-07-01", "2026-06-30"],
              "analysis": ["2005-07-29", "2026-12-03"]},
  "data": {"n_matches": 164959, "n_leagues": 22, "leagues": ["B1", "..."], "source": "..."},
  "margin_methods": [{"method": "power", "label": "Güç (power)", "bookmaker": "PS", "logloss": 1.004029, "n": 101874, "chosen": true}],
  "market_selection": {"phase": "early", "bookmaker": "PS", "bookmaker_name": "Pinnacle", "method": "power",
                       "method_label": "Güç (power)", "fallback": [...], "period": [null, "2026-12-04"], "n": 164906,
                       "criterion": "...", "table": [...]},
  "market_by_fold": [{"fold": 2006, "season": "2006/07", "bookmaker": "MAX", "bookmaker_name": "Piyasa en yükseği",
                      "method": "power", "method_label": "Güç (power)", "n_history": 7784, "default": false}],
  "analyses": [
    {"code": "B1", "title": "...", "question": "...", "method": "...", "available": true,
     "table": {"columns": [{"key": "...", "label": "..."}], "rows": [{...}]},
     "chart": {"type": "calibration", "series": [{"name": "Ev", "points": [{"x": .., "y": .., "lo": .., "hi": ..}]}]},
     "tests": [{"name": "...", "statistic": .., "p_value": .., "q_value": ..}],
     "finding": "..."}
  ],
  "multiple_testing": {"n_candidates": 10775, "n_tests": 10536, "method": "Benjamini–Hochberg", "alpha": 0.05,
                       "min_n": 150, "n_insufficient": 239,
                       "n_significant_discovery": 178, "n_significant_bonferroni": 27, "n_significant_holm": 27,
                       "n_validated": 0, "n_failed_validation": 178, "expected_false_discoveries": 8.9,
                       "by_outcome": {"H": {"tested": 2634, "significant": 52, "validated": 0}, "...": {}},
                       // holdout aşamasının şans karşılaştırması (eski dosyalarda API örüntü listesinden hesaplar):
                       "holdout_corrected": true, "n_holdout_tested": 178, "n_holdout_p05": 10,
                       "expected_chance_holdout": 8.9, "n_holdout_bh": 0, "min_holdout_q": 0.52,
                       "holdout_same_direction": 82, "holdout_median_p": 0.54},
  "null_check": [
    {"kind": "resample", "label": "...", "is_strict_null": true, "n_tests": 10536, "n_significant_discovery": 0,
     "n_significant_bonferroni": 0, "n_validated": 0, "n_significant_non_probability": 0,
     "n_validated_non_probability": 0, "validated_examples": []},
    {"kind": "shuffle", "label": "... kesin bir sıfır DEĞİLDİR ...", "is_strict_null": false, "n_tests": 10536,
     "n_significant_discovery": 71, "n_significant_bonferroni": 26, "n_validated": 0,
     "n_significant_non_probability": 3, "n_validated_non_probability": 0, "validated_examples": []}
  ],
  "clusters": {"method": "KMeans", "k": 3, "features": [...], "selection": [...], "centers": [...]},
  "knn": {"selection": {"config": {"metric": "mahalanobis", "k": 50, "alpha": 1600.0, ...}, ...}},
  "patterns": [ ...§5 örüntü nesneleri (applies / used_in_model_b alanları olmadan)... ],
  "notes": ["Olasılıklar marjdan arındırılmış piyasa olasılıklarıdır; hiçbir bulgu kesin sonuç ya da bahis tavsiyesi değildir.", "..."]
}
```
Örüntü durumları: keşif penceresinde BH-FDR (q < 0,05) → holdout'ta keşifle aynı yönde, etkinin en az yarısı kadar
ve **holdout'a taşınan adaylar arasında BH düzeltmeli q < 0,05** ise `dogrulandi`. Mevcut `research_*.json` dosyaları
bu ölçütle üretildi (`holdout_corrected: true`; gerçek veride doğrulanan örüntü sayısı 0). Bu ölçüt eklenmeden
(holdout'ta düzeltmesiz p < 0,05 ile) üretilmiş eski bir dosya yüklenirse `holdout_corrected: false` döner ve
yukarıdaki holdout şans karşılaştırması API tarafından örüntü listesinden hesaplanır (dosya değiştirilmez).

## 8. `GET /api/data-quality`
```json
{"leagues": [{"code": "E0", "name": "Premier Lig", "seasons": .., "matches": ..,
              "with_stats": .., "with_xg": .., "with_early_odds": .., "with_closing_odds": ..,
              "bookmakers_avg": 8.4,              // erken oran yoksa kapanış oranlarındaki ortalama
              "bookmakers_avg_phase": "early",    // early | closing | null
              "bookmakers_avg_early": 8.4, "bookmakers_avg_closing": 8.1}],
 "variables": [{"key": "injuries", "label": "Sakatlık", "status": "yok", "source": "API-Football",
                "detail": "API-Football: kaynak bu kurulumda denetlenmedi ya da yapılandırılmadı (...)."}],
 "sources": [...§1 sources...],          // status: active | unknown (denetlenmedi) | not_configured | suspended | blocked | ...
 "ingest_runs": [{"source": "football-data", "started_at": "...", "status": "ok", "stats": {...}}]}
```
`variables[].detail` ve `model_a.unavailable[].reason` aynı fonksiyonla, `sources[]` kayıtlarından üretilir; bir
erişim sorunu yalnızca bir toplayıcı onu `data_sources` tablosuna yazdıysa gösterilir.

## 9. Statik anlık görüntü (APK / sunucusuz mod)
`python -m futbol_analiz export-snapshot --out ./snapshot [--modes early,closing] [--leagues E0,T1] [--played 30] [--played-analyses 10] [--force]`
aşağıdaki dosyaları üretir; arayüz canlı API yoksa bunları okur:
```
snapshot/meta.json                    (§1, data_mode = "snapshot"; snapshot_stats: leagues, analyses, n_failed)
snapshot/leagues.json                 (§2)
snapshot/teams/{code}.json            (§3)
snapshot/matches/{code}.json          (§4, gelecek maçlar + lig başına son 30 oynanmış maç; arayüz status alanına göre süzer)
snapshot/analysis/{id}.json           (§5 erken mod: gelecek maçlar + lig başına son 10 oynanmış maç)
snapshot/analysis/{id}-closing.json   (§5 kapanış modu: aynı maçlar; gelecek maçta Model A + model_b_unavailable_reason)
snapshot/backtest.json                (§6)
snapshot/research.json                (§7, erken mod)
snapshot/research-closing.json        (§7, kapanış modu)
snapshot/data-quality.json            (§8)
```
Erken mod zorunludur. Çıktı önce geçici bir dizine yazılır; yalnızca başarıyla biterse eski anlık görüntünün yerine
geçer. Proje/depo kökü, ev dizini ve önceki bir anlık görüntü olmayan dolu dizinler (`--force` verilmedikçe) hedef
olarak reddedilir; analizlerin yarısından fazlası başarısız olursa anlık görüntü yazılmaz (çıkış kodu 2).

**Günlük veri paketi** ([GUNCELLEME.md](GUNCELLEME.md)): `python -m futbol_analiz pack-bundle --snapshot <anlık görüntü>
--out <yayın dizini>` (ya da tüm hattı çalıştıran `daily-update`) anlık görüntüyü uygulamanın indirdiği pakete çevirir.
Yayın dizini = `futbol-analiz-veri` dalının içeriği:
```
manifest.json                      (biçim 1; aşağıda)
bundles/fa-<DAMGA>.tar.gz          güncel paket + en çok bir önceki (DAMGA = generated_at, ör. 20261206T152959Z)
README.md                          dalın açıklaması (otomatik üretilir)
```
Paket, yukarıdaki dosyaların (aynı göreli yollarla) gzip'li POSIX ustar tar arşividir: yalnızca düzenli dosyalar,
yola göre sıralı, kip 0644, mtime = `generated_at`; aynı anlık görüntü → bayt bayt aynı paket. `meta.json`
(`data_mode = "snapshot"`) ve boş olmayan `leagues.json` zorunludur.
```json
{"format": 1, "kind": "futbol-analiz-veri", "version": "20261206T152959Z",
 "generated_at": "2026-12-06T15:29:59Z", "data_cutoff": "2026-12-04", "models_trained_at": "2026-12-06T15:27:20Z",
 "snapshot_stats": {"leagues": 38, "analyses": 1158, "n_failed": 0}, "min_app_version": "0.2.0",
 "bundle": {"path": "bundles/fa-20261206T152959Z.tar.gz", "size": 8647705, "sha256": "<64 onaltılık>",
            "files": 1240, "uncompressed_size": 42240000},
 "published_at": "2026-12-06T16:00:00Z", "pipeline": "daily",
 "app": null}
```
`bundle.path` manifest adresine göredir. Daha yeni veri = daha büyük `generated_at`. `pipeline`: `daily` (günlük hat)
ya da `full` (örneklem dışı tahminler ve geriye dönük test de yeniden üretildi). `app`: en yeni yayın anahtarlı APK
(`{"version", "url", "page", "sha256", "published_at"}`) ya da `null`. `min_app_version` yüklü uygulamadan yeniyse
uygulama paketi kurmaz. Yayındaki manifest daha yeni veri gösteriyorsa (`generated_at` ya da `data_cutoff` daha büyük)
`pack-bundle` yazmayı reddeder (`--force` hariç, çıkış kodu 2).
