"""API.md §5 biçiminde takım durumu (`team_stats`), kafa kafaya (`h2h`) ve stil eşleşmesi sözlükleri.

Hepsi zaman içinde noktadır: yalnızca `match_date < as_of_date` olan oynanmış maçlar kullanılır.
Bağlam (`SnapshotContext`) maç tablosundan bir kez kurulur ve önbelleğe alınır.
"""
from __future__ import annotations

from typing import Any

import numpy as np
import pandas as pd

from .common import day_number, played_mask, select_match_columns, team_long
from .elo import EloParams, compute_elo
from .sxg import match_xg

WINDOW_LABELS = {"last5": "Son 5", "last10": "Son 10", "last20": "Son 20"}
TREND_THRESHOLD = 0.3


def _fingerprint(matches: pd.DataFrame) -> tuple:
    mid = matches["match_id"].to_numpy()
    return (id(matches), len(matches), int(mid.sum()) if len(mid) else 0,
            float(np.nansum(matches["fthg"].to_numpy(float))) if "fthg" in matches else 0.0)


class SnapshotContext:
    """Takım bazlı sıralı geçmiş (oynanmış maçlar) + maç başına xG ve maç sonrası Elo."""

    def __init__(self, matches: pd.DataFrame, elo_params: EloParams | None = None,
                 match_xg_df: pd.DataFrame | None = None, elo_df: pd.DataFrame | None = None):
        from .builder import load_elo_params

        self.elo_params = elo_params or load_elo_params()
        df = select_match_columns(matches)
        self.df = df
        xg = match_xg_df if match_xg_df is not None else match_xg(df)
        xg = xg.set_index("match_id").reindex(df["match_id"].to_numpy())
        elo = elo_df if elo_df is not None else compute_elo(df, self.elo_params)
        self.elo = elo.set_index("match_id").reindex(df["match_id"].to_numpy())
        pm = played_mask(df)
        long = team_long(df[pm], xg["h_xgv"].to_numpy()[pm], xg["a_xgv"].to_numpy()[pm],
                         xg["xg_real"].to_numpy()[pm].astype(float))
        e = self.elo
        long["elo_post"] = np.concatenate([e["elo_home_post"].to_numpy()[pm], e["elo_away_post"].to_numpy()[pm]])
        long["day"] = day_number(long["match_date"])
        long = long.sort_values(["team_id", "day", "match_id"], kind="mergesort").reset_index(drop=True)
        self.long = long
        self._team = long["team_id"].to_numpy(np.int64)
        self._day = long["day"].to_numpy(np.int64)
        self._key = self._team * 1_000_000 + self._day
        names = pd.concat([df[["home_id", "home"]].rename(columns={"home_id": "id", "home": "name"}),
                           df[["away_id", "away"]].rename(columns={"away_id": "id", "away": "name"})])
        self.names = names.drop_duplicates("id").set_index("id")["name"].to_dict()
        ts = pd.concat([
            df[["league_code", "season", "home_id", "league_tier", "match_date"]].rename(columns={"home_id": "team_id"}),
            df[["league_code", "season", "away_id", "league_tier", "match_date"]].rename(columns={"away_id": "team_id"}),
        ])
        self.team_seasons = ts
        self.pm = pm

    # ------------------------------------------------------------------ yardımcılar
    def team_rows(self, team_id: int, as_of: pd.Timestamp) -> pd.DataFrame:
        d = int(day_number([as_of])[0])
        lo = np.searchsorted(self._key, int(team_id) * 1_000_000, side="left")
        hi = np.searchsorted(self._key, int(team_id) * 1_000_000 + d, side="left")
        return self.long.iloc[lo:hi]

    def rating_as_of(self, team_id: int, as_of: pd.Timestamp, tier: int | None = None) -> float | None:
        rows = self.team_rows(team_id, as_of)
        if len(rows):
            return float(rows["elo_post"].iloc[-1])
        if tier is None:
            return None
        return float(self.elo_params.base - self.elo_params.tier_gap * (tier - 1))

    def league_season_of(self, team_id: int, as_of: pd.Timestamp) -> tuple[str, str, int] | None:
        ts = self.team_seasons[self.team_seasons["team_id"] == team_id]
        if ts.empty:
            return None
        on = ts[ts["match_date"] >= as_of].sort_values("match_date")
        r = on.iloc[0] if len(on) else ts.sort_values("match_date").iloc[-1]
        return str(r["league_code"]), str(r["season"]), int(r["league_tier"])

    def elo_rank(self, team_id: int, as_of: pd.Timestamp, league_code: str, season: str) -> tuple[int | None, int]:
        ts = self.team_seasons[(self.team_seasons["league_code"] == league_code)
                               & (self.team_seasons["season"] == season)].drop_duplicates("team_id")
        ratings = {int(r.team_id): self.rating_as_of(int(r.team_id), as_of, int(r.league_tier))
                   for r in ts.itertuples(index=False)}
        if team_id not in ratings or ratings[team_id] is None:
            return None, len(ratings)
        own = ratings[team_id]
        return 1 + sum(1 for v in ratings.values() if v is not None and v > own), len(ratings)


