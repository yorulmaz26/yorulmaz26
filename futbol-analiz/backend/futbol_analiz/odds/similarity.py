"""Benzer maç arama motoru (kNN) — MIMARI §5.1.

* Özellik seti moda göre `profiles.KNN_FEATURES` (zorunlu + isteğe bağlı gruplar). Hedef maçta eksik olan
  isteğe bağlı grup o hedef için aramadan çıkarılır; indeks yalnızca hedefin kullandığı tüm özellikleri
  bulunan maçlardan oluşur.
* Mesafeler (hepsi dönüştürülmüş uzayda Öklid olarak hesaplanır, KD-ağacı kullanılır):
  - euclid      : standartlaştırılmış Öklid (olasılık sütunlarına isteğe bağlı ağırlık)
  - mahalanobis : kovaryans beyazlatması (olasılık ve hareket simplekslerinde birer sütun atılır; tekil olmasın)
  - hellinger   : olasılıklar √p uzayında (Hellinger) + diğer özellikler standartlaştırılmış Öklid
  Ölçekleme parametreleri katman başlangıcından ÖNCEKİ veriden hesaplanır.
* Komşu sonuç dağılımı: çekirdek ağırlıklı (uniform | tricube) sayımlar; etkin örnek sayısı
  n_eff = (Σw)²/Σw²; Dirichlet önseli (merkez = hedef maçın piyasa olasılığı, güç α) ile düzgünleştirme:
  p = (n_eff·q + α·p_mkt)/(n_eff + α).
* Sapma testi: komşuların ağırlıklı gerçek sonuçları vs komşuların kendi marjsız olasılıkları
  (ki-kare, sd = 2, n_eff'e ölçekli) ve her sonuç için Poisson-binom z.
* knn_oos: AYLIK indeks — ay başından önce oynanmış maçlar. Hedef hiçbir zaman kendisini ya da kendisiyle
  aynı aydaki / gelecekteki bir maçı komşu alamaz.
"""
from __future__ import annotations

from dataclasses import asdict, dataclass, field
from itertools import product
from typing import Any

import numpy as np
import pandas as pd
from scipy import stats as st
from scipy.spatial import cKDTree

from .common import fold_start, month_starts, to_ts
from .profiles import KNN_FEATURES, MOVE_FEATURES, PROB_FEATURES
from .stats import dirichlet_ci, wilson_ci

METRICS = ("euclid", "mahalanobis", "hellinger")
METRIC_LABELS = {"euclid": "Standartlaştırılmış Öklid", "mahalanobis": "Mahalanobis",
                 "hellinger": "Hellinger (olasılık) + Öklid (diğer)"}
KERNELS = ("uniform", "tricube")
EPS = 1e-12
WORKERS = 2


@dataclass
class KnnConfig:
    metric: str = "euclid"
    k: int = 200
    alpha: float = 50.0
    kernel: str = "tricube"
    prob_weight: float = 1.0
    alpha_o25: float = 50.0
    alpha_btts: float = 50.0

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, d: dict[str, Any]) -> KnnConfig:
        keys = set(cls.__dataclass_fields__)
        return cls(**{k: v for k, v in d.items() if k in keys})


DEFAULT_GRID = {
    "metric": list(METRICS),
    "prob_weight": [1.0, 3.0],
    "k": [50, 100, 200, 400],
    "alpha": [0.0, 10.0, 25.0, 50.0, 100.0, 200.0, 400.0, 800.0, 1600.0],
    "kernel": list(KERNELS),
    "alpha_aux": [0.0, 10.0, 25.0, 50.0, 100.0, 200.0, 400.0, 800.0, 1600.0],
}


# ----------------------------------------------------------------------------- özellik alt kümeleri

def feature_subsets(mode: str) -> list[tuple[str, ...]]:
    spec = KNN_FEATURES[mode]
    out = []
    groups = spec["optional"]
    for mask in product([True, False], repeat=len(groups)):
        cols = list(spec["required"])
        for use, g in zip(mask, groups):
            if use:
                cols += g
        out.append(tuple(cols))
    return out


