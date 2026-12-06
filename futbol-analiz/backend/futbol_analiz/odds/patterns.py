"""Oran örüntüsü keşfi, çoklu test düzeltmesi ve bağımsız (sonraki dönem) doğrulama (MIMARI §5.1).

Aday örüntü = profil boyutlarının tekli ya da ikili bir hücresi × bir sonuç (H, D, A, O25).
* Sayısal boyutların kova sınırları YALNIZCA keşif penceresindeki veriden (beşte birlikler) hesaplanır;
  hareket boyutları sabit, yorumlanabilir sınırlar kullanır.
* Test: hücredeki gözlenen sonuç sayısı O ile maçların kendi marjsız olasılıklarının toplamı E
  (Poisson-binom; normal yaklaşım, beklenen küçükse kesin dağılım).
* n < min_n (150) → 'yetersiz_ornek' (test edilmez, asla güçlü örüntü sayılmaz).
* Keşif penceresindeki tüm testlerde Benjamini–Hochberg FDR (q < 0,05); Bonferroni ve Holm raporlanır.
* Holdout (keşiften sonraki dönem): aynı yönde etki, holdout'a taşınan TÜM adaylar üzerinde Benjamini–Hochberg
  düzeltmeli tek yönlü q < 0,05 ve |etki| ≥ keşif etkisinin %50'si → 'dogrulandi', aksi → 'dogrulanamadi'.
  BH'den geçmeyenler 'anlamsiz'. (Holdout düzeltmesi 2026-12'de eklendi: düzeltmesiz p < 0,05 ölçütüyle
  178 adaydan 10'u geçiyordu, şans beklentisi ≈ 8,9; bu tablonun `holdout_q` sütunu yoksa eski ölçütle
  üretilmiştir — bkz. `holdout_corrected`.)
* Walk-forward katmanı Y için: keşif = (Y−2)-07-01 öncesi, holdout = [(Y−2)-07-01, Y-07-01).
"""
from __future__ import annotations

from dataclasses import dataclass, field
from itertools import combinations
from typing import Any

import numpy as np
import pandas as pd
from scipy import stats as st

from ..leagues import ALL_LEAGUES
from .common import (
    OUTCOME_LABELS,
    OUTCOME_SHORT,
    fmt_int,
    fmt_num,
    fmt_pct,
    fmt_pp,
    fold_start,
    to_ts,
)
from .stats import bh, bonferroni, holm, poisson_binomial_exact

STATUS_LABELS = {
    "dogrulandi": "Doğrulandı",
    "dogrulanamadi": "Doğrulanamadı",
    "yetersiz_ornek": "Yetersiz örnek",
    "anlamsiz": "Anlamsız",
}
PATTERN_OUTCOMES = ("H", "D", "A", "O25")
OUTCOME_COLS = {"H": ("p_H", "hit_H"), "D": ("p_D", "hit_D"), "A": ("p_A", "hit_A"), "O25": ("p_O25", "o25")}

# (sütun, Türkçe ad) — sayısal boyutlar (beşte birlik kovalar, keşif verisinden)
NUM_DIMS: dict[str, list[tuple[str, str]]] = {
    "early": [
        ("fav_prob", "favori olasılığı"),
        ("p_D", "beraberlik olasılığı"),
        ("log_ha_ratio", "ev/deplasman oran oranı (log)"),
        ("draw_pos", "beraberlik oranının ev–deplasman yayılımındaki konumu"),
        ("margin", "marj"),
        ("disp_mean", "şirketler arası yayılım"),
        ("maxavg_mean", "en yüksek/ortalama oran oranı"),
        ("ps_b365_H", "Pinnacle−Bet365 ev olasılığı farkı"),
        ("p_O25", "Üst 2.5 olasılığı"),
        ("elo_gap", "Elo−piyasa beklenen skor farkı"),
    ],
}
NUM_DIMS["closing"] = NUM_DIMS["early"] + [("mv_abs", "erken→kapanış hareket büyüklüğü")]
CAT_DIMS: dict[str, list[tuple[str, str]]] = {
    "early": [("fav_home", "favori tarafı"), ("tier", "lig seviyesi"), ("league_code", "lig")],
}
CAT_DIMS["closing"] = CAT_DIMS["early"] + [("sharp_any", "ani hareket")]
# Hareket boyutları: sabit sınırlar (olasılık farkı, kapanış − erken)
MOVE_EDGES = [-0.04, -0.015, 0.015, 0.04]
MOVE_DIMS = {"early": [], "closing": [("mv_H", "Ev sahibi"), ("mv_D", "Beraberlik"), ("mv_A", "Deplasman")]}
MOVE_BIN_TEXT = ["belirgin yükseldi", "hafif yükseldi", "sabit kaldı", "hafif düştü", "belirgin düştü"]
# Doğrudan olasılık düzeyini tanımlayan boyutlar (karıştırma sıfırı bunlarla ilişkiyi korur)
PROB_DIM_KEYS = {"fav_prob", "p_D", "log_ha_ratio", "draw_pos", "p_O25", "fav_home"}


# ----------------------------------------------------------------------------- boyutlar

