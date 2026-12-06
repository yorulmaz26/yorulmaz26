"""Zaman içinde nokta Elo derecelendirmesi.

Her maç için maç ÖNCESİ derece verilir. Aynı gün oynanan maçlar birbirinin derecesini etkilemez
(gün içindeki tüm maçlar önceki günün sonundaki derecelerle değerlendirilir, sonra güncellenir).
Planlanmış (oynanmamış) maçlar son bilinen dereceyi alır.

Parametreler (K, ev avantajı, sezon başı geri çekme, lig seviyesi farkı) `tune_elo` ile yalnızca
2008-07-01'den önceki maçlarda (ilk walk-forward katmanından önce) log-loss ile seçilir:
2006/07 tarih penceresinde Elo farkına çok sınıflı lojistik regresyon uydurulur, 2007/08 penceresinde
log-loss ölçülür. Varsayılanlar bu ayarlamanın sonucudur (bkz. `TUNED_NOTE`).
"""
from __future__ import annotations

from dataclasses import asdict, dataclass
from itertools import product

import numpy as np
import pandas as pd


@dataclass(frozen=True)
class EloParams:
    k: float = 20.0
    home_adv: float = 60.0
    season_regress: float = 0.15   # yeni sezonda lig başlangıç değerine doğru çekme oranı
    tier_gap: float = 120.0        # alt lig takımının başlangıç değeri farkı
    base: float = 1500.0
    goal_diff_scale: bool = True


TUNED_NOTE = "Varsayılan EloParams; ayarlanmış değerler artifacts/elo_params.json içinde saklanır."


def _gd_mult(gd: int) -> float:
    gd = abs(gd)
    if gd <= 1:
        return 1.0
    if gd == 2:
        return 1.5
    return (11.0 + gd) / 8.0


def _gd_mult_vec(gd: np.ndarray) -> np.ndarray:
    gd = np.abs(gd)
    return np.where(gd <= 1, 1.0, np.where(gd == 2, 1.5, (11.0 + gd) / 8.0))


def expected_home(elo_h: np.ndarray | float, elo_a: np.ndarray | float, home_adv: float) -> np.ndarray | float:
    return 1.0 / (1.0 + 10 ** (-(np.asarray(elo_h) + home_adv - np.asarray(elo_a)) / 400.0))


def compute_elo(matches: pd.DataFrame, params: EloParams = EloParams()) -> pd.DataFrame:
    """Girdi: load_matches() çıktısı. Çıktı: match_id, elo_home, elo_away, elo_diff, elo_p_home
    (ev avantajı dahil beklenen skor), elo_home_post, elo_away_post (maç sonrası; oynanmamışsa maç öncesi)."""
    df = matches[["match_id", "match_date", "season", "league_tier", "home_id", "away_id",
                  "status", "fthg", "ftag"]]
    order = np.lexsort((df["match_id"].to_numpy(), pd.to_datetime(df["match_date"]).to_numpy()))
    df = df.iloc[order].reset_index(drop=True)
    n = len(df)
    team_codes, team_idx = np.unique(np.concatenate([df["home_id"].to_numpy(), df["away_id"].to_numpy()]),
                                     return_inverse=True)
    hi = team_idx[:n]
    ai = team_idx[n:]
    season_codes, season_idx = np.unique(df["season"].astype(str).to_numpy(), return_inverse=True)
    tiers = df["league_tier"].to_numpy(dtype=np.int64)
    dates = pd.to_datetime(df["match_date"]).to_numpy().astype("datetime64[D]").astype(np.int64)
    played = ((df["status"] == "played").to_numpy() & df["fthg"].notna().to_numpy() & df["ftag"].notna().to_numpy())
    hg = df["fthg"].to_numpy(dtype=float)
    ag = df["ftag"].to_numpy(dtype=float)
    res = np.where(hg > ag, 1.0, np.where(hg == ag, 0.5, 0.0))
    mult = _gd_mult_vec(np.nan_to_num(hg - ag)) if params.goal_diff_scale else np.ones(n)

    T = len(team_codes)
    rating = np.zeros(T)
    seen = np.zeros(T, dtype=bool)
    last_season = np.full(T, -1, dtype=np.int64)
    pre_h = np.empty(n)
    pre_a = np.empty(n)
    post_h = np.empty(n)
    post_a = np.empty(n)
    k, hadv, reg, gap, base = params.k, params.home_adv, params.season_regress, params.tier_gap, params.base

    # gün sınırları
    bounds = np.flatnonzero(np.diff(dates)) + 1
    starts = np.concatenate([[0], bounds])
    ends = np.concatenate([bounds, [n]])
    for i, j in zip(starts.tolist(), ends.tolist()):
        for t in range(i, j):
            s = season_idx[t]
            init = base - gap * (tiers[t] - 1)
            for team in (hi[t], ai[t]):
                if not seen[team]:
                    rating[team] = init
                    seen[team] = True
                    last_season[team] = s
                elif last_season[team] != s:
                    rating[team] += reg * (init - rating[team])
                    last_season[team] = s
            pre_h[t] = rating[hi[t]]
            pre_a[t] = rating[ai[t]]
        for t in range(i, j):
            if played[t]:
                e = 1.0 / (1.0 + 10.0 ** (-(pre_h[t] + hadv - pre_a[t]) / 400.0))
                delta = k * mult[t] * (res[t] - e)
                rating[hi[t]] += delta
                rating[ai[t]] -= delta
                post_h[t] = pre_h[t] + delta
                post_a[t] = pre_a[t] - delta
            else:
                post_h[t] = pre_h[t]
                post_a[t] = pre_a[t]

    out = pd.DataFrame({
        "match_id": df["match_id"].to_numpy(),
        "elo_home": pre_h,
        "elo_away": pre_a,
    })
    out["elo_diff"] = out["elo_home"] - out["elo_away"]
    out["elo_p_home"] = expected_home(out["elo_home"].to_numpy(), out["elo_away"].to_numpy(), params.home_adv)
    out["elo_home_post"] = post_h
    out["elo_away_post"] = post_a
    return out