_CTX_CACHE: dict[tuple, SnapshotContext] = {}


def get_context(matches: pd.DataFrame, ctx: SnapshotContext | None = None) -> SnapshotContext:
    if ctx is not None:
        return ctx
    fp = _fingerprint(matches)
    if fp not in _CTX_CACHE:
        _CTX_CACHE.clear()
        _CTX_CACHE[fp] = SnapshotContext(matches)
    return _CTX_CACHE[fp]


def _f(x: Any, nd: int = 3) -> float | None:
    if x is None:
        return None
    try:
        v = float(x)
    except (TypeError, ValueError):
        return None
    if not np.isfinite(v):
        return None
    return round(v, nd)


def _window_dict(rows: pd.DataFrame, key: str, label: str) -> dict[str, Any]:
    n = len(rows)
    out: dict[str, Any] = {"window": key, "label": label, "n": int(n)}
    if n == 0:
        out.update({"w": 0, "d": 0, "l": 0, "points_avg": None, "gf_avg": None, "ga_avg": None,
                    "xg_for_avg": None, "xg_against_avg": None, "xg_kind": "yok", "xg_n_real": 0,
                    "shots_avg": None, "sot_avg": None, "shots_against_avg": None, "sot_against_avg": None})
        return out
    n_real = int(rows["xreal"].sum())
    n_any = int(rows["xany"].sum())
    kind = "yok" if n_any == 0 else ("gercek" if n_real == n_any == n else "sut_tabanli")
    out.update({
        "w": int(rows["win"].sum()), "d": int(rows["draw"].sum()), "l": int(rows["loss"].sum()),
        "points_avg": _f(rows["pts"].mean()), "gf_avg": _f(rows["gf"].mean()), "ga_avg": _f(rows["ga"].mean()),
        "xg_for_avg": _f(rows["xgf"].mean()) if n_any else None,
        "xg_against_avg": _f(rows["xga"].mean()) if n_any else None,
        "xg_kind": kind, "xg_n_real": n_real,
        "shots_avg": _f(rows["sh"].mean()), "sot_avg": _f(rows["sot"].mean()),
        "shots_against_avg": _f(rows["sha"].mean()), "sot_against_avg": _f(rows["sota"].mean()),
    })
    return out


def trend_label(diff: float | None) -> str | None:
    if diff is None or not np.isfinite(diff):
        return None
    if diff > TREND_THRESHOLD:
        return "yükselişte"
    if diff < -TREND_THRESHOLD:
        return "düşüşte"
    return "durağan"


def team_snapshot(matches: pd.DataFrame, team_id: int, as_of_date, venue: str | None = None, *,
                  ctx: SnapshotContext | None = None, league_code: str | None = None,
                  season: str | None = None, elo: float | None = None) -> dict[str, Any]:
    """Takımın `as_of_date` ÖNCESİ durumu (API.md §5 model_a.team_stats.home/away).

    venue: 'home' -> "İç sahada son 10", 'away' -> "Deplasmanda son 10", None -> mekân penceresi yok.
    elo: verilirse (ör. özellik tablosundaki maç öncesi derece) o kullanılır.
    """
    c = get_context(matches, ctx)
    as_of = pd.Timestamp(as_of_date)
    rows = c.team_rows(int(team_id), as_of)
    windows = []
    for key, n in (("last5", 5), ("last10", 10), ("last20", 20)):
        windows.append(_window_dict(rows.iloc[-n:], key, WINDOW_LABELS[key]))
    if venue in ("home", "away"):
        vr = rows[rows["is_home"] == (1 if venue == "home" else 0)].iloc[-10:]
        windows.append(_window_dict(vr, "venue10", "İç sahada son 10" if venue == "home" else "Deplasmanda son 10"))
    last5 = rows.iloc[-5:]
    form = "".join("G" if w else ("B" if d else "M") for w, d in zip(last5["win"], last5["draw"]))
    p5 = rows.iloc[-5:]["pts"].mean() if len(rows) else np.nan
    p20 = rows.iloc[-20:]["pts"].mean() if len(rows) else np.nan
    diff = float(p5 - p20) if len(rows) >= 5 else None
    d_as = int(day_number([as_of])[0])
    last_day = int(rows["day"].iloc[-1]) if len(rows) else None
    ls = (league_code, season) if league_code and season else None
    tier = None
    if ls is None:
        r = c.league_season_of(int(team_id), as_of)
        if r:
            ls, tier = (r[0], r[1]), r[2]
    rating = elo if elo is not None else c.rating_as_of(int(team_id), as_of, tier)
    rank, n_teams = (c.elo_rank(int(team_id), as_of, ls[0], ls[1]) if ls else (None, 0))
    n_league = int((rows["league_code"] == ls[0]).sum()) if ls else int(len(rows))
    return {
        "id": int(team_id),
        "name": c.names.get(int(team_id)),
        "elo": _f(rating, 1),
        "elo_rank_in_league": rank,
        "n_teams_in_league": n_teams,
        "rest_days": (d_as - last_day) if last_day is not None else None,
        "matches_last_14d": int((rows["day"] >= d_as - 14).sum()),
        "matches_last_30d": int((rows["day"] >= d_as - 30).sum()),
        "density_note": "Dinlenme ve yoğunluk yalnızca lig maçlarından hesaplanır (kupa/Avrupa maçları kaynakta yok).",
        "windows": windows,
        "form_string": form,
        "trend": {"points_5_vs_20": _f(diff, 2), "label": trend_label(diff)},
        "n_matches_total": int(len(rows)),
        "n_matches_in_league": n_league,
        "last_match_date": (pd.Timestamp(rows["match_date"].iloc[-1]).date().isoformat() if len(rows) else None),
    }


