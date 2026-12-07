"""Veritabanından katalog yanıtları (ligler, takımlar, maçlar, veri kalitesi).

API ve statik anlık görüntü dışa aktarımı aynı fonksiyonları kullanır (docs/API.md §1–4, §8).
"""
from __future__ import annotations

import time
from datetime import date, datetime, timezone
from typing import Any

import pandas as pd
from sqlalchemy import text

from .. import __version__
from ..db.engine import get_engine
from ..leagues import ALL_LEAGUES

DISCLAIMER = ("Bu sistem geçmiş verilerden olasılık tahmini üretir; kesin sonuç iddia etmez ve bahis "
              "tavsiyesi değildir. Oran örüntüleri geçmişte gözlenen istatistiksel ilişkilerdir, "
              "gelecekte tekrar etmeyebilir.")

_cache: dict[str, tuple[float, Any]] = {}


def _cached(key: str, ttl: float, fn):
    now = time.time()
    hit = _cache.get(key)
    if hit and now - hit[0] < ttl:
        return hit[1]
    val = fn()
    _cache[key] = (now, val)
    return val


def clear_cache() -> None:
    _cache.clear()


def _iso(v) -> str | None:
    if v is None or (isinstance(v, float) and pd.isna(v)) or v is pd.NaT:
        return None
    if isinstance(v, pd.Timestamp):
        v = v.to_pydatetime()
    if isinstance(v, datetime):
        if v.tzinfo is None:
            v = v.replace(tzinfo=timezone.utc)
        return v.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    if isinstance(v, date):
        return v.isoformat()
    return str(v)


def sources(engine=None) -> list[dict[str, Any]]:
    engine = engine or get_engine()
    with engine.connect() as conn:
        rows = conn.execute(text(
            "SELECT code, name, url, status, status_detail, attribution, license_note, last_checked_at "
            "FROM data_sources ORDER BY id")).mappings().all()
    return [{**dict(r), "last_checked_at": _iso(r["last_checked_at"])} for r in rows]


def meta(engine=None, *, data_mode: str = "live", models_trained_at: str | None = None) -> dict[str, Any]:
    engine = engine or get_engine()
    with engine.connect() as conn:
        cutoff = conn.execute(text("SELECT max(match_date) FROM matches WHERE status='played'")).scalar()
    return {
        "app": "Çift Modelli Futbol Analiz",
        "version": __version__,
        "data_mode": data_mode,
        "generated_at": _iso(datetime.now(timezone.utc)),
        "data_cutoff": _iso(cutoff),
        "models_trained_at": models_trained_at,
        "sources": sources(engine),
        "disclaimer": DISCLAIMER,
    }


def leagues(engine=None) -> list[dict[str, Any]]:
    engine = engine or get_engine()

    def build():
        q = text("""
            SELECT l.code, l.name, l.country, l.tier, l.kind,
                   count(*) FILTER (WHERE m.status='played') AS n_matches,
                   count(*) FILTER (WHERE m.status='scheduled' AND m.match_date >= CURRENT_DATE - 1) AS n_upcoming,
                   min(m.season) FILTER (WHERE m.status='played') AS first_season,
                   max(m.season) AS last_season,
                   avg(CASE WHEN st.h_shots IS NOT NULL THEN 1.0 ELSE 0.0 END) FILTER (WHERE m.status='played') AS stats_share,
                   bool_or(st.h_xg IS NOT NULL) AS has_xg
            FROM leagues l
            JOIN matches m ON m.league_id = l.id
            LEFT JOIN match_stats st ON st.match_id = m.id
            GROUP BY l.code, l.name, l.country, l.tier, l.kind
        """)
        q2 = text("""
            SELECT l.code, bool_or(q.phase = 'closing') AS has_closing
            FROM odds_quotes q JOIN matches m ON m.id = q.match_id JOIN leagues l ON l.id = m.league_id
            WHERE q.market = '1X2' AND q.phase = 'closing'
            GROUP BY l.code
        """)
        with engine.connect() as conn:
            rows = conn.execute(q).mappings().all()
            closing = {r[0]: bool(r[1]) for r in conn.execute(q2)}
        order = {c: i for i, c in enumerate(ALL_LEAGUES)}
        out = []
        for r in rows:
            out.append({
                "code": r["code"], "name": r["name"], "country": r["country"], "tier": r["tier"],
                "kind": r["kind"], "n_matches": int(r["n_matches"] or 0), "n_upcoming": int(r["n_upcoming"] or 0),
                "first_season": r["first_season"], "last_season": r["last_season"],
                "has_stats": bool((r["stats_share"] or 0) > 0.5), "has_xg": bool(r["has_xg"]),
                "has_closing_odds": closing.get(r["code"], False),
            })
        out.sort(key=lambda x: order.get(x["code"], 999))
        return out

    return _cached("leagues", 300, build)


