"""Sezon geçişi (SENTETİK veri): oran motorunun örneklem dışı son katmanı sabit bir yıl değil, en son OYNANMIŞ maçın
katmanıdır. 2027-07-01'den sonra oynanan maçlar (katman 2027 = 2027/28) tam hatta kendiliğinden kapsanır."""
from __future__ import annotations

import numpy as np
import pandas as pd
import pytest

from futbol_analiz.config import Settings, get_settings, set_settings
from futbol_analiz.features.elo import compute_elo
from futbol_analiz.odds import pipeline as P

from .synth import make_dataset

GRID = {"metric": ["euclid"], "prob_weight": [1.0], "k": [20], "alpha": [0.0], "kernel": ["tricube"],
        "alpha_aux": [10.0]}


@pytest.fixture(scope="module", autouse=True)
def _settings(tmp_path_factory):
    old = get_settings()
    set_settings(Settings(database_url="sqlite://", data_dir=tmp_path_factory.mktemp("odds_rollover")))
    yield
    set_settings(old)


@pytest.fixture(scope="module")
def ds():
    # 2023/24 … 2027/28 başı; son haftalar 2027-07-01 sonrası (katman 2027), son 6 maç henüz oynanmadı
    return make_dataset(start="2023-07-01", end="2027-10-01", seed=4, closing_from="2023-07-01")


@pytest.fixture(scope="module")
def prep(ds):
    return P.prepare(ds, compute_elo(ds.matches), "early")


def _profiles(dates: list[str], played: list[bool]) -> pd.DataFrame:
    d = pd.to_datetime(pd.Series(dates))
    return pd.DataFrame({"match_date": d, "fold": np.where(d.dt.month >= 7, d.dt.year, d.dt.year - 1),
                         "hit_H": [1.0 if p else np.nan for p in played]})


def test_fold_range_follows_latest_played_match():
    prof = _profiles(["2026-12-05", "2027-08-14", "2027-08-21"], [True, True, False])
    assert P.oos_fold_range(prof, "early") == (P.OOS_FIRST_FOLD["early"], 2027)
    assert P.oos_fold_range(prof, "closing") == (P.OOS_FIRST_FOLD["closing"], 2027)
    # açıkça verilen değerler olduğu gibi
    assert P.oos_fold_range(prof, "closing", 2016, 2026) == (2016, 2026)
    # yeni sezonun yalnızca fikstürü varken son katman önceki katmandır
    assert P.oos_fold_range(_profiles(["2026-12-05", "2027-08-14"], [True, False]), "early") == (2010, 2026)
    # bugünkü durum (son oynanmış maç 2026/27'de, fikstürler aynı katmanda): eski sabit üst sınır 2026 ile aynı
    assert P.oos_fold_range(_profiles(["2026-12-05", "2026-12-12"], [True, False]), "early") == (2010, 2026)


def test_generate_odds_oos_includes_new_season(ds, prep):
    assert P._current_fold(prep.profiles) == 2027
    assert P.oos_fold_range(prep.profiles, "early") == (2010, 2027)
    out = P.generate_odds_oos(ds, None, "early", 2026, prepared=prep, write=False, knn_grid=GRID)
    assert out.attrs["meta"]["folds"] == [2026, 2027]
    new = out[out["fold"] == 2027]
    assert len(new) > 0 and new["y"].notna().any()
    assert pd.to_datetime(new["match_date"]).min() >= pd.Timestamp("2027-07-01")
    assert np.isfinite(new.loc[new["y"].notna(), "mkt_H"]).all()
    # eski davranış (sabit son katman 2026) yeni sezonu sessizce dışarıda bırakırdı
    old = P.generate_odds_oos(ds, None, "early", 2026, 2026, prepared=prep, write=False, knn_grid=GRID)
    assert set(old["fold"]) == {2026}
