"""API-Football v3 bağlayıcısı: sakatlık/cezalar, ilk 11 ve oyuncu puanları, zaman damgalı oranlar (KG dahil).

Durum (2026-12-06): bu ortamda API `"Your account is suspended"` döndürüyor; bu yüzden bağlayıcı
canlı olarak doğrulanamadı. Yanıt biçimleri API-Football v3 belgelerine göre yazıldı ve birim
testlerinde belge biçimli örneklerle sınandı. Hesap etkinleştiğinde:

    FA_API_FOOTBALL_KEY=... python -m futbol_analiz collect-api-football --days 3

Lig kimlikleri ilk kullanımda /leagues uç noktasıyla doğrulanır; ülke uyuşmazsa o lig atlanır
(yanlış eşleşmiş veri yazılmaz).
"""
from __future__ import annotations

import logging
import re
import unicodedata
from datetime import date, datetime, timedelta, timezone
from difflib import SequenceMatcher
from typing import Any

from sqlalchemy import and_, delete, select

from ..config import Settings, get_settings
from ..db import schema as s
from ..db.engine import get_engine, id_map, init_db, set_source_status, upsert, utcnow
from ..leagues import ALL_LEAGUES
from .http import Http

log = logging.getLogger(__name__)
SOURCE = "api-football"

# football-data kodu -> (API-Football lig kimliği, beklenen ülke adı [API'nin İngilizce adı])
LEAGUE_IDS: dict[str, tuple[int, str]] = {
    "E0": (39, "England"), "E1": (40, "England"), "E2": (41, "England"), "E3": (42, "England"),
    "EC": (43, "England"), "SC0": (179, "Scotland"), "SC1": (180, "Scotland"), "SC2": (183, "Scotland"),
    "SC3": (184, "Scotland"), "D1": (78, "Germany"), "D2": (79, "Germany"), "I1": (135, "Italy"),
    "I2": (136, "Italy"), "SP1": (140, "Spain"), "SP2": (141, "Spain"), "F1": (61, "France"),
    "F2": (62, "France"), "N1": (88, "Netherlands"), "B1": (144, "Belgium"), "P1": (94, "Portugal"),
    "T1": (203, "Turkey"), "G1": (197, "Greece"), "ARG": (128, "Argentina"), "AUT": (218, "Austria"),
    "BRA": (71, "Brazil"), "CHN": (169, "China"), "DNK": (119, "Denmark"), "FIN": (244, "Finland"),
    "IRL": (357, "Ireland"), "JPN": (98, "Japan"), "MEX": (262, "Mexico"), "NOR": (103, "Norway"),
    "POL": (106, "Poland"), "ROU": (283, "Romania"), "RUS": (235, "Russia"), "SWE": (113, "Sweden"),
    "SWZ": (207, "Switzerland"), "USA": (253, "USA"),
}

_STOP = {"fc", "cf", "sk", "fk", "ac", "as", "sc", "afc", "cd", "ud", "sd", "rc", "club", "de", "spor",
         "kulubu", "the", "calcio", "1", "jk", "if", "bk", "ssc", "ss", "us", "sv", "vfb", "vfl", "tsg"}


class ApiFootballError(RuntimeError):
    pass


def norm_name(name: str) -> str:
    n = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode().lower()
    n = re.sub(r"[^a-z0-9 ]", " ", n)
    toks = [t for t in n.split() if t not in _STOP]
    return " ".join(toks) or n.strip()


def name_similarity(a: str, b: str) -> float:
    na, nb = norm_name(a), norm_name(b)
    if not na or not nb:
        return 0.0
    if na == nb or na in nb or nb in na:
        return 1.0
    return SequenceMatcher(None, na, nb).ratio()


class ApiFootball:
    def __init__(self, settings: Settings | None = None, http: Http | None = None):
        self.settings = settings or get_settings()
        self.http = http or Http(self.settings)
        self.base = self.settings.api_football_base.rstrip("/")
        self._verified: dict[str, bool] = {}

    def _headers(self) -> dict[str, str]:
        # Anahtar ortam değişkeninden gelir; ağ vekili kendi kimlik bilgisini ekliyorsa sahte değer yeterli.
        return {"x-apisports-key": self.settings.api_football_key or "proxy-injected"}

    def get(self, path: str, **params: Any) -> list[dict[str, Any]]:
        r = self.http.get(f"{self.base}/{path.lstrip('/')}", headers=self._headers(), params=params)
        if r.status_code != 200:
            raise ApiFootballError(f"HTTP {r.status_code}: {path}")
        body = r.json()
        errors = body.get("errors")
        if errors and (isinstance(errors, dict) and errors or isinstance(errors, list) and errors):
            raise ApiFootballError(f"API hatası: {errors}")
        return body.get("response", [])

    def status(self) -> tuple[bool, str]:
        try:
            r = self.http.get(f"{self.base}/status", headers=self._headers())
            body = r.json()
        except Exception as e:  # ağ hatası
            return False, f"Bağlantı hatası: {e}"
        errors = body.get("errors")
        if errors:
            msg = errors if isinstance(errors, str) else "; ".join(f"{v}" for v in (errors.values() if isinstance(errors, dict) else errors))
            return False, f"API hatası: {msg}"
        return True, "Erişilebilir"

    def verify_league(self, code: str) -> bool:
        if code in self._verified:
            return self._verified[code]
        lid, country = LEAGUE_IDS[code]
        ok = False
        try:
            resp = self.get("leagues", id=lid)
            ok = bool(resp) and (resp[0].get("country", {}).get("name") == country)
        except ApiFootballError as e:
            log.warning("Lig doğrulanamadı %s: %s", code, e)
        self._verified[code] = ok
        return ok