def teams(league_code: str, engine=None, elo: dict[int, float] | None = None) -> list[dict[str, Any]]:
    """Ligin son iki sezonunda oynamış veya planlanmış maçı olan takımlar."""
    engine = engine or get_engine()
    q = text("""
        WITH lm AS (
            SELECT m.* FROM matches m JOIN leagues l ON l.id = m.league_id WHERE l.code = :code
        ), recent AS (
            SELECT DISTINCT season FROM lm ORDER BY season DESC LIMIT 2
        ), t AS (
            SELECT home_team_id AS team_id FROM lm WHERE season IN (SELECT season FROM recent)
            UNION SELECT away_team_id FROM lm WHERE season IN (SELECT season FROM recent)
        )
        SELECT tm.id, tm.name,
               (SELECT count(*) FROM matches x WHERE x.status='played' AND (x.home_team_id=tm.id OR x.away_team_id=tm.id)) AS n_matches,
               (SELECT max(match_date) FROM matches x WHERE x.status='played' AND (x.home_team_id=tm.id OR x.away_team_id=tm.id)) AS last_match_date,
               (SELECT count(*) FROM lm x WHERE x.status='scheduled' AND x.match_date >= CURRENT_DATE - 1 AND (x.home_team_id=tm.id OR x.away_team_id=tm.id)) AS n_upcoming
        FROM t JOIN teams tm ON tm.id = t.team_id
        ORDER BY tm.name
    """)
    with engine.connect() as conn:
        rows = conn.execute(q, {"code": league_code}).mappings().all()
    return [{"id": r["id"], "name": r["name"], "n_matches": int(r["n_matches"]),
             "last_match_date": _iso(r["last_match_date"]), "elo": (elo or {}).get(r["id"]),
             "n_upcoming": int(r["n_upcoming"])} for r in rows]


def _match_obj(r, analysis_ids: set[int] | None, now: datetime | None = None) -> dict[str, Any]:
    """`analysis_ids`: analizi üretilebilen maç kimlikleri; verilmezse `has_analysis` null (bilinmiyor) döner."""
    played = r["status"] == "played"
    now = now or datetime.now(timezone.utc)
    ko = r["kickoff_utc"]
    if isinstance(ko, datetime) and ko.tzinfo is None:
        ko = ko.replace(tzinfo=timezone.utc)
    md = r["match_date"]
    started = (ko <= now) if isinstance(ko, datetime) else (isinstance(md, date) and md < now.date())
    return {
        "id": int(r["id"]), "league_code": r["league_code"], "league_name": r["league_name"],
        "country": r["country"], "season": r["season"], "date": _iso(r["match_date"]),
        "kickoff_utc": _iso(r["kickoff_utc"]),
        "home": {"id": r["home_id"], "name": r["home"]}, "away": {"id": r["away_id"], "name": r["away"]},
        "status": r["status"],
        "score": ({"home": r["fthg"], "away": r["ftag"], "ht_home": r["hthg"], "ht_away": r["htag"]}
                  if played else None),
        "has_odds": bool(r["has_odds"]),
        "has_analysis": None if analysis_ids is None else int(r["id"]) in analysis_ids,
        # Başlama saati geçmiş ama sonucu henüz kaynağa işlenmemiş maç
        "result_pending": bool(not played and started),
    }


_MATCH_SQL = """
    SELECT m.id, l.code AS league_code, l.name AS league_name, l.country, m.season, m.match_date,
           m.kickoff_utc, m.status, m.fthg, m.ftag, m.hthg, m.htag,
           ht.id AS home_id, ht.name AS home, at.id AS away_id, at.name AS away,
           EXISTS (SELECT 1 FROM odds_quotes q WHERE q.match_id = m.id AND q.market = '1X2') AS has_odds
    FROM matches m
    JOIN leagues l ON l.id = m.league_id
    JOIN teams ht ON ht.id = m.home_team_id
    JOIN teams at ON at.id = m.away_team_id
"""


