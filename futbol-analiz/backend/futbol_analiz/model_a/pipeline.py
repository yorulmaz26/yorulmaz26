"""Model A hattı: walk-forward örneklem dışı (OOS) tahminler, canlı model ve CLI girişleri.

Zaman içinde nokta düzeni (MIMARI §3):
* Katman Y = [Y-07-01, (Y+1)-07-01) tarih penceresi; sezon etiketi yalnızca raporlama içindir.
* Poisson / Dixon-Coles: her lig için haftalık yeniden uydurma (yalnızca haftanın başından önceki maçlar).
* LightGBM: katman Y için yalnızca Y'den önceki katmanlar (son katman erken durdurma doğrulaması).
* Stacking + kalibrasyon: katman Y için yalnızca Y'den önceki katmanların OOS satırları (ilk OOS katmanında yok → NaN).
* Hiperparametreler (Elo, ξ/pencere/l2) ilk OOS katmanından ÖNCEKİ veride seçilir.
Bu modül bahis oranlarına erişmez (Model A yalıtımı; bkz. tests/model_a/test_isolation.py).
"""
from __future__ import annotations

import json
import logging
import time
from dataclasses import asdict, dataclass, field
from datetime import UTC, date, datetime
from pathlib import Path
from typing import Any

import joblib
import numpy as np
import pandas as pd

from ..fsutil import joblib_dump_atomic, to_parquet_atomic, write_text_atomic
from ..config import get_settings
from ..evaluation import metrics as M
from ..features.common import (
    fold_label,
    fold_of,
    fold_start,
    last_played_fold,
    played_mask,
    select_match_columns,
)
from . import dixon_coles as dc
from . import ml
from . import poisson as pois
from .score_matrix import expected_goals, ipf_adjust
from .stacking import BinaryStacker, MultiStacker

log = logging.getLogger(__name__)

FIRST_FOLD = 2008
# Son OOS katmanı sabit değildir: verilmezse girdideki en son oynanmış maçın katmanıdır (`oos_fold_range`).
COMPONENTS = ["poisson", "dixon_coles", "lightgbm"]
COMP_PREFIX = {"poisson": "comp_poisson", "dixon_coles": "comp_dc", "lightgbm": "comp_lgb"}
BIN_COMPONENTS = ["dixon_coles", "lightgbm"]
BIN_COLS = {"over25": {"dixon_coles": "dc_over25", "lightgbm": "lgb_over25", "poisson": "pois_over25"},
            "btts": {"dixon_coles": "dc_btts", "lightgbm": "lgb_btts", "poisson": "pois_btts"}}
X12 = ["H", "D", "A"]
UNC_SAMPLES_OOS = 64
UNC_SAMPLES_LIVE = 400
UNC_Q = (0.05, 0.95)
MIN_STACK_ROWS = 1000
MIN_LGB_TRAIN = 1000
VERSION = "model_a-1.1"  # 1.1: denetim düzeltmeleri (LightGBM özellik kümesi, DC ızgarası, taban)


# --------------------------------------------------------------------------- yardımcılar

def artifacts_dir() -> Path:
    d = get_settings().artifacts_dir
    d.mkdir(parents=True, exist_ok=True)
    return d


def _log(msg: str, verbose: bool) -> None:
    log.info(msg)
    if verbose:
        print(f"[model_a {datetime.now().strftime('%H:%M:%S')}] {msg}", flush=True)


def _clean(o):
    if isinstance(o, dict):
        return {str(k): _clean(v) for k, v in o.items()}
    if isinstance(o, (list, tuple)):
        return [_clean(v) for v in o]
    if isinstance(o, (np.floating, float)):
        v = float(o)
        return v if np.isfinite(v) else None
    if isinstance(o, np.integer):
        return int(o)
    if isinstance(o, np.ndarray):
        return _clean(o.tolist())
    if isinstance(o, (pd.Timestamp, datetime, date)):
        return o.isoformat()
    return o


def write_json(path: Path, data: Any) -> None:
    write_text_atomic(path, json.dumps(_clean(data), ensure_ascii=False, indent=1))


@dataclass
class DCHyper:
    xi: float = dc.DEFAULT_XI
    window_days: int = dc.DEFAULT_WINDOW
    l2: float = dc.DEFAULT_L2
    refit_days: int = 7
    min_train: int = dc.MIN_TRAIN
    info: dict = field(default_factory=dict)

    def kw(self) -> dict[str, Any]:
        return {"xi": self.xi, "window_days": self.window_days, "l2": self.l2}


def component_probs(lam_h, lam_a, rho, chunk: int = 20000) -> dict[str, np.ndarray]:
    """λ'lardan skor matrisi okumaları (parça parça, bellek dostu). NaN λ -> NaN."""
    lam_h = np.asarray(lam_h, dtype=float)
    lam_a = np.asarray(lam_a, dtype=float)
    rho = np.broadcast_to(np.asarray(rho, dtype=float), lam_h.shape)
    n = len(lam_h)
    out = {k: np.full(n, np.nan) for k in ("over15", "over25", "over35", "btts")}
    out["p"] = np.full((n, 3), np.nan)
    ok = np.isfinite(lam_h) & np.isfinite(lam_a) & np.isfinite(rho)
    idx = np.flatnonzero(ok)
    for s in range(0, len(idx), chunk):
        ii = idx[s:s + chunk]
        m = dc.score_matrix(lam_h[ii], lam_a[ii], rho[ii])
        out["p"][ii] = dc.outcome_probs(m)
        out["over15"][ii] = dc.over_prob(m, 1.5)
        out["over25"][ii] = dc.over_prob(m, 2.5)
        out["over35"][ii] = dc.over_prob(m, 3.5)
        out["btts"][ii] = dc.btts_prob(m)
    return out


def prepare_base(matches: pd.DataFrame, features: pd.DataFrame) -> pd.DataFrame:
    """Maç + özellik tablosu (match_id hizalı) ve hedefler. Yalnızca izinli maç sütunları kullanılır."""
    df = select_match_columns(matches)
    keep = ["match_id", "match_date", "league_code", "league_kind", "season", "home_id", "away_id", "status",
            "fthg", "ftag", "home", "away"]
    base = df[keep].copy()
    f = features.drop(columns=[c for c in features.columns if c in base.columns and c != "match_id"])
    base = base.merge(f, on="match_id", how="left")
    base["fold"] = fold_of(base["match_date"])
    base["played"] = played_mask(base)
    hg, ag = base["fthg"].to_numpy(float), base["ftag"].to_numpy(float)
    base["y"] = np.where(base["played"], np.where(hg > ag, 0, np.where(hg == ag, 1, 2)), -1)
    base["over25"] = np.where(base["played"], ((hg + ag) > 2.5).astype(float), np.nan)
    base["btts"] = np.where(base["played"], ((hg > 0) & (ag > 0)).astype(float), np.nan)
    return base.sort_values(["match_date", "match_id"], kind="mergesort").reset_index(drop=True)


# --------------------------------------------------------------------------- DC hiperparametre seçimi

DC_XI_GRID = (0.0, 0.001, 0.0015, 0.002, 0.003, 0.004)
DC_L2_GRID = (1.0, 3.0, 10.0, 30.0)
DC_WINDOW_GRID = (730, 1095)


