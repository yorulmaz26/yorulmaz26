"""Kullanılamayan değişkenler (sakatlık, ilk 11 / oyuncu, hava / saha) — VERI_KAYNAKLARI.md §2.

* `availability(match_row, engine=None)` -> API.md §5 `model_a.unavailable` listesi. `injuries`, `lineups`,
  `weather` tablolarında o maça ait satır yoksa öğe nedeniyle birlikte "yok" olarak döner.
* Gerçek xG öğesi: maçta gerçek xG yoksa ve veride o lig/sezon için hiç gerçek xG yoksa listelenir; hangi
  lig/sezonlarda gerçek xG olduğu sabit yazılmaz, veriden okunur (`real_xg_seasons`).
* `availability_features(match_ids, engine)` -> bayrak + sayısal özet tablosu (altyapı). Model, bir sütunu
  ancak eğitim verisinde yeterli kapsama varsa kullanır (`usable_availability_columns`); şu an bu tablolar
  boş olduğundan hiçbir sütun modele girmez.
"""
from __future__ import annotations

from typing import Any

import numpy as np
import pandas as pd

ITEMS = [
    {"key": "injuries", "label": "Sakatlık / cezalı oyuncular", "table": "injuries", "source": "api-football",
     "what": "sakatlık/ceza kaydı"},
    {"key": "lineups", "label": "İlk 11 ve oyuncu performansı", "table": "lineups", "source": "api-football",
     "what": "ilk 11, diziliş ve oyuncu puanı kaydı"},
    {"key": "weather", "label": "Hava durumu / saha koşulu", "table": "weather", "source": "open-meteo",
     "what": "hava/saha kaydı", "suffix": " Saha zemini için kaynak yok."},
]
SOURCE_NAMES = {"api-football": "API-Football", "open-meteo": "Open-Meteo", "xg-csv": "Lisanslı xG dosyası"}
UNAVAILABLE_STATUSES = ("unavailable", "not_configured", "failed", "suspended", "blocked")


def source_reason(code: str, sources: dict[str, dict[str, Any]] | None) -> str:
    """Kaynağın veritabanındaki (data_sources) kayıtlı durumuna göre açıklama — sabit metin değil.
    Kaynak hiç denetlenmediyse bunu söyler; bir erişim sorunu yalnızca bir toplayıcı onu kaydettiyse yazılır."""
    name = SOURCE_NAMES.get(code, code)
    rec = (sources or {}).get(code) or {}
    status, detail, checked = rec.get("status"), rec.get("status_detail"), rec.get("last_checked_at")
    when = ""
    if checked:
        when = f" (son denetim: {str(checked)[:10]})"
    if status in UNAVAILABLE_STATUSES:
        return f"{name}: kaynak erişilemedi — {detail or status}{when}."
    if status == "active":
        return f"{name}: kaynak etkin{when}."
    return (f"{name}: kaynak bu kurulumda denetlenmedi ya da yapılandırılmadı (ilgili toplayıcı hiç "
            "çalıştırılmadı / anahtar tanımlı değil).")

# Gerçek xG'nin hangi lig/sezonlarda olduğu sabit yazılmaz, veriden okunur (`real_xg_seasons`): football-data gerçek
# xG'yi yalnızca bazı lig/sezon dosyalarında veriyor (bu sürüm yazılırken 2026/27 ana lig dosyalarında; EC ve
# SC1–SC3 dosyalarında xG sütunu yok). Lisanslı xG dosyası içe aktarılırsa (import-xg) o lig/sezonlar da sayılır.
XG_SOURCE_NOTE = "football-data gerçek xG'yi yalnızca bazı lig/sezon dosyalarında veriyor"
XG_REASON_NOSTATS = ("Bu ligde şut istatistiği yok (football-data ek ligleri yalnızca sonuç içerir); "
                     "xG/sxG hesaplanamadı.")

MIN_COVERAGE = 0.5


def real_xg_seasons(matches: pd.DataFrame) -> frozenset[tuple[str, str]]:
    """Veride en az bir maçında gerçek xG (h_xg) bulunan (lig kodu, sezon) çiftleri."""
    if not len(matches) or not {"h_xg", "league_code", "season"} <= set(matches.columns):
        return frozenset()
    sub = matches.loc[matches["h_xg"].notna(), ["league_code", "season"]].drop_duplicates()
    return frozenset((str(a), str(b)) for a, b in sub.itertuples(index=False))


def _xg_seasons_db(conn) -> frozenset[tuple[str, str]]:
    from sqlalchemy import select

    from ..db import schema as s

    q = (select(s.leagues.c.code, s.matches.c.season).distinct()
         .select_from(s.match_stats.join(s.matches, s.matches.c.id == s.match_stats.c.match_id)
                      .join(s.leagues, s.leagues.c.id == s.matches.c.league_id))
         .where(s.match_stats.c.h_xg.is_not(None)))
    return frozenset((str(a), str(b)) for a, b in conn.execute(q))


