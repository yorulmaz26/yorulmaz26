"""football-data.co.uk alıcısı: ana ligler, ek ligler ve gelecek maç (fikstür) dosyaları.

Kaynak sütun anahtarı: https://www.football-data.co.uk/notes.txt
* Kapanışsız sütunlar (B365H ...) = "erken" oran (hafta sonu maçları için Cuma, hafta içi için Salı toplanır).
* "C" ekli sütunlar (B365CH ...) = kapanış oranı.
* Saatler İngiltere saatidir (Europe/London) — UTC'ye bu varsayımla çevrilir.
"""
from __future__ import annotations

import csv
import io
import logging
from collections.abc import Iterable
from dataclasses import dataclass, field
from datetime import date, datetime, timedelta, timezone
from typing import Any
from zoneinfo import ZoneInfo

from sqlalchemy import and_, delete, select

from ..config import Settings, get_settings
from ..db import schema as s
from ..db.engine import get_engine, id_map, init_db, set_source_status, upsert, utcnow
from ..leagues import (
    ALL_LEAGUES,
    EXTRA_BY_COUNTRY,
    EXTRA_LEAGUES,
    MAIN_LEAGUES,
    League,
    current_season_start_year,
    normalize_extra_season,
    season_code,
    season_for_date,
    season_label,
)
from .http import Http

log = logging.getLogger(__name__)
BASE = "https://www.football-data.co.uk"
SOURCE = "football-data"
LONDON = ZoneInfo("Europe/London")

# 1X2: CSV öneki -> şirket kodu. Sıra önemlidir: aynı şirket için ilk dolu önek kullanılır.
X12_PREFIXES: list[tuple[str, str]] = [
    ("B365", "B365"), ("PS", "PS"), ("P", "PS"), ("BW", "BW"), ("IW", "IW"), ("WH", "WH"),
    ("VC", "VC"), ("BV", "BV"), ("LB", "LB"), ("CL", "CL"), ("BFD", "BFD"), ("BMGM", "BMGM"),
    ("PP", "PP"), ("SKB", "SKB"), ("SK", "SK"), ("1XB", "1XB"), ("GB", "GB"), ("SB", "SB"),
    ("SJ", "SJ"), ("SY", "SY"), ("SO", "SO"), ("BS", "BS"), ("BF", "BF"), ("BFE", "BFE"),
    ("Max", "MAX"), ("Avg", "AVG"), ("BbMx", "MAX"), ("BbAv", "AVG"),
]
OU_PREFIXES: list[tuple[str, str]] = [
    ("B365", "B365"), ("P", "PS"), ("PS", "PS"), ("GB", "GB"), ("BFE", "BFE"),
    ("Max", "MAX"), ("Avg", "AVG"), ("BbMx", "MAX"), ("BbAv", "AVG"),
]
AH_PREFIXES: list[tuple[str, str]] = [
    ("B365", "B365"), ("P", "PS"), ("GB", "GB"), ("LB", "LB"), ("BFE", "BFE"),
    ("Max", "MAX"), ("Avg", "AVG"), ("BbMx", "MAX"), ("BbAv", "AVG"),
]
CLOSING_X12_PREFIXES = [p for p in X12_PREFIXES if not p[0].startswith("Bb")]
CLOSING_OU_PREFIXES = [("B365", "B365"), ("P", "PS"), ("PS", "PS"), ("BFE", "BFE"), ("Max", "MAX"), ("Avg", "AVG")]
CLOSING_AH_PREFIXES = [("B365", "B365"), ("P", "PS"), ("BFE", "BFE"), ("Max", "MAX"), ("Avg", "AVG")]

STAT_MAP = {
    "HS": "h_shots", "AS": "a_shots", "HST": "h_sot", "AST": "a_sot",
    "HF": "h_fouls", "AF": "a_fouls", "HC": "h_corners", "AC": "a_corners",
    "HY": "h_yellow", "AY": "a_yellow", "HR": "h_red", "AR": "a_red",
    "HxG": "h_xg", "AxG": "a_xg", "Attendance": "attendance",
}
FLOAT_STATS = {"h_xg", "a_xg"}


@dataclass
class ParsedMatch:
    league_code: str
    season: str
    match_date: date
    home: str
    away: str
    status: str
    kickoff_local: str | None = None
    kickoff_utc: datetime | None = None
    fthg: int | None = None
    ftag: int | None = None
    ftr: str | None = None
    hthg: int | None = None
    htag: int | None = None
    htr: str | None = None
    referee: str | None = None
    stats: dict[str, Any] | None = None
    odds: list[dict[str, Any]] = field(default_factory=list)

    @property
    def source_key(self) -> str:
        return f"fd:{self.league_code}:{self.match_date.isoformat()}:{self.home}:{self.away}"


