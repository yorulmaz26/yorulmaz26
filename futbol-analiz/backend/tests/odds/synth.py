"""SENTETİK test verisi (yalnızca birim testleri için; gerçek veri DEĞİLDİR).

Takım güçlerinden Poisson gol modeliyle 'gerçek' 1X2 / Üst 2.5 olasılıkları üretilir, sonuçlar bu modelden
örneklenir; şirket oranları gerçek olasılıklara marj ve gürültü eklenerek kurulur. Sütun adları
data.loader.load_matches / load_odds_wide sözleşmesiyle aynıdır.
"""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np
import pandas as pd
from scipy import stats as st

from futbol_analiz.leagues import ALL_LEAGUES

LEAGUES = ["E0", "SP1", "T1", "BRA"]


@dataclass
class SynthDataset:
    matches: pd.DataFrame
    odds: pd.DataFrame

    def played(self) -> pd.DataFrame:
        return self.matches[self.matches["status"] == "played"]

    def merged(self) -> pd.DataFrame:
        return self.matches.merge(self.odds, on="match_id", how="left")


def _probs(lh: np.ndarray, la: np.ndarray, gmax: int = 10) -> tuple[np.ndarray, np.ndarray]:
    g = np.arange(gmax + 1)
    ph = st.poisson.pmf(g[None, :], lh[:, None])
    pa = st.poisson.pmf(g[None, :], la[:, None])
    M = ph[:, :, None] * pa[:, None, :]
    H = np.tril(np.ones((gmax + 1, gmax + 1)), -1)
    D = np.eye(gmax + 1)
    A = np.triu(np.ones((gmax + 1, gmax + 1)), 1)
    p3 = np.stack([(M * H).sum((1, 2)), (M * D).sum((1, 2)), (M * A).sum((1, 2))], axis=1)
    p3 /= p3.sum(axis=1, keepdims=True)
    tot = g[:, None] + g[None, :]
    po = (M * (tot > 2.5)).sum((1, 2))
    return p3, po


def make_dataset(start: str = "2008-07-01", end: str = "2014-07-01", per_week: int = 4, n_teams: int = 12,
                 seed: int = 0, n_scheduled: int = 6, closing_from: str = "2010-07-01") -> SynthDataset:
    rng = np.random.default_rng(seed)
    days = pd.date_range(start, end, freq="7D", inclusive="left")
    rows = []
    mid = 1
    team_id = {}
    strength = {}
    for lg in LEAGUES:
        for t in range(n_teams):
            team_id[(lg, t)] = len(team_id) + 1
            strength[(lg, t)] = rng.normal(0, 0.35)
    for d in days:
        for lg in LEAGUES:
            teams = rng.permutation(n_teams)
            for j in range(per_week):
                h, a = int(teams[2 * j]), int(teams[2 * j + 1])
                rows.append({"match_id": mid, "league_code": lg, "match_date": d + pd.Timedelta(days=int(j % 2)),
                             "h": h, "a": a})
                mid += 1
    m = pd.DataFrame(rows)
    sh = np.array([strength[(lg, h)] for lg, h in zip(m["league_code"], m["h"])])
    sa = np.array([strength[(lg, a)] for lg, a in zip(m["league_code"], m["a"])])
    lh = np.exp(0.30 + 0.25 + sh - sa * 0.8)
    la = np.exp(0.30 - sa + sh * 0.0 - 0.1 + (sa - sh) * 0.2)
    p3, po = _probs(lh, la)
    fthg = rng.poisson(lh).astype(float)
    ftag = rng.poisson(la).astype(float)
    n = len(m)
    sched = np.zeros(n, dtype=bool)
    if n_scheduled:
        sched[-n_scheduled:] = True
    fthg[sched] = np.nan
    ftag[sched] = np.nan
    ftr = np.where(np.isnan(fthg), None, np.where(fthg > ftag, "H", np.where(fthg == ftag, "D", "A")))
    lgs = m["league_code"].to_numpy()
    out = pd.DataFrame({
        "match_id": m["match_id"].to_numpy(),
        "league_code": lgs,
        "league_tier": [ALL_LEAGUES[x].tier for x in lgs],
        "league_kind": [ALL_LEAGUES[x].kind for x in lgs],
        "country": [ALL_LEAGUES[x].country for x in lgs],
        "season": [f"{d.year if d.month >= 7 else d.year - 1}/{((d.year if d.month >= 7 else d.year - 1) + 1) % 100:02d}"
                   for d in m["match_date"]],
        "match_date": pd.to_datetime(m["match_date"]),
        "kickoff_utc": pd.to_datetime(m["match_date"]).dt.tz_localize("UTC") + pd.Timedelta(hours=15),
        "home_id": [team_id[(lg, h)] for lg, h in zip(lgs, m["h"])],
        "away_id": [team_id[(lg, a)] for lg, a in zip(lgs, m["a"])],
        "home": [f"S-{lg}-{h}" for lg, h in zip(lgs, m["h"])],
        "away": [f"S-{lg}-{a}" for lg, a in zip(lgs, m["a"])],
        "status": np.where(sched, "scheduled", "played"),
        "fthg": fthg, "ftag": ftag, "ftr": ftr,
    })
    out["y"] = out["ftr"].map({"H": 0, "D": 1, "A": 2}).astype("Int64")
    for c in ("hthg", "htag", "h_shots", "a_shots", "h_sot", "a_sot", "h_fouls", "a_fouls", "h_corners", "a_corners",
              "h_yellow", "a_yellow", "h_red", "a_red", "h_xg", "a_xg"):
        out[c] = np.nan
    out["true_H"], out["true_D"], out["true_A"], out["true_O25"] = p3[:, 0], p3[:, 1], p3[:, 2], po
    odds = make_odds(out, p3, po, rng, closing_from)
    return SynthDataset(out.drop(columns=["true_H", "true_D", "true_A", "true_O25"]), odds)