def xg_reason(league_code: str | None, season: str | None, xg_seasons: frozenset[tuple[str, str]]) -> str:
    """'Gerçek xG yok' gerekçesi; o ligde veride gerçek xG olan sezonları (varsa) adıyla yazar."""
    have = sorted(se for lg, se in xg_seasons if lg == str(league_code))
    if have:
        head = (f"Bu maçın sezonunda ({season}) bu lig için veride gerçek xG yok; veride gerçek xG olan sezonlar: "
                f"{', '.join(have)} ({XG_SOURCE_NOTE}).")
    else:
        head = f"Bu lig için veride hiçbir sezonda gerçek xG yok ({XG_SOURCE_NOTE})."
    return head + (" Form pencerelerinde gerçek xG'si olmayan maçlar için şut tabanlı tahmin (sxG, gerçek xG "
                   "değildir) kullanıldı.")


def _engine(engine):
    if engine is not None:
        return engine
    from ..db.engine import get_engine

    return get_engine()


def _counts(engine, match_ids: list[int], want_xg: bool = False
            ) -> tuple[dict[str, set[int]], dict[str, dict[str, Any]], str | None, frozenset | None]:
    """Her tablo için satırı olan maç kümeleri + kaynakların kayıtlı durumları (data_sources) + (want_xg ise)
    veride gerçek xG olan (lig, sezon) çiftleri (okunamazsa None)."""
    from sqlalchemy import select

    from ..db import schema as s

    present: dict[str, set[int]] = {it["key"]: set() for it in ITEMS}
    details: dict[str, dict[str, Any]] = {}
    xg_seasons: frozenset | None = None
    try:
        eng = _engine(engine)
        with eng.connect() as conn:
            for it in ITEMS:
                tbl = getattr(s, it["table"])
                for i in range(0, len(match_ids), 5000):
                    part = match_ids[i:i + 5000]
                    q = select(tbl.c.match_id).where(tbl.c.match_id.in_(part)).distinct()
                    present[it["key"]].update(int(r[0]) for r in conn.execute(q) if r[0] is not None)
            q = select(s.data_sources.c.code, s.data_sources.c.status, s.data_sources.c.status_detail,
                       s.data_sources.c.last_checked_at)
            for code, status, detail, checked in conn.execute(q):
                details[code] = {"status": status, "status_detail": detail, "last_checked_at": checked}
            if want_xg:
                try:
                    xg_seasons = _xg_seasons_db(conn)
                except Exception:  # pragma: no cover - xG sorgusu diğer kayıtları geçersiz kılmaz
                    xg_seasons = None
        return present, details, None, xg_seasons
    except Exception as e:  # veritabanı yoksa: hiçbir kayıt yok kabul edilir
        return present, details, f"Veritabanına erişilemedi ({type(e).__name__}).", xg_seasons


def _xg_item(match_row: Any, xg_seasons: frozenset[tuple[str, str]]) -> dict[str, Any] | None:
    """Maçın kendisinde gerçek xG yoksa ve veride o lig/sezon için hiç gerçek xG yoksa öğe döner (sezon sabit
    yazılmaz: yeni sezonun dosyalarında xG varsa ilk xG'li maç yüklenince öğe kendiliğinden kalkar)."""
    get = match_row.get if hasattr(match_row, "get") else (lambda k, d=None: getattr(match_row, k, d))
    kind = get("league_kind")
    hs = get("h_shots")
    if kind == "extra" or (hs is not None and isinstance(hs, float) and np.isnan(hs) and get("status") == "played"):
        return {"key": "xg", "label": "xG (gol beklentisi)", "reason": XG_REASON_NOSTATS}
    hx = get("h_xg")
    lg, season = get("league_code"), get("season")
    no_xg_source = (str(lg), str(season)) not in xg_seasons
    if (hx is None or (isinstance(hx, float) and np.isnan(hx))) and no_xg_source:
        return {"key": "xg", "label": "Gerçek xG", "reason": xg_reason(lg, season, xg_seasons)}
    return None


def availability_batch(match_rows: pd.DataFrame, engine=None, include_xg: bool = True,
                       xg_seasons: frozenset[tuple[str, str]] | None = None) -> dict[int, list[dict[str, Any]]]:
    """`xg_seasons`: veride gerçek xG olan (lig, sezon) çiftleri — çağıran tüm maç tablosunu tutuyorsa
    `real_xg_seasons(matches)` ile verir; verilmezse veritabanından okunur (okunamazsa verilen satırlardan)."""
    ids = [int(x) for x in match_rows["match_id"].tolist()]
    present, details, err, xg_db = _counts(engine, ids, want_xg=include_xg and xg_seasons is None)
    if include_xg and xg_seasons is None:
        xg_seasons = xg_db if xg_db is not None else real_xg_seasons(match_rows)
    out: dict[int, list[dict[str, Any]]] = {}
    for r in match_rows.to_dict("records"):
        mid = int(r["match_id"])
        items = []
        for it in ITEMS:
            if mid in present[it["key"]]:
                continue
            reason = f"{source_reason(it['source'], details)} Bu maç için {it['what']} yok.{it.get('suffix', '')}"
            if err:
                reason += f" ({err})"
            items.append({"key": it["key"], "label": it["label"], "reason": reason})
        if include_xg:
            x = _xg_item(r, xg_seasons)
            if x:
                items.append(x)
        out[mid] = items
    return out