@dataclass
class ParseReport:
    rows: int = 0
    skipped: int = 0
    reasons: dict[str, int] = field(default_factory=dict)

    def skip(self, why: str) -> None:
        self.skipped += 1
        self.reasons[why] = self.reasons.get(why, 0) + 1


# --------------------------------------------------------------------------- yardımcılar

def decode(content: bytes) -> str:
    for enc in ("utf-8-sig", "cp1252", "latin-1"):
        try:
            return content.decode(enc)
        except UnicodeDecodeError:
            continue
    return content.decode("latin-1", errors="replace")


def read_rows(content: bytes, report: ParseReport) -> list[dict[str, str]]:
    """Bozuk satırlara dayanıklı CSV okuma (fazla boş sütunlar kırpılır)."""
    text = decode(content).replace("\r\n", "\n").replace("\r", "\n")
    reader = csv.reader(io.StringIO(text))
    try:
        header = [h.strip().lstrip("﻿") for h in next(reader)]
    except StopIteration:
        return []
    while header and header[-1] == "":
        header.pop()
    out: list[dict[str, str]] = []
    for row in reader:
        if not row or all(not c.strip() for c in row):
            continue
        if len(row) > len(header):
            extra = row[len(header):]
            if any(c.strip() for c in extra):
                report.skip("fazla_sutun")
                continue
            row = row[: len(header)]
        elif len(row) < len(header):
            row = row + [""] * (len(header) - len(row))
        out.append(dict(zip(header, (c.strip() for c in row))))
    return out


def parse_date(v: str) -> date | None:
    v = (v or "").strip()
    for fmt in ("%d/%m/%Y", "%d/%m/%y", "%Y-%m-%d"):
        try:
            return datetime.strptime(v, fmt).date()
        except ValueError:
            continue
    return None


def parse_time(v: str) -> str | None:
    v = (v or "").strip()
    if len(v) >= 4 and ":" in v:
        hh, mm = v.split(":", 1)
        try:
            h, m = int(hh), int(mm[:2])
            if 0 <= h < 24 and 0 <= m < 60:
                return f"{h:02d}:{m:02d}"
        except ValueError:
            return None
    return None


def to_utc(d: date, hhmm: str | None) -> datetime | None:
    if not hhmm:
        return None
    h, m = map(int, hhmm.split(":"))
    return datetime(d.year, d.month, d.day, h, m, tzinfo=LONDON).astimezone(timezone.utc)


def fnum(v: str | None) -> float | None:
    if v is None:
        return None
    v = v.strip()
    if not v:
        return None
    try:
        x = float(v)
    except ValueError:
        return None
    return x


def inum(v: str | None) -> int | None:
    x = fnum(v)
    if x is None:
        return None
    return int(round(x))


def valid_odds(*vals: float | None) -> bool:
    return all(v is not None and 1.0 < v < 1000.0 for v in vals)


def extract_odds(row: dict[str, str], *, closing_only: bool = False) -> list[dict[str, Any]]:
    """Bir CSV satırından tüm oran kayıtlarını çıkarır."""
    out: list[dict[str, Any]] = []
    seen: set[tuple[str, str, str]] = set()

    def add(bk: str, market: str, phase: str, o1, ox, o2, line: float = 0.0) -> None:
        key = (bk, market, phase)
        if key in seen:
            return
        need = (o1, o2) if market != "1X2" else (o1, ox, o2)
        if not valid_odds(*need):
            return
        seen.add(key)
        out.append({"bk": bk, "market": market, "line": float(line), "phase": phase,
                    "o1": o1, "ox": ox if market == "1X2" else None, "o2": o2})

    phases: list[tuple[str, str]] = [("closing", "C")] if closing_only else [("early", ""), ("closing", "C")]
    for phase, c in phases:
        x12 = CLOSING_X12_PREFIXES if c else X12_PREFIXES
        for pre, bk in x12:
            add(bk, "1X2", phase, fnum(row.get(f"{pre}{c}H")), fnum(row.get(f"{pre}{c}D")),
                fnum(row.get(f"{pre}{c}A")))
        if closing_only:
            continue
        ou = CLOSING_OU_PREFIXES if c else OU_PREFIXES
        for pre, bk in ou:
            add(bk, "OU", phase, fnum(row.get(f"{pre}{c}>2.5")), None, fnum(row.get(f"{pre}{c}<2.5")), 2.5)
        ah = CLOSING_AH_PREFIXES if c else AH_PREFIXES
        market_line = fnum(row.get("AHCh")) if c else (fnum(row.get("AHh")) or fnum(row.get("BbAHh")))
        for pre, bk in ah:
            line = None if c else fnum(row.get(f"{pre}AH"))
            if line is None:
                line = market_line
            if line is None:
                continue
            add(bk, "AH", phase, fnum(row.get(f"{pre}{c}AHH")), None, fnum(row.get(f"{pre}{c}AHA")), line)
    return out