def row_subset_ids(df: pd.DataFrame, mode: str) -> tuple[np.ndarray, list[tuple[str, ...]]]:
    """Her satır için kullanılabilen en geniş özellik alt kümesinin sırası (−1: zorunlular eksik)."""
    subsets = feature_subsets(mode)
    ids = np.full(len(df), -1, dtype=np.int64)
    for si in range(len(subsets) - 1, -1, -1):  # en dar → en geniş; en geniş kazanır
        cols = subsets[si]
        ok = np.ones(len(df), dtype=bool)
        for c in cols:
            ok &= pd.to_numeric(df[c], errors="coerce").notna().to_numpy() if c in df else False
        ids[ok] = si
    return ids, subsets


def has_cols(df: pd.DataFrame, cols: tuple[str, ...]) -> np.ndarray:
    ok = np.ones(len(df), dtype=bool)
    for c in cols:
        if c not in df.columns:
            return np.zeros(len(df), dtype=bool)
        ok &= np.isfinite(pd.to_numeric(df[c], errors="coerce").to_numpy(dtype=float))
    return ok


class FeatureTransform:
    """Bir özellik alt kümesi + mesafe için dönüşüm; `fit` yalnızca geçmiş satırlarla çağrılır."""

    def __init__(self, cols: tuple[str, ...], metric: str, prob_weight: float = 1.0):
        self.cols = tuple(cols)
        self.metric = metric
        self.prob_weight = float(prob_weight)
        drop = set()
        if metric == "mahalanobis":
            drop = {"p_A"} | ({"mv_A"} if "mv_A" in cols else set())
        self.use = tuple(c for c in self.cols if c not in drop)
        self.mu: np.ndarray | None = None
        self.sd: np.ndarray | None = None
        self.W: np.ndarray | None = None
        self.h_scale: float = 1.0

    def _X(self, df: pd.DataFrame) -> np.ndarray:
        return np.column_stack([pd.to_numeric(df[c], errors="coerce").to_numpy(dtype=float) for c in self.use])

    def fit(self, hist: pd.DataFrame) -> FeatureTransform:
        X = self._X(hist)
        X = X[np.all(np.isfinite(X), axis=1)]
        if len(X) < 10:
            raise ValueError("ölçekleme için yetersiz geçmiş veri")
        if self.metric == "hellinger":
            pi = [i for i, c in enumerate(self.use) if c in PROB_FEATURES]
            S = np.sqrt(np.clip(X[:, pi], 0, 1))
            self.h_scale = float(np.sqrt(np.mean(S.var(axis=0)))) or 1.0
        self.mu = X.mean(axis=0)
        sd = X.std(axis=0)
        self.sd = np.where(sd > 1e-9, sd, 1.0)
        if self.metric == "mahalanobis":
            Z = (X - self.mu) / self.sd
            C = np.cov(Z, rowvar=False) + 1e-6 * np.eye(Z.shape[1])
            Ci = np.linalg.inv(C)
            self.W = np.linalg.cholesky(Ci)  # Ci = W Wᵀ → d² = ‖Wᵀ z‖²
        return self

    def transform(self, df: pd.DataFrame) -> np.ndarray:
        X = self._X(df)
        Z = (X - self.mu) / self.sd
        if self.metric == "mahalanobis":
            return Z @ self.W
        if self.metric == "hellinger":
            for i, c in enumerate(self.use):
                if c in PROB_FEATURES:
                    Z[:, i] = np.sqrt(np.clip(X[:, i], 0, 1)) / self.h_scale * self.prob_weight
            return Z
        for i, c in enumerate(self.use):
            if c in PROB_FEATURES:
                Z[:, i] *= self.prob_weight
        return Z


# ----------------------------------------------------------------------------- birleştirme

def kernel_weights(d: np.ndarray, kernel: str) -> np.ndarray:
    if kernel == "uniform":
        return np.ones_like(d)
    h = d[:, -1:] * 1.0001 + EPS
    w = (1 - np.clip(d / h, 0, 1) ** 3) ** 3
    # tüm mesafeler 0 ise (aynı profil) eşit ağırlık
    w = np.where(np.isfinite(w), w, 1.0)
    w[w.sum(axis=1) <= EPS] = 1.0
    return w