@dataclass
class DimSpec:
    key: str
    label: str
    kind: str                      # num | cat | move
    edges: list[float] = field(default_factory=list)
    cats: list[Any] = field(default_factory=list)
    decimals: int = 2

    @property
    def n_bins(self) -> int:
        return len(self.edges) + 1 if self.kind in ("num", "move") else len(self.cats)

    def assign(self, df: pd.DataFrame) -> np.ndarray:
        if self.key not in df.columns:
            return np.full(len(df), -1, dtype=np.int64)
        if self.kind in ("num", "move"):
            x = pd.to_numeric(df[self.key], errors="coerce").to_numpy(dtype=float)
            b = np.searchsorted(np.asarray(self.edges, dtype=float), x, side="right").astype(np.int64)
            b[~np.isfinite(x)] = -1
            return b
        vals = df[self.key].to_numpy(dtype=object)
        lut = {self._norm(c): i for i, c in enumerate(self.cats)}
        return np.array([lut.get(self._norm(v), -1) for v in vals], dtype=np.int64)

    @staticmethod
    def _norm(v: Any) -> Any:
        if v is None:
            return None
        if isinstance(v, (float, np.floating)):
            if not np.isfinite(v):
                return None
            return int(v) if float(v).is_integer() else float(v)
        if isinstance(v, (np.integer,)):
            return int(v)
        return v

    def bin_text(self, b: int) -> str:
        if self.kind == "move":
            return f"{self.label} oranı erken→kapanış {MOVE_BIN_TEXT[b]}"
        if self.kind == "num":
            e = self.edges
            nd = self.decimals
            if b == 0:
                return f"{self.label} < {fmt_num(e[0], nd)}"
            if b == len(e):
                return f"{self.label} ≥ {fmt_num(e[-1], nd)}"
            return f"{self.label} {fmt_num(e[b - 1], nd)}–{fmt_num(e[b], nd)}"
        c = self.cats[b]
        if self.key == "league_code":
            lg = ALL_LEAGUES.get(str(c))
            return f"lig: {lg.name} ({lg.country})" if lg else f"lig: {c}"
        if self.key == "fav_home":
            return "ev sahibi favori" if int(c) == 1 else "deplasman favori"
        if self.key == "tier":
            return f"lig seviyesi {int(c)}"
        if self.key == "sharp_any":
            return "ani oran hareketi var (geçmiş dağılımın uç %5'i)" if int(c) == 1 else "ani oran hareketi yok"
        return f"{self.label}: {c}"

    def bin_def(self, b: int) -> dict[str, Any]:
        if self.kind in ("num", "move"):
            lo = None if b == 0 else float(self.edges[b - 1])
            hi = None if b == len(self.edges) else float(self.edges[b])
            return {"dim": self.key, "lo": lo, "hi": hi}
        return {"dim": self.key, "value": self.cats[b]}

    def to_dict(self) -> dict[str, Any]:
        return {"key": self.key, "label": self.label, "kind": self.kind, "edges": list(self.edges),
                "cats": list(self.cats), "decimals": self.decimals}


def _round_edges(q: np.ndarray) -> tuple[list[float], int]:
    q = np.asarray(q, dtype=float)
    q = q[np.isfinite(q)]
    for nd in range(2, 6):
        r = np.unique(np.round(q, nd))
        if len(r) == len(np.unique(q)):
            return [float(v) for v in r], nd
    return [float(v) for v in np.unique(np.round(q, 5))], 5


def build_dims(disc: pd.DataFrame, mode: str, n_quantiles: int = 5, min_rows: int = 300) -> list[DimSpec]:
    """Boyut tanımları; sayısal kovalar YALNIZCA verilen (keşif) verisinin beşte birlikleri."""
    dims: list[DimSpec] = []
    qs = np.linspace(0, 1, n_quantiles + 1)[1:-1]
    for key, label in NUM_DIMS[mode]:
        if key not in disc.columns:
            continue
        x = pd.to_numeric(disc[key], errors="coerce").to_numpy(dtype=float)
        x = x[np.isfinite(x)]
        if len(x) < min_rows:
            continue
        edges, nd = _round_edges(np.quantile(x, qs))
        if len(edges) < 1:
            continue
        dims.append(DimSpec(key, label, "num", edges=edges, decimals=nd))
    for key, label in MOVE_DIMS[mode]:
        if key in disc.columns and pd.to_numeric(disc[key], errors="coerce").notna().sum() >= min_rows:
            dims.append(DimSpec(key, label, "move", edges=list(MOVE_EDGES), decimals=3))
    for key, label in CAT_DIMS[mode]:
        if key not in disc.columns:
            continue
        v = disc[key].dropna()
        if key in ("fav_home", "tier", "sharp_any"):
            v = pd.to_numeric(v, errors="coerce").dropna().astype(int)
        cats = sorted(pd.unique(v).tolist(), key=lambda c: str(c))
        if len(cats) < 2:
            continue
        dims.append(DimSpec(key, label, "cat", cats=cats))
    return dims


# ----------------------------------------------------------------------------- hücre istatistikleri

