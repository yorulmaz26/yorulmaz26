"""Modellerin ortak girdi sözleşmesi: veritabanından pandas tablolarına.

`load_matches()` -> maç başına bir satır (oynanmış + planlanmış), tarih sırasına göre.
`load_odds_wide()` -> maç başına bir satır, seçili şirket/aşama oranları geniş biçimde.
`load_odds_long()` -> ayrıntılı (UI) oran kayıtları.

Sütun adları sabittir; diğer modüller bu adlara güvenir (bkz. docs/VERITABANI.md).
Sonuç kodlaması: y = 0 (ev sahibi), 1 (beraberlik), 2 (deplasman).
"""
from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import pandas as pd
from sqlalchemy import func, select, text

from ..config import get_settings
from ..db import schema as s
from ..db.engine import get_engine

RESULT_CODE = {"H": 0, "D": 1, "A": 2}
WIDE_BOOKMAKERS = ["AVG", "MAX", "PS", "B365", "BFE"]
PHASES = ["early", "closing"]

MATCH_COLUMNS = [
    "match_id", "league_code", "league_tier", "league_kind", "country", "season", "match_date",
    "kickoff_utc", "home_id", "away_id", "home", "away", "status", "fthg", "ftag", "ftr", "y",
    "hthg", "htag", "h_shots", "a_shots", "h_sot", "a_sot", "h_fouls", "a_fouls", "h_corners",
    "a_corners", "h_yellow", "a_yellow", "h_red", "a_red", "h_xg", "a_xg",
]


def _fingerprint(engine) -> str:
    with engine.connect() as conn:
        a = conn.execute(select(func.count(), func.max(s.matches.c.updated_at))).one()
        b = conn.execute(select(func.count()).select_from(s.odds_quotes)).scalar()
    raw = json.dumps([a[0], str(a[1]), b, engine.url.render_as_string(hide_password=True)])
    return hashlib.sha1(raw.encode()).hexdigest()[:12]


def _cache_path(name: str, fp: str) -> Path:
    d = get_settings().cache_dir
    d.mkdir(parents=True, exist_ok=True)
    return d / f"{name}-{fp}.parquet"


def _cached(name: str, engine, builder, use_cache: bool) -> pd.DataFrame:
    if not use_cache:
        return builder()
    fp = _fingerprint(engine)
    p = _cache_path(name, fp)
    if p.exists():
        return pd.read_parquet(p)
    df = builder()
    for old in p.parent.glob(f"{name}-*.parquet"):
        old.unlink(missing_ok=True)
    from ..fsutil import to_parquet_atomic

    to_parquet_atomic(df, p, index=False)
    return df


def load_matches(engine=None, *, use_cache: bool = True) -> pd.DataFrame:
    engine = engine or get_engine()

    def build() -> pd.DataFrame:
        q = text("""
            SELECT m.id AS match_id, l.code AS league_code, l.tier AS league_tier, l.kind AS league_kind,
                   l.country AS country, m.season, m.match_date, m.kickoff_utc,
                   m.home_team_id AS home_id, m.away_team_id AS away_id, ht.name AS home, at.name AS away,
                   m.status, m.fthg, m.ftag, m.ftr, m.hthg, m.htag,
                   st.h_shots, st.a_shots, st.h_sot, st.a_sot, st.h_fouls, st.a_fouls,
                   st.h_corners, st.a_corners, st.h_yellow, st.a_yellow, st.h_red, st.a_red,
                   st.h_xg, st.a_xg
            FROM matches m
            JOIN leagues l ON l.id = m.league_id
            JOIN teams ht ON ht.id = m.home_team_id
            JOIN teams at ON at.id = m.away_team_id
            LEFT JOIN match_stats st ON st.match_id = m.id
        """)
        with engine.connect() as conn:
            df = pd.read_sql(q, conn)
        df["match_date"] = pd.to_datetime(df["match_date"])
        df["kickoff_utc"] = pd.to_datetime(df["kickoff_utc"], utc=True)
        df["y"] = df["ftr"].map(RESULT_CODE).astype("Int64")
        num = ["fthg", "ftag", "hthg", "htag", "h_shots", "a_shots", "h_sot", "a_sot", "h_fouls", "a_fouls",
               "h_corners", "a_corners", "h_yellow", "a_yellow", "h_red", "a_red", "h_xg", "a_xg"]
        for c in num:
            df[c] = pd.to_numeric(df[c], errors="coerce").astype("float64")
        df = df.sort_values(["match_date", "kickoff_utc", "match_id"], na_position="first").reset_index(drop=True)
        return df[MATCH_COLUMNS]

    return _cached("matches", engine, build, use_cache)