def availability(match_row: Any, engine=None, include_xg: bool = True,
                 xg_seasons: frozenset[tuple[str, str]] | None = None) -> list[dict[str, Any]]:
    """Tek maç için kullanılamayan değişkenler listesi (API.md §5 `unavailable`)."""
    if isinstance(match_row, pd.Series):
        row = match_row.to_dict()
    elif isinstance(match_row, dict):
        row = dict(match_row)
    else:
        row = {"match_id": int(match_row)}
    return availability_batch(pd.DataFrame([row]), engine, include_xg, xg_seasons)[int(row["match_id"])]


def availability_features(match_ids: list[int] | np.ndarray, engine=None) -> pd.DataFrame:
    """Bayrak + sayısal özet (sakatlık sayısı, ilk 11 puan ortalaması, hava). Veri yoksa bayrak 0, değer NaN."""
    ids = [int(x) for x in match_ids]
    out = pd.DataFrame({"match_id": ids})
    cols = {"inj_has": 0.0, "inj_n_home": np.nan, "inj_n_away": np.nan, "lu_has": 0.0, "lu_rating_home": np.nan,
            "lu_rating_away": np.nan, "wx_has": 0.0, "wx_temp_c": np.nan, "wx_precip_mm": np.nan, "wx_wind_kmh": np.nan}
    for c, v in cols.items():
        out[c] = v
    try:
        from sqlalchemy import text

        eng = _engine(engine)
        with eng.connect() as conn:
            n_inj = conn.execute(text("SELECT count(*) FROM injuries")).scalar() or 0
            n_lu = conn.execute(text("SELECT count(*) FROM lineups")).scalar() or 0
            n_wx = conn.execute(text("SELECT count(*) FROM weather")).scalar() or 0
            if n_inj:
                q = text("""SELECT i.match_id, SUM(CASE WHEN i.team_id = m.home_team_id THEN 1 ELSE 0 END) AS nh,
                                   SUM(CASE WHEN i.team_id = m.away_team_id THEN 1 ELSE 0 END) AS na
                            FROM injuries i JOIN matches m ON m.id = i.match_id GROUP BY i.match_id""")
                inj = pd.read_sql(q, conn)
                out = out.merge(inj, on="match_id", how="left")
                has = out["nh"].notna()
                out.loc[has, "inj_has"] = 1.0
                out["inj_n_home"] = out["nh"]
                out["inj_n_away"] = out["na"]
                out = out.drop(columns=["nh", "na"])
            if n_lu:
                q = text("""SELECT l.match_id, AVG(CASE WHEN l.team_id = m.home_team_id THEN l.rating END) AS rh,
                                   AVG(CASE WHEN l.team_id = m.away_team_id THEN l.rating END) AS ra
                            FROM lineups l JOIN matches m ON m.id = l.match_id
                            WHERE l.is_starting GROUP BY l.match_id""")
                lu = pd.read_sql(q, conn)
                out = out.merge(lu, on="match_id", how="left")
                out.loc[out["rh"].notna() | out["ra"].notna(), "lu_has"] = 1.0
                out["lu_rating_home"] = out["rh"]
                out["lu_rating_away"] = out["ra"]
                out = out.drop(columns=["rh", "ra"])
            if n_wx:
                wx = pd.read_sql(text("SELECT match_id, temperature_c, precipitation_mm, wind_kmh FROM weather"), conn)
                out = out.merge(wx, on="match_id", how="left")
                out.loc[out["temperature_c"].notna(), "wx_has"] = 1.0
                out["wx_temp_c"] = out["temperature_c"]
                out["wx_precip_mm"] = out["precipitation_mm"]
                out["wx_wind_kmh"] = out["wind_kmh"]
                out = out.drop(columns=["temperature_c", "precipitation_mm", "wind_kmh"])
    except Exception:
        pass
    return out


def usable_availability_columns(train: pd.DataFrame, min_coverage: float = MIN_COVERAGE) -> list[str]:
    """Eğitim satırlarında kapsaması yeterli olan bayrak grupları (şu an: hiçbiri)."""
    groups = {"inj_has": ["inj_has", "inj_n_home", "inj_n_away"],
              "lu_has": ["lu_has", "lu_rating_home", "lu_rating_away"],
              "wx_has": ["wx_has", "wx_temp_c", "wx_precip_mm", "wx_wind_kmh"]}
    cols: list[str] = []
    for flag, members in groups.items():
        if flag in train.columns and len(train) and float(train[flag].fillna(0).mean()) >= min_coverage:
            cols.extend(members)
    return cols
