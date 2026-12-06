"""team_snapshot / h2h / style_matchup / availability biçim testleri — SENTETİK veriyle."""
from __future__ import annotations

import numpy as np
import pandas as pd
import pytest
from sqlalchemy import create_engine

from futbol_analiz.features.availability import (
    availability,
    availability_features,
    usable_availability_columns,
)
from futbol_analiz.features.builder import build_features
from futbol_analiz.features.elo import EloParams
from futbol_analiz.features.snapshot import (
    SnapshotContext,
    h2h,
    style_matchup,
    team_snapshot,
)
from tests.model_a.synth import make_matches

ELO = EloParams(k=18, home_adv=25, season_regress=0.0, tier_gap=180)


@pytest.fixture(scope="module")
def synth():
    return make_matches(seasons=(2005, 2006, 2007), n_teams=10, seed=5)


@pytest.fixture(scope="module")
def ctx(synth):
    return SnapshotContext(synth, elo_params=ELO)


@pytest.fixture()
def sqlite_engine():
    from futbol_analiz.db import schema as s

    eng = create_engine("sqlite://", future=True)
    s.metadata.create_all(eng)
    return eng


def test_team_snapshot_format(synth, ctx):
    row = synth[synth["status"] == "played"].iloc[-20]
    snap = team_snapshot(synth, int(row["home_id"]), row["match_date"], "home", ctx=ctx)
    for k in ("name", "elo", "elo_rank_in_league", "rest_days", "matches_last_14d", "matches_last_30d", "windows",
              "form_string", "trend"):
        assert k in snap
    assert [w["window"] for w in snap["windows"]] == ["last5", "last10", "last20", "venue10"]
    assert snap["windows"][3]["label"] == "İç sahada son 10"
    assert set(snap["form_string"]) <= set("GBM") and len(snap["form_string"]) == 5
    w5 = snap["windows"][0]
    assert w5["w"] + w5["d"] + w5["l"] == w5["n"] == 5
    assert w5["xg_kind"] in ("gercek", "sut_tabanli", "yok")
    assert snap["trend"]["label"] in ("yükselişte", "düşüşte", "durağan")
    assert 1 <= snap["elo_rank_in_league"] <= snap["n_teams_in_league"]
    away = team_snapshot(synth, int(row["away_id"]), row["match_date"], "away", ctx=ctx)
    assert away["windows"][3]["label"] == "Deplasmanda son 10"


def test_team_snapshot_is_point_in_time(synth, ctx):
    row = synth[synth["status"] == "played"].iloc[-20]
    snap = team_snapshot(synth, int(row["home_id"]), row["match_date"], "home", ctx=ctx)
    # aynı gün ve sonrası maçlar sayılmaz
    prev = synth[(synth["status"] == "played") & (synth["match_date"] < row["match_date"])
                 & ((synth["home_id"] == row["home_id"]) | (synth["away_id"] == row["home_id"]))]
    assert snap["n_matches_total"] == len(prev)


def test_h2h_format_and_counts(synth, ctx):
    row = synth[synth["status"] == "played"].iloc[-1]
    out = h2h(synth, int(row["home_id"]), int(row["away_id"]), row["match_date"], 6, ctx=ctx)
    assert out["n"] == len(out["matches"]) <= 6
    assert out["home_wins"] + out["draws"] + out["away_wins"] == out["n"]
    for m in out["matches"]:
        assert pd.Timestamp(m["date"]) < row["match_date"]
        assert "-" in m["score"]


def test_style_matchup_items(synth):
    f = build_features(synth, elo_params=ELO)
    items = style_matchup(f.iloc[-1].to_dict())
    assert {"key", "label", "value", "note"} <= set(items[0])
    assert any(i["value"] is not None for i in items)


def test_availability_marks_missing_sources(synth, sqlite_engine):
    row = synth.iloc[-1].to_dict()
    items = availability(row, sqlite_engine)
    keys = {i["key"] for i in items}
    assert {"injuries", "lineups", "weather"} <= keys
    for i in items:
        assert i["reason"] and i["label"]
    inj = next(i for i in items if i["key"] == "injuries")
    assert "API-Football" in inj["reason"]


def test_availability_present_rows_not_listed(synth, sqlite_engine):
    from futbol_analiz.db import schema as s

    row = synth.iloc[-1].to_dict()
    with sqlite_engine.begin() as c:
        c.execute(s.leagues.insert().values(id=1, code="E0", name="x", country="x", tier=1, kind="main",
                                            calendar_year=False))
        c.execute(s.teams.insert().values(id=int(row["home_id"]), name="a", country="x"))
        c.execute(s.teams.insert().values(id=int(row["away_id"]), name="b", country="x"))
        c.execute(s.matches.insert().values(id=int(row["match_id"]), source_key="k", league_id=1, season="2007/08",
                                            match_date=pd.Timestamp(row["match_date"]).date(),
                                            home_team_id=int(row["home_id"]), away_team_id=int(row["away_id"]),
                                            status="scheduled", source_code="test"))
        c.execute(s.weather.insert().values(match_id=int(row["match_id"]), temperature_c=10.0, source_code="test"))
    keys = {i["key"] for i in availability(row, sqlite_engine)}
    assert "weather" not in keys and "injuries" in keys
    feats = availability_features([int(row["match_id"])], sqlite_engine)
    assert feats["wx_has"].iloc[0] == 1.0 and feats["inj_has"].iloc[0] == 0.0
    # tek maçlık kapsama < %50 eşiği değil: bu tabloda kapsama %100 -> sütunlar kullanılabilir;
    # boş tabloda hiçbiri kullanılmaz
    assert usable_availability_columns(feats) == ["wx_has", "wx_temp_c", "wx_precip_mm", "wx_wind_kmh"]
    empty = availability_features([1, 2, 3], create_engine("sqlite://"))
    assert usable_availability_columns(empty) == []
    assert np.isnan(empty["inj_n_home"]).all()