@dataclass
class IndexArrays:
    Y: np.ndarray        # (N,3) sonuç tek-sıcak
    P: np.ndarray        # (N,3) komşunun kendi marjsız olasılıkları
    o25: np.ndarray      # (N,) 0/1/NaN
    btts: np.ndarray     # (N,)
    pO25: np.ndarray     # (N,) komşunun piyasa Üst 2.5 olasılığı (NaN olabilir)


def index_arrays(df: pd.DataFrame) -> IndexArrays:
    y = pd.to_numeric(df["y"], errors="coerce").to_numpy(dtype=float)
    Y = np.zeros((len(df), 3))
    ok = np.isfinite(y)
    Y[np.flatnonzero(ok), y[ok].astype(int)] = 1.0
    P = df[["p_H", "p_D", "p_A"]].to_numpy(dtype=float)
    o25 = pd.to_numeric(df["o25"], errors="coerce").to_numpy(dtype=float) if "o25" in df else np.full(len(df), np.nan)
    btts = pd.to_numeric(df["btts"], errors="coerce").to_numpy(dtype=float) if "btts" in df else np.full(len(df), np.nan)
    pO = pd.to_numeric(df["p_O25"], errors="coerce").to_numpy(dtype=float) if "p_O25" in df else np.full(len(df), np.nan)
    return IndexArrays(Y, P, o25, btts, pO)


def aggregate(d: np.ndarray, nbr: np.ndarray, arr: IndexArrays, p_target: np.ndarray, kernel: str, alpha: float,
              pO25_target: np.ndarray | None = None, base_o25: float = 0.5, base_btts: float = 0.5,
              alpha_o25: float | None = None, alpha_btts: float | None = None) -> dict[str, np.ndarray]:
    """Komşu matrisleri (m,k) → hedef başına dağılımlar. nbr: indeks dizisindeki satır numaraları."""
    w = kernel_weights(d, kernel)
    sw = w.sum(axis=1)
    sw2 = (w * w).sum(axis=1)
    eff = sw * sw / np.maximum(sw2, EPS)
    Yn = arr.Y[nbr]                       # (m,k,3)
    Pn = arr.P[nbr]
    raw = (w[:, :, None] * Yn).sum(axis=1) / sw[:, None]
    impl = (w[:, :, None] * Pn).sum(axis=1) / sw[:, None]
    pt = np.asarray(p_target, dtype=float)
    pt = np.where(np.isfinite(pt), pt, impl)
    sm = (eff[:, None] * raw + alpha * pt) / (eff + alpha)[:, None]
    sm = np.clip(sm, 1e-6, 1)
    sm = sm / sm.sum(axis=1, keepdims=True)
    # artık (yerel kalibrasyon) düzeltmesi: p_mkt + n_eff/(n_eff+α)·(q − komşuların ima ettiği)
    adj = pt + (eff / (eff + alpha))[:, None] * (raw - impl) if alpha > 0 else pt + (raw - impl)
    adj = np.clip(adj, 1e-4, 1)
    adj = adj / adj.sum(axis=1, keepdims=True)

    def wmean(v: np.ndarray, base: float, prior_center: np.ndarray | None,
              a: float) -> tuple[np.ndarray, np.ndarray]:
        vn = v[nbr]
        okv = np.isfinite(vn)
        ww = np.where(okv, w, 0.0)
        s = ww.sum(axis=1)
        s2 = (ww * ww).sum(axis=1)
        eff_v = s * s / np.maximum(s2, EPS)
        r = np.where(s > 0, (ww * np.nan_to_num(vn)).sum(axis=1) / np.maximum(s, EPS), np.nan)
        c = np.full(len(r), base) if prior_center is None else np.where(np.isfinite(prior_center), prior_center,
                                                                         base)
        a = max(a, 1.0)
        smooth = np.where(s > 0, (eff_v * np.nan_to_num(r) + a * c) / (eff_v + a), c)
        return r, np.clip(smooth, 1e-4, 1 - 1e-4)

    o25_raw, o25_sm = wmean(arr.o25, base_o25, pO25_target, alpha if alpha_o25 is None else alpha_o25)
    btts_raw, btts_sm = wmean(arr.btts, base_btts, None, alpha if alpha_btts is None else alpha_btts)
    with np.errstate(invalid="ignore", divide="ignore"):
        chi2 = eff * (((raw - impl) ** 2) / np.maximum(impl, EPS)).sum(axis=1)
    dev_p = st.chi2.sf(chi2, 2)
    return {"raw": raw, "impl": impl, "smoothed": sm, "adj": adj, "eff_n": eff, "mean_dist": d.mean(axis=1),
            "o25_raw": o25_raw, "o25": o25_sm, "btts_raw": btts_raw, "btts": btts_sm, "dev_chi2": chi2,
            "dev_p": dev_p, "sum_w": sw}


