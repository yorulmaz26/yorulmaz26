"""Model A hattı: OOS sızıntı testi, sütun/olasılık denetimleri, canlı tahmin bloğu — SENTETİK veriyle."""
from __future__ import annotations

import numpy as np
import pandas as pd
import pytest
from sqlalchemy import create_engine

from futbol_analiz.config import Settings, set_settings
from futbol_analiz.features.builder import build_features
from futbol_analiz.features.elo import EloParams
from futbol_analiz.model_a import pipeline as P
from tests.model_a.synth import make_matches, perturb_after

ELO = EloParams(k=18, home_adv=25, season_regress=0.0, tier_gap=180)
HYPER = {"xi": 0.002, "window_days": 1095, "l2": 1.0, "min_train": 60}
LGB = {"min_data_in_leaf": 20}
CUTOFF = pd.Timestamp("2010-02-01")  # katman 2009'un ortası: stacker (2008 OOS ile) ve LightGBM (<2009) sabit


@pytest.fixture(scope="module", autouse=True)
def _settings(tmp_path_factory):
    set_settings(Settings(data_dir=tmp_path_factory.mktemp("fa_data")))
    old = (P.MIN_STACK_ROWS, P.MIN_LGB_TRAIN)
    P.MIN_STACK_ROWS, P.MIN_LGB_TRAIN = 100, 200
    yield
    P.MIN_STACK_ROWS, P.MIN_LGB_TRAIN = old
    set_settings(Settings())


@pytest.fixture(scope="module")
def synth():
    return make_matches(seasons=tuple(range(2005, 2012)), n_teams=12, seed=11)


@pytest.fixture(scope="module")
def run(synth):
    f = build_features(synth, elo_params=ELO)
    oos, rep, base = P.generate_oos(synth, f, 2008, 2011, dc_hyper=HYPER, lgb_params=LGB, n_jobs=1,
                                    unc_samples=16, write=False, verbose=False, return_extras=True)
    return f, oos, rep, base


def test_oos_columns_and_probabilities(run):
    f, oos, rep, base = run
    need = ["match_id", "fold", "season", "league_code", "match_date", "y", "over25", "btts",
            *[f"comp_{c}_{k}" for c in ("poisson", "dc", "lgb") for k in "HDA"], "dc_lam_h", "dc_lam_a", "dc_rho",
            "dc_over25", "dc_btts", "lgb_over25", "lgb_btts", "pA_H", "pA_D", "pA_A", "pA_over25", "pA_btts",
            "unc_lo_H", "unc_hi_H", "unc_entropy", "unc_spread", "unc_level"]
    assert not [c for c in need if c not in oos.columns]
    assert oos["match_id"].is_unique
    assert set(oos["fold"]) == {2008, 2009, 2010, 2011}
    # ilk katmanda stacker yok
    assert oos.loc[oos["fold"] == 2008, "pA_H"].isna().all()
    later = oos[oos["fold"] > 2008]
    assert later["pA_H"].notna().all()
    for pref in ("pA", "comp_lgb", "comp_dc", "comp_poisson"):
        p = later[[f"{pref}_{k}" for k in "HDA"]].to_numpy(float)
        ok = np.isfinite(p).all(axis=1)
        assert np.allclose(p[ok].sum(axis=1), 1.0, atol=1e-6)
    assert ((later["pA_over25"] > 0) & (later["pA_over25"] < 1)).all()
    lo, hi = later["unc_lo_H"].to_numpy(), later["unc_hi_H"].to_numpy()
    assert (lo <= later["pA_H"] + 0.05).all() and (hi >= lo).all()
    assert set(later["unc_level"]) <= {"düşük", "orta", "yüksek"}
    # yalnızca oynanmış maçlar
    assert oos["y"].isin([0, 1, 2]).all()
    ev = P.evaluate_oos(oos)
    assert {"poisson", "dixon_coles", "lightgbm", "model_a", "baseline_league_rates"} <= set(ev["overall"]["1x2"])


