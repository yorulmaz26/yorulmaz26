"""Gol pazarları (Ü1.5/Ü3.5) ve kesin skor değerlendirmesi: sızıntı, IPF tutarlılığı ve rapor yapısı."""
from __future__ import annotations

import numpy as np
import pandas as pd

from futbol_analiz.backtest import goal_markets as gm
from futbol_analiz.backtest import walk_forward as wf
from futbol_analiz.model_a import dixon_coles as dc


def _frame(n_per_fold: int = 400, folds=(2018, 2019, 2020, 2021), seed: int = 0) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    rows = []
    mid = 0
    for f in folds:
        for lg in ("L1", "L2"):
            lam_h = rng.uniform(1.1, 1.9, n_per_fold)
            lam_a = rng.uniform(0.8, 1.4, n_per_fold)
            hg = rng.poisson(lam_h)
            ag = rng.poisson(lam_a)
            m = dc.score_matrix(lam_h, lam_a, np.zeros(n_per_fold))
            p = dc.outcome_probs(m)
            dates = pd.date_range(f"{f}-08-10", periods=n_per_fold, freq="D")
            for i in range(n_per_fold):
                mid += 1
                rows.append({"match_id": mid, "fold": f, "league_code": lg, "match_date": dates[i],
                             "fthg": float(hg[i]), "ftag": float(ag[i]),
                             "dc_lam_h": lam_h[i], "dc_lam_a": lam_a[i], "dc_rho": 0.0,
                             "pA_H": p[i, 0], "pA_D": p[i, 1], "pA_A": p[i, 2],
                             "pA_over25": float(dc.over_prob(m[i], 2.5)), "pA_btts": float(dc.btts_prob(m[i])),
                             # B: A'dan biraz farklı ama geçerli marjinaller
                             "pB_H": p[i, 0] * 0.98 + 0.01, "pB_D": p[i, 1] * 0.98 + 0.005,
                             "pB_A": p[i, 2] * 0.98 + 0.005,
                             "pB_over25": float(dc.over_prob(m[i], 2.5)), "pB_btts": float(dc.btts_prob(m[i]))})
    return pd.DataFrame(rows)


def test_baseline_uses_only_prior_folds():
    df = _frame()
    ev = df[df["fold"] == 2020].reset_index(drop=True)
    b1 = gm.baseline_matrices(ev, df)
    # aynı ve sonraki katmanların sonuçlarını bozmak tabanı DEĞİŞTİRMEMELİ
    df2 = df.copy()
    late = df2["fold"] >= 2020
    df2.loc[late, "fthg"] = 9.0
    df2.loc[late, "ftag"] = 0.0
    b2 = gm.baseline_matrices(ev, df2)
    assert np.allclose(b1, b2)
    # önceki katmanı değiştirmek ise değiştirmeli
    df3 = df.copy()
    df3.loc[df3["fold"] == 2019, "fthg"] = 9.0
    assert not np.allclose(b1, gm.baseline_matrices(ev, df3))
    assert np.allclose(b1.sum(axis=(1, 2)), 1.0)


def test_model_matrices_match_marginals():
    df = _frame(n_per_fold=50)
    mats = gm.model_matrices(df)
    for k, cols, o25, bt in (("A", ["pA_H", "pA_D", "pA_A"], "pA_over25", "pA_btts"),
                             ("B", ["pB_H", "pB_D", "pB_A"], "pB_over25", "pB_btts")):
        m = mats[k]
        assert np.allclose(dc.outcome_probs(m), df[cols].to_numpy(), atol=1e-6)
        assert np.allclose(dc.over_prob(m, 2.5), df[o25].to_numpy(), atol=1e-6)
        assert np.allclose(dc.btts_prob(m), df[bt].to_numpy(), atol=1e-6)
    assert np.allclose(mats["DC"].sum(axis=(1, 2)), 1.0)


def test_evaluate_structure_and_holm():
    df = _frame()
    ev = df[df["fold"] >= 2019].reset_index(drop=True)
    res = gm.evaluate(ev, df, "early", "Erken analiz", wf.period_of, n_boot=50)
    assert res is not None and res["n"] == len(ev)
    assert [m["market"] for m in res["markets"]] == ["OU15", "OU35", "SCORE"]
    for m in res["markets"]:
        assert {x["model"] for x in m["models"]} == {"A", "B", "DC", "TABAN"}
        assert {(c["a"], c["b"]) for c in m["comparisons"]} == set(gm.COMPARISONS)
    score = res["markets"][2]
    a = next(x for x in score["models"] if x["model"] == "A")
    assert 0 < a["top1_accuracy"] < 1 and a["top3_hit"] >= a["top1_accuracy"]
    # A = DC burada (ρ = 0, marjinaller DC'den): IPF matrisi DC ile aynı olmalı
    assert abs(a["logloss"] - next(x for x in score["models"] if x["model"] == "DC")["logloss"]) < 1e-6
    # aşırı güven ölçüsü ve hücre bazında kalibrasyon (A, B)
    assert set(a["top1_gap"]) == {"diff", "ci", "p_value"}
    assert abs(a["top1_gap"]["diff"] - (a["mean_top1_p"] - a["top1_accuracy"])) < 1e-9
    for k in ("A", "B"):
        cells = score["cells"][k]
        assert 0 < len(cells) <= gm.CELL_TOP
        freqs = [c["obs"] for c in cells]
        assert freqs == sorted(freqs, reverse=True)  # en sık skorlar
        assert all(abs(c["diff"] - (c["mean_pred"] - c["obs"])) < 1e-9 for c in cells)
    # quantile kovaları: tek kovaya yığılma yok
    assert len(score["calibration"]["A"]) >= 5
    gm.annotate([res])
    assert all("p_holm" in c and c["verdict"] for m in res["markets"] for c in m["comparisons"])
    txt = gm.conclusions([res])
    assert len(txt) == 3 and all(t.startswith("Erken analiz") for t in txt)


def test_scores_above_grid_are_clipped_and_counted():
    df = _frame(n_per_fold=100)  # 3 katman × 2 lig × 100 ≥ 500 (değerlendirme alt sınırı)
    df.loc[df.index[-3:], "fthg"] = 15.0
    ev = df[df["fold"] >= 2019].reset_index(drop=True)
    res = gm.evaluate(ev, df, "early", "Erken analiz", wf.period_of, n_boot=20)
    assert res["markets"][2]["n_clipped"] == 3
    assert all(np.isfinite(x["logloss"]) for x in res["markets"][2]["models"])