# Biri diğerinin fonksiyonu olan boyut çiftleri: ikili hücreleri tekli hücrenin kopyasıdır (ör. lig → lig
# seviyesi). Bunlar test edilmez; aksi halde aynı örüntü iki kez "doğrulanmış" sayılır ve BH ailesi şişer.
REDUNDANT_PAIRS = {frozenset({"tier", "league_code"})}


def _combos(n_dims: int, pairs: bool = True, keys: list[str] | None = None) -> list[tuple[int, ...]]:
    out: list[tuple[int, ...]] = [(i,) for i in range(n_dims)]
    if pairs:
        for i, j in combinations(range(n_dims), 2):
            if keys is not None and frozenset({keys[i], keys[j]}) in REDUNDANT_PAIRS:
                continue
            out.append((i, j))
    return out


def _cell_codes(B: list[np.ndarray], nb: list[int], combo: tuple[int, ...]) -> tuple[np.ndarray, int]:
    if len(combo) == 1:
        return B[combo[0]], nb[combo[0]]
    i, j = combo
    g = B[i] * nb[j] + B[j]
    g = np.where((B[i] < 0) | (B[j] < 0), -1, g)
    return g, nb[i] * nb[j]


def _decode(code: int, combo: tuple[int, ...], nb: list[int]) -> tuple[int, ...]:
    if len(combo) == 1:
        return (int(code),)
    j = combo[1]
    return (int(code // nb[j]), int(code % nb[j]))


def cell_stats(df: pd.DataFrame, dims: list[DimSpec], outcomes=PATTERN_OUTCOMES, pairs: bool = True,
               B: list[np.ndarray] | None = None) -> tuple[pd.DataFrame, list[np.ndarray]]:
    """Tüm (hücre, sonuç) çiftleri için n, O (gözlenen), E (beklenen), V (varyans)."""
    if B is None:
        B = [d.assign(df) for d in dims]
    nb = [d.n_bins for d in dims]
    cols: dict[str, list] = {k: [] for k in ("combo", "cell", "outcome", "n", "observed", "expected", "var")}
    for o in outcomes:
        pc, hc = OUTCOME_COLS[o]
        if pc not in df.columns or hc not in df.columns:
            continue
        p = pd.to_numeric(df[pc], errors="coerce").to_numpy(dtype=float)
        h = pd.to_numeric(df[hc], errors="coerce").to_numpy(dtype=float)
        ok = np.isfinite(p) & np.isfinite(h)
        for combo in _combos(len(dims), pairs, [d.key for d in dims]):
            g, G = _cell_codes(B, nb, combo)
            m = ok & (g >= 0)
            if not m.any():
                continue
            gg = g[m]
            n = np.bincount(gg, minlength=G)
            nz = np.flatnonzero(n)
            if not len(nz):
                continue
            O = np.bincount(gg, weights=h[m], minlength=G)
            E = np.bincount(gg, weights=p[m], minlength=G)
            V = np.bincount(gg, weights=p[m] * (1 - p[m]), minlength=G)
            for c in nz:
                cols["combo"].append(combo)
                cols["cell"].append(_decode(int(c), combo, nb))
            cols["outcome"].extend([o] * len(nz))
            cols["n"].extend(n[nz].tolist())
            cols["observed"].extend(O[nz].tolist())
            cols["expected"].extend(E[nz].tolist())
            cols["var"].extend(V[nz].tolist())
    out = pd.DataFrame(cols)
    if len(out):
        out["n"] = out["n"].astype(int)
    return out, B


def _members(B: list[np.ndarray], combo: tuple[int, ...], cell: tuple[int, ...]) -> np.ndarray:
    m = np.ones(len(B[0]), dtype=bool)
    for d, b in zip(combo, cell):
        m &= B[d] == b
    return m


def _test_cells(stats: pd.DataFrame, df: pd.DataFrame, B: list[np.ndarray], alternative: np.ndarray | str,
                small_expected: float = 10.0, min_n: int = 1) -> np.ndarray:
    """Hücre başına p değeri (normal yaklaşım; beklenen küçükse kesin Poisson-binom)."""
    n = stats["n"].to_numpy(dtype=float)
    o = stats["observed"].to_numpy(dtype=float)
    e = stats["expected"].to_numpy(dtype=float)
    v = stats["var"].to_numpy(dtype=float)
    with np.errstate(invalid="ignore", divide="ignore"):
        z = np.where(v > 0, (o - e) / np.sqrt(v), np.nan)
    alt = np.full(len(stats), alternative, dtype=object) if isinstance(alternative, str) else \
        np.asarray(alternative, dtype=object)
    pv = np.full(len(stats), np.nan)
    for a, fn in (("two-sided", lambda zz: 2 * st.norm.sf(np.abs(zz))), ("greater", st.norm.sf),
                  ("less", st.norm.cdf)):
        sel = alt == a
        if sel.any():
            pv[sel] = fn(z[sel])
    small = (n >= min_n) & (v > 0) & ((e < small_expected) | ((n - e) < small_expected))
    if small.any():
        cache: dict[str, tuple[np.ndarray, np.ndarray]] = {}
        for i in np.flatnonzero(small):
            r = stats.iloc[i]
            oc = r["outcome"]
            if oc not in cache:
                pc, hc = OUTCOME_COLS[oc]
                pp = pd.to_numeric(df[pc], errors="coerce").to_numpy(dtype=float)
                hh = pd.to_numeric(df[hc], errors="coerce").to_numpy(dtype=float)
                cache[oc] = (pp, np.isfinite(pp) & np.isfinite(hh))
            pp, ok = cache[oc]
            m = _members(B, r["combo"], r["cell"]) & ok
            pv[i] = poisson_binomial_exact(pp[m], o[i], str(alt[i]))
    return pv, z, small


# ----------------------------------------------------------------------------- kayıt

@dataclass
class PatternRegistry:
    mode: str
    discovery: tuple[str | None, str]
    holdout: tuple[str, str]
    dims: list[DimSpec]
    table: pd.DataFrame                 # tüm adaylar (durumlarıyla)
    min_n: int = 150
    q_alpha: float = 0.05
    null_kind: str | None = None

    # ---- özet
    def summary(self) -> dict[str, Any]:
        t = self.table
        tested = t["status"] != "yetersiz_ornek"
        sig = t["status"].isin(["dogrulandi", "dogrulanamadi"])
        n_tests = int(tested.sum())
        n_sig = int(sig.sum())
        return {
            "n_candidates": int(len(t)), "n_tests": n_tests, "method": "Benjamini–Hochberg", "alpha": self.q_alpha,
            "min_n": self.min_n,
            "n_insufficient": int((t["status"] == "yetersiz_ornek").sum()),
            "n_significant_discovery": n_sig,
            "n_significant_bonferroni": int((tested & (t["p_bonferroni"] < self.q_alpha)).sum()),
            "n_significant_holm": int((tested & (t["p_holm"] < self.q_alpha)).sum()),
            "n_validated": int((t["status"] == "dogrulandi").sum()),
            "n_failed_validation": int((t["status"] == "dogrulanamadi").sum()),
            "expected_false_discoveries": float(self.q_alpha * n_sig),
            **holdout_summary(t, self.q_alpha),
            "by_outcome": {o: {"tested": int((tested & (t["outcome"] == o)).sum()),
                               "significant": int((sig & (t["outcome"] == o)).sum()),
                               "validated": int(((t["status"] == "dogrulandi") & (t["outcome"] == o)).sum())}
                           for o in PATTERN_OUTCOMES},
        }

    def validated(self) -> pd.DataFrame:
        return self.table[self.table["status"] == "dogrulandi"]

    # ---- uygulama
    def assign(self, df: pd.DataFrame) -> list[np.ndarray]:
        return [d.assign(df) for d in self.dims]

    def active_mask(self, df: pd.DataFrame, rows: pd.DataFrame | None = None,
                    B: list[np.ndarray] | None = None) -> tuple[pd.DataFrame, np.ndarray]:
        """(örüntüler, (n_maç, n_örüntü) üyelik matrisi)."""
        rows = self.validated() if rows is None else rows
        B = B if B is not None else self.assign(df)
        M = np.zeros((len(df), len(rows)), dtype=bool)
        for j, (_, r) in enumerate(rows.iterrows()):
            M[:, j] = _members(B, r["combo"], r["cell"])
        return rows, M

    def records(self, statuses=("dogrulandi", "dogrulanamadi"), limit: int | None = None) -> list[dict[str, Any]]:
        t = self.table[self.table["status"].isin(statuses)].copy()
        order = {"dogrulandi": 0, "dogrulanamadi": 1, "anlamsiz": 2, "yetersiz_ornek": 3}
        t["_o"] = t["status"].map(order)
        t = t.sort_values(["_o", "q_value", "p_value"])
        if limit:
            t = t.head(limit)
        return [pattern_record(r) for _, r in t.iterrows()]


def pattern_record(r: pd.Series) -> dict[str, Any]:
    def f(x):
        return None if x is None or (isinstance(x, float) and not np.isfinite(x)) else float(x)

    hold = None
    if np.isfinite(r.get("n_holdout", np.nan)) and r.get("n_holdout", 0) > 0:
        hold = {"n": int(r["n_holdout"]), "effect": f(r["holdout_effect"]), "p_value": f(r["holdout_p"]),
                "q_value": f(r.get("holdout_q", np.nan)),
                "observed_rate": f(r["holdout_observed_rate"]), "expected_rate": f(r["holdout_expected_rate"])}
    return {
        "key": r["key"], "description": r["description"], "outcome": r["outcome"],
        "outcome_label": OUTCOME_LABELS[r["outcome"]], "summary": r.get("summary_text"),
        "definition": r["definition"], "n_discovery": int(r["n"]),
        "observed_rate": f(r["observed_rate"]), "expected_rate": f(r["expected_rate"]), "effect": f(r["effect"]),
        "z": f(r["z"]), "p_value": f(r["p_value"]), "q_value": f(r["q_value"]),
        "p_bonferroni": f(r["p_bonferroni"]), "holdout": hold, "expected_deviation": f(r.get("exp_dev")),
        "status": r["status"], "status_label": STATUS_LABELS[r["status"]],
        # False: tablo eski (holdout'ta çoklu test düzeltmesi olmadan) ölçütle üretildi
        "holdout_corrected": bool("holdout_q" in r.index),
    }


def holdout_summary(t: pd.DataFrame, q_alpha: float = 0.05) -> dict[str, Any]:
    """Holdout aşamasının şans karşılaştırması: holdout'a taşınan aday sayısı, düzeltmesiz p < 0,05 olanlar,
    tüm adaylarda etki olmasaydı beklenen sayı (n × 0,05), BH düzeltmesiyle geçenler, aynı yönde etki payı.
    Eski (düzeltmesiz) tablolarda BH q burada hesaplanır."""
    if "holdout_p" not in t.columns:
        return {}
    hp = pd.to_numeric(t["holdout_p"], errors="coerce").to_numpy(dtype=float)
    m = np.isfinite(hp)
    n = int(m.sum())
    if "holdout_q" in t.columns:
        hq = pd.to_numeric(t["holdout_q"], errors="coerce").to_numpy(dtype=float)
    else:
        hq = np.full(len(t), np.nan)
        if n:
            hq[m] = bh(hp[m])
    eh = pd.to_numeric(t.get("holdout_effect"), errors="coerce").to_numpy(dtype=float) if "holdout_effect" in t else np.full(len(t), np.nan)
    ed = pd.to_numeric(t["effect"], errors="coerce").to_numpy(dtype=float)
    same = m & (np.sign(eh) == np.sign(ed))
    return {
        "holdout_corrected": bool("holdout_q" in t.columns),
        "n_holdout_tested": n,
        "n_holdout_p05": int((m & (hp < 0.05)).sum()),
        "expected_chance_holdout": float(0.05 * n),
        "n_holdout_bh": int((m & (hq < q_alpha)).sum()),
        "min_holdout_q": float(np.nanmin(hq[m])) if n else None,
        "holdout_same_direction": int(same.sum()),
        "holdout_median_p": float(np.median(hp[m])) if n else None,
    }


def _describe(dims: list[DimSpec], combo: tuple[int, ...], cell: tuple[int, ...]) -> str:
    parts = [dims[d].bin_text(b) for d, b in zip(combo, cell)]
    s = " ve ".join(parts)
    return s[:1].upper() + s[1:]


def _key(dims: list[DimSpec], combo: tuple[int, ...], cell: tuple[int, ...], outcome: str) -> str:
    parts = []
    for d, b in zip(combo, cell):
        ds = dims[d]
        if ds.kind == "cat":
            parts.append(f"{ds.key}={ds.cats[b]}")
        else:
            parts.append(f"{ds.key}[{b}]")
    return "&".join(parts) + f"|outcome={outcome}"


def discover(profiles: pd.DataFrame, mode: str, discovery_end: Any, holdout_end: Any,
             discovery_start: Any | None = None, *, min_n: int = 150, q_alpha: float = 0.05,
             pairs: bool = True, outcomes=PATTERN_OUTCOMES, dims: list[DimSpec] | None = None,
             null_kind: str | None = None) -> PatternRegistry:
    """Keşif [discovery_start, discovery_end) + holdout [discovery_end, holdout_end) üzerinde tarama.

    profiles: build_profiles + attach_outcomes çıktısı (hit_*, o25 sütunları gerekli). Yalnızca sonucu
    bilinen (oynanmış) satırlar kullanılır.
    """
    d_end = to_ts(discovery_end)
    h_end = to_ts(holdout_end)
    dt = pd.to_datetime(profiles["match_date"])
    played = profiles["hit_H"].notna()
    dmask = played & (dt < d_end)
    if discovery_start is not None:
        dmask &= dt >= to_ts(discovery_start)
    hmask = played & (dt >= d_end) & (dt < h_end)
    disc = profiles.loc[dmask].reset_index(drop=True)
    hold = profiles.loc[hmask].reset_index(drop=True)
    d_start_s = str(dt[dmask].min().date()) if dmask.any() else None
    if dims is None:
        dims = build_dims(disc, mode)
    empty_cols = ["key", "combo", "cell", "outcome", "n", "observed", "expected", "var", "status"]
    if not len(dims) or not len(disc):
        t = pd.DataFrame(columns=empty_cols + ["p_bonferroni", "p_holm", "q_value", "p_value"])
        return PatternRegistry(mode, (d_start_s, str(d_end.date())), (str(d_end.date()), str(h_end.date())),
                               dims, t, min_n, q_alpha, null_kind)
    t, B = cell_stats(disc, dims, outcomes, pairs)
    t["effect"] = (t["observed"] - t["expected"]) / t["n"]
    t["observed_rate"] = t["observed"] / t["n"]
    t["expected_rate"] = t["expected"] / t["n"]
    tested = (t["n"] >= min_n).to_numpy()
    t["p_value"] = np.nan
    t["z"] = np.nan
    tt = t.loc[tested].reset_index()
    pv, z, small = _test_cells(tt, disc, B, "two-sided", min_n=min_n)
    t.loc[tt["index"].to_numpy(), "p_value"] = pv
    t.loc[tt["index"].to_numpy(), "z"] = z
    t["small_sample_test"] = False
    t.loc[tt["index"].to_numpy(), "small_sample_test"] = small
    p_all = t["p_value"].to_numpy(dtype=float)
    t["q_value"] = bh(p_all)
    t["p_bonferroni"] = bonferroni(p_all)
    t["p_holm"] = holm(p_all)
    sig = tested & (t["q_value"].to_numpy() < q_alpha)

    # holdout: aynı kova sınırlarıyla
    for c in ("n_holdout", "holdout_observed", "holdout_expected", "holdout_effect", "holdout_p", "holdout_q",
              "holdout_observed_rate", "holdout_expected_rate"):
        t[c] = np.nan
    validated = np.zeros(len(t), dtype=bool)
    if sig.any() and len(hold):
        hs, HB = cell_stats(hold, dims, outcomes, pairs)
        hs["k"] = list(zip(hs["combo"], hs["cell"], hs["outcome"]))
        hmap = {k: i for i, k in enumerate(hs["k"])}
        sig_idx = np.flatnonzero(sig)
        rows = []
        for i in sig_idx:
            r = t.iloc[i]
            j = hmap.get((r["combo"], r["cell"], r["outcome"]))
            rows.append((i, j))
        have = [(i, j) for i, j in rows if j is not None]
        if have:
            ii = np.array([i for i, _ in have])
            jj = np.array([j for _, j in have])
            sub = hs.iloc[jj].reset_index(drop=True)
            alt = np.where(t["effect"].to_numpy()[ii] > 0, "greater", "less")
            hp, _, _ = _test_cells(sub, hold, HB, alt)
            # holdout'ta da çoklu test: taşınan tüm adaylar bir aile (BH)
            hq = bh(hp)
            n_h = sub["n"].to_numpy(dtype=float)
            eff_h = (sub["observed"].to_numpy() - sub["expected"].to_numpy()) / n_h
            t.loc[t.index[ii], "n_holdout"] = n_h
            t.loc[t.index[ii], "holdout_observed"] = sub["observed"].to_numpy()
            t.loc[t.index[ii], "holdout_expected"] = sub["expected"].to_numpy()
            t.loc[t.index[ii], "holdout_effect"] = eff_h
            t.loc[t.index[ii], "holdout_p"] = hp
            t.loc[t.index[ii], "holdout_q"] = hq
            t.loc[t.index[ii], "holdout_observed_rate"] = sub["observed"].to_numpy() / n_h
            t.loc[t.index[ii], "holdout_expected_rate"] = sub["expected"].to_numpy() / n_h
            eff_d = t["effect"].to_numpy()[ii]
            ok = (np.sign(eff_h) == np.sign(eff_d)) & (hq < q_alpha) & (np.abs(eff_h) >= 0.5 * np.abs(eff_d))
            validated[ii] = ok
    status = np.where(~tested, "yetersiz_ornek", np.where(~sig, "anlamsiz",
                                                         np.where(validated, "dogrulandi", "dogrulanamadi")))
    t["status"] = status
    # beklenen sapma (Model B girdisi): keşif ve holdout etkilerinden mutlak değerce küçüğü
    eh = t["holdout_effect"].to_numpy(dtype=float)
    ed = t["effect"].to_numpy(dtype=float)
    t["exp_dev"] = np.where(validated, np.sign(ed) * np.minimum(np.abs(ed), np.abs(eh)), np.nan)
    # metinler (yalnızca anlamlı ya da doğrulanmış adaylar için; diğerleri istek üzerine)
    t["key"] = [_key(dims, c, b, o) for c, b, o in zip(t["combo"], t["cell"], t["outcome"])]
    t["description"] = None
    t["summary_text"] = None
    t["definition"] = None
    for i in np.flatnonzero(sig):
        _fill_text(t, i, dims)
    reg = PatternRegistry(mode, (d_start_s, str(d_end.date())), (str(d_end.date()), str(h_end.date())), dims, t,
                          min_n, q_alpha, null_kind)
    return reg


def _fill_text(t: pd.DataFrame, i: int, dims: list[DimSpec]) -> None:
    r = t.iloc[i]
    desc = _describe(dims, r["combo"], r["cell"])
    eff = float(r["effect"])
    yon = "beklenenden sık" if eff > 0 else "beklenenden seyrek"
    summ = (f"{desc}: {OUTCOME_SHORT[r['outcome']].lower()} sonucu {yon} — gözlenen "
            f"{fmt_pct(r['observed_rate'])}, ima edilen {fmt_pct(r['expected_rate'])} ({fmt_pp(eff)}, "
            f"n={fmt_int(r['n'])})")
    idx = t.index[i]
    t.at[idx, "description"] = desc
    t.at[idx, "summary_text"] = summ
    t.at[idx, "definition"] = {"conditions": [dims[d].bin_def(b) for d, b in zip(r["combo"], r["cell"])],
                               "outcome": r["outcome"]}


def describe_rows(reg: PatternRegistry, rows: pd.DataFrame) -> pd.DataFrame:
    """Metni olmayan satırlar için açıklama üretir (ör. anlamsız örüntüler listelenecekse)."""
    rows = rows.copy()
    for i in range(len(rows)):
        if rows["description"].iloc[i] is None:
            _fill_text(rows, i, reg.dims)
    return rows


# ----------------------------------------------------------------------------- Model B girdisi

def pattern_features(registry: PatternRegistry | None, profiles: pd.DataFrame) -> pd.DataFrame:
    """Maça uyan doğrulanmış örüntülerin beklenen sapması (sonuç başına).

    * ``pat_{H,D,A,O25}``: o sonuç için aktif doğrulanmış örüntülerin beklenen sapmalarının ORTALAMASI.
    * ``pat_sum_{H,D,A,O25}``: aynı sapmaların TOPLAMI (MIMARI §5.2'deki tanım; şeffaflık için).
    * ``n_active_patterns``: aktif doğrulanmış örüntü sayısı; ``n_active_{o}`` sonuç başına.

    Ortalama kullanılmasının nedeni: tekli hücre ile onun ikili alt hücreleri (ör. "Serie B" ve
    "seviye 2 & Serie B") aynı maçları kapsar; toplam bu iç içe örüntüleri defalarca sayar. Gerçek veride
    (erken mod, 2010–2026 katmanları) toplam piyasa olasılığına eklendiğinde log-loss'u belirgin bozdu,
    ortalama bozmadı (bkz. odds_oos meta / rapor)."""
    out = pd.DataFrame({"match_id": profiles["match_id"].to_numpy()})
    for o in PATTERN_OUTCOMES:
        out[f"pat_{o}"] = 0.0
    for o in PATTERN_OUTCOMES:
        out[f"pat_sum_{o}"] = 0.0
    for o in PATTERN_OUTCOMES:
        out[f"n_active_{o}"] = 0
    out["n_active_patterns"] = 0
    if registry is None or not len(profiles):
        return out
    rows = registry.validated()
    if not len(rows):
        return out
    rows, M = registry.active_mask(profiles, rows)
    dev = rows["exp_dev"].to_numpy(dtype=float)
    for o in PATTERN_OUTCOMES:
        sel = (rows["outcome"] == o).to_numpy()
        if sel.any():
            Ms = M[:, sel].astype(float)
            tot = Ms @ dev[sel]
            cnt = Ms.sum(axis=1)
            out[f"pat_sum_{o}"] = tot
            out[f"pat_{o}"] = np.where(cnt > 0, tot / np.maximum(cnt, 1.0), 0.0)
            out[f"n_active_{o}"] = cnt.astype(int)
    out["n_active_patterns"] = M.sum(axis=1).astype(int)
    return out


def patterns_by_fold(profiles: pd.DataFrame, mode: str, folds: list[int], *, min_n: int = 150,
                     q_alpha: float = 0.05, pairs: bool = True,
                     progress=None) -> tuple[pd.DataFrame, dict[int, PatternRegistry]]:
    """Katman Y için keşif = (Y−2)-07-01 öncesi, holdout = [(Y−2)-07-01, Y-07-01); özellikler katman Y
    maçlarına uygulanır. Dönüş: (pat_* tablosu + fold, {Y: kayıt})."""
    dt = pd.to_datetime(profiles["match_date"])
    parts = []
    regs: dict[int, PatternRegistry] = {}
    for y in folds:
        reg = discover(profiles, mode, fold_start(y - 2), fold_start(y), min_n=min_n, q_alpha=q_alpha, pairs=pairs)
        regs[int(y)] = reg
        sel = (dt >= fold_start(y)) & (dt < fold_start(y + 1))
        f = pattern_features(reg, profiles.loc[sel])
        f["fold"] = int(y)
        parts.append(f)
        if progress:
            s = reg.summary()
            progress(f"örüntü katmanı {y}: test={s['n_tests']} anlamlı={s['n_significant_discovery']} "
                     f"doğrulanan={s['n_validated']}")
    out = pd.concat(parts, ignore_index=True) if parts else pd.DataFrame()
    return out, regs


# ----------------------------------------------------------------------------- sahte pozitif kontrolü

def null_outcomes(profiles: pd.DataFrame, kind: str = "resample", seed: int = 0,
                  bin_width: float = 0.02) -> pd.DataFrame:
    """Sıfır hipotezi verisi.

    * resample: her maçın sonucu kendi marjsız olasılıklarından yeniden örneklenir (H/D/A ve Üst 2.5).
      Bu veride gerçek örüntü YOKTUR; doğrulanan örüntü sayısı ~0 olmalıdır.
    * shuffle: 1X2 sonuçları aynı katman ve neredeyse aynı (p_H, p_A) — dolayısıyla p_D — kovası (genişlik
      ``bin_width``, varsayılan 0,02) içindeki maçlar arasında; Üst 2.5 sonuçları ayrıca aynı katman ve Üst 2.5
      olasılığı kovası içinde karıştırılır. Olasılık düzeyine bağlı gerçek kalibrasyon (ör. favori–sürpriz
      yanlılığı) korunur, olasılık DIŞINDAKİ özelliklerle ilişki bozulur. Bu nedenle olasılık boyutlarıyla
      tanımlı hücrelerde bulunan sapmalar yanlış pozitif değil, gerçek kalibrasyon etkisi olabilir.
    """
    rng = np.random.default_rng(seed)
    df = profiles.copy()
    played = df["hit_H"].notna().to_numpy()
    if kind == "resample":
        p = df[["p_H", "p_D", "p_A"]].to_numpy(dtype=float)
        u = rng.random(len(df))
        cp = np.cumsum(p, axis=1)
        y = (u[:, None] > cp[:, :2]).sum(axis=1).astype(float)
        for i, s in enumerate(("H", "D", "A")):
            df[f"hit_{s}"] = np.where(played, (y == i).astype(float), np.nan)
        df["y"] = np.where(played, y, np.nan)
        po = df["p_O25"].to_numpy(dtype=float) if "p_O25" in df else np.full(len(df), np.nan)
        o = (rng.random(len(df)) < po).astype(float)
        df["o25"] = np.where(played & np.isfinite(po), o, np.nan)
        return df
    if kind == "shuffle":
        fold = df["fold"].to_numpy().astype(int)

        def shuffle(idx: np.ndarray, strata: np.ndarray, cols: list[str]) -> None:
            vals = {c: df[c].to_numpy(dtype=float).copy() for c in cols}
            orig = {c: df[c].to_numpy(dtype=float) for c in cols}
            for s_ in np.unique(strata):
                members = idx[strata == s_]
                perm = rng.permutation(members)
                for c in cols:
                    vals[c][members] = orig[c][perm]
            for c in cols:
                df[c] = vals[c]

        nb = int(np.ceil(1.0 / bin_width))
        ph = df["p_H"].to_numpy(dtype=float)
        pa = df["p_A"].to_numpy(dtype=float)
        idx = np.flatnonzero(played & np.isfinite(ph) & np.isfinite(pa))
        bh = np.clip(np.floor(ph[idx] / bin_width), 0, nb - 1).astype(np.int64)
        ba = np.clip(np.floor(pa[idx] / bin_width), 0, nb - 1).astype(np.int64)
        strata = (fold[idx].astype(np.int64) * nb + bh) * nb + ba
        shuffle(idx, strata, [c for c in ("hit_H", "hit_D", "hit_A", "y", "fthg", "ftag") if c in df.columns])
        if "o25" in df and "p_O25" in df:
            po = df["p_O25"].to_numpy(dtype=float)
            okk = played & np.isfinite(po) & np.isfinite(df["o25"].to_numpy(dtype=float))
            idx2 = np.flatnonzero(okk)
            strata2 = fold[idx2].astype(np.int64) * nb + np.clip(np.floor(po[idx2] / bin_width), 0, nb - 1).astype(np.int64)
            shuffle(idx2, strata2, ["o25"])
        return df
    raise ValueError("kind: resample | shuffle")


def null_check(profiles: pd.DataFrame, mode: str, discovery_end: Any, holdout_end: Any, *,
               kinds=("resample", "shuffle"), seed: int = 0, min_n: int = 150, q_alpha: float = 0.05,
               pairs: bool = True) -> list[dict[str, Any]]:
    """Aynı taramayı sıfır hipotezi verisinde çalıştırır; anlamlı/doğrulanan sayılarını döndürür."""
    out = []
    labels = {"resample": "Sonuçlar maçların kendi marjsız olasılıklarından yeniden örneklendi",
              "shuffle": "Sonuçlar aynı katman ve neredeyse aynı olasılıklı (0,02'lik kova) maçlar arasında "
                          "karıştırıldı; olasılığa bağlı gerçek kalibrasyon (favori–sürpriz yanlılığı) korunduğundan "
                          "bu kesin bir sıfır DEĞİLDİR: olasılık boyutlu hücrelerdeki bulgular gerçek kalibrasyon "
                          "etkisi olabilir; olasılık boyutu içermeyen hücrelerde ~0 beklenir"}
    for k in kinds:
        nd = null_outcomes(profiles, k, seed)
        reg = discover(nd, mode, discovery_end, holdout_end, min_n=min_n, q_alpha=q_alpha, pairs=pairs,
                       null_kind=k)
        s = reg.summary()
        top = reg.records(("dogrulandi",), limit=5)
        t = reg.table
        if len(t):
            nonprob = np.array([all(reg.dims[d].key not in PROB_DIM_KEYS for d in c) for c in t["combo"]], dtype=bool)
            sig = t["status"].isin(["dogrulandi", "dogrulanamadi"]).to_numpy()
            val = (t["status"] == "dogrulandi").to_numpy()
        else:
            nonprob = sig = val = np.zeros(0, dtype=bool)
        out.append({"kind": k, "label": labels[k], "is_strict_null": k == "resample", "n_tests": s["n_tests"],
                    "n_significant_discovery": s["n_significant_discovery"],
                    "n_significant_bonferroni": s["n_significant_bonferroni"],
                    "n_validated": s["n_validated"],
                    "n_significant_non_probability": int((sig & nonprob).sum()),
                    "n_validated_non_probability": int((val & nonprob).sum()),
                    "validated_examples": top})
    return out