def select_dc_hyper(matches: pd.DataFrame, *, folds: tuple[int, ...] = (2006, 2007),
                    xi_grid: tuple[float, ...] = DC_XI_GRID, l2_grid: tuple[float, ...] = DC_L2_GRID,
                    window_grid: tuple[int, ...] = DC_WINDOW_GRID,
                    n_jobs: int = 2, verbose: bool = False) -> DCHyper:
    """ξ, l2 ve pencereyi YALNIZCA `folds` katmanlarının (ilk OOS katmanından önce) DC 1X2 log-loss'uyla seçer.

    Aşamalar: (1) ξ × l2 ortak ızgarası (pencere 1095); (2) en iyi (ξ, l2) ile pencere. Değerlendirme kümesi tüm
    yapılandırmaların tahmin ürettiği ortak maçlardır. Seçilen l2 ızgaranın sınırındaysa bu `info`'da belirtilir.
    (Denetim düzeltmesi: önceki aşamalı arama l2'yi ızgaranın üst sınırında (3,0) seçiyordu; l2 = 10 aynı
    2006–2007 verisinde daha düşük log-loss verdi. Izgara genişletildi ve ξ ile l2 birlikte aranıyor.)"""
    t0 = time.time()
    df = select_match_columns(matches)
    lo, hi = fold_start(min(folds)), fold_start(max(folds) + 1)
    sub = df[df["match_date"] < hi]
    played = sub[played_mask(sub) & (sub["match_date"] >= lo)]
    if len(played) < 500:
        return DCHyper(info={"note": "Seçim için yeterli veri yok; varsayılanlar kullanıldı.", "n_eval": len(played)})
    y = pd.Series(np.where(played["fthg"] > played["ftag"], 0, np.where(played["fthg"] == played["ftag"], 1, 2)),
                  index=played["match_id"].to_numpy())
    o25 = pd.Series(((played["fthg"] + played["ftag"]) > 2.5).astype(int).to_numpy(),
                    index=played["match_id"].to_numpy())

    def run(xi, l2, win):
        wf = dc.walk_forward(sub, xi=xi, window_days=win, l2=l2, start=lo, end=hi, compute_cov=False,
                             targets="played", n_jobs=n_jobs)
        cp = component_probs(wf["lam_h"], wf["lam_a"], wf["rho"])
        out = pd.DataFrame(cp["p"], index=wf["match_id"].to_numpy(), columns=X12)
        out["over25"] = cp["over25"]
        return out

    results = []
    cache: dict[tuple, pd.DataFrame] = {}

    def score(keys):
        common = None
        for k in keys:
            ids = cache[k].index
            common = ids if common is None else common.intersection(ids)
        out = {}
        for k in keys:
            p = cache[k].loc[common, X12].to_numpy()
            yy = y.loc[common].to_numpy()
            out[k] = {"logloss": float(M.logloss_per(p, yy).mean()), "rps": float(M.rps_per(p, yy).mean()),
                      "over25_logloss": float(M.binary_logloss_per(cache[k].loc[common, "over25"].to_numpy(),
                                                                   o25.loc[common].to_numpy()).mean()),
                      "n": len(common)}
        return out

    stage1 = []
    for xi in xi_grid:
        for l2 in l2_grid:
            k = (xi, l2, 1095)
            cache[k] = run(*k)
            stage1.append(k)
    s1 = score(stage1)
    best = min(s1, key=lambda k: s1[k]["logloss"])
    results += [{"stage": "xi_l2", "xi": k[0], "l2": k[1], "window_days": k[2], **v} for k, v in s1.items()]
    _log(f"DC ξ/l2 seçimi: ξ={best[0]}, l2={best[1]} (log-loss {s1[best]['logloss']:.5f})", verbose)
    stage2 = []
    for w in window_grid:
        k = (best[0], best[1], w)
        if k not in cache:
            cache[k] = run(*k)
        stage2.append(k)
    s2 = score(stage2)
    best = min(s2, key=lambda k: s2[k]["logloss"])
    results += [{"stage": "window", "xi": k[0], "l2": k[1], "window_days": k[2], **v} for k, v in s2.items()]
    edge = []
    if best[1] in (min(l2_grid), max(l2_grid)):
        edge.append("l2")
    if best[0] in (min(xi_grid), max(xi_grid)):
        edge.append("xi")
    info = {"selected": {"xi": best[0], "l2": best[1], "window_days": best[2]}, "grid": results,
            "criterion": "DC 1X2 log-loss (ortak maç kümesi)", "grid_edge": edge,
            "eval_window": [str(lo.date()), str(hi.date())], "eval_folds": list(folds),
            "note": ("Seçim yalnızca ilk OOS katmanından önceki katmanlarda yapıldı (sızıntı yok). Veri 2005/06'da "
                     "başladığı için 3 yıllık pencere bu dönemde tam sınanamaz; pencere farkları küçük çıkabilir."),
            "seconds": round(time.time() - t0, 1)}
    return DCHyper(xi=float(best[0]), window_days=int(best[2]), l2=float(best[1]), info=info)


# --------------------------------------------------------------------------- belirsizlik (Laplace → stacking)

_Z_CACHE: dict[int, np.ndarray] = {}


def _common_z(S: int) -> np.ndarray:
    """Ortak rastgele sayılar (her satır aynı z'leri kullanır → tahminler satır kümesinden bağımsız)."""
    if S not in _Z_CACHE:
        _Z_CACHE[S] = np.random.default_rng(20261206).standard_normal((S, 2))
    return _Z_CACHE[S]


def interval_samples(rows: dict[str, np.ndarray], stack: MultiStacker | None, st_o25: BinaryStacker | None,
                     st_btts: BinaryStacker | None, S: int = UNC_SAMPLES_OOS, q=UNC_Q,
                     chunk: int = 1000) -> dict[str, np.ndarray]:
    """DC parametre belirsizliğini (Laplace: log λ ~ N) stacking'e kadar taşır; nihai olasılıklar için
    [q_lo, q_hi] aralıkları. Poisson λ'ları aynı göreli sapmayla oynatılır; LightGBM sabit tutulur.

    rows: lam_h, lam_a, rho, var_lh, var_la, cov_lhla, plam_h, plam_a, lgb (n,3), lgb_over25, lgb_btts."""
    n = len(rows["lam_h"])
    keys = [f"unc_{s}_{k}" for k in X12 + ["over25", "btts"] for s in ("lo", "hi")]
    out = {k: np.full(n, np.nan) for k in keys}
    if stack is None or n == 0:
        return out
    z = _common_z(S)
    a = np.sqrt(np.maximum(rows["var_lh"], 0.0))
    c = np.where(a > 0, rows["cov_lhla"] / np.maximum(a, 1e-12), 0.0)
    b = np.sqrt(np.maximum(rows["var_la"] - c ** 2, 0.0))
    ok = np.isfinite(a) & np.isfinite(b) & np.isfinite(rows["lam_h"]) & np.isfinite(rows["plam_h"]) \
        & np.all(np.isfinite(rows["lgb"]), axis=1)
    idx = np.flatnonzero(ok)
    for s in range(0, len(idx), chunk):
        ii = idx[s:s + chunk]
        k = len(ii)
        dlh = a[ii, None] * z[None, :, 0]
        dla = c[ii, None] * z[None, :, 0] + b[ii, None] * z[None, :, 1]
        f_h, f_a = np.exp(dlh).ravel(), np.exp(dla).ravel()
        lh = np.repeat(rows["lam_h"][ii], S) * f_h
        la = np.repeat(rows["lam_a"][ii], S) * f_a
        rho = np.repeat(rows["rho"][ii], S)
        m_dc = dc.score_matrix(lh, la, rho)
        p_dc = dc.outcome_probs(m_dc)
        plh = np.repeat(rows["plam_h"][ii], S) * f_h
        pla = np.repeat(rows["plam_a"][ii], S) * f_a
        p_po = dc.outcome_probs(dc.score_matrix(plh, pla, 0.0))
        lgbp = np.repeat(rows["lgb"][ii], S, axis=0)
        pa = stack.predict({"poisson": p_po, "dixon_coles": p_dc, "lightgbm": lgbp}).reshape(k, S, 3)
        for j, key in enumerate(X12):
            out[f"unc_lo_{key}"][ii] = np.quantile(pa[:, :, j], q[0], axis=1)
            out[f"unc_hi_{key}"][ii] = np.quantile(pa[:, :, j], q[1], axis=1)
        for name, st, comp in (("over25", st_o25, dc.over_prob(m_dc, 2.5)), ("btts", st_btts, dc.btts_prob(m_dc))):
            if st is None:
                continue
            lgb_b = np.repeat(rows[f"lgb_{name}"][ii], S)
            pb = st.predict({"dixon_coles": comp, "lightgbm": lgb_b}).reshape(k, S)
            out[f"unc_lo_{name}"][ii] = np.quantile(pb, q[0], axis=1)
            out[f"unc_hi_{name}"][ii] = np.quantile(pb, q[1], axis=1)
    return out