# ----------------------------------------------------------------------------- motor

@dataclass
class KnnResult:
    frame: pd.DataFrame                              # hedef başına çıktı sütunları
    neighbors: dict[int, tuple[np.ndarray, np.ndarray]] = field(default_factory=dict)  # match_id -> (ids, dist)


class KnnEngine:
    """Zaman içinde nokta kNN. `profiles` = build_profiles + attach_outcomes (aynı mod)."""

    def __init__(self, profiles: pd.DataFrame, mode: str, config: KnnConfig | None = None):
        self.mode = mode
        self.cfg = config or KnnConfig()
        df = profiles.sort_values(["match_date", "match_id"]).reset_index(drop=True)
        self.df = df
        self.dates = pd.to_datetime(df["match_date"]).to_numpy()
        self.played = pd.to_numeric(df["y"], errors="coerce").notna().to_numpy()
        self.subset_id, self.subsets = row_subset_ids(df, mode)
        self.has_subset = {i: has_cols(df, s) for i, s in enumerate(self.subsets)}
        self.arr = index_arrays(df)
        self.match_id = df["match_id"].to_numpy()
        self._tf_cache: dict[tuple, FeatureTransform] = {}
        self._z_cache: dict[tuple, tuple[np.ndarray, np.ndarray]] = {}

    # -- ölçekleme (katman başı öncesi veriyle)
    def transform_for(self, subset: int, before: pd.Timestamp, metric: str, prob_weight: float) -> FeatureTransform:
        key = (subset, str(before.date()), metric, prob_weight)
        tf = self._tf_cache.get(key)
        if tf is None:
            hist = (self.dates < np.datetime64(before)) & self.played & self.has_subset[subset]
            if hist.sum() < 50:  # çok erken dönem: hedef ayına kadar olan tüm geçmiş (yine yalnızca geçmiş)
                raise ValueError("yetersiz geçmiş")
            tf = FeatureTransform(self.subsets[subset], metric, prob_weight).fit(self.df.loc[hist])
            self._tf_cache[key] = tf
        return tf

    def _z(self, tf: FeatureTransform, key: tuple) -> np.ndarray:
        """Alt kümesi tam olan TÜM satırların dönüştürülmüş matrisi (aynı ölçekleme için önbellekli)."""
        hit = self._z_cache.get(key)
        if hit is None:
            if len(self._z_cache) > 6:
                self._z_cache.clear()
            rows = np.flatnonzero(self.has_subset[key[0]])
            Z = np.full((len(self.df), len(tf.use)), np.nan)
            Z[rows] = tf.transform(self.df.iloc[rows])
            hit = (rows, Z)
            self._z_cache[key] = hit
        return hit[1]

    def query_month(self, month: pd.Timestamp, targets: np.ndarray, k_max: int, metric: str, prob_weight: float,
                    scale_before: pd.Timestamp | None = None, cutoff: pd.Timestamp | None = None,
                    min_index: int = 30) -> dict[int, tuple[np.ndarray, np.ndarray, np.ndarray]]:
        """targets: self.df satır numaraları. İndeks: cutoff (varsayılan: ay başı) öncesi oynanmış maçlar.
        Dönüş: {alt küme: (hedef satırları, mesafeler (m,k), komşu satırları (m,k))}."""
        cutoff = cutoff or month
        scale_before = scale_before or cutoff
        idx_mask = self.played & (self.dates < np.datetime64(cutoff))
        out = {}
        sids = self.subset_id[targets]
        for s in np.unique(sids):
            if s < 0:
                continue
            tg = targets[sids == s]
            cand = np.flatnonzero(idx_mask & self.has_subset[int(s)])
            if len(cand) < min_index:
                continue
            sb = scale_before
            try:
                tf = self.transform_for(int(s), sb, metric, prob_weight)
            except ValueError:
                sb = cutoff
                try:
                    tf = self.transform_for(int(s), sb, metric, prob_weight)
                except ValueError:
                    continue
            Z = self._z(tf, (int(s), str(sb.date()), metric, prob_weight))
            Zi = Z[cand]
            Zt = Z[tg]
            k = int(min(k_max, len(cand)))
            tree = cKDTree(Zi)
            d, j = tree.query(Zt, k=k, workers=WORKERS)
            if k == 1:
                d, j = d[:, None], j[:, None]
            out[int(s)] = (tg, d, cand[j])
        return out

    def run(self, start: Any, end: Any, cfg: KnnConfig | None = None, keep_neighbors: bool = False,
            progress=None) -> KnnResult:
        """[start, end) aralığındaki tüm maçlar (oynanmış + planlanmış) için aylık indeksle kNN."""
        cfg = cfg or self.cfg
        start, end = to_ts(start), to_ts(end)
        frames = []
        neigh: dict[int, tuple[np.ndarray, np.ndarray]] = {}
        base_o25, base_btts = 0.5, 0.5
        for ms in month_starts(start, end):
            me = ms + pd.offsets.MonthBegin(1)
            tg = np.flatnonzero((self.dates >= np.datetime64(max(ms, start))) & (self.dates < np.datetime64(min(me, end))))
            if not len(tg):
                continue
            fy = ms.year if ms.month >= 7 else ms.year - 1
            res = self.query_month(ms, tg, cfg.k, cfg.metric, cfg.prob_weight, scale_before=fold_start(fy))
            hist = self.played & (self.dates < np.datetime64(ms))
            if hist.any():
                o = self.arr.o25[hist]
                b = self.arr.btts[hist]
                base_o25 = float(np.nanmean(o)) if np.isfinite(o).any() else 0.5
                base_btts = float(np.nanmean(b)) if np.isfinite(b).any() else 0.5
            for s, (rows, d, nbr) in res.items():
                agg = aggregate(d, nbr, self.arr, self.arr.P[rows], cfg.kernel, cfg.alpha,
                                self.arr.pO25[rows], base_o25, base_btts, cfg.alpha_o25, cfg.alpha_btts)
                frames.append(_frame(self.match_id[rows], agg, ms, s, d.shape[1]))
                if keep_neighbors:
                    for i, r in enumerate(rows):
                        neigh[int(self.match_id[r])] = (self.match_id[nbr[i]], d[i])
            if progress and ms.month == 7:
                progress(f"kNN {ms.date()}: {len(tg)} hedef")
        frame = pd.concat(frames, ignore_index=True) if frames else pd.DataFrame(columns=KNN_COLUMNS)
        return KnnResult(frame, neigh)

    # -- tek maç (canlı / geçmiş maç analizi)
    def neighbors_for(self, match_id: int, cfg: KnnConfig | None = None, cutoff: Any | None = None,
                      target_row: pd.Series | None = None) -> dict[str, Any] | None:
        """Bir maçın komşuları. Varsayılan indeks kesimi: maç tarihinin ay başı (OOS ile aynı kural)."""
        cfg = cfg or self.cfg
        pos = np.flatnonzero(self.match_id == match_id)
        if not len(pos):
            return None
        r = int(pos[0])
        dt = pd.Timestamp(self.dates[r])
        ms = pd.Timestamp(year=dt.year, month=dt.month, day=1)
        cut = to_ts(cutoff) if cutoff is not None else ms
        cut = min(cut, ms)
        fy = ms.year if ms.month >= 7 else ms.year - 1
        res = self.query_month(ms, np.array([r]), cfg.k, cfg.metric, cfg.prob_weight, scale_before=fold_start(fy),
                               cutoff=cut)
        if not res:
            return None
        s, (rows, d, nbr) = next(iter(res.items()))
        hist = self.played & (self.dates < np.datetime64(cut))
        base_o25 = float(np.nanmean(self.arr.o25[hist])) if np.isfinite(self.arr.o25[hist]).any() else 0.5
        base_btts = float(np.nanmean(self.arr.btts[hist])) if np.isfinite(self.arr.btts[hist]).any() else 0.5
        agg = aggregate(d, nbr, self.arr, self.arr.P[rows], cfg.kernel, cfg.alpha, self.arr.pO25[rows],
                        base_o25, base_btts, cfg.alpha_o25, cfg.alpha_btts)
        w = kernel_weights(d, cfg.kernel)[0]
        return {"row": r, "subset": self.subsets[s], "neighbors": nbr[0], "dist": d[0], "weights": w,
                "agg": {k: v[0] for k, v in agg.items()}, "cutoff": cut,
                "n_candidates": int((hist & self.has_subset[s]).sum())}


