"""Telefon bülteni: son maç öncesi çalıştırmanın sonuçlarını tek bir JSON dosyasına yazar.

Android uygulaması bilgisayara bağlanmadan çalışır: tahminler her gün bulutta (otomatik görev) hesaplanır, bu
modül sonuçları `veri/bulten/bulten.json` dosyasına yazar ve dosya GitHub'a konur; uygulama dosyayı internetten
indirir. Canlı "Son 15 Dakika Radarı" telefonda, kullanıcının API-Football anahtarıyla hesaplanır; bunun için
her maçın maç öncesi MODEL A girdileri (λ'lar, ilk yarı payı) ve radar sabitleri de dosyaya yazılır.

Dosya yalnızca hesaplanmış sonuçları içerir: kişisel veri ve anahtar içermez.
"""
from __future__ import annotations

import json
import os
import sqlite3
from pathlib import Path

from .api import service
from .config import SETTINGS
from .data.api_football import APIF_LEAGUE_IDS
from .db.database import MODE_CODES, to_iso, utcnow
from .domain.markets import MARKETS_BY_ID
from .leagues import display_name
from .radar import window_radar as W

SCHEMA_VERSION = 1
#: Kartlarda gösterilen marketler (sırasıyla).
SHOWN_MARKETS = ("1X2", "DC", "OU_1.5", "OU_2.5", "OU_3.5", "BTTS", "HT_OU_0.5", "HT_1X2")
#: football-data.co.uk kısa adları → okunaklı adlar (yalnızca görüntü; eşleştirmede ham ad da kullanılır).
TEAM_DISPLAY = {
    "Kasimpasa": "Kasımpaşa", "Besiktas": "Beşiktaş", "Eyupspor": "Eyüpspor", "Buyuksehyr": "Başakşehir",
    "Corum": "Çorum FK", "Fenerbahce": "Fenerbahçe", "Genclerbirligi": "Gençlerbirliği", "Goztep": "Göztepe",
    "Karagumruk": "Karagümrük", "Ad. Demirspor": "Adana Demirspor", "Erzurumspor": "Erzurumspor FK",
    "Man United": "Manchester United", "Man City": "Manchester City", "Nott'm Forest": "Nottingham Forest",
    "Wolves": "Wolverhampton", "Hull": "Hull City", "Leeds": "Leeds United", "Newcastle": "Newcastle United",
    "Ath Madrid": "Atlético Madrid", "Ath Bilbao": "Athletic Bilbao", "Sociedad": "Real Sociedad",
    "Santander": "Racing Santander", "Malaga": "Málaga", "Betis": "Real Betis", "Celta": "Celta Vigo",
    "Espanol": "Espanyol", "Vallecano": "Rayo Vallecano", "La Coruna": "Deportivo La Coruña", "Alaves": "Alavés",
    "Leganes": "Leganés", "Ein Frankfurt": "Eintracht Frankfurt", "M'gladbach": "Mönchengladbach",
    "FC Koln": "1. FC Köln", "Bayern Munich": "Bayern München", "Leverkusen": "Bayer Leverkusen",
    "Paris SG": "Paris Saint-Germain", "St Etienne": "Saint-Étienne", "Inter": "Inter", "Milan": "AC Milan",
}
DEFAULT_OUT = Path(__file__).resolve().parents[1] / "veri" / "bulten" / "bulten.json"


def _team(name: str) -> dict:
    return {"name": name, "display": TEAM_DISPLAY.get(name, name)}


def _gate_ok(gate_failed: str | None) -> bool:
    """Kalibrasyon kontrolünden geçti mi (Kalite Kapısı'ndaki kalibrasyon şartları)."""
    return not (gate_failed and "calibration_" in gate_failed)


def _r(x: float | None, nd: int = 4) -> float | None:
    return None if x is None else round(float(x), nd)


