"""Veritabanı bağlantısı, şema kurulumu ve toplu upsert yardımcıları."""
from __future__ import annotations

from collections.abc import Iterable, Sequence
from datetime import datetime, timezone
from functools import lru_cache
from typing import Any

from sqlalchemy import Engine, Table, create_engine, select
from sqlalchemy.dialects import postgresql, sqlite

from ..config import get_settings
from ..leagues import ALL_LEAGUES
from . import schema as s

SOURCES: list[dict[str, Any]] = [
    {
        "code": "football-data",
        "name": "football-data.co.uk",
        "url": "https://www.football-data.co.uk/",
        "license_note": (
            "Ücretsiz yayımlanan CSV dosyaları. Site doğruluk garantisi vermez ve verinin bahis "
            "tavsiyesi olmadığını belirtir. Ham dosyalar depoya konmaz, çalışma anında indirilir."
        ),
        "attribution": "Sonuçlar, maç istatistikleri ve bahis oranları: football-data.co.uk",
    },
    {
        "code": "api-football",
        "name": "API-Football v3",
        "url": "https://www.api-football.com/",
        "license_note": "Ücretli/kotalı API; kullanım koşulları sağlayıcıya aittir. Anahtar gerekir.",
        "attribution": "Sakatlık, kadro ve oran zaman serisi: API-Football",
    },
    {
        "code": "open-meteo",
        "name": "Open-Meteo",
        "url": "https://open-meteo.com/",
        "license_note": "CC BY 4.0; ticari olmayan kullanım ücretsiz. Stadyum koordinatları gerekir.",
        "attribution": "Hava durumu: Open-Meteo.com",
    },
    {
        "code": "xg-csv",
        "name": "Kullanıcı xG dosyası",
        "url": None,
        "license_note": "Kullanıcının sağladığı dosya; lisans sorumluluğu kullanıcıdadır.",
        "attribution": "xG: kullanıcı tarafından içe aktarılan dosya",
    },
]


@lru_cache(maxsize=8)
def _engine_for(url: str) -> Engine:
    kwargs: dict[str, Any] = {"future": True}
    if url.startswith("postgresql"):
        kwargs.update(pool_pre_ping=True, pool_size=5, max_overflow=5)
    return create_engine(url, **kwargs)


def get_engine(url: str | None = None) -> Engine:
    return _engine_for(url or get_settings().database_url)


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


def init_db(engine: Engine | None = None) -> Engine:
    """Tabloları oluşturur ve sabit sözlükleri (ligler, şirketler, kaynaklar) doldurur."""
    engine = engine or get_engine()
    s.metadata.create_all(engine)
    with engine.begin() as conn:
        upsert(
            conn, s.leagues,
            [
                {"code": lg.code, "name": lg.name, "country": lg.country, "tier": lg.tier,
                 "kind": lg.kind, "calendar_year": lg.calendar_year}
                for lg in ALL_LEAGUES.values()
            ],
            ["code"],
        )
        upsert(conn, s.bookmakers, [{"code": c, "name": n, "kind": k} for c, n, k in s.BOOKMAKERS], ["code"])
        upsert(
            conn, s.data_sources,
            [{**src, "status": "unknown"} for src in SOURCES],
            ["code"],
            update_cols=["name", "url", "license_note", "attribution"],
        )
    return engine


def upsert(
    conn,
    table: Table,
    rows: Sequence[dict[str, Any]],
    index_elements: Sequence[str],
    update_cols: Iterable[str] | None = None,
    chunk: int = 2000,
) -> int:
    """PostgreSQL/SQLite için INSERT ... ON CONFLICT DO UPDATE (toplu)."""
    if not rows:
        return 0
    dialect = conn.engine.dialect.name
    ins_mod = postgresql if dialect == "postgresql" else sqlite
    all_cols = list(rows[0].keys())
    if update_cols is None:
        update_cols = [c for c in all_cols if c not in index_elements]
    update_cols = list(update_cols)
    n = 0
    for i in range(0, len(rows), chunk):
        part = rows[i : i + chunk]
        stmt = ins_mod.insert(table).values(part)
        if update_cols:
            stmt = stmt.on_conflict_do_update(
                index_elements=list(index_elements),
                set_={c: getattr(stmt.excluded, c) for c in update_cols},
            )
        else:
            stmt = stmt.on_conflict_do_nothing(index_elements=list(index_elements))
        conn.execute(stmt)
        n += len(part)
    return n


def id_map(conn, table: Table, key_col: str = "code") -> dict[str, int]:
    rows = conn.execute(select(getattr(table.c, key_col), table.c.id)).all()
    return {r[0]: r[1] for r in rows}


def set_source_status(conn, code: str, status: str, detail: str | None = None) -> None:
    conn.execute(
        s.data_sources.update()
        .where(s.data_sources.c.code == code)
        .values(status=status, status_detail=detail, last_checked_at=utcnow())
    )