def test_oos_predictions_do_not_change_when_future_is_corrupted(synth, run):
    f0, oos0, _, _ = run
    m1 = perturb_after(synth, CUTOFF)
    f1 = build_features(m1, elo_params=ELO)
    oos1 = P.generate_oos(m1, f1, 2008, 2011, dc_hyper=HYPER, lgb_params=LGB, n_jobs=1, unc_samples=16,
                          write=False, verbose=False)
    a = oos0.set_index("match_id")
    b = oos1.set_index("match_id")
    past = a.index[a["match_date"] < CUTOFF]
    assert len(past) > 100
    assert a.loc[past, "pA_H"].notna().sum() > 50  # stacker'lı satırlar da sınanıyor
    num = [c for c in a.columns if pd.api.types.is_numeric_dtype(a[c]) and c not in ("fthg", "ftag", "y", "over25",
                                                                                         "btts")]
    for c in num:
        x, y = a.loc[past, c].to_numpy(float), b.loc[past, c].to_numpy(float)
        same = (np.isnan(x) & np.isnan(y)) | np.isclose(x, y, rtol=0, atol=1e-12)
        assert same.all(), f"{c} değişti"
    fut = a.index[a["match_date"] > CUTOFF + pd.Timedelta(days=60)]
    assert not np.allclose(a.loc[fut, "comp_dc_H"], b.loc[fut, "comp_dc_H"])


def test_live_fit_predict_and_block(synth, run):
    f, oos, rep, base = run
    wf = base[base["played"]][["match_id", "dc_lam_h", "dc_lam_a"]]
    art = P.fit_live(synth, f, None, oos=oos, wf=wf, dc_hyper=HYPER, lgb_params=LGB, write=False, verbose=False)
    assert pd.Timestamp(art.as_of) > synth.loc[synth["status"] == "played", "match_date"].max()
    assert len(art.dc_params) == 2 and "multi" in art.stackers
    ids = synth.loc[synth["status"] == "scheduled", "match_id"].tolist()
    eng = create_engine("sqlite://")
    blocks = P.predict_live(art, synth, f, ids, engine=eng)
    assert set(blocks) == set(ids)
    b = blocks[ids[0]]
    for k in ("probs", "markets", "expected_goals", "top_scores", "score_matrix", "components", "stacking",
              "uncertainty", "team_stats", "h2h", "style_matchup", "features_used", "unavailable"):
        assert k in b, k
    p = b["probs"]
    assert p["home"] + p["draw"] + p["away"] == pytest.approx(1.0, abs=1e-3)
    assert len(b["score_matrix"]) == 7 and len(b["top_scores"]) == 10
    assert set(b["markets"]) == {"over_1_5", "over_2_5", "over_3_5", "btts_yes"}
    assert b["markets"]["over_1_5"] >= b["markets"]["over_2_5"] >= b["markets"]["over_3_5"]
    assert [c["key"] for c in b["components"]] == ["poisson", "dixon_coles", "lightgbm"]
    assert b["uncertainty"]["level"] in ("düşük", "orta", "yüksek")
    assert b["uncertainty"]["intervals"]["home"][0] <= b["uncertainty"]["intervals"]["home"][1]
    assert b["team_stats"]["home"]["windows"][3]["window"] == "venue10"
    assert {u["key"] for u in b["unavailable"]} >= {"injuries", "lineups", "weather"}
    assert b["stacking"]["weights"] and b["stacking"]["trained_on"]
    # IPF: skor matrisi nihai olasılıklarla uyumlu
    rows = P.predict_live_rows(art, synth, f, ids[:1], unc_samples=32)
    assert b["markets"]["over_2_5"] == pytest.approx(float(rows["pA_over25"].iloc[0]), abs=1e-3)