def build(conn: sqlite3.Connection, now: str | None = None) -> dict:
    now = now or to_iso(utcnow())
    run = service.latest_run(conn)
    out: dict = {
        "schema": SCHEMA_VERSION, "generated_at": now, "run_id": run["id"] if run else None,
        "data_cutoff_at": run["data_cutoff_at"] if run else None, "disclaimer": service.DISCLAIMER,
        "source": "football-data.co.uk (maç programı, sonuçlar, maç öncesi oranlar) · MODEL A ve MODEL B",
        "is_synthetic_data": service.is_synthetic(conn),
    }
    fixtures: list[dict] = []
    if run is not None:
        rows = conn.execute(
            "SELECT f.id, f.league_id, f.kickoff_at, th.name, ta.name FROM fixtures f"
            " JOIN teams th ON th.id=f.home_team_id JOIN teams ta ON ta.id=f.away_team_id"
            " WHERE f.id IN (SELECT fixture_id FROM fixture_evaluations WHERE run_id=?) AND f.kickoff_at > ?"
            " ORDER BY f.kickoff_at, f.id", (run["id"], now)).fetchall()
        for fid, lg, ko, home, away in rows:
            cands = {(m, o): (p, pa, pb, g) for m, o, p, pa, pb, g in conn.execute(
                "SELECT market_id, outcome_id, estimated_probability, p_a_cal, p_b_cal, gate_failed"
                " FROM candidate_evaluations WHERE run_id=? AND fixture_id=?", (run["id"], fid))}
            markets = []
            for mid in SHOWN_MARKETS:
                mk = MARKETS_BY_ID.get(mid)
                if mk is None:
                    continue
                outs = [{"id": oc.id, "name": oc.name, "p": _r(cands[(mid, oc.id)][0]),
                         "pa": _r(cands[(mid, oc.id)][1]), "pb": _r(cands[(mid, oc.id)][2]),
                         "ok": _gate_ok(cands[(mid, oc.id)][3])}
                        for oc in mk.outcomes if (mid, oc.id) in cands]
                if outs:
                    markets.append({"id": mid, "name": mk.name, "outcomes": outs})
            inp = W._prematch_inputs(conn, fid, SETTINGS)
            radar = None
            if "lam_home" in inp:
                lh, la, ht = inp["lam_home"], inp["lam_away"], inp["ht_share"]
                radar = {"lam_home": _r(lh), "lam_away": _r(la), "ht_share": _r(ht), "model_ok": bool(inp["ok"]),
                         "note": inp["reason"],
                         "prematch": {w.code: _r(W.prematch_window_probability(lh, la, ht, w)) for w in W.WINDOWS.values()}}
            fixtures.append({
                "id": fid, "league_id": lg, "league": display_name(lg), "apif_league_id": APIF_LEAGUE_IDS.get(lg),
                "kickoff_at": ko, "home": _team(home), "away": _team(away), "markets": markets, "radar": radar,
            })
    out["fixtures"] = fixtures

    selections, summary = [], {}
    for mode in MODE_CODES:
        rec = service.recommendations(conn, mode)
        summary[mode] = {"name": rec.get("mode_name"), "selected": rec["summary"]["selected"],
                         "message": rec.get("message")}
        for it in rec.get("items", []):
            fx = it.get("fixture") or {}
            odds = it.get("odds") or {}
            selections.append({
                "mode": mode, "fixture_id": fx.get("id"), "market": (it.get("market") or {}).get("name"),
                "outcome": (it.get("outcome") or {}).get("name"), "p": _r(it.get("estimated_probability")),
                "odds": odds.get("decimal") if isinstance(odds, dict) else None,
                "reason": it.get("reason_summary"),
            })
    reasons = []
    try:
        rj = service.rejections(conn, "highest_probability", limit=1)
        reasons = [{"label": r.get("label"), "count": r.get("count")} for r in (rj.get("reason_counts") or [])[:4]]
    except Exception:  # bülten yine de üretilir
        reasons = []
    out["selections"] = selections
    out["modes"] = summary
    out["top_rejection_reasons"] = reasons
    out["performance"] = _performance(conn, now)
    out["radar_model"] = {
        "dispersion": W.DEFAULT_DISPERSION, "red_card_own": W.RED_CARD_OWN_FACTOR,
        "red_card_opponent": W.RED_CARD_OPPONENT_FACTOR, "default_threshold": W.DEFAULT_CONFIG["threshold"],
        "min_reach": W.DEFAULT_CONFIG["min_reach"], "min_remaining_minutes": W.DEFAULT_CONFIG["min_remaining_minutes"],
        "windows": {w.code: {"period": w.period, "start": w.start, "end": w.end, "nominal_offset": w.nominal_offset,
                             "share_of_half": W.WINDOW_SHARE_OF_HALF[w.code], "stoppage": W.MEAN_STOPPAGE[w.code],
                             "market_id": w.market_id, "label": w.label, "target": w.target}
                    for w in W.WINDOWS.values()},
        "notification_rule": ("Bildirim için MODEL A ve MODEL B'nin eşiği geçmesi ve nadir olay kalibrasyonu gerekir; "
                              "telefonda MODEL B eğitilmediği için radar yalnızca bilgi verir."),
    }
    return out


def _performance(conn: sqlite3.Connection, now: str) -> dict:
    """Geçmiş (geriye dönük test dahil) seçimlerin özet başarısı; mod başına."""
    try:
        from .performance.tracker import selection_modes_overview

        ov = selection_modes_overview(conn, now)
    except Exception:
        return {}
    perf = {}
    for m in ov.get("modes", []):
        o = m.get("overall") or {}
        hr = o.get("hit_rate") or {}
        perf[m.get("code")] = {"name": m.get("short_name") or m.get("name"), "selections": o.get("n_selections"),
                               "settled": o.get("n_settled"), "hit_rate": hr.get("value"),
                               "hit_rate_ci": [hr.get("ci_low"), hr.get("ci_high")],
                               "avg_probability": o.get("avg_probability")}
    return perf


def write(conn: sqlite3.Connection, out_path: str | Path = DEFAULT_OUT, now: str | None = None) -> dict:
    data = build(conn, now)
    path = Path(out_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    os.replace(tmp, path)
    return data


__all__ = ["build", "write", "DEFAULT_OUT", "SHOWN_MARKETS", "TEAM_DISPLAY"]
