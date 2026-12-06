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
`status` varsayılanı `upcoming`. Oynanmış maçlar tarih azalan, gelecek maçlar artan sıradadır.
```json
[{"id": 123456, "league_code": "T1", "league_name": "Süper Lig", "country": "Türkiye", "season": "2026/27",
  "date": "2026-12-07", "kickoff_utc": "2026-12-07T16:00:00Z",
  "home": {"id": 101, "name": "Galatasaray"}, "away": {"id": 102, "name": "Fenerbahce"},
  "status": "scheduled", "score": null,          // oynanmışsa {"home": 2, "away": 1, "ht_home": 1, "ht_away": 0}
  "has_odds": true, "has_analysis": true}]
```

## 5. `GET /api/matches/{id}/analysis?mode=early|closing`
Ana analiz yükü. Oynanmış bir maç istenirse analiz **o maçın analiz anındaki** veriyle yeniden üretilir
(sonuç yalnızca karşılaştırma için `match.score` alanında gösterilir).

```json
{
  "match": { ...§4 maç nesnesi... },
  "generated_at": "2026-12-06T12:00:00Z",
  "data_cutoff": "2026-12-04",
  "analysis_mode": "early",
  "mode_note": "Erken analiz: yalnızca erken oranlar kullanıldı (kapanış oranı henüz yok).",

  "model_a": {
    "probs": {"home": 0.47, "draw": 0.27, "away": 0.26},
    "markets": {"over_1_5": 0.76, "over_2_5": 0.52, "over_3_5": 0.29, "btts_yes": 0.54},
    "expected_goals": {"home": 1.55, "away": 1.12},
    "top_scores": [{"score": "1-1", "home": 1, "away": 1, "p": 0.12}],   // en olası 10 skor
    "score_matrix": [[0.07, 0.06, ...], ...],   // satır = ev golü 0..6, sütun = deplasman golü 0..6
    "components": [
      {"key": "poisson", "label": "Poisson", "probs": {"home": .., "draw": .., "away": ..}},
      {"key": "dixon_coles", "label": "Dixon-Coles", "probs": {...}, "extra": {"rho": -0.08, "lambda_home": 1.5, "lambda_away": 1.1}},
      {"key": "lightgbm", "label": "LightGBM", "probs": {...}}
    ],
    "stacking": {"method": "Çok sınıflı lojistik stacking + sıcaklık ölçekleme",
                 "trained_on": "2008/09–2025/26 örneklem dışı tahminleri", "n_train": 98000,
                 "weights": [{"component": "dixon_coles", "label": "Dixon-Coles", "weight": 0.41}]},
    "uncertainty": {"level": "orta",           // düşük | orta | yüksek
                    "entropy": 1.05, "component_spread": 0.04,
                    "intervals": {"home": [0.41, 0.53], "draw": [0.23, 0.31], "away": [0.21, 0.31]},
                    "notes": ["Deplasman takımı bu ligde 12 maç oynamış (yeni yükselen)."]},
    "team_stats": {
      "home": {"name": "Galatasaray", "elo": 1712.4, "elo_rank_in_league": 1,
               "rest_days": 4, "matches_last_14d": 3, "matches_last_30d": 5,
               "windows": [
                 {"window": "last5", "label": "Son 5", "n": 5, "w": 4, "d": 1, "l": 0, "points_avg": 2.6,
                  "gf_avg": 2.2, "ga_avg": 0.6, "xg_for_avg": 1.9, "xg_against_avg": 0.8,
                  "xg_kind": "gercek",       // gercek | sut_tabanli | yok
                  "shots_avg": 16.2, "sot_avg": 6.0}
                 // last10, last20, venue10 ("İç sahada son 10" / "Deplasmanda son 10")
               ],
               "form_string": "GGBGG",       // G=galibiyet, B=beraberlik, M=mağlubiyet (en yeni sağda)
               "trend": {"points_5_vs_20": 0.4, "label": "yükselişte"}},
      "away": {...}
    },
    "h2h": {"n": 6, "home_wins": 3, "draws": 2, "away_wins": 1, "goals_avg": 2.5,
            "matches": [{"date": "2026-04-12", "home": "...", "away": "...", "score": "2-1"}]},
    "style_matchup": [{"key": "shot_volume", "label": "Şut hacmi eşleşmesi", "value": 0.8, "note": "..."}],
    "features_used": [{"key": "elo_diff", "label": "Elo farkı", "value": 85.2}],
    "unavailable": [
      {"key": "injuries", "label": "Sakatlık / cezalı oyuncular", "reason": "Kaynak erişilemedi: API-Football hesabı askıda"},
      {"key": "lineups", "label": "İlk 11 ve oyuncu performansı", "reason": "..."},
      {"key": "weather", "label": "Hava durumu / saha koşulu", "reason": "..."}
    ]
  },

  "model_b": {
    "probs": {"home": 0.45, "draw": 0.28, "away": 0.27},
    "markets": {"over_2_5": 0.50, "btts_yes": 0.53, "over_1_5": 0.75, "over_3_5": 0.28},
    "expected_goals": {"home": 1.5, "away": 1.15},
    "top_scores": [...], "score_matrix": [[...]],
    "sources": [
      {"key": "model_a", "label": "Model A (istatistik)", "probs": {...}, "weight": 0.31},
      {"key": "market", "label": "Piyasa (marjsız)", "probs": {...}, "weight": 0.58},
      {"key": "knn", "label": "Benzer tarihsel maçlar", "probs": {...}, "weight": 0.07},
      {"key": "patterns", "label": "Doğrulanmış oran örüntüleri", "probs": null, "weight": 0.04, "n_active": 1}
    ],
    "combiner": {"method": "Çok sınıflı lojistik birleştirici (öğrenilmiş)", "trained_on": "2012/13–2025/26",
                 "n_train": 64000, "note": "Ağırlıklar örneklem dışı tahminlerden öğrenildi."},
    "market": {
      "phase": "early",
      "consensus": {"bookmaker": "AVG", "method": "shin", "method_label": "Shin", "overround": 0.052,
                    "probs": {"home": .., "draw": .., "away": ..}},
      "methods": [{"method": "multiplicative", "label": "Çarpımsal", "probs": {...}}],
      "bookmakers": [{"code": "B365", "name": "Bet365", "phase": "early", "captured_at": null,
                      "odds": {"home": 2.05, "draw": 3.4, "away": 3.6}, "overround": 0.054,
                      "fair": {"home": .., "draw": .., "away": ..}}],
      "ou25": {"odds": {"over": 1.9, "under": 1.95}, "probs": {"over": 0.51, "under": 0.49}, "bookmaker": "AVG"},
      "profile": [{"key": "fav_prob", "label": "Favori olasılığı", "value": 0.47}]
    },
    "odds_history": {
      "note": "Geçmiş maçlarda yalnızca erken ve kapanış noktaları vardır.",
      "series": [{"bookmaker": "AVG", "name": "Piyasa ortalaması",
                  "points": [{"label": "Erken", "phase": "early", "captured_at": null, "home": 2.1, "draw": 3.4, "away": 3.5},
                             {"label": "Kapanış", "phase": "closing", "captured_at": null, "home": 2.0, "draw": 3.5, "away": 3.7}]}]
    },
    "similar": {
      "n_candidates": 150000, "k": 200, "metric": "mahalanobis", "metric_label": "Mahalanobis",
      "effective_n": 143.2, "mean_distance": 0.41,
      "outcome_dist": {"home": 0.47, "draw": 0.27, "away": 0.26},
      "outcome_ci": {"home": [0.40, 0.54], "draw": [0.21, 0.33], "away": [0.20, 0.32]},
      "implied_dist": {"home": 0.46, "draw": 0.27, "away": 0.27},
      "smoothed": {"home": .., "draw": .., "away": ..},
      "deviation_test": {"chi2": 1.2, "p_value": 0.55, "significant": false,
                         "text": "Benzer maçların sonuçları, kendi oranlarının ima ettiğinden anlamlı biçimde sapmıyor."},
      "over25_rate": 0.49, "btts_rate": 0.51,
      "score_dist": [{"score": "1-1", "p": 0.11}],
      "matches": [{"id": 9876, "date": "2019-03-02", "league_code": "SP1", "season": "2018/19",
                   "home": "...", "away": "...", "odds": {"home": 2.05, "draw": 3.3, "away": 3.7},
                   "closing_odds": null, "score": "1-0", "result": "H", "distance": 0.12}]  // en yakın 25
    },
    "cluster": {"id": 4, "label": "Hafif ev sahibi favorisi", "n": 21000,
                "outcome_dist": {...}, "implied_dist": {...}},
    "patterns": [
      {"key": "move_home_strong_drop|outcome=H", "description": "Ev sahibi oranı erken→kapanış belirgin düştü",
       "outcome": "H", "n_discovery": 2400, "observed_rate": 0.55, "expected_rate": 0.52, "effect": 0.03,
       "q_value": 0.01, "holdout": {"n": 900, "effect": 0.025, "p_value": 0.03},
       "status": "dogrulandi", "status_label": "Doğrulandı", "applies": true}
    ],
    "explanation": ["Piyasa olasılıkları birleştiricide en yüksek ağırlığı aldı.", "..."]
  },

  "comparison": {
    "diff": {"home": -0.02, "draw": 0.01, "away": 0.01},          // B − A (olasılık farkı)
    "markets_diff": {"over_2_5": -0.02, "btts_yes": -0.01},
    "max_abs_diff": 0.02,
    "agreement": "yüksek",                                         // yüksek | orta | düşük
    "summary": "İki model aynı sonucu en olası görüyor; fark 2 puanın altında."
  },
  "data_quality": {
    "score": 78, "level": "iyi",                                   // iyi | orta | zayıf
    "items": [{"key": "history", "label": "Takım geçmişi", "status": "ok", "detail": "Ev: 412 maç, Dep: 398 maç"},
              {"key": "odds", "label": "Oranlar", "status": "ok", "detail": "9 şirket, erken"},
              {"key": "xg", "label": "xG", "status": "kismi", "detail": "Yalnızca 2026/27 sezonunda gerçek xG"},
              {"key": "injuries", "label": "Sakatlık", "status": "yok", "detail": "..."}]
  },
  "disclaimer": "..."
}
```
`model_b` alanı, maçın hiç oranı yoksa `null` olur ve `model_b_unavailable_reason` metni verilir.

