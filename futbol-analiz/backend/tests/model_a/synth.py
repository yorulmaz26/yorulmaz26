"""SENTETİK test verisi üreticisi — yalnızca birim testleri içindir, gerçek veri DEĞİLDİR.

load_matches() sütun sözleşmesine uygun bir maç tablosu üretir: lig başına çift devreli fikstür, takım
hücum/savunma güçlerinden Poisson goller, gollerle ilişkili şut/isabetli şut, korner ve faul.
"""
from __future__ import annotations

import numpy as np
import pandas as pd

from futbol_analiz.data.loader import MATCH_COLUMNS


def _round_robin(n: int) -> list[list[tuple[int, int]]]:
    teams = list(range(n))
    rounds = []
    for r in range(n - 1):
        pairs = []
        for i in range(n // 2):
            a, b = teams[i], teams[n - 1 - i]
            pairs.append((a, b) if r % 2 == 0 else (b, a))
        rounds.append(pairs)
        teams = [teams[0]] + [teams[-1]] + teams[1:-1]
    second = [[(b, a) for a, b in rnd] for rnd in rounds]
    return rounds + second


def make_matches(leagues: tuple[tuple[str, str, int], ...] = (("E0", "main", 1), ("E1", "main", 2)),
                 n_teams: int = 12, seasons: tuple[int, ...] = tuple(range(2005, 2012)), seed: int = 0,
                 n_scheduled: int = 6, with_stats: bool = True, home_adv: float = 0.25, rho_like: float = 0.0) -> pd.DataFrame:
    """SENTETİK maç tablosu. Her sezon Ağustos'ta başlar; maçlar Cumartesi (ve bazı haftalar Salı) oynanır."""
    rng = np.random.default_rng(seed)
    rows = []
    mid = 1
    team_base = 100
    for li, (code, kind, tier) in enumerate(leagues):
        ids = np.arange(team_base + li * 100, team_base + li * 100 + n_teams)
        att = rng.normal(0, 0.3, n_teams)
        dfn = rng.normal(0, 0.25, n_teams)
        for sy in seasons:
            att = 0.85 * att + rng.normal(0, 0.12, n_teams)
            dfn = 0.85 * dfn + rng.normal(0, 0.1, n_teams)
            att -= att.mean()
            dfn -= dfn.mean()
            start = pd.Timestamp(year=sy, month=8, day=1)
            start = start + pd.Timedelta(days=(5 - start.weekday()) % 7)  # ilk Cumartesi
            for r, pairs in enumerate(_round_robin(n_teams)):
                day = start + pd.Timedelta(days=7 * r + (3 if (r % 5 == 4) else 0))
                for k, (h, a) in enumerate(pairs):
                    d = day + pd.Timedelta(days=int(k % 2))  # bazı maçlar ertesi gün
                    lh = np.exp(0.15 + home_adv + att[h] + dfn[a])
                    la = np.exp(0.15 + att[a] + dfn[h])
                    hg, ag = rng.poisson(lh), rng.poisson(la)
                    hs = hg + rng.poisson(3 + 4 * lh)
                    as_ = ag + rng.poisson(3 + 4 * la)
                    hsot = hg + rng.binomial(hs - hg, 0.25)
                    asot = ag + rng.binomial(as_ - ag, 0.25)
                    rows.append({
                        "match_id": mid, "league_code": code, "league_tier": tier, "league_kind": kind,
                        "country": "Sentetik", "season": f"{sy}/{(sy + 1) % 100:02d}", "match_date": d,
                        "kickoff_utc": pd.NaT, "home_id": int(ids[h]), "away_id": int(ids[a]),
                        "home": f"Takim{ids[h]}", "away": f"Takim{ids[a]}", "status": "played",
                        "fthg": float(hg), "ftag": float(ag), "hthg": float(min(hg, rng.poisson(lh / 2))),
                        "htag": float(min(ag, rng.poisson(la / 2))),
                        "h_shots": float(hs), "a_shots": float(as_), "h_sot": float(hsot), "a_sot": float(asot),
                        "h_fouls": float(rng.poisson(12)), "a_fouls": float(rng.poisson(12)),
                        "h_corners": float(rng.poisson(5 + lh)), "a_corners": float(rng.poisson(4 + la)),
                        "h_yellow": float(rng.poisson(1.5)), "a_yellow": float(rng.poisson(1.8)),
                        "h_red": 0.0, "a_red": 0.0, "h_xg": np.nan, "a_xg": np.nan,
                    })
                    mid += 1
    df = pd.DataFrame(rows)
    if not with_stats:
        for c in ["h_shots", "a_shots", "h_sot", "a_sot", "h_fouls", "a_fouls", "h_corners", "a_corners"]:
            df[c] = np.nan
    # son günlerdeki birkaç maçı "planlanmış" yap
    if n_scheduled:
        last = df.sort_values(["match_date", "match_id"]).tail(n_scheduled).index
        df.loc[last, ["fthg", "ftag", "hthg", "htag", "h_shots", "a_shots", "h_sot", "a_sot", "h_fouls", "a_fouls",
                      "h_corners", "a_corners", "h_yellow", "a_yellow", "h_red", "a_red"]] = np.nan
        df.loc[last, "status"] = "scheduled"
    df["ftr"] = np.where(df["fthg"] > df["ftag"], "H", np.where(df["fthg"] == df["ftag"], "D",
                                                                np.where(df["fthg"] < df["ftag"], "A", None)))
    df["y"] = pd.array(np.where(df["ftr"] == "H", 0, np.where(df["ftr"] == "D", 1, 2)), dtype="Int64")
    df.loc[df["status"] != "played", "y"] = pd.NA
    df["match_date"] = pd.to_datetime(df["match_date"])
    df = df.sort_values(["match_date", "match_id"]).reset_index(drop=True)
    return df[MATCH_COLUMNS]


def perturb_after(df: pd.DataFrame, cutoff, seed: int = 99) -> pd.DataFrame:
    """cutoff ve sonrasındaki oynanmış maçların sonuç ve istatistiklerini rastgele değiştirir (sızıntı testi)."""
    rng = np.random.default_rng(seed)
    out = df.copy()
    m = (out["match_date"] >= pd.Timestamp(cutoff)) & (out["status"] == "played")
    k = int(m.sum())
    out.loc[m, "fthg"] = rng.integers(0, 6, k).astype(float)
    out.loc[m, "ftag"] = rng.integers(0, 6, k).astype(float)
    for c in ["h_shots", "a_shots"]:
        out.loc[m, c] = rng.integers(10, 30, k).astype(float)
    for c in ["h_sot", "a_sot"]:
        out.loc[m, c] = rng.integers(6, 10, k).astype(float)
    for c in ["h_corners", "a_corners", "h_fouls", "a_fouls"]:
        out.loc[m, c] = rng.integers(0, 20, k).astype(float)
    out["ftr"] = np.where(out["fthg"] > out["ftag"], "H", np.where(out["fthg"] == out["ftag"], "D",
                                                                   np.where(out["fthg"] < out["ftag"], "A", None)))
    return out
