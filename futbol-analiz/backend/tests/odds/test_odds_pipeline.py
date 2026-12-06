"""Uçtan uca hat (SENTETİK veri): araştırma sözlüğü, OOS sütunları, canlı artefakt ve rapor blokları."""
import json

import numpy as np
import pandas as pd
import pytest

from futbol_analiz.config import Settings, get_settings, set_settings
from futbol_analiz.features.elo import compute_elo
from futbol_analiz.odds import pipeline as P
from futbol_analiz.odds import report as R

from .synth import make_dataset, odds_long_for

GRID = {"metric": ["euclid", "hellinger"], "prob_weight": [1.0], "k": [20, 50], "alpha": [0.0, 50.0],
        "kernel": ["tricube"], "alpha_aux": [10.0, 100.0]}
REQUIRED_OOS = ["match_id", "fold", "mkt_H", "mkt_D", "mkt_A", "mkt_overround", "mkt_bk", "mkt_method", "mkt_O25",
                "knn_H", "knn_D", "knn_A", "knn_raw_H", "knn_raw_D", "knn_raw_A", "knn_eff_n", "knn_mean_dist",
                "knn_O25", "knn_btts", "pat_H", "pat_D", "pat_A", "pat_O25", "n_active_patterns"]


@pytest.fixture(scope="module")
def ds():
    return make_dataset(seed=4)


@pytest.fixture(scope="module")
def elo(ds):
    return compute_elo(ds.matches)


@pytest.fixture(scope="module")
def tmp_settings(tmp_path_factory):
    old = get_settings()
    d = tmp_path_factory.mktemp("odds_art")
    set_settings(Settings(database_url="sqlite://", data_dir=d))
    yield d
    set_settings(old)


@pytest.fixture(scope="module")
def bk1x2(ds):
    rows = []
    for phase in ("early", "closing"):
        for bk in ("AVG", "PS", "B365", "MAX"):
            cols = [f"{phase}_{bk}_{s}" for s in "HDA"]
            sub = ds.odds[["match_id"] + cols].dropna()
            rows.append(pd.DataFrame({"match_id": sub["match_id"], "bk": bk, "bk_kind": "bookmaker", "phase": phase,
                                      "o1": sub[cols[0]], "ox": sub[cols[1]], "o2": sub[cols[2]]}))
    return pd.concat(rows, ignore_index=True)


@pytest.mark.parametrize("mode", ["early", "closing"])
def test_research_dictionary(ds, elo, bk1x2, mode, tmp_settings):
    prep = P.prepare(ds, elo, mode)
    res = P.run_research(ds, elo, mode, "2012-07-01", "2014-07-01", prepared=prep, write=True, write_db=False,
                         bk1x2=bk1x2)
    assert [a["code"] for a in res["analyses"]] == [f"B{i}" for i in range(1, 10)]
    for a in res["analyses"]:
        assert {"code", "title", "question", "method", "table", "tests", "finding"} <= set(a)
        assert isinstance(a["finding"], str) and len(a["finding"]) > 10
        assert {"columns", "rows"} <= set(a["table"])
    avail = {a["code"]: a["available"] for a in res["analyses"]}
    if mode == "early":
        assert not avail["B4"] and not avail["B5"] and not avail["B7"]
    else:
        assert avail["B4"] and avail["B7"]
    mt = res["multiple_testing"]
    assert mt["method"] == "Benjamini–Hochberg" and mt["n_tests"] > 0
    assert res["periods"]["discovery"][1] == "2012-06-30" and res["periods"]["holdout"] == ["2012-07-01", "2014-06-30"]
    assert res["margin_methods"] and sum(m["chosen"] for m in res["margin_methods"]) == 1
    assert len(res["null_check"]) == 2
    # JSON dosyası geçerli
    js = json.loads((tmp_settings / "artifacts" / f"research_{mode}.json").read_text(encoding="utf-8"))
    assert js["mode"] == mode


def test_oos_columns_and_folds(ds, elo, tmp_settings):
    df = P.generate_odds_oos(ds, elo, "early", 2011, 2013, write=True, knn_grid=GRID)
    for c in REQUIRED_OOS:
        assert c in df.columns, c
    assert set(df["fold"].unique()) == {2011, 2012, 2013}
    assert df["match_id"].is_unique
    played = df[df["y"].notna()]
    assert played["knn_H"].notna().mean() > 0.95
    assert np.allclose(played[["mkt_H", "mkt_D", "mkt_A"]].sum(axis=1), 1)
    assert (df["mkt_method"].dropna().isin(["multiplicative", "additive", "shin", "power", "odds_ratio"])).all()
    meta = json.loads((tmp_settings / "artifacts" / "odds_oos_early_meta.json").read_text(encoding="utf-8"))
    assert meta["knn"]["config"]["metric"] in ("euclid", "hellinger")
    assert "market_logloss" in meta["evaluation"]
    # her katmanın kNN indeksi katmandan önce / aynı ayın başından önce
    assert (pd.to_datetime(df["knn_index_month"]) <= pd.to_datetime(df["match_date"])).all()