def current_ratings(matches: pd.DataFrame, params: EloParams = EloParams()) -> pd.DataFrame:
    """Her takımın oynanmış son maçından sonraki derecesi (arayüz için)."""
    played = matches[matches["status"] == "played"]
    pre = compute_elo(played, params).merge(played[["match_id", "home_id", "away_id", "match_date"]], on="match_id")
    pre = pre.sort_values(["match_date", "match_id"])
    long = pd.concat([
        pd.DataFrame({"team_id": pre["home_id"], "elo": pre["elo_home_post"], "as_of": pre["match_date"]}),
        pd.DataFrame({"team_id": pre["away_id"], "elo": pre["elo_away_post"], "as_of": pre["match_date"]}),
    ]).sort_values("as_of", kind="mergesort")
    return long.groupby("team_id", as_index=False).last()[["team_id", "elo", "as_of"]]


# --------------------------------------------------------------------------- ayarlama

def _elo_logloss(elo: pd.DataFrame, matches: pd.DataFrame, fit_lo: str, fit_hi: str, ev_hi: str) -> float:
    from sklearn.linear_model import LogisticRegression

    d = matches[["match_id", "match_date", "y", "status"]].merge(elo, on="match_id")
    d = d[d["status"] == "played"]
    dt = pd.to_datetime(d["match_date"])
    tr = (dt >= fit_lo) & (dt < fit_hi)
    te = (dt >= fit_hi) & (dt < ev_hi)
    x = (d["elo_diff"].to_numpy() / 400.0).reshape(-1, 1)
    y = d["y"].astype(int).to_numpy()
    lr = LogisticRegression(C=1e4, max_iter=1000)
    lr.fit(x[tr.to_numpy()], y[tr.to_numpy()])
    p = np.clip(lr.predict_proba(x[te.to_numpy()]), 1e-12, 1)
    return float(-np.mean(np.log(p[np.arange(te.sum()), y[te.to_numpy()]])))


def tune_elo(matches: pd.DataFrame, *, fit_lo: str = "2006-07-01", fit_hi: str = "2007-07-01",
             ev_hi: str = "2008-07-01", grid: dict | None = None) -> dict:
    """Elo parametrelerini YALNIZCA ev_hi'den önceki maçlarla seçer (ilk OOS katmanı 2008'den önce).

    Dönüş: {"params": EloParams sözlüğü, "logloss": en iyi, "grid": [...], "window": {...}}
    """
    sub = matches[pd.to_datetime(matches["match_date"]) < pd.Timestamp(ev_hi)].copy()
    if "y" not in sub.columns or sub["y"].isna().all():
        sub["y"] = np.where(sub["fthg"] > sub["ftag"], 0, np.where(sub["fthg"] == sub["ftag"], 1, 2))
    grid = grid or {"k": [10, 12, 15, 18, 20, 25, 30, 40], "home_adv": [25, 50, 75, 100],
                    "season_regress": [0.0, 0.15, 0.3]}
    rows = []
    best = (np.inf, None)
    for k, h, r in product(grid["k"], grid["home_adv"], grid["season_regress"]):
        p = EloParams(k=float(k), home_adv=float(h), season_regress=float(r))
        ll = _elo_logloss(compute_elo(sub, p), sub, fit_lo, fit_hi, ev_hi)
        rows.append({**asdict(p), "logloss": ll})
        if ll < best[0]:
            best = (ll, p)
    # ikinci aşama: lig seviyesi farkı
    p0 = best[1]
    for gap in grid.get("tier_gap", [60.0, 120.0, 180.0, 240.0]):
        p = EloParams(k=p0.k, home_adv=p0.home_adv, season_regress=p0.season_regress, tier_gap=float(gap))
        ll = _elo_logloss(compute_elo(sub, p), sub, fit_lo, fit_hi, ev_hi)
        rows.append({**asdict(p), "logloss": ll})
        if ll < best[0]:
            best = (ll, p)
    return {"params": asdict(best[1]), "logloss": best[0], "grid": rows,
            "window": {"fit": [fit_lo, fit_hi], "eval": [fit_hi, ev_hi]},
            "n_matches_used": int(len(sub))}


def params_from_dict(d: dict | None) -> EloParams:
    if not d:
        return EloParams()
    keys = set(EloParams.__dataclass_fields__)
    return EloParams(**{k: v for k, v in d.items() if k in keys})