KNN_COLUMNS = ["match_id", "knn_H", "knn_D", "knn_A", "knn_raw_H", "knn_raw_D", "knn_raw_A", "knn_adj_H",
               "knn_adj_D", "knn_adj_A", "knn_impl_H",
               "knn_impl_D", "knn_impl_A", "knn_eff_n", "knn_mean_dist", "knn_O25", "knn_O25_raw", "knn_btts",
               "knn_btts_raw", "knn_dev_chi2", "knn_dev_p", "knn_k", "knn_index_month", "knn_subset"]


def _frame(mid: np.ndarray, agg: dict[str, np.ndarray], ms: pd.Timestamp, subset: int, k: int) -> pd.DataFrame:
    f = pd.DataFrame({"match_id": mid})
    for i, s in enumerate(("H", "D", "A")):
        f[f"knn_{s}"] = agg["smoothed"][:, i]
    for i, s in enumerate(("H", "D", "A")):
        f[f"knn_raw_{s}"] = agg["raw"][:, i]
    for i, s in enumerate(("H", "D", "A")):
        f[f"knn_adj_{s}"] = agg["adj"][:, i]
    for i, s in enumerate(("H", "D", "A")):
        f[f"knn_impl_{s}"] = agg["impl"][:, i]
    f["knn_eff_n"] = agg["eff_n"]
    f["knn_mean_dist"] = agg["mean_dist"]
    f["knn_O25"] = agg["o25"]
    f["knn_O25_raw"] = agg["o25_raw"]
    f["knn_btts"] = agg["btts"]
    f["knn_btts_raw"] = agg["btts_raw"]
    f["knn_dev_chi2"] = agg["dev_chi2"]
    f["knn_dev_p"] = agg["dev_p"]
    f["knn_k"] = k
    f["knn_index_month"] = ms
    f["knn_subset"] = subset
    return f


