"""kNN benzer maç motoru: gelecek/kendisi sızıntısı yok (SENTETİK veri)."""
import numpy as np
import pandas as pd
import pytest

from futbol_analiz.features.elo import compute_elo
from futbol_analiz.odds.profiles import attach_outcomes, build_profiles
from futbol_analiz.odds.similarity import (
    KnnConfig,
    KnnEngine,
    knn_oos,
    select_knn_config,
)

from .synth import make_dataset

GRID = {"metric": ["euclid", "mahalanobis", "hellinger"], "prob_weight": [1.0], "k": [20, 60], "alpha": [0.0, 50.0],
        "kernel": ["uniform", "tricube"], "alpha_aux": [10.0, 100.0]}


@pytest.fixture(scope="module")
def prof():
    ds = make_dataset(seed=2)
    pr = build_profiles(ds.matches, ds.odds, compute_elo(ds.matches), "early")
    return attach_outcomes(pr, ds.matches)


@pytest.mark.parametrize("metric", ["euclid", "mahalanobis", "hellinger"])
def test_neighbors_only_before_month_start(prof, metric):
    eng = KnnEngine(prof, "early", KnnConfig(metric=metric, k=30))
    res = eng.run("2011-07-01", "2012-07-01", keep_neighbors=True)
    assert len(res.frame) > 500
    dates = eng.df.set_index("match_id")["match_date"]
    status = eng.df.set_index("match_id")["y"]
    for mid, (nb, d) in res.neighbors.items():
        t = pd.Timestamp(dates[mid])
        ms = pd.Timestamp(year=t.year, month=t.month, day=1)
        nd = pd.to_datetime(dates.loc[nb].to_numpy())
        assert mid not in set(nb.tolist())
        assert (nd < ms).all()
        assert status.loc[nb].notna().all()  # yalnızca oynanmış maçlar
        assert np.all(np.diff(d) >= -1e-12)


def test_future_rows_do_not_change_past_outputs(prof):
    cfg = KnnConfig(metric="hellinger", k=40, alpha=25)
    a = knn_oos(prof, "early", cfg, 2011, 2011)
    p2 = prof.copy()
    fut = pd.to_datetime(p2["match_date"]) >= pd.Timestamp("2012-07-01")
    rng = np.random.default_rng(0)
    for c in ("p_H", "p_D", "p_A", "margin", "elo_diff"):
        p2.loc[fut, c] = rng.permutation(p2.loc[fut, c].to_numpy())
    p2.loc[fut, "y"] = 2.0
    p2.loc[fut, ["hit_H", "hit_D", "hit_A"]] = [0.0, 0.0, 1.0]
    b = knn_oos(p2, "early", cfg, 2011, 2011)
    num = a.select_dtypes(include=[np.number]).columns
    pd.testing.assert_frame_equal(a[num].reset_index(drop=True), b[num].reset_index(drop=True))


def test_target_outcome_not_used(prof):
    cfg = KnnConfig(metric="euclid", k=40, alpha=25)
    a = knn_oos(prof, "early", cfg, 2011, 2011)
    p2 = prof.copy()
    tgt = (pd.to_datetime(p2["match_date"]) >= pd.Timestamp("2012-03-01")) & \
          (pd.to_datetime(p2["match_date"]) < pd.Timestamp("2012-04-01"))
    p2.loc[tgt, "y"] = 1.0
    b = knn_oos(p2, "early", cfg, 2011, 2011)
    sel = a["match_id"].isin(p2.loc[tgt, "match_id"])
    cols = ["knn_H", "knn_D", "knn_A", "knn_eff_n"]
    assert np.allclose(a.loc[sel, cols].to_numpy(), b.loc[sel, cols].to_numpy())


def test_outputs_valid_distributions(prof):
    f = knn_oos(prof, "early", KnnConfig(metric="mahalanobis", k=50, alpha=20), 2011, 2012)
    P = f[["knn_H", "knn_D", "knn_A"]].to_numpy()
    assert np.allclose(P.sum(axis=1), 1) and (P > 0).all()
    assert ((f["knn_O25"] > 0) & (f["knn_O25"] < 1)).all()
    assert (f["knn_eff_n"] > 1).all()
    assert set(f["fold"].unique()) == {2011, 2012}


def test_neighbors_for_respects_cutoff(prof):
    eng = KnnEngine(prof, "early", KnnConfig(k=25))
    mid = int(prof.loc[pd.to_datetime(prof["match_date"]) >= pd.Timestamp("2013-03-10"), "match_id"].iloc[0])
    r = eng.neighbors_for(mid)
    nd = pd.to_datetime(eng.df["match_date"].to_numpy()[r["neighbors"]])
    assert (nd < pd.Timestamp("2013-03-01")).all()
    r2 = eng.neighbors_for(mid, cutoff="2012-01-01")
    nd2 = pd.to_datetime(eng.df["match_date"].to_numpy()[r2["neighbors"]])
    assert (nd2 < pd.Timestamp("2012-01-01")).all()


def test_select_knn_config_picks_min_logloss(prof):
    sel = select_knn_config(prof, "early", "2010-07-01", "2011-07-01", grid=GRID)
    best = min((r for r in sel["table"] if r["n"] == sel["n"]), key=lambda r: r["logloss"])
    assert sel["config"]["metric"] == best["metric"] and sel["config"]["k"] == best["k"]
    assert sel["market_logloss"] is not None and sel["n"] > 100
    assert {"alpha_o25", "alpha_btts"} <= set(sel["config"])
