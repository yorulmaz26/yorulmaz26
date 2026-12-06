"""Model B birleştiricisi ve walk-forward değerlendirmesi — tamamen SENTETİK veriyle (gerçek değildir)."""
import numpy as np
import pandas as pd

from futbol_analiz.backtest.walk_forward import conclusions, evaluate_mode, merge_sources, walk_forward_b
from futbol_analiz.model_b.combiner import ModelBCombiner, PoolModel1X2


def _softmax(z):
    z = z - z.max(axis=1, keepdims=True)
    e = np.exp(z)
    return e / e.sum(axis=1, keepdims=True)


def synthetic(n=12000, seed=0):
    rng = np.random.default_rng(seed)
    true_logit = rng.normal(0, 0.8, (n, 3)) + np.array([0.3, 0.0, -0.2])
    p_true = _softmax(true_logit)
    y = np.array([rng.choice(3, p=p) for p in p_true])
    noisy = lambda s: _softmax(true_logit + rng.normal(0, s, (n, 3)))
    pA, mkt, knn = noisy(0.9), noisy(0.25), _softmax(rng.normal(0, 0.5, (n, 3)))
    goals = rng.poisson(2.6, n)
    folds = np.repeat(np.arange(2010, 2022), n // 12)
    dates = pd.to_datetime([f"{f}-09-{1 + i % 27:02d}" for i, f in enumerate(folds)])
    a = pd.DataFrame({"match_id": np.arange(n), "fold": folds, "season": "x", "league_code": rng.choice(["E0", "T1"], n),
                      "match_date": dates, "y": y, "over25": (goals > 2).astype(float), "btts": rng.integers(0, 2, n).astype(float),
                      "pA_over25": np.full(n, 0.5), "pA_btts": np.full(n, 0.5)})
    for i, c in enumerate("HDA"):
        a[f"pA_{c}"] = pA[:, i]
    o = pd.DataFrame({"match_id": np.arange(n), "fold": folds, "mkt_O25": np.clip(0.5 + rng.normal(0, .05, n), .05, .95),
                      "knn_O25": np.full(n, 0.5), "knn_btts": np.full(n, 0.5), "pat_O25": 0.0})
    for i, c in enumerate("HDA"):
        o[f"mkt_{c}"] = mkt[:, i]
        o[f"knn_{c}"] = knn[:, i]
        o[f"pat_{c}"] = 0.0
    return a, o


def test_pool_learns_informative_source_weight():
    a, o = synthetic()
    df = merge_sources(a, o)
    m = PoolModel1X2(["model_a", "market", "knn"], use_patterns=False).fit(
        {"model_a": df[["pA_H", "pA_D", "pA_A"]].to_numpy(), "market": df[["mkt_H", "mkt_D", "mkt_A"]].to_numpy(),
         "knn": df[["knn_H", "knn_D", "knn_A"]].to_numpy()}, df["y"].to_numpy())
    w = m.weights
    assert w["market"] > w["model_a"] > w["knn"] - 1e-9
    assert w["knn"] < 0.15  # bilgisiz kaynak ~0 ağırlık


def test_walk_forward_uses_only_past_folds_and_evaluates():
    a, o = synthetic()
    df = merge_sources(a, o)
    preds, weights = walk_forward_b(df, first_eval_fold=2013)
    assert set(preds.merge(df[["match_id", "fold"]])["fold"]) == set(range(2013, 2022))
    assert all(w["n_train"] == (df["fold"] < w["fold"]).sum() for w in weights)
    ev = df.merge(preds, on="match_id")
    res = evaluate_mode(ev, "early", n_boot=100)
    r = res["results"][0]
    ll = {m["model"]: m["logloss"] for m in r["models"]}
    assert ll["B"] <= ll["A"] + 1e-3
    assert {c["metric"] for c in r["comparisons"]} == {"logloss", "brier", "rps"}
    assert any(x["variant"] == "no_knn" for x in res["ablation"])
    txt = conclusions(res)
    assert txt and all(isinstance(t, str) for t in txt)


def test_future_rows_do_not_change_past_predictions():
    a, o = synthetic()
    df = merge_sources(a, o)
    p1, _ = walk_forward_b(df, first_eval_fold=2013, last_fold=2015, variants=())
    df2 = df.copy()
    rng = np.random.default_rng(5)
    late = df2["fold"] >= 2016
    df2.loc[late, "y"] = rng.integers(0, 3, late.sum())
    p2, _ = walk_forward_b(df2, first_eval_fold=2013, last_fold=2015, variants=())
    pd.testing.assert_frame_equal(p1.reset_index(drop=True), p2.reset_index(drop=True))