def _result(h: int | None, a: int | None) -> str | None:
    if h is None or a is None:
        return None
    return "H" if h > a else ("A" if h < a else "D")


# --------------------------------------------------------------------------- ayrıştırıcılar

def parse_main_csv(content: bytes, league: League, season: str, report: ParseReport,
                   scheduled: bool = False) -> list[ParsedMatch]:
    out: list[ParsedMatch] = []
    for row in read_rows(content, report):
        d = parse_date(row.get("Date", ""))
        home, away = row.get("HomeTeam", "").strip(), row.get("AwayTeam", "").strip()
        if not d or not home or not away:
            report.skip("eksik_tarih_veya_takim")
            continue
        fthg, ftag = inum(row.get("FTHG") or row.get("HG")), inum(row.get("FTAG") or row.get("AG"))
        played = fthg is not None and ftag is not None and not scheduled
        if not played and not scheduled:
            report.skip("sonuc_yok")
            continue
        t = parse_time(row.get("Time", ""))
        stats = None
        if played:
            st: dict[str, Any] = {}
            for col, name in STAT_MAP.items():
                v = fnum(row.get(col))
                if v is not None:
                    st[name] = v if name in FLOAT_STATS else int(round(v))
            if "h_fouls" not in st and fnum(row.get("HFKC")) is not None:
                st["h_fouls"] = inum(row.get("HFKC"))
                st["a_fouls"] = inum(row.get("AFKC"))
            stats = st or None
        hthg, htag = inum(row.get("HTHG")), inum(row.get("HTAG"))
        pm = ParsedMatch(
            league_code=league.code,
            season=season if not scheduled else season_for_date(d, league.calendar_year),
            match_date=d, home=home, away=away,
            status="played" if played else "scheduled",
            kickoff_local=t, kickoff_utc=to_utc(d, t),
            fthg=fthg if played else None, ftag=ftag if played else None,
            ftr=(row.get("FTR") or row.get("Res") or _result(fthg, ftag)) if played else None,
            hthg=hthg if played else None, htag=htag if played else None,
            htr=(row.get("HTR") or None) if played else None,
            referee=(row.get("Referee") or None),
            stats=stats,
            odds=extract_odds(row),
        )
        if pm.ftr not in (None, "H", "D", "A"):
            pm.ftr = _result(fthg, ftag)
        report.rows += 1
        out.append(pm)
    return out


def parse_extra_csv(content: bytes, report: ParseReport, scheduled: bool = False) -> list[ParsedMatch]:
    out: list[ParsedMatch] = []
    for row in read_rows(content, report):
        league = EXTRA_BY_COUNTRY.get(row.get("Country", "").strip())
        if league is None:
            report.skip("bilinmeyen_ulke")
            continue
        d = parse_date(row.get("Date", ""))
        home, away = row.get("Home", "").strip(), row.get("Away", "").strip()
        if not d or not home or not away:
            report.skip("eksik_tarih_veya_takim")
            continue
        hg, ag = inum(row.get("HG")), inum(row.get("AG"))
        played = hg is not None and ag is not None and not scheduled
        if not played and not scheduled:
            report.skip("sonuc_yok")
            continue
        t = parse_time(row.get("Time", ""))
        season = (normalize_extra_season(row["Season"], league.calendar_year)
                  if row.get("Season") else season_for_date(d, league.calendar_year))
        odds = extract_odds(row, closing_only=not scheduled)
        if scheduled:  # gelecek maç dosyasında 'C'siz sütunlar erken orandır
            odds = [o for o in extract_odds(row) if o["phase"] == "early"]
        out.append(ParsedMatch(
            league_code=league.code, season=season, match_date=d, home=home, away=away,
            status="played" if played else "scheduled", kickoff_local=t, kickoff_utc=to_utc(d, t),
            fthg=hg if played else None, ftag=ag if played else None,
            ftr=(row.get("Res") or _result(hg, ag)) if played else None,
            odds=odds,
        ))
        report.rows += 1
    return out


