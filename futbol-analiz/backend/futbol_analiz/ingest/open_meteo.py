"""Open-Meteo hava durumu bağlayıcısı (CC BY 4.0) — isteğe bağlı.

Gereken: stadyum koordinatları. `data/venues.csv` dosyası (country,team,stadium,latitude,longitude)
`import-venues` komutuyla `venues` tablosuna yüklenir. Koordinatı olmayan takımın maçına hava
durumu yazılmaz (uydurulmaz).

Geçmiş maçlar: archive-api.open-meteo.com, gelecek maçlar: api.open-meteo.com/v1/forecast.
Başlama saatindeki saatlik değerler kullanılır.
Durum (2026-12-06): geliştirme ortamının ağ politikası bu adresleri engelliyor; canlı doğrulanmadı.
"""
from __future__ import annotations

import csv
import logging
from datetime import date, datetime, timedelta, timezone
from pathlib import Path
from typing import Any

from sqlalchemy import and_, select

from ..config import Settings, get_settings
from ..db import schema as s
from ..db.engine import get_engine, init_db, set_source_status, upsert, utcnow
from .http import FetchError, Http

log = logging.getLogger(__name__)
SOURCE = "open-meteo"
ARCHIVE = "https://archive-api.open-meteo.com/v1/archive"
FORECAST = "https://api.open-meteo.com/v1/forecast"
HOURLY = "temperature_2m,precipitation,wind_speed_10m,relative_humidity_2m,weather_code"


def import_venues(path: Path, engine=None) -> int:
    engine = engine or get_engine()
    rows = []
    with engine.begin() as conn:
        tid = {(r.country, r.name): r.id for r in conn.execute(select(s.teams.c.id, s.teams.c.country, s.teams.c.name))}
        with open(path, newline="", encoding="utf-8") as f:
            for r in csv.DictReader(f):
                key = (r["country"].strip(), r["team"].strip())
                if key not in tid:
                    log.warning("Takım bulunamadı: %s", key)
                    continue
                rows.append({"team_id": tid[key], "stadium": r.get("stadium") or None,
                             "latitude": float(r["latitude"]), "longitude": float(r["longitude"]),
                             "source_code": "venues-csv"})
        upsert(conn, s.venues, rows, ["team_id"])
    return len(rows)


def pick_hour(payload: dict[str, Any], kickoff_utc: datetime) -> dict[str, Any] | None:
    """Saatlik seriden başlama saatine en yakın kaydı seçer (Open-Meteo yanıt biçimi)."""
    h = payload.get("hourly") or {}
    times = h.get("time") or []
    if not times:
        return None
    target = kickoff_utc.astimezone(timezone.utc).replace(minute=0, second=0, microsecond=0)
    best, best_d = None, None
    for i, t in enumerate(times):
        ts = datetime.fromisoformat(t).replace(tzinfo=timezone.utc)
        d = abs((ts - target).total_seconds())
        if best_d is None or d < best_d:
            best, best_d = i, d
    if best is None or best_d > 3 * 3600:
        return None

    def val(k: str):
        arr = h.get(k) or []
        return arr[best] if best < len(arr) else None

    return {"temperature_c": val("temperature_2m"), "precipitation_mm": val("precipitation"),
            "wind_kmh": val("wind_speed_10m"), "humidity": val("relative_humidity_2m"),
            "weather_code": val("weather_code")}


def collect(*, since: date | None = None, until: date | None = None, settings: Settings | None = None,
            engine=None) -> dict[str, Any]:
    settings = settings or get_settings()
    engine = engine or get_engine(settings.database_url)
    init_db(engine)
    if not settings.open_meteo_enabled:
        with engine.begin() as conn:
            set_source_status(conn, SOURCE, "not_configured", "FA_OPEN_METEO=1 ile etkinleştirilmedi")
        return {"status": "not_configured"}
    today = datetime.now(timezone.utc).date()
    since = since or today - timedelta(days=7)
    until = until or today + timedelta(days=7)
    with engine.connect() as conn:
        rows = conn.execute(
            select(s.matches.c.id, s.matches.c.kickoff_utc, s.venues.c.latitude, s.venues.c.longitude)
            .join(s.venues, s.venues.c.team_id == s.matches.c.home_team_id)
            .where(and_(s.matches.c.match_date.between(since, until), s.matches.c.kickoff_utc.is_not(None)))
        ).all()
    out, errors = [], 0
    with Http(settings) as http:
        for r in rows:
            d = r.kickoff_utc.date()
            url = ARCHIVE if d < today - timedelta(days=5) else FORECAST
            try:
                resp = http.get(url, params={"latitude": r.latitude, "longitude": r.longitude,
                                             "start_date": d.isoformat(), "end_date": d.isoformat(),
                                             "hourly": HOURLY, "timezone": "UTC"})
                if resp.status_code != 200:
                    errors += 1
                    continue
                rec = pick_hour(resp.json(), r.kickoff_utc)
            except FetchError:
                errors += 1
                continue
            if rec:
                out.append({"match_id": r.id, **rec, "fetched_at": utcnow(), "source_code": SOURCE})
    with engine.begin() as conn:
        upsert(conn, s.weather, out, ["match_id"])
        set_source_status(conn, SOURCE, "active" if out or not errors else "unavailable",
                          f"{len(out)} maç, {errors} hata")
    return {"status": "ok", "written": len(out), "errors": errors, "candidates": len(rows)}