def test_live_and_report_blocks(ds, elo, tmp_settings):
    meta = P.fit_live(ds, elo, "early", as_of="2014-06-20")
    assert meta["n_profiles"] > 1000
    R.clear_cache()
    live = R.LiveOdds.load("early")
    played_id = int(ds.matches.loc[(ds.matches["status"] == "played") &
                                   (ds.matches["league_code"] == "E0"), "match_id"].iloc[-50])
    sched_id = int(ds.matches.loc[(ds.matches["status"] == "scheduled") &
                                  (ds.matches["league_code"] != "BRA"), "match_id"].iloc[0])
    for mid in (played_id, sched_id):
        ol = odds_long_for(ds, mid)
        blk = R.build_model_b_odds(mid, "early", live, ol)
        assert blk["unavailable_reason"] is None
        mk = blk["market"]
        assert mk["phase"] == "early" and len(mk["methods"]) == 5
        assert all(b["phase"] != "closing" for b in mk["bookmakers"])  # erken modda kapanış gösterilmez
        assert all(p["phase"] != "closing" for s in blk["odds_history"]["series"] for p in s["points"])
        sim = blk["similar"]
        assert sim["k"] > 0 and len(sim["matches"]) <= 25
        cut = pd.Timestamp(sim["index_cutoff"])
        md = pd.Timestamp(ds.matches.set_index("match_id").loc[mid, "match_date"])
        assert cut <= md
        assert all(pd.Timestamp(m["date"]) < cut for m in sim["matches"])
        assert abs(sum(sim["smoothed"].values()) - 1) < 1e-6
        assert blk["cluster"]["label"]
        # küme merkezleri maçın analiz anından önceki profillerle kurulmuş olmalı (zaman içinde nokta)
        assert pd.Timestamp(blk["cluster"]["fit_end"]) <= md
        if mid == played_id:
            fy = md.year if md.month >= 7 else md.year - 1
            assert pd.Timestamp(blk["cluster"]["fit_end"]) <= pd.Timestamp(f"{fy}-07-01")
        assert isinstance(blk["patterns"], list)
    # kapanış modu canlı artefaktı yokken / planlanmış maç için kapanış analizi yok
    P.fit_live(ds, elo, "closing", as_of="2014-06-20")
    R.clear_cache()
    blk = R.build_model_b_odds(sched_id, "closing", None, odds_long_for(ds, sched_id))
    assert blk["market"] is None and blk["unavailable_reason"]


def test_cli_wrappers_accept_mode_keyword(ds, elo, tmp_settings, monkeypatch):
    """cli.py bu fonksiyonları `mode=m` ile çağırır (SENTETİK veri)."""
    monkeypatch.setattr(P, "load_inputs", lambda engine=None: (ds, elo))
    out = P.run_odds_live(mode="early", as_of="2014-06-20")
    assert list(out) == ["early"] and out["early"]["n_profiles"] > 1000
    out = P.run_odds_oos(mode="closing", first_fold=2013, last_fold=2013)
    assert list(out) == ["closing"] and out["closing"]["rows"] > 0
    assert P._modes(None, None) == ["early", "closing"]


def test_logit_fit_cluster_robust_se():
    """B9: bir maçın H/D/A satırları bağımsız değildir; küme-dayanıklı SH bağımsızlık varsayımından farklı
    hesaplanır ve sıfır altında eğim ≈ 1 (SENTETİK)."""
    from futbol_analiz.odds.research import _logit_fit
    rng = np.random.default_rng(0)
    n = 20000
    P = rng.dirichlet([4, 3, 3], n)
    y = (rng.random(n)[:, None] > np.cumsum(P, axis=1)[:, :2]).sum(axis=1)
    H = np.eye(3)[y]
    g = np.repeat(np.arange(n), 3)
    naive = _logit_fit(P.ravel(), H.ravel())
    rob = _logit_fit(P.ravel(), H.ravel(), groups=g)
    assert rob["slope"] == pytest.approx(naive["slope"])
    assert abs(rob["slope"] - 1) < 4 * rob["slope_se"]
    assert rob["se_kind"] == "kume_dayanikli" and rob["slope_se"] != pytest.approx(naive["slope_se"], rel=0.05)