def uncertainty_level(width: float, spread: float, min_team_n: float, has_stats: bool = True) -> str:
    """Belirsizlik düzeyi (kural tabanlı; eşikler raporda açıklanır):
    yüksek: aralık genişliği ≥ 0,20 ya da bileşen ayrışması ≥ 0,15 ya da takımlardan biri < 10 maç;
    düşük: genişlik < 0,10, ayrışma < 0,06, iki takım da ≥ 30 maç ve maç istatistikleri mevcut; aksi halde orta."""
    w = float(width) if width is not None and np.isfinite(width) else np.nan
    s = float(spread) if spread is not None and np.isfinite(spread) else 0.0
    n = float(min_team_n) if min_team_n is not None and np.isfinite(min_team_n) else 0.0
    if (np.isfinite(w) and w >= 0.20) or s >= 0.15 or n < 10:
        return "yüksek"
    if np.isfinite(w) and w < 0.10 and s < 0.06 and n >= 30 and has_stats:
        return "düşük"
    return "orta"


def _entropy(p: np.ndarray) -> np.ndarray:
    p = np.clip(p, 1e-12, 1.0)
    return -(p * np.log(p)).sum(axis=1)


# --------------------------------------------------------------------------- OOS üretimi

def _stack_inputs(df: pd.DataFrame) -> dict[str, np.ndarray]:
    return {c: df[[f"{COMP_PREFIX[c]}_{k}" for k in X12]].to_numpy(float) for c in COMPONENTS}


def _bin_inputs(df: pd.DataFrame, target: str, comps: list[str]) -> dict[str, np.ndarray]:
    return {c: df[BIN_COLS[target][c]].to_numpy(float) for c in comps}


def _has(df: pd.DataFrame, cols: list[str]) -> np.ndarray:
    return np.all(np.isfinite(df[cols].to_numpy(float)), axis=1)


def fit_stackers(train: pd.DataFrame) -> dict[str, Any]:
    """Bir eğitim kümesinden (OOS satırları) tüm stacker'lar: tam (3 bileşen) ve yedek (yalnız LightGBM)."""
    out: dict[str, Any] = {}
    full_cols = [f"{COMP_PREFIX[c]}_{k}" for c in COMPONENTS for k in X12]
    lgb_cols = [f"comp_lgb_{k}" for k in X12]
    tr_full = train[_has(train, full_cols)]
    tr_lgb = train[_has(train, lgb_cols)]
    if len(tr_full) >= MIN_STACK_ROWS:
        out["multi"] = MultiStacker(list(COMPONENTS)).fit(_stack_inputs(tr_full), tr_full["y"].to_numpy(int),
                                                          tr_full["fold"].to_numpy(int))
    if len(tr_lgb) >= MIN_STACK_ROWS:
        out["multi_lgb"] = MultiStacker(["lightgbm"]).fit(
            {"lightgbm": tr_lgb[lgb_cols].to_numpy(float)}, tr_lgb["y"].to_numpy(int), tr_lgb["fold"].to_numpy(int))
    for t in ("over25", "btts"):
        cols = [BIN_COLS[t][c] for c in BIN_COMPONENTS]
        trb = train[_has(train, cols)]
        if len(trb) >= MIN_STACK_ROWS:
            out[t] = BinaryStacker(list(BIN_COMPONENTS)).fit(_bin_inputs(trb, t, BIN_COMPONENTS),
                                                             trb[t].to_numpy(int), trb["fold"].to_numpy(int))
        trl = train[_has(train, [BIN_COLS[t]["lightgbm"]])]
        if len(trl) >= MIN_STACK_ROWS:
            out[f"{t}_lgb"] = BinaryStacker(["lightgbm"]).fit(_bin_inputs(trl, t, ["lightgbm"]),
                                                               trl[t].to_numpy(int), trl["fold"].to_numpy(int))
    return out


def apply_stackers(st: dict[str, Any], df: pd.DataFrame) -> pd.DataFrame:
    """pA_* sütunları ve kaynak bayrağı (stack | stack_lgb_only)."""
    n = len(df)
    res = pd.DataFrame(index=df.index)
    for k in X12:
        res[f"pA_{k}"] = np.nan
    res["pA_over25"] = np.nan
    res["pA_btts"] = np.nan
    res["pA_source"] = None
    if n == 0:
        return res
    full_cols = [f"{COMP_PREFIX[c]}_{k}" for c in COMPONENTS for k in X12]
    lgb_cols = [f"comp_lgb_{k}" for k in X12]
    has_full = _has(df, full_cols)
    has_lgb = _has(df, lgb_cols)
    pa = np.full((n, 3), np.nan)
    src = np.array([None] * n, dtype=object)
    if "multi" in st and has_full.any():
        pa[has_full] = st["multi"].predict(_stack_inputs(df[has_full]))
        src[has_full] = "stack"
    rest = ~has_full & has_lgb
    if "multi_lgb" in st and rest.any():
        pa[rest] = st["multi_lgb"].predict({"lightgbm": df.loc[rest, lgb_cols].to_numpy(float)})
        src[rest] = "stack_lgb_only"
    res[[f"pA_{k}" for k in X12]] = pa
    res["pA_source"] = src
    for t in ("over25", "btts"):
        cols = [BIN_COLS[t][c] for c in BIN_COMPONENTS]
        hb = _has(df, cols)
        hl = _has(df, [BIN_COLS[t]["lightgbm"]])
        v = np.full(n, np.nan)
        if t in st and hb.any():
            v[hb] = st[t].predict(_bin_inputs(df[hb], t, BIN_COMPONENTS))
        r = ~hb & hl
        if f"{t}_lgb" in st and r.any():
            v[r] = st[f"{t}_lgb"].predict(_bin_inputs(df[r], t, ["lightgbm"]))
        res[f"pA_{t}"] = v
    return res


def _ipf_columns(df: pd.DataFrame, chunk: int = 5000) -> pd.DataFrame:
    """Nihai olasılıklara IPF ile uydurulmuş DC matrisinden Üst 1.5/3.5 ve beklenen goller."""
    n = len(df)
    out = {k: np.full(n, np.nan) for k in ("pA_over15", "pA_over35", "pA_exp_h", "pA_exp_a", "ipf_resid")}
    ok = _has(df, ["dc_lam_h", "dc_lam_a", "dc_rho", "pA_H", "pA_D", "pA_A", "pA_over25", "pA_btts"])
    idx = np.flatnonzero(ok)
    for s in range(0, len(idx), chunk):
        ii = idx[s:s + chunk]
        sub = df.iloc[ii]
        m = dc.score_matrix(sub["dc_lam_h"].to_numpy(), sub["dc_lam_a"].to_numpy(), sub["dc_rho"].to_numpy())
        madj, resid = ipf_adjust(m, sub[["pA_H", "pA_D", "pA_A"]].to_numpy(), sub["pA_over25"].to_numpy(),
                                 sub["pA_btts"].to_numpy(), max_iter=100, tol=1e-7)
        out["pA_over15"][ii] = dc.over_prob(madj, 1.5)
        out["pA_over35"][ii] = dc.over_prob(madj, 3.5)
        eh, ea = expected_goals(madj)
        out["pA_exp_h"][ii] = eh
        out["pA_exp_a"][ii] = ea
        out["ipf_resid"][ii] = resid
    return pd.DataFrame(out, index=df.index)