def load_odds_long(engine=None, match_ids: list[int] | None = None) -> pd.DataFrame:
    engine = engine or get_engine()
    q = (select(s.odds_quotes.c.match_id, s.bookmakers.c.code.label("bk"), s.bookmakers.c.name.label("bk_name"),
                s.bookmakers.c.kind.label("bk_kind"), s.odds_quotes.c.market, s.odds_quotes.c.line,
                s.odds_quotes.c.phase, s.odds_quotes.c.captured_at, s.odds_quotes.c.o1, s.odds_quotes.c.ox,
                s.odds_quotes.c.o2)
         .join(s.bookmakers, s.bookmakers.c.id == s.odds_quotes.c.bookmaker_id))
    if match_ids is not None:
        q = q.where(s.odds_quotes.c.match_id.in_(list(match_ids)))
    with engine.connect() as conn:
        return pd.read_sql(q, conn)


def load_odds_wide(engine=None, *, use_cache: bool = True) -> pd.DataFrame:
    """Maç başına geniş oran tablosu.

    Sütunlar (her phase ∈ {early, closing}):
      {phase}_{BK}_{H|D|A}   1X2 ondalık oranlar, BK ∈ WIDE_BOOKMAKERS
      {phase}_{BK}_{O|U}     Alt/Üst 2.5
      {phase}_AH_line, {phase}_AVG_AHH, {phase}_AVG_AHA   Asya handikapı (piyasa ortalaması)
      {phase}_n_bk           1X2 fiyatı olan bireysel şirket sayısı (AVG/MAX hariç)
      {phase}_disp_{H|D|A}   bireysel şirketlerin ima ettiği (marjlı) olasılıkların standart sapması
      {phase}_bkmax_{H|D|A}  bireysel şirketler arasındaki en yüksek oran
    """
    engine = engine or get_engine()

    def build() -> pd.DataFrame:
        q = text("""
            SELECT q.match_id, b.code AS bk, b.kind AS bk_kind, q.market, q.line, q.phase, q.o1, q.ox, q.o2
            FROM odds_quotes q JOIN bookmakers b ON b.id = q.bookmaker_id
            WHERE q.phase IN ('early', 'closing')
        """)
        frames = []
        with engine.connect() as conn:
            for chunk in pd.read_sql(q, conn, chunksize=500_000):
                frames.append(chunk)
        long = pd.concat(frames, ignore_index=True) if frames else pd.DataFrame(
            columns=["match_id", "bk", "bk_kind", "market", "line", "phase", "o1", "ox", "o2"])
        out = pd.DataFrame({"match_id": np.sort(long["match_id"].unique())}).set_index("match_id")
        x12 = long[long["market"] == "1X2"]
        for phase in PHASES:
            ph = x12[x12["phase"] == phase]
            for bk in WIDE_BOOKMAKERS:
                sub = ph[ph["bk"] == bk].set_index("match_id")
                out[f"{phase}_{bk}_H"] = sub["o1"]
                out[f"{phase}_{bk}_D"] = sub["ox"]
                out[f"{phase}_{bk}_A"] = sub["o2"]
            ind = ph[ph["bk_kind"] != "aggregate"].copy()
            if len(ind):
                for sel, col in (("H", "o1"), ("D", "ox"), ("A", "o2")):
                    ind[f"ip_{sel}"] = 1.0 / ind[col]
                g = ind.groupby("match_id")
                out[f"{phase}_n_bk"] = g.size()
                for sel, col in (("H", "o1"), ("D", "ox"), ("A", "o2")):
                    out[f"{phase}_disp_{sel}"] = g[f"ip_{sel}"].std(ddof=0)
                    out[f"{phase}_bkmax_{sel}"] = g[col].max()
            else:
                out[f"{phase}_n_bk"] = np.nan
            ou = long[(long["market"] == "OU") & (long["phase"] == phase) & (long["line"] == 2.5)]
            for bk in WIDE_BOOKMAKERS:
                sub = ou[ou["bk"] == bk].set_index("match_id")
                out[f"{phase}_{bk}_O"] = sub["o1"]
                out[f"{phase}_{bk}_U"] = sub["o2"]
            ah = long[(long["market"] == "AH") & (long["phase"] == phase) & (long["bk"] == "AVG")]
            ah = ah.drop_duplicates("match_id").set_index("match_id")
            out[f"{phase}_AH_line"] = ah["line"]
            out[f"{phase}_AVG_AHH"] = ah["o1"]
            out[f"{phase}_AVG_AHA"] = ah["o2"]
        out[[c for c in out.columns if c.endswith("_n_bk")]] = out[[c for c in out.columns if c.endswith("_n_bk")]].fillna(0)
        return out.reset_index()

    return _cached("odds_wide", engine, build, use_cache)


@dataclass
class Dataset:
    matches: pd.DataFrame
    odds: pd.DataFrame  # geniş oran tablosu, match_id ile hizalı DEĞİL (birleştirmek için merge kullanın)

    def played(self) -> pd.DataFrame:
        return self.matches[self.matches["status"] == "played"]

    def merged(self) -> pd.DataFrame:
        return self.matches.merge(self.odds, on="match_id", how="left")


def load_dataset(engine=None, *, use_cache: bool = True) -> Dataset:
    engine = engine or get_engine()
    return Dataset(load_matches(engine, use_cache=use_cache), load_odds_wide(engine, use_cache=use_cache))
