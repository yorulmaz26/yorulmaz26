"""API katalog uç noktaları — test veritabanında SENTETİK maçlarla."""
from datetime import date, timedelta

import pytest
from fastapi.testclient import TestClient

from futbol_analiz.ingest.football_data import ParsedMatch, write_matches

pytestmark = pytest.mark.db


@pytest.fixture()
def client(pg_engine, monkeypatch):
    from futbol_analiz.db import engine as eng_mod
    from futbol_analiz.service import catalog

    monkeypatch.setattr(eng_mod, "get_engine", lambda url=None: pg_engine)
    monkeypatch.setattr(catalog, "get_engine", lambda url=None: pg_engine)
    catalog.clear_cache()
    today = date.today()
    odds = [{"bk": "AVG", "market": "1X2", "line": 0.0, "phase": "early", "o1": 2.0, "ox": 3.4, "o2": 3.8}]
    with pg_engine.begin() as c:
        write_matches(c, [
            ParsedMatch("T1", "2026/27", today - timedelta(days=3), "Takim A", "Takim B", "played", fthg=2, ftag=1, ftr="H",
                        stats={"h_shots": 10, "a_shots": 7}, odds=odds),
            ParsedMatch("T1", "2026/27", today + timedelta(days=2), "Takim B", "Takim A", "scheduled", odds=odds),
        ])
    from futbol_analiz.api.app import app
    yield TestClient(app)
    catalog.clear_cache()


def test_meta_and_leagues(client):
    m = client.get("/api/meta").json()
    assert m["data_mode"] == "live" and m["disclaimer"]
    lg = client.get("/api/leagues").json()
    t1 = next(x for x in lg if x["code"] == "T1")
    assert t1["n_matches"] == 1 and t1["n_upcoming"] == 1 and t1["has_stats"]


def test_teams_and_matches(client):
    teams = client.get("/api/leagues/T1/teams").json()
    assert {t["name"] for t in teams} == {"Takim A", "Takim B"}
    up = client.get("/api/matches", params={"league": "T1"}).json()
    assert len(up) == 1 and up[0]["status"] == "scheduled" and up[0]["has_odds"] and up[0]["score"] is None
    pl = client.get("/api/matches", params={"league": "T1", "status": "played"}).json()
    assert pl[0]["score"]["home"] == 2
    assert client.get("/api/leagues/XX/teams").status_code == 404


def test_data_quality(client):
    dq = client.get("/api/data-quality").json()
    keys = {v["key"]: v["status"] for v in dq["variables"]}
    assert keys["injuries"] == "yok" and keys["weather"] == "yok"
    assert dq["leagues"][0]["code"] == "T1"