def h2h(matches: pd.DataFrame, home_id: int, away_id: int, before_date, n: int = 6, *,
        ctx: SnapshotContext | None = None) -> dict[str, Any]:
    """Son n kafa kafaya maç (tarih < before_date). home_wins = şimdiki ev sahibi takımın galibiyetleri."""
    c = get_context(matches, ctx)
    rows = c.team_rows(int(home_id), pd.Timestamp(before_date))
    rows = rows[rows["opp_id"] == int(away_id)].iloc[-n:]
    out_matches = []
    for r in rows.iloc[::-1].itertuples(index=False):
        home_n = c.names.get(int(r.team_id)) if r.is_home == 1 else c.names.get(int(r.opp_id))
        away_n = c.names.get(int(r.opp_id)) if r.is_home == 1 else c.names.get(int(r.team_id))
        hg, ag = (r.gf, r.ga) if r.is_home == 1 else (r.ga, r.gf)
        out_matches.append({"date": pd.Timestamp(r.match_date).date().isoformat(), "home": home_n, "away": away_n,
                            "score": f"{int(hg)}-{int(ag)}", "league_code": r.league_code})
    k = len(rows)
    return {
        "n": int(k),
        "home_wins": int(rows["win"].sum()), "draws": int(rows["draw"].sum()), "away_wins": int(rows["loss"].sum()),
        "goals_avg": _f((rows["gf"] + rows["ga"]).mean(), 2) if k else None,
        "matches": out_matches,
    }


STYLE_ITEMS = [
    ("shot_volume_home", "Şut hacmi eşleşmesi (ev hücumu × dep. savunması)", "style_shot_h",
     "Ev sahibinin son 10 maç şut ortalaması × deplasmanın yediği şut ortalaması, lig ortalamasına oranla (1 = lig ortalaması)."),
    ("shot_volume_away", "Şut hacmi eşleşmesi (dep. hücumu × ev savunması)", "style_shot_a",
     "Deplasmanın şut ortalaması × ev sahibinin yediği şut ortalaması, lig ortalamasına oranla."),
    ("accuracy_diff", "İsabet oranı farkı (ev − dep.)", "acc_diff",
     "Son 10 maçta isabetli şut / şut oranlarının farkı."),
    ("corner_home", "Korner profili (ev)", "style_cor_h",
     "Ev sahibinin korner ortalaması × deplasmanın verdiği korner ortalaması (lig ortalamasına oranla)."),
    ("corner_away", "Korner profili (dep.)", "style_cor_a",
     "Deplasmanın korner ortalaması × ev sahibinin verdiği korner ortalaması (lig ortalamasına oranla)."),
    ("fouls_sum", "Faul profili (toplam)", "foul_sum", "İki takımın son 10 maçtaki faul ortalamaları toplamı."),
    ("fouls_diff", "Faul farkı (ev − dep.)", "foul_diff", "Son 10 maç faul ortalaması farkı."),
]


def style_matchup(feature_row: pd.Series | dict) -> list[dict[str, Any]]:
    """İstatistiksel stil eşleşmesi (yaklaşık; gerçek taktik veri yok)."""
    get = feature_row.get if isinstance(feature_row, dict) else (lambda k, d=None: feature_row.get(k, d))
    out = []
    for key, label, col, note in STYLE_ITEMS:
        v = _f(get(col), 3)
        out.append({"key": key, "label": label, "value": v,
                    "note": note if v is not None else "Veri yok: bu ligde/maçlarda şut-korner-faul istatistiği yok."})
    return out
