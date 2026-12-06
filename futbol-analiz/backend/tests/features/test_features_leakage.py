"""Özellik katmanı: zaman içinde nokta (sızıntı) testleri — SENTETİK veriyle."""
from __future__ import annotations

import numpy as np
import pandas as pd
import pytest

from futbol_analiz.features.builder import build_features, model_feature_columns
from futbol_analiz.features.common import fold_start
from futbol_analiz.features.elo import EloParams, compute_elo
from futbol_analiz.features.sxg import match_xg, sxg_coefficients
from tests.model_a.synth import make_matches, perturb_after

ELO = EloParams(k=18, home_adv=25, season_regress=0.0, tier_gap=180)


@pytest.fixture(scope="module")
def synth():
    return make_matches(seasons=tuple(range(2005, 2010)), n_teams=10, seed=3)


def _assert_frames_equal(a: pd.DataFrame, b: pd.DataFrame, cols: list[str]) -> None:
    a = a.set_index("match_id").sort_index()
    b = b.set_index("match_id").sort_index()
    assert list(a.index) == list(b.index)
    for c in cols:
        x, y = a[c].to_numpy(float), b[c].to_numpy(float)
        same = (np.isnan(x) & np.isnan(y)) | (x == y)
        assert same.all(), f"{c}: {np.flatnonzero(~same)[:5]}"


def test_future_perturbation_does_not_change_past_features(synth):
    cutoff = pd.Timestamp("2008-01-10")
    f0 = build_features(synth, elo_params=ELO)
    f1 = build_features(perturb_after(synth, cutoff), elo_params=ELO)
    cols = model_feature_columns(f0)
    past = f0["match_date"] < cutoff
    _assert_frames_equal(f0[past], f1[f1["match_id"].isin(f0.loc[past, "match_id"])], cols)
    # akıl sağlığı: gelecekteki satırlar gerçekten değişti
    fut = f0["match_date"] > cutoff + pd.Timedelta(days=30)
    a = f0[fut].set_index("match_id")["h_gf_5"]
    b = f1.set_index("match_id").loc[a.index, "h_gf_5"]
    assert not np.allclose(a.to_numpy(float), b.to_numpy(float), equal_nan=True)


def test_same_day_matches_do_not_see_each_other(synth):
    # en kalabalık günü bul; o günün (ve sonrasının) sonuçlarını boz -> o günün özellikleri değişmemeli
    day = synth.groupby("match_date").size().sort_values().index[-1]
    f0 = build_features(synth, elo_params=ELO)
    f1 = build_features(perturb_after(synth, day), elo_params=ELO)
    cols = model_feature_columns(f0)
    upto = f0["match_date"] <= day
    _assert_frames_equal(f0[upto], f1[f1["match_id"].isin(f0.loc[upto, "match_id"])], cols)
    assert (f0["match_date"] == day).sum() >= 2


def test_elo_pre_match_ignores_same_day_results(synth):
    day = synth.groupby("match_date").size().sort_values().index[-1]
    e0 = compute_elo(synth, ELO).set_index("match_id")
    e1 = compute_elo(perturb_after(synth, day), ELO).set_index("match_id")
    ids = synth.loc[synth["match_date"] <= day, "match_id"]
    assert np.allclose(e0.loc[ids, "elo_home"], e1.loc[ids, "elo_home"])
    assert np.allclose(e0.loc[ids, "elo_away"], e1.loc[ids, "elo_away"])


def test_sxg_coefficients_use_only_prior_folds(synth):
    c0 = sxg_coefficients(synth, [2007, 2008])
    c1 = sxg_coefficients(perturb_after(synth, fold_start(2008)), [2007, 2008])
    assert np.allclose(c0[2007], c1[2007]) and np.allclose(c0[2008], c1[2008])
    c2 = sxg_coefficients(perturb_after(synth, fold_start(2007)), [2008])
    assert not np.allclose(c0[2008], c2[2008])
    xg = match_xg(synth)
    assert set(xg["xg_kind"]) <= {"gercek", "sut_tabanli", "yok"}
    # ilk katmanda (önceki veri yok) sxG hesaplanmaz
    assert (xg.loc[xg["fold"] == 2005, "xg_kind"] == "yok").all()


def test_real_xg_used_when_present(synth):
    m = synth.copy()
    last = m.index[m["status"] == "played"][-5:]
    m.loc[last, "h_xg"] = 1.23
    m.loc[last, "a_xg"] = 0.45
    xg = match_xg(m).set_index("match_id")
    ids = m.loc[last, "match_id"]
    assert (xg.loc[ids, "xg_kind"] == "gercek").all()
    assert np.allclose(xg.loc[ids, "h_xgv"], 1.23)


def test_no_stats_league_gives_nan_xg():
    m = make_matches(seasons=(2005, 2006, 2007), n_teams=8, with_stats=False)
    f = build_features(m, elo_params=ELO)
    assert f["h_xgf_10"].isna().all() and f["h_sh_10"].isna().all()
    assert f["h_pts_10"].notna().any()


def test_feature_columns_exclude_outcomes(synth):
    f = build_features(synth, elo_params=ELO)
    f2 = f.merge(synth[["match_id", "fthg", "ftag", "y", "h_shots"]], on="match_id")
    cols = model_feature_columns(f2)
    assert not {"fthg", "ftag", "y", "h_shots", "match_id", "fold"} & set(cols)
    assert len(f) == len(synth) and f["match_id"].is_unique
    # planlanmış maçlar da satır alır
    assert set(synth.loc[synth["status"] == "scheduled", "match_id"]) <= set(f["match_id"])


def test_windows_match_manual_computation(synth):
    f = build_features(synth, elo_params=ELO).set_index("match_id")
    row = synth[synth["status"] == "played"].iloc[-30]
    team, d = row["home_id"], row["match_date"]
    prev = synth[(synth["status"] == "played") & (synth["match_date"] < d)
                 & ((synth["home_id"] == team) | (synth["away_id"] == team))].sort_values(["match_date", "match_id"])
    last5 = prev.tail(5)
    gf = np.where(last5["home_id"] == team, last5["fthg"], last5["ftag"])
    ga = np.where(last5["home_id"] == team, last5["ftag"], last5["fthg"])
    pts = np.where(gf > ga, 3, np.where(gf == ga, 1, 0))
    assert f.loc[row["match_id"], "h_gf_5"] == pytest.approx(gf.mean())
    assert f.loc[row["match_id"], "h_pts_5"] == pytest.approx(pts.mean())
    assert f.loc[row["match_id"], "h_rest"] == (d - prev["match_date"].iloc[-1]).days
    home_only = prev[prev["home_id"] == team].tail(10)
    assert f.loc[row["match_id"], "h_v_gf_10"] == pytest.approx(home_only["fthg"].mean())