def knn_oos(profiles: pd.DataFrame, mode: str, config: KnnConfig, first_fold: int, last_fold: int,
            engine: KnnEngine | None = None, progress=None) -> pd.DataFrame:
    """Katman first_fold..last_fold için aylık indeksli örneklem dışı kNN çıktıları (+ fold sütunu)."""
    eng = engine or KnnEngine(profiles, mode, config)
    res = eng.run(fold_start(first_fold), fold_start(last_fold + 1), config, progress=progress)
    f = res.frame
    if len(f):
        md = eng.df.set_index("match_id")["match_date"]
        d = pd.to_datetime(f["match_id"].map(md))
        f["fold"] = np.where(d.dt.month >= 7, d.dt.year, d.dt.year - 1).astype(int)
    return f


# ----------------------------------------------------------------------------- yapılandırma seçimi

def select_knn_config(profiles: pd.DataFrame, mode: str, val_start: Any, val_end: Any,
                      grid: dict[str, list] | None = None, engine: KnnEngine | None = None,
                      progress=None) -> dict[str, Any]:
    """Mesafe × olasılık ağırlığı × k × α × çekirdek ızgarası; [val_start, val_end) doğrulama döneminde
    aylık indeksle (yalnızca ay başı öncesi maçlar) örneklem dışı log-loss ile seçilir.
    Dönüş: {"config": KnnConfig sözlüğü, "table": [...], "market_logloss": .., "n": .., "period": [..]}."""
    grid = {**DEFAULT_GRID, **(grid or {})}
    eng = engine or KnnEngine(profiles, mode)
    vs, ve = to_ts(val_start), to_ts(val_end)
    k_max = int(max(grid["k"]))
    acc: dict[tuple, list] = {}
    mkt_ll: dict[tuple, list] = {}
    combos = []
    for metric in grid["metric"]:
        for pw in grid["prob_weight"]:
            if metric == "mahalanobis" and pw != grid["prob_weight"][0]:
                continue  # Mahalanobis ölçekten bağımsızdır; olasılık ağırlığı etkisiz
            combos.append((metric, pw))
    y_all = pd.to_numeric(eng.df["y"], errors="coerce").to_numpy(dtype=float)
    for ms in month_starts(vs, ve):
        me = ms + pd.offsets.MonthBegin(1)
        tg = np.flatnonzero((eng.dates >= np.datetime64(ms)) & (eng.dates < np.datetime64(min(me, ve)))
                            & eng.played)
        if not len(tg):
            continue
        fy = ms.year if ms.month >= 7 else ms.year - 1
        for metric, pw in combos:
            res = eng.query_month(ms, tg, k_max, metric, pw, scale_before=fold_start(fy))
            for s, (rows, d, nbr) in res.items():
                y = eng.df["y"].to_numpy(dtype=float)[rows].astype(int)
                pt = eng.arr.P[rows]
                ar = np.arange(len(y))
                Yy = (y_all[nbr] == y[:, None]).astype(float)  # (m,k): komşu sonucu hedefin sonucu mu
                for k in grid["k"]:
                    kk = min(k, d.shape[1])
                    for kern in grid["kernel"]:
                        w = kernel_weights(d[:, :kk], kern)
                        sw = w.sum(axis=1)
                        eff = sw * sw / np.maximum((w * w).sum(axis=1), EPS)
                        q_y = (w * Yy[:, :kk]).sum(axis=1) / sw
                        p_y = pt[ar, y]
                        for a in grid["alpha"]:
                            sm_y = np.clip((eff * q_y + a * p_y) / (eff + a), 1e-6, 1)
                            # aggregate() ile aynı kırpma/normalleştirme: diğer sınıflar en az 1e-6
                            ll = -np.log(np.clip(sm_y, EPS, 1))
                            acc.setdefault((metric, pw, k, kern, a), []).append(ll)
                if (metric, pw) == combos[0]:
                    mkt_ll.setdefault("m", []).append(-np.log(np.clip(pt[np.arange(len(y)), y], EPS, 1)))
                    mkt_ll.setdefault("rows", []).append(rows)
        if progress and ms.month == 7:
            progress(f"kNN seçim {ms.date()}")
    table = []
    for (metric, pw, k, kern, a), lls in acc.items():
        ll = np.concatenate(lls)
        table.append({"metric": metric, "metric_label": METRIC_LABELS[metric], "prob_weight": pw, "k": k,
                      "kernel": kern, "alpha": a, "logloss": float(ll.mean()), "n": int(len(ll))})
    if not table:
        return {"config": KnnConfig().to_dict(), "table": [], "market_logloss": None, "n": 0,
                "period": [str(vs.date()), str(ve.date())], "default": True}
    nmax = max(r["n"] for r in table)
    full = [r for r in table if r["n"] == nmax]
    best = min(full, key=lambda r: (r["logloss"], r["metric"], r["k"]))
    for r in table:
        r["chosen"] = r is best
    mk = np.concatenate(mkt_ll["m"]) if mkt_ll else np.array([np.nan])
    cfg = KnnConfig(metric=best["metric"], k=int(best["k"]), alpha=float(best["alpha"]), kernel=best["kernel"],
                    prob_weight=float(best["prob_weight"]))
    aux = _select_aux_alpha(eng, cfg, vs, ve, grid["alpha_aux"])
    cfg.alpha_o25 = aux["alpha_o25"]
    cfg.alpha_btts = aux["alpha_btts"]
    table.sort(key=lambda r: r["logloss"])
    by_metric = {}
    for r in table:
        if r["n"] == nmax and r["metric"] not in by_metric:
            by_metric[r["metric"]] = r
    return {"config": cfg.to_dict(), "table": table, "best_by_metric": list(by_metric.values()),
            "market_logloss": float(np.mean(mk)), "logloss": best["logloss"], "n": nmax,
            "aux": aux, "period": [str(vs.date()), str(ve.date())], "default": False}