def make_odds(m: pd.DataFrame, p3: np.ndarray, po: np.ndarray, rng, closing_from: str) -> pd.DataFrame:
    n = len(m)
    extra = (m["league_kind"] == "extra").to_numpy()
    has_closing = ((m["match_date"] >= pd.Timestamp(closing_from)).to_numpy() | extra) & \
        (m["status"] == "played").to_numpy()  # gelecek maçlarda kapanış oranı yayımlanmaz
    o = pd.DataFrame({"match_id": m["match_id"].to_numpy()})

    def noisy(p, sd):
        q = p * np.exp(rng.normal(0, sd, p.shape))
        return q / q.sum(axis=1, keepdims=True)

    # erken: piyasa görüşü = gerçek + gürültü; kapanış: gerçeğe daha yakın
    pe = noisy(p3, 0.06)
    pc = noisy(p3, 0.03)
    books = {"AVG": 0.065, "MAX": -0.01, "PS": 0.025, "B365": 0.06, "BFE": 0.01}
    for phase, pv, avail in (("early", pe, ~extra), ("closing", pc, has_closing)):
        for bk, mg in books.items():
            q = noisy(pv, 0.01)
            odd = 1.0 / (q * (1 + mg))
            odd[~avail] = np.nan
            for i, s in enumerate("HDA"):
                o[f"{phase}_{bk}_{s}"] = np.round(odd[:, i], 2)
            qo = np.clip(po * np.exp(rng.normal(0, 0.04, n)), 0.05, 0.95)
            oo = np.c_[1 / (qo * (1 + mg / 2)), 1 / ((1 - qo) * (1 + mg / 2))]
            oo[~avail] = np.nan
            o[f"{phase}_{bk}_O"] = np.round(oo[:, 0], 2)
            o[f"{phase}_{bk}_U"] = np.round(oo[:, 1], 2)
        o[f"{phase}_n_bk"] = np.where(avail, rng.integers(3, 9, n), 0).astype(float)
        for i, s in enumerate("HDA"):
            o[f"{phase}_disp_{s}"] = np.where(avail, np.abs(rng.normal(0.01, 0.004, n)), np.nan)
            o[f"{phase}_bkmax_{s}"] = o[f"{phase}_MAX_{s}"]
        o[f"{phase}_AH_line"] = np.nan
        o[f"{phase}_AVG_AHH"] = np.nan
        o[f"{phase}_AVG_AHA"] = np.nan
    return o


def odds_long_for(ds: SynthDataset, match_id: int) -> pd.DataFrame:
    """Bir maç için load_odds_long biçiminde SENTETİK uzun oran tablosu."""
    r = ds.odds[ds.odds["match_id"] == match_id].iloc[0]
    rows = []
    for phase in ("early", "closing"):
        for bk in ("AVG", "MAX", "PS", "B365"):
            v = [r.get(f"{phase}_{bk}_{s}") for s in "HDA"]
            if all(np.isfinite(x) for x in v):
                rows.append({"match_id": match_id, "bk": bk, "bk_name": bk, "bk_kind": "bookmaker", "market": "1X2",
                             "line": 0.0, "phase": phase, "captured_at": None, "o1": v[0], "ox": v[1], "o2": v[2]})
            ou = [r.get(f"{phase}_{bk}_O"), r.get(f"{phase}_{bk}_U")]
            if all(np.isfinite(x) for x in ou):
                rows.append({"match_id": match_id, "bk": bk, "bk_name": bk, "bk_kind": "bookmaker", "market": "OU",
                             "line": 2.5, "phase": phase, "captured_at": None, "o1": ou[0], "ox": None, "o2": ou[1]})
    return pd.DataFrame(rows)