# ---------------------------------------------------------------- ayrıştırıcılar (birim test edilebilir)

def parse_fixtures(resp: list[dict[str, Any]]) -> list[dict[str, Any]]:
    out = []
    for f in resp:
        fx, teams = f.get("fixture", {}), f.get("teams", {})
        ts = fx.get("timestamp")
        out.append({
            "fixture_id": fx.get("id"),
            "kickoff_utc": datetime.fromtimestamp(ts, tz=timezone.utc) if ts else None,
            "venue": (fx.get("venue") or {}).get("name"),
            "home_ext_id": teams.get("home", {}).get("id"), "home": teams.get("home", {}).get("name"),
            "away_ext_id": teams.get("away", {}).get("id"), "away": teams.get("away", {}).get("name"),
            "season": f.get("league", {}).get("season"),
        })
    return out


def parse_injuries(resp: list[dict[str, Any]]) -> list[dict[str, Any]]:
    out = []
    for it in resp:
        p, t = it.get("player", {}), it.get("team", {})
        typ = (p.get("type") or "").lower()
        reason = p.get("reason") or ""
        kind = "suspension" if ("card" in reason.lower() or "suspend" in reason.lower()) else (
            "doubtful" if "question" in typ or "doubt" in typ else "injury")
        out.append({"team_ext_id": t.get("id"), "team": t.get("name"), "player_name": p.get("name"),
                    "kind": kind, "reason": reason or None,
                    "fixture_id": (it.get("fixture") or {}).get("id")})
    return out


def parse_lineups(resp: list[dict[str, Any]], players: list[dict[str, Any]] | None = None) -> list[dict[str, Any]]:
    ratings: dict[int, float] = {}
    for team in players or []:
        for pl in team.get("players", []):
            pid = (pl.get("player") or {}).get("id")
            st = (pl.get("statistics") or [{}])[0]
            r = (st.get("games") or {}).get("rating")
            if pid is not None and r not in (None, ""):
                try:
                    ratings[pid] = float(r)
                except ValueError:
                    pass
    out = []
    for team in resp:
        t = team.get("team", {})
        for starting, key in ((True, "startXI"), (False, "substitutes")):
            for e in team.get(key) or []:
                p = e.get("player", {})
                out.append({"team_ext_id": t.get("id"), "team": t.get("name"), "formation": team.get("formation"),
                            "player_name": p.get("name"), "position": p.get("pos"), "is_starting": starting,
                            "rating": ratings.get(p.get("id"))})
    return out


_MARKETS = {"Match Winner": "1X2", "Goals Over/Under": "OU", "Both Teams Score": "BTTS"}