def matches(*, league: str | None = None, team_id: int | None = None, status: str = "upcoming",
            limit: int = 50, engine=None, analysis_ids: set[int] | None = None,
            today: date | None = None) -> list[dict[str, Any]]:
    engine = engine or get_engine()
    today = today or datetime.now(timezone.utc).date()
    where, params = [], {"limit": int(min(max(limit, 1), 500)), "today": today}
    if status == "played":
        where.append("m.status = 'played'")
        order = "m.match_date DESC, m.kickoff_utc DESC NULLS LAST, m.id DESC"
    else:
        where.append("m.status = 'scheduled' AND m.match_date >= :today - 1")
        order = "m.match_date ASC, m.kickoff_utc ASC NULLS LAST, m.id ASC"
    if league:
        where.append("l.code = :league")
        params["league"] = league
    if team_id is not None:
        where.append("(m.home_team_id = :team OR m.away_team_id = :team)")
        params["team"] = int(team_id)
    sql = _MATCH_SQL + " WHERE " + " AND ".join(where) + f" ORDER BY {order} LIMIT :limit"
    with engine.connect() as conn:
        rows = conn.execute(text(sql), params).mappings().all()
    return [_match_obj(r, analysis_ids) for r in rows]


def match_by_id(match_id: int, engine=None) -> dict[str, Any] | None:
    engine = engine or get_engine()
    with engine.connect() as conn:
        r = conn.execute(text(_MATCH_SQL + " WHERE m.id = :id"), {"id": int(match_id)}).mappings().first()
    return _match_obj(r, None) if r else None


def match_odds_summary(match_id: int, engine=None) -> dict[str, dict[str, int]]:
    """Maçın 1X2 oranları, faz başına: bireysel şirket sayısı (`n_bk`) ve toplu kaynak sayısı (`n_agg`: AVG/MAX)."""
    engine = engine or get_engine()
    q = text("""
        SELECT q.phase,
               count(DISTINCT q.bookmaker_id) FILTER (WHERE b.kind <> 'aggregate') AS n_bk,
               count(DISTINCT q.bookmaker_id) FILTER (WHERE b.kind = 'aggregate') AS n_agg
        FROM odds_quotes q JOIN bookmakers b ON b.id = q.bookmaker_id
        WHERE q.match_id = :id AND q.market = '1X2'
        GROUP BY q.phase
    """)
    out = {ph: {"n_bk": 0, "n_agg": 0} for ph in ("early", "closing", "collected")}
    with engine.connect() as conn:
        for ph, nb, na in conn.execute(q, {"id": int(match_id)}):
            out[str(ph)] = {"n_bk": int(nb or 0), "n_agg": int(na or 0)}
    return out


def _xg_detail(xg_seasons: list[str]) -> str:
    """Veri kalitesi sayfasının xG satırı: gerçek xG'li sezonlar veriden (lig bazında kapsama `with_xg`)."""
    if not xg_seasons:
        return "Veride gerçek xG yok; şut tabanlı tahmin (sxG) kullanılır"
    where = (f"{xg_seasons[0]} sezonunda" if len(xg_seasons) == 1
             else f"şu sezonlarda: {', '.join(xg_seasons)}")
    return (f"Gerçek xG veride yalnızca {where} (lig bazında kapsama tabloda; football-data gerçek xG'yi yalnızca "
            "bazı lig/sezon dosyalarında veriyor); gerçek xG'si olmayan maçlarda şut tabanlı tahmin (sxG) kullanılır")