## 6. `GET /api/backtest/summary`
```json
{
  "run_id": 3, "created_at": "...", "status": "ok",
  "config": {"test_seasons": ["2015/16", "..."], "leagues": ["E0", "..."], "modes": ["early", "closing"]},
  "results": [
    {"mode": "early", "market": "1X2", "period": "2015/16–2026/27", "n": 52000,
     "models": [{"model": "A", "label": "Model A", "n": 52000, "brier": 0.585, "logloss": 0.99, "rps": 0.205,
                 "accuracy": 0.50, "ece": 0.012},
                {"model": "B", ...}, {"model": "MARKET", "label": "Piyasa referansı", ...}],
     "comparisons": [{"a": "B", "b": "A", "metric": "logloss", "diff": -0.012, "ci": [-0.015, -0.009],
                      "p_value": 0.0001, "verdict": "B daha iyi"}]}
  ],
  "calibration": [{"mode": "early", "model": "A", "market": "1X2", "outcome": "home",
                   "bins": [{"lo": 0.0, "hi": 0.1, "n": 900, "mean_pred": 0.07, "obs": 0.08, "ci": [0.06, 0.10]}]}],
  "by_league": [{"league_code": "T1", "mode": "early", "n": 2300, "A": {"logloss": ..}, "B": {...}, "MARKET": {...}}],
  "by_season": [{"season": "2024/25", "mode": "early", "A": {...}, "B": {...}, "MARKET": {...}}],
  "ablation": [{"mode": "early", "variant": "B_without_knn", "label": "B (kNN olmadan)", "logloss": .., "diff_vs_B": ..}],
  "combiner_weights": [{"mode": "early", "season": "2024/25", "weights": {"model_a": .., "market": .., "knn": .., "patterns": ..}}],
  "conclusion": ["Erken modda Model B, Model A'ya göre log-loss'u 0,012 düşürdü (GA %95: −0,015 … −0,009).",
                 "Model B'nin piyasa referansına göre farkı anlamlı değil (GA: −0,001 … 0,002)."]
}
```