def parse_odds(resp: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """/odds yanıtı -> şirket bazında 1X2, OU (tüm çizgiler) ve KG kayıtları (zaman damgalı)."""
    out = []
    for item in resp:
        upd = item.get("update")
        captured = datetime.fromisoformat(upd.replace("Z", "+00:00")) if upd else None
        for bk in item.get("bookmakers", []):
            for bet in bk.get("bets", []):
                market = _MARKETS.get(bet.get("name"))
                if not market:
                    continue
                vals = {v.get("value"): v.get("odd") for v in bet.get("values", [])}
                if market == "1X2":
                    rows = [(0.0, vals.get("Home"), vals.get("Draw"), vals.get("Away"))]
                elif market == "BTTS":
                    rows = [(0.0, vals.get("Yes"), None, vals.get("No"))]
                else:
                    lines: dict[float, dict[str, str]] = {}
                    for k, v in vals.items():
                        m = re.match(r"(Over|Under)\s+([0-9.]+)", str(k))
                        if m:
                            lines.setdefault(float(m.group(2)), {})[m.group(1)] = v
                    rows = [(ln, d.get("Over"), None, d.get("Under")) for ln, d in lines.items()]
                for line, o1, ox, o2 in rows:
                    try:
                        o1f = float(o1) if o1 else None
                        oxf = float(ox) if ox else None
                        o2f = float(o2) if o2 else None
                    except ValueError:
                        continue
                    if o1f is None or o2f is None or (market == "1X2" and oxf is None):
                        continue
                    out.append({"bookmaker": bk.get("name"), "market": market, "line": line,
                                "o1": o1f, "ox": oxf, "o2": o2f, "captured_at": captured})
    return out


# ---------------------------------------------------------------- eşleştirme ve yazma

def match_fixture(conn, league_code: str, kickoff: datetime, home: str, away: str) -> int | None:
    """API maçını football-data maçına eşler: aynı lig, ±1 gün, en yüksek isim benzerliği (≥0,6)."""
    lid = id_map(conn, s.leagues)[league_code]
    d = kickoff.date()
    ht, at = s.teams.alias("ht"), s.teams.alias("at")
    cand = conn.execute(
        select(s.matches.c.id, ht.c.name.label("h"), at.c.name.label("a"))
        .join(ht, ht.c.id == s.matches.c.home_team_id)
        .join(at, at.c.id == s.matches.c.away_team_id)
        .where(and_(s.matches.c.league_id == lid,
                    s.matches.c.match_date.between(d - timedelta(days=1), d + timedelta(days=1))))
    ).all()
    best, best_score = None, 0.0
    for r in cand:
        sc = min(name_similarity(home, r.h), name_similarity(away, r.a))
        if sc > best_score:
            best, best_score = r.id, sc
    return best if best_score >= 0.6 else None


def collect(*, days: int = 3, settings: Settings | None = None, engine=None,
            leagues: list[str] | None = None, today: date | None = None) -> dict[str, Any]:
    """Önümüzdeki `days` gündeki maçlar için sakatlık, kadro (açıklandıysa) ve oranları toplar."""
    settings = settings or get_settings()
    engine = engine or get_engine(settings.database_url)
    init_db(engine)
    api = ApiFootball(settings)
    ok, detail = api.status()
    with engine.begin() as conn:
        set_source_status(conn, SOURCE, "active" if ok else "unavailable", detail)
    if not ok:
        return {"status": "unavailable", "detail": detail}
    today = today or datetime.now(timezone.utc).date()
    stats = {"fixtures": 0, "matched": 0, "injuries": 0, "lineups": 0, "odds": 0, "skipped_leagues": []}
    for code in leagues or list(LEAGUE_IDS):
        if code not in ALL_LEAGUES or not api.verify_league(code):
            stats["skipped_leagues"].append(code)
            continue
        lid, _ = LEAGUE_IDS[code]
        season = today.year if ALL_LEAGUES[code].calendar_year else (today.year if today.month >= 7 else today.year - 1)
        fixtures = parse_fixtures(api.get("fixtures", league=lid, season=season,
                                          **{"from": today.isoformat(), "to": (today + timedelta(days=days)).isoformat()}))
        stats["fixtures"] += len(fixtures)
        for fx in fixtures:
            if not fx["kickoff_utc"]:
                continue
            with engine.begin() as conn:
                mid = match_fixture(conn, code, fx["kickoff_utc"], fx["home"], fx["away"])
                if mid is None:
                    continue
                stats["matched"] += 1
                row = conn.execute(select(s.matches.c.home_team_id, s.matches.c.away_team_id)
                                   .where(s.matches.c.id == mid)).one()
                team_of = {fx["home_ext_id"]: row.home_team_id, fx["away_ext_id"]: row.away_team_id}
                inj = parse_injuries(api.get("injuries", fixture=fx["fixture_id"]))
                conn.execute(delete(s.injuries).where(and_(s.injuries.c.match_id == mid,
                                                           s.injuries.c.source_code == SOURCE)))
                for i in inj:
                    if i["team_ext_id"] in team_of and i["player_name"]:
                        conn.execute(s.injuries.insert().values(
                            match_id=mid, team_id=team_of[i["team_ext_id"]], player_name=i["player_name"],
                            kind=i["kind"], reason=i["reason"], reported_at=utcnow(), source_code=SOURCE))
                        stats["injuries"] += 1
                lu = parse_lineups(api.get("fixtures/lineups", fixture=fx["fixture_id"]))
                if lu:
                    conn.execute(delete(s.lineups).where(s.lineups.c.match_id == mid))
                    for p in lu:
                        if p["team_ext_id"] in team_of and p["player_name"]:
                            conn.execute(s.lineups.insert().values(
                                match_id=mid, team_id=team_of[p["team_ext_id"]], formation=p["formation"],
                                player_name=p["player_name"], position=p["position"],
                                is_starting=p["is_starting"], rating=p["rating"], source_code=SOURCE))
                            stats["lineups"] += 1
                odds = parse_odds(api.get("odds", fixture=fx["fixture_id"]))
                apif = id_map(conn, s.bookmakers)["APIF"]
                rows = []
                for o in odds:
                    ts = (o["captured_at"] or utcnow()).astimezone(timezone.utc).replace(microsecond=0)
                    # şirket adı satırın kimliğine katılır: APIF + ad (snap_key içinde)
                    key = f"collected@{ts.strftime('%Y-%m-%dT%H:%M:%SZ')}#{o['bookmaker'][:12]}"
                    rows.append({"match_id": mid, "bookmaker_id": apif, "market": o["market"], "line": o["line"],
                                 "phase": "collected", "captured_at": ts, "snap_key": key[:40],
                                 "o1": o["o1"], "ox": o["ox"], "o2": o["o2"], "source_code": SOURCE})
                upsert(conn, s.odds_quotes, rows, ["match_id", "bookmaker_id", "market", "line", "snap_key"],
                       update_cols=["o1", "ox", "o2"])
                stats["odds"] += len(rows)
    return {"status": "ok", **stats}