def run_component_walk_forward(base: pd.DataFrame, hyper: DCHyper, *, end=None, n_jobs: int = 2,
                               verbose: bool = False) -> pd.DataFrame:
    """Dixon-Coles ve Poisson haftalık walk-forward λ'ları (oynanmış maçlar)."""
    out = base[["match_id"]].copy()
    for name, fit_rho in (("dc", True), ("pois", False)):
        t = time.time()
        kw = dict(**hyper.kw(), end=end, refit_days=hyper.refit_days, min_train=hyper.min_train, targets="played",
                  n_jobs=n_jobs)
        wf = (dc.walk_forward(base, fit_rho=True, compute_cov=True, **kw) if fit_rho
              else pois.walk_forward_poisson(base, compute_cov=False, **kw))
        cols = {"lam_h": f"{name}_lam_h", "lam_a": f"{name}_lam_a", "rho": f"{name}_rho"}
        if fit_rho:
            cols.update({"var_lh": "dc_var_lh", "var_la": "dc_var_la", "cov_lhla": "dc_cov_lhla", "h_n": "dc_h_n",
                         "a_n": "dc_a_n", "n_train": "dc_n_train", "fit_day": "dc_fit_day",
                         "home_adv": "dc_home_adv"})
        wf = wf[["match_id"] + list(cols)].rename(columns=cols)
        out = out.merge(wf, on="match_id", how="left")
        _log(f"{name} walk-forward: {wf.shape[0]} tahmin, {time.time() - t:.0f} sn", verbose)
    return out


class _Cache:
    """Ara sonuç önbelleği (kesintiye dayanıklı, kaldığı yerden devam). Girdi parmak izi değişirse temizlenir."""

    def __init__(self, cache_dir: Path | None, key: str):
        self.dir = cache_dir
        if self.dir is None:
            return
        self.dir.mkdir(parents=True, exist_ok=True)
        kp = self.dir / "key.txt"
        if not kp.exists() or kp.read_text() != key:
            for f in self.dir.glob("*"):
                f.unlink()
            kp.write_text(key)

    def get(self, name: str):
        if self.dir is None:
            return None
        p = self.dir / name
        if not p.exists():
            return None
        return pd.read_parquet(p) if name.endswith(".parquet") else joblib.load(p)

    def put(self, name: str, obj) -> None:
        if self.dir is None:
            return
        p = self.dir / name
        tmp = p.with_suffix(p.suffix + ".tmp")
        if name.endswith(".parquet"):
            obj.to_parquet(tmp, index=False)
        else:
            joblib.dump(obj, tmp)
        tmp.replace(p)


def _fingerprint(matches: pd.DataFrame, features: pd.DataFrame, extra: dict) -> str:
    import hashlib

    df = select_match_columns(matches)
    h = hashlib.sha1()
    h.update(pd.util.hash_pandas_object(df[["match_id", "match_date", "fthg", "ftag", "status", "home_id",
                                             "away_id"]], index=False).to_numpy().tobytes())
    num = features.select_dtypes("number")
    h.update(pd.util.hash_pandas_object(num, index=False).to_numpy().tobytes())
    h.update(json.dumps(sorted(features.columns.tolist())).encode())
    h.update(json.dumps(_clean(extra), sort_keys=True, default=str).encode())
    return h.hexdigest()


def oos_fold_range(matches: pd.DataFrame, first_fold: int | None = None,
                   last_fold: int | None = None) -> tuple[int, int]:
    """OOS katman aralığı [ilk, son]. Son katman verilmezse girdideki en son OYNANMIŞ maçın katmanıdır
    (sezon geçişi: Y-07-01'den sonra yeni katmanın ilk maçı oynanınca tam hat onu da kapsar); oynanmış maç yoksa
    ilk katman. Açıkça verilen değerler olduğu gibi kullanılır."""
    first = int(first_fold if first_fold is not None else FIRST_FOLD)
    if last_fold is None:
        lp = last_played_fold(matches)
        last_fold = lp if lp is not None else first
    return first, int(last_fold)


def oos_cache_extra(first_fold: int, last_fold: int, *, dc_hyper: DCHyper | dict | None, lgb_params: dict | None,
                    unc_samples: int, features: pd.DataFrame) -> dict[str, Any]:
    """model_a_cache parmak izinin ayar bölümü. `last_fold` ÇÖZÜLMÜŞ son katmandır (varsayılan değil): aynı veriyle
    son katman açıkça verilse de veriden türetilse de önbellek anahtarı aynı kalır."""
    hyper_in = asdict(dc_hyper) if isinstance(dc_hyper, DCHyper) else dc_hyper
    return {"first": int(first_fold), "last": int(last_fold), "hyper": hyper_in, "lgb": lgb_params,
            "unc": unc_samples, "v": VERSION, "dc_grid": [DC_XI_GRID, DC_L2_GRID, DC_WINDOW_GRID],
            "lgb_cols": ml.feature_columns(features)}


class Partial(Exception):
    """Zaman bütçesi doldu; ara sonuçlar önbellekte, aynı çağrı tekrarlanınca kaldığı yerden devam eder."""


def generate_oos(matches: pd.DataFrame, features: pd.DataFrame, first_fold: int = FIRST_FOLD,
                 last_fold: int | None = None, *, dc_hyper: DCHyper | dict | None = None,
                 lgb_params: dict | None = None, n_jobs: int = 2, unc_samples: int = UNC_SAMPLES_OOS,
                 write: bool = True, out_path: Path | None = None, verbose: bool = True,
                 return_extras: bool = False, cache_dir: Path | None = None, time_budget: float | None = None):
    """Walk-forward OOS tahminleri. Dönüş: OOS DataFrame (yalnızca oynanmış maçlar, katman ∈ [first, last]).
    last_fold verilmezse girdideki en son oynanmış maçın katmanıdır (`oos_fold_range`).

    write=True ise artifacts/model_a_oos.parquet, model_a_wf.parquet (tüm dönem bileşen λ'ları; canlı LightGBM
    eğitimi için) ve model_a_report.json yazılır. cache_dir verilirse ara adımlar önbelleğe alınır;
    time_budget (sn) aşılırsa `Partial` yükseltilir ve aynı çağrı tekrarlanınca kaldığı yerden devam edilir."""
    from threadpoolctl import threadpool_limits

    with threadpool_limits(limits=1, user_api="blas"):
        return _generate_oos(matches, features, first_fold, last_fold, dc_hyper=dc_hyper, lgb_params=lgb_params,
                             n_jobs=n_jobs, unc_samples=unc_samples, write=write, out_path=out_path,
                             verbose=verbose, return_extras=return_extras, cache_dir=cache_dir,
                             time_budget=time_budget)


