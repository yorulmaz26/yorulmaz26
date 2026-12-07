"""Sezon geçişi (SENTETİK veri): Model A'nın son OOS katmanı sabit bir yıl değil, girdideki en son OYNANMIŞ maçın
katmanıdır. 2027-07-01'den sonra oynanan maçlar (katman 2027 = 2027/28) haftalık tam hatta kendiliğinden kapsanır;
çözülmüş son katman model_a_cache parmak izine girer (açık ya da türetilmiş: aynı anahtar, yeniden hesap yok)."""
from __future__ import annotations

import numpy as np
import pandas as pd
import pytest

from futbol_analiz.config import Settings, get_settings, set_settings
from futbol_analiz.features.builder import build_features
from futbol_analiz.features.common import last_played_fold
from futbol_analiz.features.elo import EloParams
from futbol_analiz.model_a import pipeline as P
from tests.model_a.synth import make_matches

ELO = EloParams(k=18, home_adv=25, season_regress=0.0, tier_gap=180)
HYPER = {"xi": 0.002, "window_days": 1095, "l2": 1.0, "min_train": 40}


@pytest.fixture(scope="module", autouse=True)
def _settings(tmp_path_factory):
    old = get_settings()
    set_settings(Settings(data_dir=tmp_path_factory.mktemp("fa_rollover")))
    yield
    set_settings(old)


@pytest.fixture(scope="module")
def synth():
    # 2024/25 … 2027/28; 2027/28 maçları Ağustos 2027'de başlar (katman 2027), son 4 maç henüz oynanmadı
    m = make_matches(leagues=(("E0", "main", 1),), n_teams=6, seasons=(2024, 2025, 2026, 2027), seed=5,
                     n_scheduled=4)
    played = m[m["status"] == "played"]
    assert pd.to_datetime(played["match_date"]).max() >= pd.Timestamp("2027-07-01")
    return m


def _unplay(m: pd.DataFrame, since: str) -> pd.DataFrame:
    """`since` ve sonrasındaki maçları fikstüre çevir (oynanmamış, skor yok)."""
    m = m.copy()
    fut = pd.to_datetime(m["match_date"]) >= pd.Timestamp(since)
    m.loc[fut, "status"] = "scheduled"
    m.loc[fut, ["fthg", "ftag"]] = np.nan
    return m


def test_last_fold_resolved_from_latest_played_match(synth):
    assert last_played_fold(synth) == 2027
    assert P.oos_fold_range(synth) == (P.FIRST_FOLD, 2027)
    assert P.oos_fold_range(synth, 2026) == (2026, 2027)
    # açıkça verilen değerler olduğu gibi
    assert P.oos_fold_range(synth, 2025, 2026) == (2025, 2026)
    # yeni sezonun yalnızca fikstürü varken (henüz oynanmış maç yok) son katman önceki katmandır
    fixtures_only = _unplay(synth, "2027-07-01")
    assert last_played_fold(fixtures_only) == 2026
    assert P.oos_fold_range(fixtures_only, 2026) == (2026, 2026)
    # bugünkü durum (son oynanmış maç 2026/27'de): eski sabit LAST_FOLD = 2026 ile aynı
    today = synth[pd.to_datetime(synth["match_date"]) < pd.Timestamp("2027-07-01")]
    assert P.oos_fold_range(today) == (P.FIRST_FOLD, 2026)
    assert last_played_fold(synth.iloc[:0]) is None


def test_generate_oos_covers_new_season_with_resolved_cache_key(synth, tmp_path):
    f = build_features(synth, elo_params=ELO)
    kw = dict(dc_hyper=HYPER, n_jobs=1, unc_samples=0, write=False, verbose=False, return_extras=True,
              cache_dir=tmp_path / "cache")
    oos, rep, _ = P.generate_oos(synth, f, 2026, **kw)  # son katman verilmedi → veriden
    assert rep["last_fold"] == 2027 and rep["first_fold"] == 2026
    assert set(oos["fold"]) == {2026, 2027}
    new = oos[oos["fold"] == 2027]
    assert len(new) > 0 and np.isfinite(new["dc_lam_h"]).all()  # yeni sezon maçlarının DC bileşeni var
    assert pd.to_datetime(new["match_date"]).min() >= pd.Timestamp("2027-07-01")

    # önbellek anahtarı ÇÖZÜLMÜŞ son katmanla kurulur
    key = (tmp_path / "cache" / "key.txt").read_text()
    extra = P.oos_cache_extra(2026, 2027, dc_hyper=HYPER, lgb_params=None, unc_samples=0, features=f)
    assert extra["last"] == 2027 and key == P._fingerprint(synth, f, extra)

    # son katman açıkça verilince anahtar aynı: önbellek silinmez, sonuç aynı
    wf_p = tmp_path / "cache" / "wf.parquet"
    mtime = wf_p.stat().st_mtime_ns
    oos2, rep2, _ = P.generate_oos(synth, f, 2026, 2027, **kw)
    assert (tmp_path / "cache" / "key.txt").read_text() == key and wf_p.stat().st_mtime_ns == mtime
    pd.testing.assert_frame_equal(oos, oos2)

    # eski davranış (sabit son katman 2026) yeni sezonu sessizce dışarıda bırakırdı
    old, rep_old, _ = P.generate_oos(synth, f, 2026, 2026, **{**kw, "cache_dir": None})
    assert set(old["fold"]) == {2026} and rep_old["last_fold"] == 2026