def test_played_block_from_oos(synth, run):
    from futbol_analiz.model_a.report import played_block

    f, oos, rep, base = run
    mid = int(oos.loc[oos["fold"] == 2010, "match_id"].iloc[5])
    rep_j = P._clean(rep)
    b = played_block(mid, oos=oos, matches=synth, features=f, report=rep_j, engine=create_engine("sqlite://"))
    assert b is not None
    row = oos.set_index("match_id").loc[mid]
    assert b["probs"]["home"] == pytest.approx(row["pA_H"], abs=1e-4)
    md = pd.Timestamp(row["match_date"])
    # takım durumu maç tarihindeki (as_of = maç tarihi) bilgiyle
    snap = b["team_stats"]["home"]
    assert snap["last_match_date"] is None or pd.Timestamp(snap["last_match_date"]) < md
    assert b["stacking"]["trained_on"].startswith("2008/09")
    # ilk katman: stacker yok -> DC'ye düşülür ve not eklenir
    mid0 = int(oos.loc[oos["fold"] == 2008, "match_id"].iloc[-1])
    b0 = played_block(mid0, oos=oos, matches=synth, features=f, report=rep_j, engine=create_engine("sqlite://"))
    assert b0["probs"]["home"] is not None
    assert any("stacking" in n.lower() for n in b0["uncertainty"]["notes"])


# --------------------------------------------------------------------------- denetim düzeltmeleri (regresyon)

def test_lgb_feature_set_is_explicit_and_same_for_oos_and_live(synth, run):
    """OOS ve canlı LightGBM aynı özellik kümesini kullanmalı; hattın ara sütunları (bileşen olasılıkları,
    DC meta sütunları, takvim zamanı `dc_fit_day`, `played`) girdi olmamalı."""
    from futbol_analiz.model_a import ml

    f, oos, rep, base = run
    cols = rep["lgb_feature_columns"]
    assert "dc_lam_h" in cols and "dc_lam_a" in cols
    bad = [c for c in cols if c.startswith(ml.PIPELINE_PREFIXES) and c not in ml.DC_FEATURES]
    assert not bad, bad
    assert not {"played", "dc_fit_day", "fold", "y", "over25", "btts"} & set(cols)
    # base'deki fazladan sütunlar sonucu değiştirmez
    assert ml.feature_columns(base) == cols
    wf = base[base["played"]][["match_id", "dc_lam_h", "dc_lam_a"]]
    art = P.fit_live(synth, f, None, oos=oos, wf=wf, dc_hyper=HYPER, lgb_params=LGB, write=False, verbose=False)
    assert art.lgb.feature_cols == cols


def test_dc_hyper_selection_ignores_data_after_selection_window(synth):
    kw = {"folds": (2006, 2007), "xi_grid": (0.002,), "l2_grid": (1.0, 10.0), "window_grid": (1095,), "n_jobs": 1}
    h0 = P.select_dc_hyper(synth, **kw)
    h1 = P.select_dc_hyper(perturb_after(synth, pd.Timestamp("2008-07-01")), **kw)
    assert (h0.xi, h0.l2, h0.window_days) == (h1.xi, h1.l2, h1.window_days)
    g0 = pd.DataFrame(h0.info["grid"]).set_index(["stage", "xi", "l2", "window_days"])["logloss"]
    g1 = pd.DataFrame(h1.info["grid"]).set_index(["stage", "xi", "l2", "window_days"])["logloss"]
    assert np.allclose(g0, g1.loc[g0.index])
    assert h0.info["eval_window"] == ["2006-07-01", "2008-07-01"]


def test_baseline_uses_prior_folds_not_constants():
    rows = []
    for fold, ys in ((2008, [0, 0, 1, 2]), (2009, [0, 1, 1, 2, 2, 2])):
        for k, y in enumerate(ys):
            rows.append({"fold": fold, "y": y, "over25": float(k % 2), "btts": float(k % 3 == 0),
                         "lg_home_rate": np.nan, "lg_draw_rate": np.nan, "lg_away_rate": np.nan,
                         "lg_over25_rate": np.nan, "lg_btts_rate": np.nan})
    o = pd.DataFrame(rows)
    prior = P._prior_pooled_rates(o)
    assert prior.loc[2008].isna().all()
    assert prior.loc[2009, ["H", "D", "A"]].tolist() == pytest.approx([0.5, 0.25, 0.25])
    sub = o[o["fold"] == 2009]
    p = P._baseline_1x2(sub, prior)
    assert np.allclose(p, [0.5, 0.25, 0.25])
    assert np.allclose(P._bin_baseline(sub, "lg_over25_rate", prior, "over25"), 0.5)