def _generate_oos(matches, features, first_fold, last_fold, *, dc_hyper, lgb_params, n_jobs, unc_samples, write,
                  out_path, verbose, return_extras, cache_dir, time_budget):
    timings: dict[str, float] = {}
    T0 = time.time()

    def check_budget(stage: str) -> None:
        if time_budget is not None and time.time() - T0 > time_budget:
            raise Partial(f"Zaman bütçesi doldu ({stage}); önbellekten devam edilecek.")

    first_fold, last_fold = oos_fold_range(matches, first_fold, last_fold)
    base = prepare_base(matches, features)
    end = fold_start(last_fold + 1)
    base = base[base["match_date"] < end].reset_index(drop=True)
    _log(f"Taban tablo: {len(base)} maç ({int(base['played'].sum())} oynanmış); OOS katmanları "
         f"{fold_label(first_fold)}–{fold_label(last_fold)}", verbose)
    # Parmak izine ÇÖZÜLMÜŞ son katman girer: son katman açıkça verilse de veriden türetilse de aynı veri için anahtar
    # aynıdır (eski sabit LAST_FOLD = 2026 ile kurulan önbellek, son oynanmış maç 2026 katmanındayken geçerli kalır).
    cache = _Cache(cache_dir, _fingerprint(matches, features, oos_cache_extra(
        first_fold, last_fold, dc_hyper=dc_hyper, lgb_params=lgb_params, unc_samples=unc_samples,
        features=features)))
    timings_prev = cache.get("timings.joblib") or {}

    # 1) DC hiperparametreleri (ilk OOS katmanından önceki veride)
    t = time.time()
    cached_h = cache.get("dc_hyper.joblib")
    if cached_h is not None:
        dc_hyper = cached_h
    elif dc_hyper is None:
        sel_folds = tuple(f for f in (first_fold - 2, first_fold - 1) if f >= int(base["fold"].min()) + 1)
        dc_hyper = select_dc_hyper(matches[pd.to_datetime(matches["match_date"]) < fold_start(first_fold)],
                                   folds=sel_folds or (first_fold - 1,), n_jobs=n_jobs, verbose=verbose)
    elif isinstance(dc_hyper, dict):
        dc_hyper = DCHyper(**{k: v for k, v in dc_hyper.items() if k in DCHyper.__dataclass_fields__})
    if cached_h is None:
        cache.put("dc_hyper.joblib", dc_hyper)
        timings_prev["dc_hyper_selection"] = time.time() - t
        cache.put("timings.joblib", timings_prev)
    _log(f"DC/Poisson hiperparametreleri: ξ={dc_hyper.xi}, pencere={dc_hyper.window_days} gün, l2={dc_hyper.l2}",
         verbose)
    check_budget("dc_hyper")

    # 2) Poisson + Dixon-Coles haftalık walk-forward (tüm dönem)
    t = time.time()
    wf = cache.get("wf.parquet")
    if wf is None:
        wf = run_component_walk_forward(base[base["played"]], dc_hyper, end=end, n_jobs=n_jobs, verbose=verbose)
        cache.put("wf.parquet", wf)
        timings_prev["dc_poisson_walk_forward"] = time.time() - t
        cache.put("timings.joblib", timings_prev)
    base = base.merge(wf, on="match_id", how="left")
    t = time.time()
    cp = component_probs(base["dc_lam_h"], base["dc_lam_a"], base["dc_rho"])
    base[["comp_dc_H", "comp_dc_D", "comp_dc_A"]] = cp["p"]
    base["dc_over25"], base["dc_btts"] = cp["over25"], cp["btts"]
    pp = component_probs(base["pois_lam_h"], base["pois_lam_a"], 0.0)
    base[["comp_poisson_H", "comp_poisson_D", "comp_poisson_A"]] = pp["p"]
    base["pois_over25"], base["pois_btts"] = pp["over25"], pp["btts"]
    timings["score_matrices"] = time.time() - t
    check_budget("walk_forward")

    # 3) LightGBM (katman başına genişleyen pencere)
    lgb_cols = ml.feature_columns(base)
    lgb_out = [f"comp_lgb_{k}" for k in X12] + ["lgb_over25", "lgb_btts"]
    for c in lgb_out:
        base[c] = np.nan
    lgb_info: dict[int, Any] = {}
    played = base["played"].to_numpy()
    folds = base["fold"].to_numpy()
    for Y in range(first_fold, last_fold + 1):
        te = played & (folds == Y)
        tr = played & (folds < Y)
        if te.sum() == 0 or tr.sum() < MIN_LGB_TRAIN:
            continue
        got = cache.get(f"lgb_{Y}.parquet")
        if got is None:
            t1 = time.time()
            train = base.loc[tr]
            bundle = ml.fit_bundle(train, lgb_cols, (train["fold"] == Y - 1).to_numpy(), params=lgb_params)
            pr = bundle.predict(base.loc[te])
            got = pd.DataFrame({"match_id": base.loc[te, "match_id"].to_numpy()})
            got[[f"comp_lgb_{k}" for k in X12]] = pr["1x2"]
            got["lgb_over25"] = pr["over25"]
            got["lgb_btts"] = pr["btts"]
            info = {"info": bundle.info, "n_train": int(tr.sum()), "n_test": int(te.sum()),
                    "seconds": round(time.time() - t1, 1), "top_features": bundle.importance("1x2", 15)}
            cache.put(f"lgb_{Y}.parquet", got)
            cache.put(f"lgb_{Y}.joblib", info)
            _log(f"LightGBM katman {Y}: eğitim {int(tr.sum())}, test {int(te.sum())}, "
                 f"turlar {bundle.rounds}, {time.time() - t1:.0f} sn", verbose)
        else:
            info = cache.get(f"lgb_{Y}.joblib")
        lgb_info[Y] = info
        m_ = base.loc[te, ["match_id"]].merge(got, on="match_id", how="left")
        base.loc[te, lgb_out] = m_[lgb_out].to_numpy()
        check_budget(f"lightgbm {Y}")
    timings["lightgbm"] = float(sum((v or {}).get("seconds", 0.0) for v in lgb_info.values()))

    # 4) OOS tablosu (katman >= first_fold, oynanmış)
    oos = base[played & (folds >= first_fold) & (folds <= last_fold)].copy()

    # 5) Stacking + kalibrasyon (katman Y için yalnızca Y'den önceki OOS katmanları) + belirsizlik aralıkları
    t = time.time()
    st_out = ["pA_H", "pA_D", "pA_A", "pA_over25", "pA_btts", "pA_source"]
    unc_cols = [f"unc_{s}_{k}" for k in X12 + ["over25", "btts"] for s in ("lo", "hi")]
    for c in st_out + unc_cols:
        oos[c] = np.nan
    oos["pA_source"] = None
    stack_reports: dict[int, Any] = {}
    st_seconds = 0.0
    for Y in range(first_fold + 1, last_fold + 1):
        te = (oos["fold"] == Y).to_numpy()
        if te.sum() == 0:
            continue
        got = cache.get(f"stack_{Y}.parquet")
        if got is None:
            t1 = time.time()
            train = oos[(oos["fold"] < Y).to_numpy()]
            st = fit_stackers(train)
            if not st:
                continue
            sub = oos.loc[te]
            res = apply_stackers(st, sub)
            got = pd.DataFrame({"match_id": sub["match_id"].to_numpy()})
            for c in res.columns:
                got[c] = res[c].to_numpy()
            rows = {"lam_h": sub["dc_lam_h"].to_numpy(float), "lam_a": sub["dc_lam_a"].to_numpy(float),
                    "rho": sub["dc_rho"].to_numpy(float), "var_lh": sub["dc_var_lh"].to_numpy(float),
                    "var_la": sub["dc_var_la"].to_numpy(float), "cov_lhla": sub["dc_cov_lhla"].to_numpy(float),
                    "plam_h": sub["pois_lam_h"].to_numpy(float), "plam_a": sub["pois_lam_a"].to_numpy(float),
                    "lgb": sub[[f"comp_lgb_{k}" for k in X12]].to_numpy(float),
                    "lgb_over25": sub["lgb_over25"].to_numpy(float), "lgb_btts": sub["lgb_btts"].to_numpy(float)}
            if unc_samples:
                iv = interval_samples(rows, st.get("multi"), st.get("over25"), st.get("btts"), S=unc_samples)
                for c, v in iv.items():
                    got[c] = v
            rep = {k: v.report() for k, v in st.items()}
            rep["_seconds"] = time.time() - t1
            cache.put(f"stack_{Y}.parquet", got)
            cache.put(f"stack_{Y}.joblib", rep)
            _log(f"Stacking katman {Y}: eğitim {len(train)} satır; C={getattr(st.get('multi'), 'C', None)}, "
                 f"T={getattr(st.get('multi'), 'T', None)}, {time.time() - t1:.0f} sn", verbose)
        else:
            rep = cache.get(f"stack_{Y}.joblib")
        st_seconds += float(rep.pop("_seconds", 0.0)) if isinstance(rep, dict) else 0.0
        stack_reports[Y] = rep
        m_ = oos.loc[te, ["match_id"]].merge(got, on="match_id", how="left")
        for c in got.columns:
            if c != "match_id":
                oos.loc[te, c] = m_[c].to_numpy()
        check_budget(f"stacking {Y}")
    timings["stacking_and_uncertainty"] = st_seconds

    # 6) IPF okumaları ve belirsizlik özetleri
    t = time.time()
    ipf = _ipf_columns(oos)
    for c in ipf.columns:
        oos[c] = ipf[c].to_numpy()
    pa = oos[["pA_H", "pA_D", "pA_A"]].to_numpy(float)
    comps = np.stack([oos[[f"{COMP_PREFIX[c]}_{k}" for k in X12]].to_numpy(float) for c in COMPONENTS], axis=0)
    import warnings

    with warnings.catch_warnings():
        warnings.simplefilter("ignore", RuntimeWarning)
        spread = np.nanmax(np.nanmax(comps, axis=0) - np.nanmin(comps, axis=0), axis=1) if len(oos) else np.array([])
        width = np.nanmax(np.stack([oos[f"unc_hi_{k}"] - oos[f"unc_lo_{k}"] for k in X12], axis=1), axis=1) \
            if len(oos) else np.array([])
    oos["unc_entropy"] = _entropy(pa)
    oos["unc_spread"] = spread
    oos["unc_dc_sd_lh"] = np.sqrt(oos["dc_var_lh"])
    oos["unc_dc_sd_la"] = np.sqrt(oos["dc_var_la"])
    oos["unc_min_team_n"] = np.fmin(oos["dc_h_n"], oos["dc_a_n"])
    oos["unc_width"] = width
    has_stats = oos["h_sh_10"].notna().to_numpy() if "h_sh_10" in oos else np.ones(len(oos), bool)
    oos["unc_level"] = [uncertainty_level(w, s, n, hs) if np.isfinite(p) else None
                        for w, s, n, hs, p in zip(width, spread, oos["unc_min_team_n"].to_numpy(float), has_stats,
                                                  oos["pA_H"].to_numpy(float))]
    timings["ipf_and_summaries"] = time.time() - t

    oos["fold_label"] = [fold_label(f) for f in oos["fold"]]
    keep = ["match_id", "fold", "fold_label", "season", "league_code", "league_kind", "match_date", "home_id",
            "away_id", "y", "over25", "btts", "fthg", "ftag",
            *[f"{COMP_PREFIX[c]}_{k}" for c in COMPONENTS for k in X12],
            "dc_lam_h", "dc_lam_a", "dc_rho", "dc_over25", "dc_btts", "dc_var_lh", "dc_var_la", "dc_cov_lhla",
            "dc_h_n", "dc_a_n", "dc_n_train", "dc_fit_day", "dc_home_adv",
            "pois_lam_h", "pois_lam_a", "pois_over25", "pois_btts", "lgb_over25", "lgb_btts",
            "pA_H", "pA_D", "pA_A", "pA_over25", "pA_btts", "pA_source", "pA_over15", "pA_over35",
            "pA_exp_h", "pA_exp_a", "ipf_resid", *unc_cols, "unc_entropy", "unc_spread", "unc_dc_sd_lh",
            "unc_dc_sd_la", "unc_min_team_n", "unc_width", "unc_level",
            "lg_home_rate", "lg_draw_rate", "lg_away_rate", "lg_over25_rate", "lg_btts_rate"]
    oos = oos[[c for c in keep if c in oos.columns]].reset_index(drop=True)
    oos["y"] = oos["y"].astype(int)
    oos["pA_source"] = oos["pA_source"].astype(object).where(oos["pA_source"].notna(), None)
    timings.update({k: v for k, v in timings_prev.items()})
    timings["this_call_total"] = time.time() - T0

    report = {"version": VERSION, "created_at": datetime.now(UTC).isoformat(),
              "first_fold": first_fold, "last_fold": last_fold, "dc_hyper": asdict(dc_hyper),
              "lgb_params": {**ml.LGB_PARAMS, **(lgb_params or {})}, "lgb_feature_columns": lgb_cols,
              "lgb_folds": lgb_info, "stacking": stack_reports, "timings_seconds": timings,
              "n_oos": len(oos)}
    if write:
        p = out_path or (artifacts_dir() / "model_a_oos.parquet")
        to_parquet_atomic(oos, p, index=False)
        wf_keep = ["match_id", "fold", "dc_lam_h", "dc_lam_a", "dc_rho", "pois_lam_h", "pois_lam_a",
                   "comp_dc_H", "comp_dc_D", "comp_dc_A", "comp_poisson_H", "comp_poisson_D", "comp_poisson_A",
                   "dc_over25", "dc_btts", "pois_over25", "pois_btts"]
        to_parquet_atomic(base.loc[played, wf_keep], p.parent / "model_a_wf.parquet", index=False)
        try:
            report["evaluation"] = evaluate_oos(oos)
        except Exception as e:  # pragma: no cover
            report["evaluation_error"] = repr(e)
        write_json(p.parent / "model_a_report.json", report)
        _log(f"Yazıldı: {p} ({len(oos)} satır), bu çağrı {timings['this_call_total']:.0f} sn", verbose)
    if return_extras:
        return oos, report, base
    return oos