def parse_fixtures_csv(content: bytes, report: ParseReport) -> list[ParsedMatch]:
    out: list[ParsedMatch] = []
    rows = read_rows(content, report)
    by_div: dict[str, list[dict[str, str]]] = {}
    for r in rows:
        by_div.setdefault(r.get("Div", "").strip(), []).append(r)
    for div, rs in by_div.items():
        league = ALL_LEAGUES.get(div)
        if league is None:
            report.skipped += len(rs)
            continue
        buf = io.StringIO()
        w = csv.DictWriter(buf, fieldnames=list(rs[0].keys()))
        w.writeheader()
        w.writerows(rs)
        out.extend(parse_main_csv(buf.getvalue().encode(), league, "", report, scheduled=True))
    return out


# --------------------------------------------------------------------------- veritabanına yazma

def _before_kickoff(p: ParsedMatch, ts: datetime) -> bool:
    """ts (UTC) maçın başlama saatinden önce mi? Saat bilinmiyorsa maç günü başlangıcı (UTC) sınır alınır."""
    ko = p.kickoff_utc
    if ko is not None:
        ko = ko if ko.tzinfo is not None else ko.replace(tzinfo=timezone.utc)
        return ts < ko
    md = p.match_date if isinstance(p.match_date, date) else None
    return md is None or ts.date() < md


def write_matches(conn, parsed: list[ParsedMatch], *, collected_at: datetime | None = None) -> dict[str, int]:
    """Maçları, istatistikleri ve oranları upsert eder.

    collected_at verilirse, oranlar ayrıca phase='collected' + zaman damgasıyla saklanır
    (gelecek maçların oran zaman serisi).
    """
    if not parsed:
        return {"matches": 0, "odds": 0}
    league_ids = id_map(conn, s.leagues)
    bk_ids = id_map(conn, s.bookmakers)

    team_rows = {(ALL_LEAGUES[p.league_code].country, n) for p in parsed for n in (p.home, p.away)}
    upsert(conn, s.teams, [{"country": c, "name": n} for c, n in sorted(team_rows)], ["country", "name"],
           update_cols=[])
    tid = {(r.country, r.name): r.id for r in conn.execute(select(s.teams.c.id, s.teams.c.country, s.teams.c.name))}

    now = utcnow()
    # Aynı anahtar bir dosyada iki kez geçebilir: son kayıt geçerli
    uniq: dict[str, ParsedMatch] = {p.source_key: p for p in parsed}
    m_rows = []
    for p in uniq.values():
        c = ALL_LEAGUES[p.league_code].country
        m_rows.append({
            "source_key": p.source_key, "league_id": league_ids[p.league_code], "season": p.season,
            "match_date": p.match_date, "kickoff_local": p.kickoff_local, "kickoff_utc": p.kickoff_utc,
            "home_team_id": tid[(c, p.home)], "away_team_id": tid[(c, p.away)], "status": p.status,
            "fthg": p.fthg, "ftag": p.ftag, "ftr": p.ftr, "hthg": p.hthg, "htag": p.htag, "htr": p.htr,
            "referee": p.referee, "source_code": SOURCE, "updated_at": now,
        })
    upsert(conn, s.matches, m_rows, ["source_key"])
    keys = list(uniq.keys())
    mid: dict[str, int] = {}
    for i in range(0, len(keys), 5000):
        part = keys[i:i + 5000]
        for r in conn.execute(select(s.matches.c.source_key, s.matches.c.id).where(s.matches.c.source_key.in_(part))):
            mid[r[0]] = r[1]

    stat_rows = []
    all_stat_cols = [c.name for c in s.match_stats.c if c.name != "match_id"]
    for p in uniq.values():
        if p.stats:
            row = {c: None for c in all_stat_cols}
            row.update(p.stats)
            row["match_id"] = mid[p.source_key]
            stat_rows.append(row)
    upsert(conn, s.match_stats, stat_rows, ["match_id"])

    odds_rows = []
    col_ts = collected_at.astimezone(timezone.utc).replace(microsecond=0) if collected_at is not None else None
    for p in uniq.values():
        # Maç başladıktan sonra alınan 'collected' anlık görüntüsü yazılmaz (değeri fikstür dosyasındaki bayat
        # erken oranın kopyasıdır; maç öncesi zaman serisi gibi gösterilmemeli).
        take_collected = col_ts is not None and _before_kickoff(p, col_ts)
        for o in p.odds:
            base = {
                "match_id": mid[p.source_key], "bookmaker_id": bk_ids[o["bk"]], "market": o["market"],
                "line": o["line"], "o1": o["o1"], "ox": o["ox"], "o2": o["o2"], "source_code": SOURCE,
            }
            odds_rows.append({**base, "phase": o["phase"], "captured_at": None, "snap_key": o["phase"]})
            if take_collected and o["phase"] == "early":
                ts = col_ts
                odds_rows.append({**base, "phase": "collected", "captured_at": ts,
                                  "snap_key": "collected@" + ts.strftime("%Y-%m-%dT%H:%M:%SZ")})
    upsert(conn, s.odds_quotes, odds_rows, ["match_id", "bookmaker_id", "market", "line", "snap_key"],
           update_cols=["o1", "ox", "o2", "phase", "captured_at", "source_code"])
    return {"matches": len(m_rows), "stats": len(stat_rows), "odds": len(odds_rows)}