## 7. `GET /api/research/summary`
```json
{
  "run_id": 2, "created_at": "...",
  "periods": {"discovery": ["2005-07-01", "2021-06-30"], "holdout": ["2021-07-01", "2024-06-30"]},
  "margin_methods": [{"method": "shin", "label": "Shin", "logloss": 0.982, "n": 120000, "chosen": true}],
  "analyses": [
    {"code": "B1", "title": "Oran aralıklarına göre sonuç dağılımı",
     "question": "...", "method": "...",
     "table": {"columns": [{"key": "bin", "label": "Ev olasılığı aralığı"}, {"key": "n", "label": "Maç"}],
               "rows": [{"bin": "0.40–0.45", "n": 8000}]},
     "chart": {"type": "calibration", "series": [{"name": "Ev", "points": [{"x": 0.42, "y": 0.43, "lo": .., "hi": ..}]}]},
     "tests": [{"name": "Poisson-binom z", "statistic": 1.2, "p_value": 0.23, "q_value": 0.6}],
     "finding": "Ev sahibi olasılığı aralıklarında gözlenen sıklıklar piyasa olasılıklarıyla uyumlu; ..."}
  ],
  "multiple_testing": {"n_tests": 4200, "method": "Benjamini–Hochberg", "alpha": 0.05,
                       "n_significant_discovery": 35, "n_validated": 6, "n_failed_validation": 29,
                       "expected_false_discoveries": 1.75},
  "patterns": [ ...§5 örüntü nesneleri (applies alanı olmadan)... ]
}
```

## 8. `GET /api/data-quality`
```json
{"leagues": [{"code": "T1", "name": "Süper Lig", "seasons": 22, "matches": 6400,
              "with_stats": 0.95, "with_xg": 0.02, "with_early_odds": 0.99, "with_closing_odds": 0.33,
              "bookmakers_avg": 8.4}],
 "variables": [{"key": "injuries", "label": "Sakatlık", "status": "yok", "source": "API-Football", "detail": "..."}],
 "sources": [...§1 sources...],
 "ingest_runs": [{"source": "football-data", "started_at": "...", "status": "ok", "stats": {...}}]}
```

## 9. Statik anlık görüntü (APK / sunucusuz mod)
`export-snapshot` komutu aşağıdaki dosyaları üretir; arayüz canlı API yoksa bunları okur:
```
snapshot/meta.json                 (§1, data_mode = "snapshot")
snapshot/leagues.json              (§2)
snapshot/teams/{code}.json         (§3)
snapshot/matches/{code}.json       (§4, yalnızca gelecek maçlar + son 30 oynanmış maç)
snapshot/analysis/{id}.json        (§5, yalnızca gelecek maçlar)
snapshot/backtest.json             (§6)
snapshot/research.json             (§7)
snapshot/data-quality.json         (§8)
```