# --------------------------------------------------------------------------- değerlendirme

def _prior_pooled_rates(oos: pd.DataFrame) -> pd.DataFrame:
    """Katman Y için, Y'den ÖNCEKİ tüm OOS katmanlarının (tüm ligler) sonuç sıklıkları: H, D, A, over25, btts.
    Lig geçmişi olmayan maçlarda taban oranın yerine geçer (sabit/uydurma değer ya da aynı kümeden ortalama
    kullanılmaz). İlk katmanda önceki veri yoksa NaN."""
    o = oos[oos["y"].isin([0, 1, 2])]
    g = o.groupby("fold").agg(n=("y", "size"), H=("y", lambda s: (s == 0).sum()), D=("y", lambda s: (s == 1).sum()),
                              A=("y", lambda s: (s == 2).sum()), over25=("over25", "sum"), btts=("btts", "sum"))
    folds = np.arange(int(oos["fold"].min()), int(oos["fold"].max()) + 1) if len(oos) else np.array([], int)
    g = g.reindex(folds, fill_value=0.0)
    cum = g.cumsum().shift(1)
    n = cum["n"].where(cum["n"] > 0)
    return pd.DataFrame({k: cum[k] / n for k in ("H", "D", "A", "over25", "btts")}, index=folds)


def _baseline_1x2(df: pd.DataFrame, prior: pd.DataFrame | None = None) -> np.ndarray:
    p = df[["lg_home_rate", "lg_draw_rate", "lg_away_rate"]].to_numpy(float, copy=True)
    bad = ~np.all(np.isfinite(p), axis=1)
    if bad.any() and prior is not None:
        p[bad] = prior.reindex(df.loc[bad, "fold"].to_numpy())[["H", "D", "A"]].to_numpy(float)
    return p / p.sum(axis=1, keepdims=True)


def _bin_baseline(df: pd.DataFrame, col: str, prior: pd.DataFrame | None, key: str) -> np.ndarray:
    v = df[col].to_numpy(float, copy=True) if col in df else np.full(len(df), np.nan)
    bad = ~np.isfinite(v)
    if bad.any() and prior is not None:
        v[bad] = prior.reindex(df.loc[bad, "fold"].to_numpy())[key].to_numpy(float)
    return v


def evaluate_oos(oos: pd.DataFrame) -> dict[str, Any]:
    """Katman başına ve toplam Log Loss / Brier / RPS / ECE: bileşenler, stacking sonrası Model A ve lig taban
    oranı referansı — hepsi AYNI maç kümesinde (pA'nın mevcut olduğu satırlar).

    Taban: önceki 3 katmanın lig oranları; lig geçmişi yoksa önceki tüm OOS katmanlarının havuzlanmış oranları."""
    prior = _prior_pooled_rates(oos)
    d = oos[np.isfinite(oos["pA_H"].to_numpy(float))]
    full = _has(d, [f"{COMP_PREFIX[c]}_{k}" for c in COMPONENTS for k in X12])
    d = d[full]
    models = {"poisson": [f"comp_poisson_{k}" for k in X12], "dixon_coles": [f"comp_dc_{k}" for k in X12],
              "lightgbm": [f"comp_lgb_{k}" for k in X12], "model_a": ["pA_H", "pA_D", "pA_A"]}

    def block(sub: pd.DataFrame) -> dict[str, Any]:
        y = sub["y"].to_numpy(int)
        r = {m: M.summary(sub[c].to_numpy(float), y) for m, c in models.items()}
        r["baseline_league_rates"] = M.summary(_baseline_1x2(sub, prior), y)
        out = {"1x2": r}
        for t, bcols in (("over25", {"dixon_coles": "dc_over25", "lightgbm": "lgb_over25", "poisson": "pois_over25",
                                       "model_a": "pA_over25"}),
                         ("btts", {"dixon_coles": "dc_btts", "lightgbm": "lgb_btts", "poisson": "pois_btts",
                                   "model_a": "pA_btts"})):
            ok = _has(sub, list(bcols.values()))
            s2 = sub[ok]
            yy = s2[t].to_numpy(int)
            rr = {m: M.binary_summary(s2[c].to_numpy(float), yy) for m, c in bcols.items()}
            rr["baseline_league_rates"] = M.binary_summary(
                _bin_baseline(s2, f"lg_{'over25' if t == 'over25' else 'btts'}_rate", prior, t), yy)
            out[t] = rr
        return out

    res: dict[str, Any] = {"n": len(d), "rows_note": "Bileşenlerin ve stacking'in hepsinin mevcut olduğu maçlar.",
                           "overall": block(d) if len(d) else {}, "by_fold": {}, "by_league_kind": {}}
    for f, g in d.groupby("fold"):
        res["by_fold"][fold_label(int(f))] = {"n": len(g), **block(g)}
    for k, g in d.groupby("league_kind"):
        res["by_league_kind"][str(k)] = {"n": len(g), **block(g)}
    # stacker'ın olmadığı ilk katmanda bileşenler
    first = oos[oos["fold"] == oos["fold"].min()]
    ff = first[_has(first, [f"{COMP_PREFIX[c]}_{k}" for c in COMPONENTS for k in X12])]
    if len(ff):
        y = ff["y"].to_numpy(int)
        res["first_fold_components"] = {"fold": fold_label(int(oos["fold"].min())), "n": len(ff),
                                        **{m: M.summary(ff[c].to_numpy(float), y) for m, c in models.items()
                                           if m != "model_a"}}
    if "unc_level" in d:
        res["uncertainty_levels"] = d["unc_level"].value_counts().to_dict()
        hit = {}
        for k, j in zip(X12, range(3)):
            lo, hi = d[f"unc_lo_{k}"].to_numpy(float), d[f"unc_hi_{k}"].to_numpy(float)
            ok = np.isfinite(lo)
            hit[k] = {"mean_width": float(np.mean(hi[ok] - lo[ok])) if ok.any() else None}
        res["interval_width"] = hit
    return res


