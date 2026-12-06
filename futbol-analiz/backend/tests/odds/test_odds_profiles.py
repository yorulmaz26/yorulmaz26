"""Oran profilleri ve piyasa olasılıkları: zaman içinde nokta ve erken modda kapanış yalıtımı (SENTETİK veri)."""
import numpy as np
import pandas as pd
import pytest

from futbol_analiz.features.elo import compute_elo
from futbol_analiz.odds.margin import devig
from futbol_analiz.odds.market import (
    MarketEvaluator,
    market_probs,
    select_market_config,
)
from futbol_analiz.odds.profiles import build_profiles

from .synth import make_dataset


@pytest.fixture(scope="module")
def ds():
    return make_dataset(seed=1)


@pytest.fixture(scope="module")
def elo(ds):
    return compute_elo(ds.matches)


def _num(df):
    return df.select_dtypes(include=[np.number]).reset_index(drop=True)


def test_early_mode_never_uses_closing_columns(ds, elo):
    base = build_profiles(ds.matches, ds.odds, elo, "early")
    rng = np.random.default_rng(0)
    odds2 = ds.odds.copy()
    for c in [c for c in odds2.columns if c.startswith("closing_")]:
        odds2[c] = rng.uniform(1.01, 50, len(odds2))
    pert = build_profiles(ds.matches, odds2, elo, "early")
    pd.testing.assert_frame_equal(_num(base), _num(pert))
    dropped = build_profiles(ds.matches, ds.odds[[c for c in ds.odds.columns if not c.startswith("closing_")]], elo,
                             "early")
    pd.testing.assert_frame_equal(_num(base), _num(dropped))
    assert not any(c.startswith(("pc_", "mv_", "sharp_", "mc_", "me_")) for c in base.columns)


def test_profiles_do_not_depend_on_future_outcomes(ds, elo):
    """2012-07-01 sonrası sonuçlar bozulduğunda: o tarihten önceki maçların TÜM profil sütunları ve katman 2012
    maçlarının piyasa/lig/eşik sütunları (katman başı öncesi veriden öğrenilen parçalar) değişmez.
    (Katman 2012 içindeki Elo, aynı katmanın daha önceki maçlarına bağlıdır; bu meşrudur.)"""
    base = build_profiles(ds.matches, ds.odds, elo, "closing")
    m2 = ds.matches.copy()
    late = m2["match_date"] >= pd.Timestamp("2012-07-01")
    rng = np.random.default_rng(5)
    m2.loc[late, "fthg"] = rng.integers(0, 6, late.sum()).astype(float)
    m2.loc[late, "ftag"] = rng.integers(0, 6, late.sum()).astype(float)
    m2["ftr"] = np.where(m2["fthg"] > m2["ftag"], "H", np.where(m2["fthg"] == m2["ftag"], "D", "A"))
    m2.loc[m2["fthg"].isna(), "ftr"] = None
    m2["y"] = m2["ftr"].map({"H": 0, "D": 1, "A": 2}).astype("Int64")
    pert = build_profiles(m2, ds.odds, compute_elo(m2), "closing")
    before = pd.Timestamp("2012-07-01")
    pd.testing.assert_frame_equal(_num(base[base["match_date"] < before]), _num(pert[pert["match_date"] < before]))
    learned = ["p_H", "p_D", "p_A", "pe_H", "pc_H", "mv_H", "margin", "lg_goals", "lg_home_adv", "lg_draw",
               "sharp_H", "sharp_any", "p_O25"]
    f12 = (base["fold"] == 2012)
    assert f12.sum() > 100
    pd.testing.assert_frame_equal(base.loc[f12, learned].reset_index(drop=True),
                                  pert.loc[pert["fold"] == 2012, learned].reset_index(drop=True))
    for col in ("mkt_bk", "mkt_method"):
        assert (base.loc[f12, col].to_numpy() == pert.loc[pert["fold"] == 2012, col].to_numpy()).all()


def test_closing_movement_uses_same_bookmaker(ds, elo):
    pr = build_profiles(ds.matches, ds.odds, elo, "closing")
    has = pr["mv_bk"].notna()
    assert has.sum() > 100
    ow = pr[["match_id"]].merge(ds.odds, on="match_id")
    for i in np.flatnonzero(has.to_numpy())[:50]:
        r = pr.iloc[i]
        bk, m = r["mv_bk"], r["pc_method"]
        e = devig(ow.loc[i, [f"early_{bk}_{s}" for s in "HDA"]].to_numpy(dtype=float), m)
        c = devig(ow.loc[i, [f"closing_{bk}_{s}" for s in "HDA"]].to_numpy(dtype=float), m)
        assert np.allclose([r["me_H"], r["me_D"], r["me_A"]], e)
        assert np.allclose([r["mv_H"], r["mv_D"], r["mv_A"]], c - e)
    # ek ligde erken oran yok → hareket yok
    assert pr.loc[pr["league_code"] == "BRA", "mv_H"].isna().all()


def test_market_probs_columns_and_fallback(ds):
    ow = ds.odds.copy()
    ow.loc[ow.index[:200], ["early_AVG_H", "early_AVG_D", "early_AVG_A"]] = np.nan
    mp = market_probs(ow, "early", "shin", "AVG")
    for c in ("match_id", "mkt_H", "mkt_D", "mkt_A", "mkt_overround", "mkt_bk", "mkt_O25", "mkt_n_bk"):
        assert c in mp.columns
    ok = mp["mkt_H"].notna()
    assert np.allclose(mp.loc[ok, ["mkt_H", "mkt_D", "mkt_A"]].sum(axis=1), 1)
    first = mp.iloc[:200]
    first = first[first["mkt_H"].notna()]
    assert (first["mkt_bk"] != "AVG").all() and len(first) > 0
    valid_avg = (ow[["early_AVG_H", "early_AVG_D", "early_AVG_A"]] > 1.0).all(axis=1)
    rest = mp.loc[200:][valid_avg.loc[200:]]
    assert (rest["mkt_bk"] == "AVG").all()
    # geçersiz AVG (oran ≤ 1) satırları yedek şirkete düşer
    inval = mp.loc[200:][~valid_avg.loc[200:] & mp.loc[200:, "mkt_H"].notna()]
    assert (inval["mkt_bk"] != "AVG").all()


def test_invalid_quotes_fall_back(ds):
    ow = ds.odds.copy()
    ow.loc[ow.index[:5], ["early_AVG_H", "early_AVG_D", "early_AVG_A"]] = [[1.2, 1.3, 1.4]] * 5  # marj > %40
    mp = market_probs(ow, "early", "multiplicative", "AVG")
    assert (mp.loc[:4, "mkt_bk"].dropna() != "AVG").all()


def test_market_selection_uses_only_past(ds):
    ev = MarketEvaluator(ds.odds, ds.matches, "early")
    cfg = ev.select(pd.Timestamp("2011-07-01"))
    m2 = ds.matches.copy()
    late = m2["match_date"] >= pd.Timestamp("2011-07-01")
    m2.loc[late, "y"] = 2
    cfg2 = select_market_config(ds.odds, m2, "early", pd.Timestamp("2011-07-01"))
    assert (cfg.bookmaker, cfg.method) == (cfg2.bookmaker, cfg2.method)
    assert cfg.n == cfg2.n and cfg.period_end == "2011-07-01"
    assert any(r["chosen"] for r in cfg.method_table)
