"""Veritabanına yazma + yükleyici (SENTETİK satırlarla; gerçek maç değildir)."""
from datetime import date, datetime, timezone

import pytest
from sqlalchemy import select, text

from futbol_analiz.data.loader import load_matches, load_odds_wide
from futbol_analiz.db import schema as s
from futbol_analiz.ingest.football_data import ParsedMatch, dedupe_collected, remove_stale_scheduled, write_matches

pytestmark = pytest.mark.db


def _pm(d, h, a, status="played", hg=1, ag=0, odds=None):
    return ParsedMatch(league_code="T1", season="2026/27", match_date=d, home=h, away=a, status=status,
                       fthg=hg if status == "played" else None, ftag=ag if status == "played" else None,
                       ftr=("H" if hg > ag else "D" if hg == ag else "A") if status == "played" else None,
                       stats={"h_shots": 10, "a_shots": 5} if status == "played" else None,
                       odds=odds or [{"bk": "AVG", "market": "1X2", "line": 0.0, "phase": "early", "o1": 2.0, "ox": 3.4, "o2": 3.8},
                                     {"bk": "B365", "market": "1X2", "line": 0.0, "phase": "early", "o1": 2.05, "ox": 3.3, "o2": 3.7},
                                     {"bk": "AVG", "market": "OU", "line": 2.5, "phase": "closing", "o1": 1.9, "ox": None, "o2": 1.9}])


def test_write_upsert_and_wide(pg_engine):
    with pg_engine.begin() as c:
        write_matches(c, [_pm(date(2026, 8, 1), "A", "B"), _pm(date(2026, 8, 2), "C", "D", hg=0, ag=0)])
        # aynı maç ikinci kez: güncelleme, kopya değil
        write_matches(c, [_pm(date(2026, 8, 1), "A", "B", hg=2, ag=0)])
    m = load_matches(pg_engine, use_cache=False)
    assert len(m) == 2
    assert m.loc[m.home == "A", "fthg"].item() == 2 and m.loc[m.home == "C", "y"].item() == 1
    w = load_odds_wide(pg_engine, use_cache=False)
    row = w.set_index("match_id").loc[m.loc[m.home == "A", "match_id"].item()]
    assert row["early_AVG_H"] == 2.0 and row["early_B365_A"] == 3.7 and row["early_n_bk"] == 1
    assert row["closing_AVG_O"] == 1.9


def test_collected_snapshots_dedupe_and_stale(pg_engine):
    t1 = datetime(2026, 12, 1, 9, tzinfo=timezone.utc)
    t2 = datetime(2026, 12, 1, 15, tzinfo=timezone.utc)
    with pg_engine.begin() as c:
        write_matches(c, [_pm(date(2026, 12, 6), "A", "B", status="scheduled")], collected_at=t1)
        write_matches(c, [_pm(date(2026, 12, 6), "A", "B", status="scheduled")], collected_at=t2)
        n = c.execute(text("select count(*) from odds_quotes where phase='collected'")).scalar()
        assert n == 4  # 2 zaman × 2 erken kayıt
        assert dedupe_collected(c) == 2  # değişmeyen ikinci görüntü silinir
        write_matches(c, [_pm(date(2026, 11, 1), "E", "F", status="scheduled")])
        assert remove_stale_scheduled(c, date(2026, 12, 6)) == 1
        assert c.execute(select(s.matches.c.id)).all().__len__() == 1