def refresh_evaluation(path: Path | None = None) -> dict[str, Any]:
    """Var olan OOS dosyasından değerlendirmeyi yeniden hesaplar ve model_a_report.json'a yazar."""
    p = path or (artifacts_dir() / "model_a_oos.parquet")
    oos = pd.read_parquet(p)
    ev = evaluate_oos(oos)
    rp = p.parent / "model_a_report.json"
    rep = json.loads(rp.read_text()) if rp.exists() else {}
    rep.pop("evaluation_error", None)
    rep["evaluation"] = ev
    write_json(rp, rep)
    return ev


# --------------------------------------------------------------------------- canlı model

@dataclass
class LiveArtifact:
    as_of: str
    created_at: str
    version: str
    dc_hyper: dict
    dc_params: dict[str, Any]          # lig -> DCParams (ρ serbest)
    pois_params: dict[str, Any]        # lig -> DCParams (ρ = 0)
    lgb: Any                           # ml.LGBBundle
    stackers: dict[str, Any]
    stack_report: dict[str, Any]
    elo_params: dict
    oos_folds: list[int]
    info: dict = field(default_factory=dict)


def _default_as_of(matches: pd.DataFrame) -> pd.Timestamp:
    """Varsayılan analiz anı: son oynanmış maç tarihi + 1 gün (veri kesimi)."""
    df = select_match_columns(matches)
    last = df.loc[played_mask(df), "match_date"].max()
    return pd.Timestamp(last) + pd.Timedelta(days=1) if pd.notna(last) else pd.Timestamp(date.today())


def fit_live(matches: pd.DataFrame, features: pd.DataFrame, as_of=None, *, oos: pd.DataFrame | None = None,
             wf: pd.DataFrame | None = None, dc_hyper: DCHyper | dict | None = None, lgb_params: dict | None = None,
             write: bool = True, path: Path | None = None, verbose: bool = True) -> LiveArtifact:
    """Canlı Model A: tüm bileşenler `as_of`'tan önceki veriyle; stacker tüm OOS satırlarıyla (as_of öncesi).

    as_of verilmezse: son oynanmış maç tarihi + 1 gün (veri kesimi). oos / wf verilmezse
    artifacts/model_a_oos.parquet ve model_a_wf.parquet okunur."""
    from threadpoolctl import threadpool_limits

    with threadpool_limits(limits=1, user_api="blas"):
        return _fit_live(matches, features, as_of, oos=oos, wf=wf, dc_hyper=dc_hyper, lgb_params=lgb_params,
                         write=write, path=path, verbose=verbose)


def _fit_live(matches, features, as_of, *, oos, wf, dc_hyper, lgb_params, write, path, verbose) -> LiveArtifact:
    T0 = time.time()
    as_of = pd.Timestamp(as_of) if as_of is not None else _default_as_of(matches)
    adir = artifacts_dir()
    if oos is None:
        oos = pd.read_parquet(adir / "model_a_oos.parquet")
    if wf is None:
        wf = pd.read_parquet(adir / "model_a_wf.parquet")
    if dc_hyper is None:
        rep_p = adir / "model_a_report.json"
        hyp = json.loads(rep_p.read_text())["dc_hyper"] if rep_p.exists() else {}
        dc_hyper = DCHyper(**{k: v for k, v in hyp.items() if k in DCHyper.__dataclass_fields__})
    elif isinstance(dc_hyper, dict):
        dc_hyper = DCHyper(**{k: v for k, v in dc_hyper.items() if k in DCHyper.__dataclass_fields__})
    base = prepare_base(matches, features)
    # 1) DC + Poisson: lig başına as_of anında tek uydurma
    t = time.time()
    upcoming = base[(base["match_date"] >= as_of) | ~base["played"]]
    dc_params, pois_params = {}, {}
    for lg, g in base.groupby("league_code"):
        ext = upcoming.loc[upcoming["league_code"] == lg, ["home_id", "away_id"]].to_numpy().ravel()
        p1 = dc.fit_league_at(g, as_of, **dc_hyper.kw(), fit_rho=True, extra_teams=ext, min_train=dc_hyper.min_train)
        p0 = pois.fit_league_at_poisson(g, as_of, **dc_hyper.kw(), extra_teams=ext, min_train=dc_hyper.min_train)
        if p1 is not None:
            dc_params[lg] = p1
        if p0 is not None:
            pois_params[lg] = p0
    t_dc = time.time() - t
    _log(f"Canlı DC/Poisson: {len(dc_params)} lig, {t_dc:.0f} sn", verbose)
    # 2) LightGBM: as_of öncesi tüm oynanmış maçlar; doğrulama = son 365 gün
    t = time.time()
    tr = base[base["played"] & (base["match_date"] < as_of)].merge(wf[["match_id", "dc_lam_h", "dc_lam_a"]],
                                                                    on="match_id", how="left")
    cols = ml.feature_columns(tr)
    val = (tr["match_date"] >= as_of - pd.Timedelta(days=365)).to_numpy()
    bundle = ml.fit_bundle(tr, cols, val, params=lgb_params)
    t_lgb = time.time() - t
    _log(f"Canlı LightGBM: {len(tr)} satır, turlar {bundle.rounds}, {t_lgb:.0f} sn", verbose)
    # 3) Stacker: tüm OOS satırları (as_of öncesi)
    t = time.time()
    o = oos[pd.to_datetime(oos["match_date"]) < as_of]
    st = fit_stackers(o)
    t_st = time.time() - t
    from ..features.builder import load_elo_params

    art = LiveArtifact(as_of=str(as_of.date()), created_at=datetime.now(UTC).isoformat(), version=VERSION,
                       dc_hyper=asdict(dc_hyper), dc_params=dc_params, pois_params=pois_params, lgb=bundle,
                       stackers=st, stack_report={k: v.report() for k, v in st.items()},
                       elo_params=asdict(load_elo_params()),
                       oos_folds=sorted(int(f) for f in o["fold"].unique()),
                       info={"seconds": {"dc_poisson": t_dc, "lightgbm": t_lgb, "stacking": t_st,
                                         "total": time.time() - T0},
                             "n_lgb_train": len(tr), "n_stack_train": len(o),
                             "lgb": bundle.info, "lgb_top_features": bundle.importance("1x2", 20)})
    if write:
        joblib_dump_atomic(art, path or (adir / "model_a_live.joblib"), compress=3)
    return art