def _select_aux_alpha(eng: KnnEngine, cfg: KnnConfig, vs: pd.Timestamp, ve: pd.Timestamp,
                      alphas: list[float]) -> dict[str, Any]:
    """Üst 2.5 (önsel merkezi: hedefin piyasa Üst 2.5 olasılığı) ve KG (önsel merkezi: geçmiş KG oranı) için
    α'yı aynı doğrulama döneminde ikili log-loss ile seçer."""
    res_o: dict[float, list] = {a: [] for a in alphas}
    res_b: dict[float, list] = {a: [] for a in alphas}
    mk_o: list = []
    base_b: list = []
    for ms in month_starts(vs, ve):
        me = ms + pd.offsets.MonthBegin(1)
        tg = np.flatnonzero((eng.dates >= np.datetime64(ms)) & (eng.dates < np.datetime64(min(me, ve)))
                            & eng.played)
        if not len(tg):
            continue
        fy = ms.year if ms.month >= 7 else ms.year - 1
        hist = eng.played & (eng.dates < np.datetime64(ms))
        bo = float(np.nanmean(eng.arr.o25[hist])) if np.isfinite(eng.arr.o25[hist]).any() else 0.5
        bb = float(np.nanmean(eng.arr.btts[hist])) if np.isfinite(eng.arr.btts[hist]).any() else 0.5
        res = eng.query_month(ms, tg, cfg.k, cfg.metric, cfg.prob_weight, scale_before=fold_start(fy))
        for _, (rows, d, nbr) in res.items():
            yo = eng.arr.o25[rows]
            yb = eng.arr.btts[rows]
            for a in alphas:
                ag = aggregate(d, nbr, eng.arr, eng.arr.P[rows], cfg.kernel, cfg.alpha, eng.arr.pO25[rows], bo, bb,
                               a, a)
                ok = np.isfinite(yo)
                po = ag["o25"][ok]
                res_o[a].append(-(yo[ok] * np.log(po) + (1 - yo[ok]) * np.log(1 - po)))
                okb = np.isfinite(yb)
                pb = ag["btts"][okb]
                res_b[a].append(-(yb[okb] * np.log(pb) + (1 - yb[okb]) * np.log(1 - pb)))
            okm = np.isfinite(yo) & np.isfinite(eng.arr.pO25[rows])
            pm = np.clip(eng.arr.pO25[rows][okm], 1e-6, 1 - 1e-6)
            mk_o.append(-(yo[okm] * np.log(pm) + (1 - yo[okm]) * np.log(1 - pm)))
            okb = np.isfinite(yb)
            base_b.append(-(yb[okb] * np.log(bb) + (1 - yb[okb]) * np.log(1 - bb)))
    def tab(r):
        return [{"alpha": a, "logloss": float(np.concatenate(v).mean()) if v else None,
                 "n": int(sum(len(x) for x in v))} for a, v in r.items()]
    to, tb = tab(res_o), tab(res_b)
    ao = min((r for r in to if r["logloss"] is not None), key=lambda r: r["logloss"], default={"alpha": 50.0})
    ab = min((r for r in tb if r["logloss"] is not None), key=lambda r: r["logloss"], default={"alpha": 50.0})
    return {"alpha_o25": float(ao["alpha"]), "alpha_btts": float(ab["alpha"]), "o25_table": to, "btts_table": tb,
            "o25_market_logloss": float(np.concatenate(mk_o).mean()) if mk_o else None,
            "btts_base_logloss": float(np.concatenate(base_b).mean()) if base_b else None}


# ----------------------------------------------------------------------------- tek maç ayrıntısı

def dirichlet_interval(agg: dict[str, Any], p_target: np.ndarray, alpha: float) -> tuple[np.ndarray, np.ndarray]:
    eff = float(agg["eff_n"])
    post = eff * np.asarray(agg["raw"]) + max(alpha, 1e-3) * np.asarray(p_target) + 1e-3
    lo, hi = dirichlet_ci(post[None, :])
    return lo[0], hi[0]


def raw_interval(agg: dict[str, Any]) -> tuple[np.ndarray, np.ndarray]:
    eff = float(agg["eff_n"])
    lo, hi = wilson_ci(np.asarray(agg["raw"]) * eff, np.full(3, eff))
    return lo, hi
