"""'Gerçek xG yok' öğesi veriden karar verir (SENTETİK satırlar): hangi lig/sezonda gerçek xG olduğu sabit yazılmaz.
Sezon geçişinde (2027/28) yeni sezonun dosyalarında xG varsa öğe kendiliğinden kalkar, yoksa doğru gerekçeyle kalır."""
from __future__ import annotations

from datetime import date

import numpy as np
import pandas as pd
from sqlalchemy import create_engine

from futbol_analiz.features.availability import (
    XG_REASON_NOSTATS,
    availability,
    availability_batch,
    real_xg_seasons,
)


def _row(mid: int, lg: str, season: str, *, xg: float | None = None, status: str = "scheduled",
         kind: str = "main") -> dict:
    return {"match_id": mid, "league_code": lg, "league_kind": kind, "season": season, "status": status,
            "h_shots": 12.0 if status == "played" else np.nan, "h_xg": np.nan if xg is None else xg}


def _xg(items: list[dict]) -> dict | None:
    return next((i for i in items if i["key"] == "xg"), None)


def test_real_xg_seasons_from_data():
    m = pd.DataFrame([_row(1, "E0", "2025/26", status="played"), _row(2, "E0", "2026/27", xg=1.2, status="played"),
                      _row(3, "SP1", "2026/27", xg=0.8, status="played"), _row(4, "EC", "2026/27", status="played"),
                      _row(5, "E0", "2026/27")])
    assert real_xg_seasons(m) == frozenset({("E0", "2026/27"), ("SP1", "2026/27")})
    assert real_xg_seasons(m.drop(columns=["h_xg"])) == frozenset()


def test_xg_item_is_data_driven_across_season_rollover():
    eng = create_engine("sqlite://")  # tablo yok: kaynak kayıtları okunamaz, xG kararı verilen çiftlerle
    today = frozenset({("E0", "2026/27")})
    rows = pd.DataFrame([_row(1, "E0", "2026/27"), _row(2, "E0", "2025/26", status="played"),
                         _row(3, "E0", "2027/28"), _row(4, "EC", "2026/27"),
                         _row(5, "BRA", "2027", kind="extra"), _row(6, "E0", "2027/28", xg=1.4, status="played")])
    out = availability_batch(rows, eng, xg_seasons=today)
    assert _xg(out[1]) is None  # gelecek maç, ligin bu sezonunda veride gerçek xG var
    r2 = _xg(out[2])["reason"]
    assert "(2025/26)" in r2 and "veride gerçek xG olan sezonlar: 2026/27" in r2 and "sxG" in r2
    # 2027/28 başında henüz xG'li maç yok: yeni sezon için yanlışlıkla "var" denmez, gerekçe veriyi söyler
    assert "(2027/28)" in _xg(out[3])["reason"]
    assert "hiçbir sezonda gerçek xG yok" in _xg(out[4])["reason"]
    assert _xg(out[5])["reason"] == XG_REASON_NOSTATS
    assert _xg(out[6]) is None  # maçın kendisinde gerçek xG var
    # yeni sezonun dosyalarında xG varsa (veriye yüklenince) öğe kendiliğinden kalkar
    out2 = availability_batch(rows, eng, xg_seasons=today | {("E0", "2027/28")})
    assert _xg(out2[3]) is None and _xg(out2[2]) is not None
    for items in out.values():
        for i in items:
            assert "2026/27 sezonu dosyalarında var" not in i["reason"]


def test_xg_seasons_read_from_database_when_not_given():
    from futbol_analiz.db import schema as s

    eng = create_engine("sqlite://", future=True)
    s.metadata.create_all(eng)
    with eng.begin() as c:
        c.execute(s.leagues.insert().values(id=1, code="E0", name="x", country="x", tier=1, kind="main",
                                            calendar_year=False))
        c.execute(s.teams.insert().values(id=1, name="a", country="x"))
        c.execute(s.teams.insert().values(id=2, name="b", country="x"))
        for mid, season, xg in ((1, "2026/27", 1.1), (2, "2027/28", 0.9), (3, "2025/26", None)):
            c.execute(s.matches.insert().values(id=mid, source_key=f"k{mid}", league_id=1, season=season,
                                                match_date=date(2027, 1, mid), home_team_id=1, away_team_id=2,
                                                status="played", fthg=1, ftag=0, source_code="test"))
            c.execute(s.match_stats.insert().values(match_id=mid, h_shots=10, a_shots=8, h_xg=xg, a_xg=xg))
    assert _xg(availability(_row(10, "E0", "2027/28"), eng)) is None
    r = _xg(availability(_row(11, "E0", "2024/25"), eng))["reason"]
    assert "veride gerçek xG olan sezonlar: 2026/27, 2027/28" in r


def test_catalog_xg_detail_lists_seasons_from_data():
    from futbol_analiz.service.catalog import _xg_detail

    assert "veride yalnızca 2026/27 sezonunda" in _xg_detail(["2026/27"])
    assert "şu sezonlarda: 2026/27, 2027/28" in _xg_detail(["2026/27", "2027/28"])
    assert _xg_detail([]).startswith("Veride gerçek xG yok")
