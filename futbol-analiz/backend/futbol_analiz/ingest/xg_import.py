"""Kullanıcının sağladığı xG CSV dosyasını içe aktarır (ör. lisanslı bir sağlayıcıdan alınmış).

Beklenen sütunlar: league_code, date (YYYY-MM-DD veya DD/MM/YYYY), home, away, home_xg, away_xg.
Takım adları football-data adlarıyla aynı olmalı (ya da team_aliases tablosunda 'xg-csv' kaynağıyla eşlenmeli).
Eşleşmeyen satırlar raporlanır, yazılmaz.
"""
from __future__ import annotations

import csv
from pathlib import Path
from typing import Any

from sqlalchemy import and_, select

from ..db import schema as s
from ..db.engine import get_engine, id_map, set_source_status, upsert
from ..leagues import ALL_LEAGUES
from .football_data import parse_date

SOURCE = "xg-csv"


def import_xg(path: Path, engine=None) -> dict[str, Any]:
    engine = engine or get_engine()
    written, unmatched = [], []
    with engine.begin() as conn:
        lids = id_map(conn, s.leagues)
        tid = {(r.country, r.name): r.id for r in conn.execute(select(s.teams.c.id, s.teams.c.country, s.teams.c.name))}
        alias = {r.alias: r.team_id for r in conn.execute(
            select(s.team_aliases.c.alias, s.team_aliases.c.team_id).where(s.team_aliases.c.source_code == SOURCE))}
        with open(path, newline="", encoding="utf-8") as f:
            for i, r in enumerate(csv.DictReader(f), start=2):
                lg = ALL_LEAGUES.get((r.get("league_code") or "").strip())
                d = parse_date(r.get("date", ""))
                if lg is None or d is None:
                    unmatched.append({"line": i, "reason": "lig/tarih"})
                    continue
                h = alias.get(r["home"].strip()) or tid.get((lg.country, r["home"].strip()))
                a = alias.get(r["away"].strip()) or tid.get((lg.country, r["away"].strip()))
                if h is None or a is None:
                    unmatched.append({"line": i, "reason": "takım adı"})
                    continue
                mid = conn.execute(select(s.matches.c.id).where(and_(
                    s.matches.c.league_id == lids[lg.code], s.matches.c.match_date == d,
                    s.matches.c.home_team_id == h, s.matches.c.away_team_id == a))).scalar()
                if mid is None:
                    unmatched.append({"line": i, "reason": "maç bulunamadı"})
                    continue
                try:
                    written.append({"match_id": mid, "h_xg": float(r["home_xg"]), "a_xg": float(r["away_xg"])})
                except (KeyError, ValueError):
                    unmatched.append({"line": i, "reason": "xG değeri"})
        # Var olan istatistik satırlarını koru, yalnızca xG alanlarını güncelle
        existing = {r[0] for r in conn.execute(select(s.match_stats.c.match_id).where(
            s.match_stats.c.match_id.in_([w["match_id"] for w in written])))} if written else set()
        for w in written:
            if w["match_id"] in existing:
                conn.execute(s.match_stats.update().where(s.match_stats.c.match_id == w["match_id"])
                             .values(h_xg=w["h_xg"], a_xg=w["a_xg"]))
            else:
                upsert(conn, s.match_stats, [w], ["match_id"])
        set_source_status(conn, SOURCE, "active" if written else "not_configured",
                          f"{len(written)} maç xG yazıldı, {len(unmatched)} satır eşleşmedi")
    return {"written": len(written), "unmatched": len(unmatched), "unmatched_samples": unmatched[:20]}