def load_live(path: Path | None = None) -> LiveArtifact:
    return joblib.load(path or (artifacts_dir() / "model_a_live.joblib"))


def predict_live_rows(art: LiveArtifact, matches: pd.DataFrame, features: pd.DataFrame,
                      match_ids, unc_samples: int = UNC_SAMPLES_LIVE) -> pd.DataFrame:
    """Canlı bileşen ve nihai olasılıklar (OOS tablosuyla aynı sütun adları)."""
    base = prepare_base(matches, features)
    sub = base[base["match_id"].isin([int(x) for x in match_ids])].copy()
    n = len(sub)
    for c in ["dc_lam_h", "dc_lam_a", "dc_rho", "dc_var_lh", "dc_var_la", "dc_cov_lhla", "dc_h_n", "dc_a_n",
              "pois_lam_h", "pois_lam_a", "dc_home_adv", "dc_n_train"]:
        sub[c] = np.nan
    for lg, idx in sub.groupby("league_code").groups.items():
        rows = sub.loc[idx]
        p1 = art.dc_params.get(lg)
        p0 = art.pois_params.get(lg)
        if p1 is not None:
            pr = p1.predict(rows["home_id"].to_numpy(), rows["away_id"].to_numpy())
            sub.loc[idx, "dc_lam_h"] = pr["lam_h"]
            sub.loc[idx, "dc_lam_a"] = pr["lam_a"]
            sub.loc[idx, "dc_rho"] = pr["rho"]
            sub.loc[idx, "dc_var_lh"] = pr["var_lh"]
            sub.loc[idx, "dc_var_la"] = pr["var_la"]
            sub.loc[idx, "dc_cov_lhla"] = pr["cov_lhla"]
            sub.loc[idx, "dc_h_n"] = pr["h_n"]
            sub.loc[idx, "dc_a_n"] = pr["a_n"]
            sub.loc[idx, "dc_home_adv"] = p1.home
            sub.loc[idx, "dc_n_train"] = p1.n_train
        if p0 is not None:
            pr0 = p0.predict(rows["home_id"].to_numpy(), rows["away_id"].to_numpy())
            sub.loc[idx, "pois_lam_h"] = pr0["lam_h"]
            sub.loc[idx, "pois_lam_a"] = pr0["lam_a"]
    cp = component_probs(sub["dc_lam_h"], sub["dc_lam_a"], sub["dc_rho"])
    sub[["comp_dc_H", "comp_dc_D", "comp_dc_A"]] = cp["p"]
    sub["dc_over25"], sub["dc_btts"] = cp["over25"], cp["btts"]
    pp = component_probs(sub["pois_lam_h"], sub["pois_lam_a"], 0.0)
    sub[["comp_poisson_H", "comp_poisson_D", "comp_poisson_A"]] = pp["p"]
    sub["pois_over25"], sub["pois_btts"] = pp["over25"], pp["btts"]
    pr = art.lgb.predict(sub) if n else {"1x2": np.zeros((0, 3)), "over25": np.zeros(0), "btts": np.zeros(0)}
    sub[[f"comp_lgb_{k}" for k in X12]] = pr["1x2"]
    sub["lgb_over25"] = pr["over25"]
    sub["lgb_btts"] = pr["btts"]
    res = apply_stackers(art.stackers, sub)
    for c in res.columns:
        sub[c] = res[c].to_numpy()
    rows = {"lam_h": sub["dc_lam_h"].to_numpy(float), "lam_a": sub["dc_lam_a"].to_numpy(float),
            "rho": sub["dc_rho"].to_numpy(float), "var_lh": sub["dc_var_lh"].to_numpy(float),
            "var_la": sub["dc_var_la"].to_numpy(float), "cov_lhla": sub["dc_cov_lhla"].to_numpy(float),
            "plam_h": sub["pois_lam_h"].to_numpy(float), "plam_a": sub["pois_lam_a"].to_numpy(float),
            "lgb": sub[[f"comp_lgb_{k}" for k in X12]].to_numpy(float),
            "lgb_over25": sub["lgb_over25"].to_numpy(float), "lgb_btts": sub["lgb_btts"].to_numpy(float)}
    iv = interval_samples(rows, art.stackers.get("multi"), art.stackers.get("over25"), art.stackers.get("btts"),
                          S=unc_samples)
    for c, v in iv.items():
        sub[c] = v
    return sub


def predict_live(art: LiveArtifact, matches: pd.DataFrame, features: pd.DataFrame, match_ids, *,
                 engine=None, with_context: bool = True) -> dict[int, dict[str, Any]]:
    """{match_id: API.md §5 model_a bloğu} (canlı model ile)."""
    from ..features.availability import availability_batch, real_xg_seasons
    from .report import build_model_a_block, stacking_block_from_report

    rows = predict_live_rows(art, matches, features, match_ids)
    stk = stacking_block_from_report(art.stack_report, art.oos_folds, live=True)
    ids = [int(x) for x in rows["match_id"]]
    mrows = matches[matches["match_id"].isin(ids)]
    unav = availability_batch(mrows, engine, xg_seasons=real_xg_seasons(matches)) if len(mrows) else {}
    out = {}
    feats = features[features["match_id"].isin(ids)].set_index("match_id")
    for r in rows.to_dict("records"):
        mid = int(r["match_id"])
        frow = feats.loc[mid].to_dict() if mid in feats.index else {}
        frow["match_id"] = mid
        out[mid] = build_model_a_block(r, matches=matches, feature_row=frow, stacking=stk,
                                       as_of=r["match_date"], engine=engine, with_context=with_context,
                                       unavailable=unav.get(mid))
    return out


# --------------------------------------------------------------------------- CLI girişleri

def _load_inputs(verbose: bool = True):
    from ..data.loader import load_matches
    from ..features.builder import features_path, load_features

    matches = load_matches()
    if not features_path().exists():
        from ..features.builder import cache_features

        _log("Özellik önbelleği yok; üretiliyor", verbose)
        cache_features(matches)
    feats = load_features()
    return matches, feats


def run_model_a_oos(first_fold: int = FIRST_FOLD, last_fold: int | None = None, verbose: bool = True,
                    time_budget: float | None = None) -> dict:
    """CLI: OOS tahminlerini üret (artifacts/model_a_oos.parquet) ve değerlendirme özetini döndür.
    Son katman verilmezse verideki en son oynanmış maçın katmanıdır (sezon geçişinde kendiliğinden ilerler).

    Ara adımlar artifacts/model_a_cache/ altında önbelleğe alınır; time_budget (sn) verilirse ve aşılırsa
    {"status": "partial"} döner — komut yeniden çalıştırıldığında kaldığı yerden devam eder."""
    matches, feats = _load_inputs(verbose)
    try:
        oos, report, _ = generate_oos(matches, feats, first_fold, last_fold, verbose=verbose, return_extras=True,
                                      cache_dir=artifacts_dir() / "model_a_cache", time_budget=time_budget)
    except Partial as e:
        return {"status": "partial", "message": str(e)}
    ev = report.get("evaluation", {})
    return {"status": "ok", "n_oos": len(oos), "path": str(artifacts_dir() / "model_a_oos.parquet"),
            "dc_hyper": report["dc_hyper"], "timings_seconds": report["timings_seconds"],
            "overall": ev.get("overall", {})}


def run_model_a_live(as_of=None, verbose: bool = True) -> dict:
    """CLI: canlı Model A'yı eğit (artifacts/model_a_live.joblib)."""
    matches, feats = _load_inputs(verbose)
    art = fit_live(matches, feats, as_of, verbose=verbose)
    return {"as_of": art.as_of, "path": str(artifacts_dir() / "model_a_live.joblib"), "n_leagues_dc": len(art.dc_params),
            "seconds": art.info["seconds"], "lgb_rounds": art.lgb.rounds,
            "stack_weights": art.stack_report.get("multi", {}).get("weights")}


def run_features() -> dict:
    """CLI: özellik önbelleğini üret (features.builder.run_features ile aynı)."""
    from ..features.builder import run_features as _rf

    return _rf()