def data_quality(engine=None) -> dict[str, Any]:
    engine = engine or get_engine()

    def build():
        q = text("""
            SELECT l.code, l.name, count(DISTINCT m.season) AS seasons, count(*) AS matches,
                   avg(CASE WHEN st.h_shots IS NOT NULL THEN 1.0 ELSE 0.0 END) AS with_stats,
                   avg(CASE WHEN st.h_xg IS NOT NULL THEN 1.0 ELSE 0.0 END) AS with_xg
            FROM matches m JOIN leagues l ON l.id = m.league_id
            LEFT JOIN match_stats st ON st.match_id = m.id
            WHERE m.status = 'played'
            GROUP BY l.code, l.name
        """)
        q2 = text("""
            SELECT l.code,
                   count(DISTINCT q.match_id) FILTER (WHERE q.phase='early') AS early_m,
                   count(DISTINCT q.match_id) FILTER (WHERE q.phase='closing') AS closing_m,
                   count(*) FILTER (WHERE q.phase='early' AND b.kind <> 'aggregate')::float
                     / NULLIF(count(DISTINCT q.match_id) FILTER (WHERE q.phase='early'), 0) AS bk_avg,
                   count(*) FILTER (WHERE q.phase='closing' AND b.kind <> 'aggregate')::float
                     / NULLIF(count(DISTINCT q.match_id) FILTER (WHERE q.phase='closing'), 0) AS bk_avg_closing
            FROM odds_quotes q JOIN matches m ON m.id = q.match_id JOIN leagues l ON l.id = m.league_id
            JOIN bookmakers b ON b.id = q.bookmaker_id
            WHERE q.market = '1X2' AND m.status = 'played'
            GROUP BY l.code
        """)
        with engine.connect() as conn:
            base = {r["code"]: dict(r) for r in conn.execute(q).mappings()}
            odds = {r["code"]: dict(r) for r in conn.execute(q2).mappings()}
            runs = conn.execute(text(
                "SELECT source_code, started_at, finished_at, status, stats FROM ingest_runs "
                "ORDER BY id DESC LIMIT 10")).mappings().all()
            counts = {k: conn.execute(text(f"SELECT count(*) FROM {k}")).scalar() for k in ("injuries", "lineups", "weather")}
            # Gerçek xG'li sezonlar sabit yazılmaz, veriden okunur (yeni sezonun dosyalarında xG varsa eklenir)
            xg_seasons = sorted(str(r[0]) for r in conn.execute(text(
                "SELECT DISTINCT m.season FROM matches m JOIN match_stats st ON st.match_id = m.id "
                "WHERE m.status = 'played' AND st.h_xg IS NOT NULL")))
        from ..features.availability import source_reason

        srcs = {x["code"]: x for x in sources(engine)}
        order = {c: i for i, c in enumerate(ALL_LEAGUES)}
        lg = []
        for code, b in base.items():
            o = odds.get(code, {})
            n = b["matches"] or 1
            lg.append({"code": code, "name": b["name"], "seasons": int(b["seasons"]), "matches": int(b["matches"]),
                       "with_stats": round(float(b["with_stats"] or 0), 4), "with_xg": round(float(b["with_xg"] or 0), 4),
                       "with_early_odds": round((o.get("early_m") or 0) / n, 4),
                       "with_closing_odds": round((o.get("closing_m") or 0) / n, 4),
                       # erken oranı olmayan liglerde (ek ligler) ortalama kapanış oranlarından
                       "bookmakers_avg": round(float(o.get("bk_avg") or o.get("bk_avg_closing") or 0), 2),
                       "bookmakers_avg_phase": "early" if o.get("bk_avg") else ("closing" if o.get("bk_avg_closing") else None),
                       "bookmakers_avg_early": round(float(o.get("bk_avg") or 0), 2),
                       "bookmakers_avg_closing": round(float(o.get("bk_avg_closing") or 0), 2)})
        lg.sort(key=lambda x: order.get(x["code"], 999))
        variables = [
            {"key": "results", "label": "Sonuçlar ve skorlar", "status": "ok", "source": "football-data.co.uk",
             "detail": "Tüm ligler"},
            {"key": "stats", "label": "Şut, isabetli şut, korner, faul, kart", "status": "kismi",
             "source": "football-data.co.uk", "detail": "Ana liglerde; ek liglerde yok"},
            {"key": "xg", "label": "xG / xGA", "status": "kismi", "source": "football-data.co.uk",
             "detail": _xg_detail(xg_seasons)},
            {"key": "odds", "label": "1X2, Alt/Üst 2.5, Asya handikapı oranları", "status": "ok",
             "source": "football-data.co.uk", "detail": "Erken (Cuma/Salı) ve kapanış; KG oranı yok"},
            {"key": "odds_timeseries", "label": "Oran zaman serisi", "status": "kismi", "source": "Sistem toplayıcısı",
             "detail": "Geçmişte yalnızca erken ve kapanış; gelecek maçlarda toplayıcı çalıştıkça birikir"},
            {"key": "injuries", "label": "Sakatlık ve cezalı oyuncular",
             "status": "ok" if counts["injuries"] else "yok", "source": "API-Football",
             "detail": f"{counts['injuries']} kayıt" if counts["injuries"] else source_reason("api-football", srcs)},
            {"key": "lineups", "label": "İlk 11 ve oyuncu performansı",
             "status": "ok" if counts["lineups"] else "yok", "source": "API-Football",
             "detail": f"{counts['lineups']} kayıt" if counts["lineups"] else source_reason("api-football", srcs)},
            {"key": "weather", "label": "Hava durumu ve saha koşulları",
             "status": "ok" if counts["weather"] else "yok", "source": "Open-Meteo",
             "detail": (f"{counts['weather']} kayıt" if counts["weather"] else
                        source_reason("open-meteo", srcs) + " Stadyum koordinatları dosyası gerekir.")},
            {"key": "tactics", "label": "Taktiksel eşleşme", "status": "kismi", "source": "Türetilmiş",
             "detail": "Gerçek taktik veri yok; şut/korner/faul profillerinden istatistiksel stil eşleşmesi"},
        ]
        return {"leagues": lg, "variables": variables, "sources": list(srcs.values()),
                "ingest_runs": [{"source": r["source_code"], "started_at": _iso(r["started_at"]),
                                 "finished_at": _iso(r["finished_at"]), "status": r["status"],
                                 "stats": r["stats"]} for r in runs]}

    return _cached("data_quality", 600, build)