def dedupe_collected(conn) -> int:
    """Ardışık iki 'collected' anlık görüntüsü aynıysa yenisini siler (zaman serisini sade tutar)."""
    q = (select(s.odds_quotes.c.id, s.odds_quotes.c.match_id, s.odds_quotes.c.bookmaker_id,
                s.odds_quotes.c.market, s.odds_quotes.c.line, s.odds_quotes.c.o1, s.odds_quotes.c.ox,
                s.odds_quotes.c.o2)
         .where(s.odds_quotes.c.phase == "collected")
         .order_by(s.odds_quotes.c.match_id, s.odds_quotes.c.bookmaker_id, s.odds_quotes.c.market,
                   s.odds_quotes.c.line, s.odds_quotes.c.captured_at))
    prev_key, prev_vals, drop = None, None, []
    for r in conn.execute(q):
        key = (r.match_id, r.bookmaker_id, r.market, r.line)
        vals = (r.o1, r.ox, r.o2)
        if key == prev_key and vals == prev_vals:
            drop.append(r.id)
        prev_key, prev_vals = key, vals
    for i in range(0, len(drop), 5000):
        conn.execute(delete(s.odds_quotes).where(s.odds_quotes.c.id.in_(drop[i:i + 5000])))
    return len(drop)


def remove_stale_scheduled(conn, today: date, grace_days: int = 3) -> int:
    """Tarihi geçmiş ama sonucu hiç gelmemiş (ertelenmiş/taşınmış) 'scheduled' kayıtlarını siler."""
    cutoff = today - timedelta(days=grace_days)
    stale = [r[0] for r in conn.execute(
        select(s.matches.c.id).where(and_(s.matches.c.status == "scheduled", s.matches.c.match_date < cutoff)))]
    for i in range(0, len(stale), 2000):
        conn.execute(delete(s.odds_quotes).where(s.odds_quotes.c.match_id.in_(stale[i:i + 2000])))
        conn.execute(delete(s.matches).where(s.matches.c.id.in_(stale[i:i + 2000])))
    return len(stale)


# --------------------------------------------------------------------------- ana giriş

def ingest(
    *,
    settings: Settings | None = None,
    leagues: Iterable[str] | None = None,
    first_year: int | None = None,
    include_extra: bool | None = None,
    include_fixtures: bool = True,
    current_max_age_s: float = 3 * 3600,
    today: date | None = None,
    engine=None,
) -> dict[str, Any]:
    """football-data.co.uk verisini indirip veritabanına yazar.

    Geçmiş sezon dosyaları bir kez indirilir; içinde bulunulan sezon ve fikstürler
    `current_max_age_s` saniyeden eskiyse yenilenir.
    """
    settings = settings or get_settings()
    settings.ensure_dirs()
    engine = engine or get_engine(settings.database_url)
    init_db(engine)
    today = today or datetime.now(timezone.utc).date()
    first_year = first_year or settings.first_season_year
    include_extra = settings.include_extra_leagues if include_extra is None else include_extra
    wanted = set(leagues or settings.leagues or [])
    mains = [lg for lg in MAIN_LEAGUES if not wanted or lg.code in wanted]
    extras = [lg for lg in EXTRA_LEAGUES if include_extra and (not wanted or lg.code in wanted)]
    cur = current_season_start_year(today)
    raw = settings.raw_dir / "football-data"
    stats: dict[str, Any] = {"files": 0, "downloaded": 0, "missing": [], "matches": 0, "odds": 0,
                             "skipped_rows": 0, "skip_reasons": {}}
    started = utcnow()
    with engine.begin() as conn:
        run_id = conn.execute(s.ingest_runs.insert().values(
            source_code=SOURCE, started_at=started, status="running",
            params={"leagues": [lg.code for lg in mains + extras], "first_year": first_year},
        )).inserted_primary_key[0]

    def merge_report(rep: ParseReport) -> None:
        stats["skipped_rows"] += rep.skipped
        for k, v in rep.reasons.items():
            stats["skip_reasons"][k] = stats["skip_reasons"].get(k, 0) + v

    status = "ok"
    try:
        with Http(settings) as http:
            for lg in mains:
                for y in range(first_year, cur + 1):
                    sc = season_code(y)
                    url = f"{BASE}/mmz4281/{sc}/{lg.code}.csv"
                    content, fresh = http.fetch_cached(url, raw / "mmz4281" / sc / f"{lg.code}.csv",
                                                       None if y < cur else current_max_age_s)
                    stats["files"] += 1
                    stats["downloaded"] += int(fresh)
                    if content is None:
                        stats["missing"].append(f"{lg.code}/{sc}")
                        continue
                    rep = ParseReport()
                    parsed = parse_main_csv(content, lg, season_label(y), rep)
                    merge_report(rep)
                    with engine.begin() as conn:
                        w = write_matches(conn, parsed)
                    stats["matches"] += w["matches"]
                    stats["odds"] += w["odds"]
                    log.info("%s %s: %d maç", lg.code, sc, w["matches"])
            for lg in extras:
                url = f"{BASE}/new/{lg.code}.csv"
                content, fresh = http.fetch_cached(url, raw / "new" / f"{lg.code}.csv", current_max_age_s)
                stats["files"] += 1
                stats["downloaded"] += int(fresh)
                if content is None:
                    stats["missing"].append(f"new/{lg.code}")
                    continue
                rep = ParseReport()
                parsed = [p for p in parse_extra_csv(content, rep)
                          if int(str(p.season)[:4]) >= first_year]
                merge_report(rep)
                with engine.begin() as conn:
                    w = write_matches(conn, parsed)
                stats["matches"] += w["matches"]
                stats["odds"] += w["odds"]
            if include_fixtures:
                collected = utcnow()
                fx_stats = {"matches": 0, "odds": 0}
                for name, parser in (("fixtures.csv", parse_fixtures_csv),
                                     ("new_league_fixtures.csv", lambda c, r: parse_extra_csv(c, r, scheduled=True))):
                    content, fresh = http.fetch_cached(f"{BASE}/{name}", raw / name, current_max_age_s)
                    if content is None:
                        stats["missing"].append(name)
                        continue
                    rep = ParseReport()
                    parsed = [p for p in parser(content, rep)
                              if p.league_code in {lg.code for lg in mains + extras} and p.match_date >= today - timedelta(days=1)]
                    merge_report(rep)
                    with engine.begin() as conn:
                        # Önce aynı anahtarlı oynanmış maçları ezmemek için filtrele
                        played_keys = {r[0] for r in conn.execute(
                            select(s.matches.c.source_key).where(
                                and_(s.matches.c.source_key.in_([p.source_key for p in parsed]),
                                     s.matches.c.status == "played")))}
                        parsed = [p for p in parsed if p.source_key not in played_keys]
                        w = write_matches(conn, parsed, collected_at=collected if fresh else None)
                    fx_stats["matches"] += w["matches"]
                    fx_stats["odds"] += w["odds"]
                stats["fixtures"] = fx_stats
            with engine.begin() as conn:
                stats["stale_scheduled_removed"] = remove_stale_scheduled(conn, today)
                stats["duplicate_snapshots_removed"] = dedupe_collected(conn)
                set_source_status(conn, SOURCE, "active",
                                  f"{stats['files']} dosya, {stats['matches']} maç satırı işlendi")
    except Exception as e:  # kayıt düşüp hatayı yükselt
        status = "failed"
        stats["error"] = str(e)
        raise
    finally:
        with engine.begin() as conn:
            conn.execute(s.ingest_runs.update().where(s.ingest_runs.c.id == run_id).values(
                finished_at=utcnow(), status=status, stats=stats))
    return stats
