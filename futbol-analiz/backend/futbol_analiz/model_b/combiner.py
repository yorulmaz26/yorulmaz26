"""Model B birleştiricisi: kaynak olasılıklarının ÖĞRENİLEN logaritmik havuzlaması.

1X2 için:   log p_c ∝ b_c + Σ_s w_s · log p_s,c + γ · pat_c
            s ∈ {model_a, market, knn}; pat_c = maça uyan doğrulanmış örüntülerin beklenen sapmalarının
            ORTALAMASI (iç içe hücreler aynı maçları kapsadığı için toplam yerine ortalama; bkz. odds/patterns.py).
İkili piyasalar (Üst 2.5, KG): logit p = b + Σ_s w_s · logit p_s + γ · pat.

* Ağırlıklar (w_s ≥ 0), sınıf sabitleri b ve γ, yalnızca eğitim satırlarında (test katmanından önceki
  katmanların örneklem dışı tahminleri) log-loss + küçük L2 cezasıyla en küçüklenerek öğrenilir.
* Hiçbir kaynağın ağırlığı önceden sabitlenmez; bir kaynak yararsızsa ağırlığı 0'a iner.
* Eksik kaynak (ör. kNN yok) için o kaynaksız alt model ayrıca öğrenilir.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any

import numpy as np
from scipy.optimize import minimize
from scipy.special import expit, log_softmax, logit

EPS = 1e-6
SOURCE_LABELS = {"model_a": "Model A (istatistik)", "market": "Piyasa (marjsız)", "knn": "Benzer tarihsel maçlar",
                 "patterns": "Doğrulanmış oran örüntüleri"}


def _clip_probs(p: np.ndarray) -> np.ndarray:
    p = np.clip(np.asarray(p, dtype=float), EPS, 1.0)
    return p / p.sum(axis=1, keepdims=True)


@dataclass
class PoolModel1X2:
    sources: list[str]
    use_patterns: bool = True
    l2: float = 1e-3
    weights: dict[str, float] = field(default_factory=dict)
    bias: np.ndarray = field(default_factory=lambda: np.zeros(3))
    gamma: float = 0.0
    n_train: int = 0
    train_logloss: float = float("nan")

    def _logits(self, theta: np.ndarray, logs: list[np.ndarray], pat: np.ndarray | None) -> np.ndarray:
        k = len(logs)
        w = theta[:k]
        b = np.r_[0.0, theta[k:k + 2]]
        z = b[None, :] + sum(w[i] * logs[i] for i in range(k))
        if self.use_patterns and pat is not None:
            z = z + theta[k + 2] * pat
        return z

    def fit(self, probs: dict[str, np.ndarray], y: np.ndarray, pat: np.ndarray | None = None) -> "PoolModel1X2":
        logs = [np.log(_clip_probs(probs[s])) for s in self.sources]
        y = np.asarray(y).astype(int)
        n = len(y)
        k = len(logs)
        use_pat = self.use_patterns and pat is not None
        if pat is not None:
            pat = np.nan_to_num(np.asarray(pat, dtype=float))
        dim = k + 2 + (1 if use_pat else 0)

        def f(theta):
            z = self._logits(theta, logs, pat if use_pat else None)
            ls = log_softmax(z, axis=1)
            nll = -ls[np.arange(n), y].mean()
            reg = self.l2 * (np.sum(theta[:k] ** 2) + (theta[k + 2] ** 2 if use_pat else 0.0))
            # analitik gradyan
            p = np.exp(ls)
            g = p.copy()
            g[np.arange(n), y] -= 1.0
            g /= n
            grad = np.empty(dim)
            for i in range(k):
                grad[i] = np.sum(g * logs[i]) + 2 * self.l2 * theta[i]
            grad[k] = g[:, 1].sum()
            grad[k + 1] = g[:, 2].sum()
            if use_pat:
                grad[k + 2] = np.sum(g * pat) + 2 * self.l2 * theta[k + 2]
            return nll + reg, grad

        x0 = np.r_[np.full(k, 1.0 / k), 0.0, 0.0, [0.0] if use_pat else []]
        bounds = [(0.0, 5.0)] * k + [(None, None)] * 2 + ([(-50.0, 50.0)] if use_pat else [])
        res = minimize(f, x0, jac=True, method="L-BFGS-B", bounds=bounds)
        th = res.x
        self.weights = {s: float(th[i]) for i, s in enumerate(self.sources)}
        self.bias = np.r_[0.0, th[k:k + 2]]
        self.gamma = float(th[k + 2]) if use_pat else 0.0
        self.use_patterns = use_pat
        self.n_train = n
        self.train_logloss = float(f(th)[0] - self.l2 * (np.sum(th[:k] ** 2)))
        return self

    def predict(self, probs: dict[str, np.ndarray], pat: np.ndarray | None = None) -> np.ndarray:
        logs = [np.log(_clip_probs(probs[s])) for s in self.sources]
        z = self.bias[None, :] + sum(self.weights[s] * logs[i] for i, s in enumerate(self.sources))
        if self.use_patterns and pat is not None:
            z = z + self.gamma * np.nan_to_num(np.asarray(pat, dtype=float))
        return np.exp(log_softmax(z, axis=1))

    def describe(self) -> dict[str, Any]:
        tot = sum(abs(v) for v in self.weights.values()) or 1.0
        out = {"weights": dict(self.weights), "shares": {s: abs(v) / tot for s, v in self.weights.items()},
               "bias": self.bias.tolist(), "n_train": self.n_train, "train_logloss": self.train_logloss}
        if self.use_patterns:
            out["pattern_gamma"] = self.gamma
        return out


@dataclass
class PoolModelBinary:
    sources: list[str]
    use_patterns: bool = True
    l2: float = 1e-3
    weights: dict[str, float] = field(default_factory=dict)
    bias: float = 0.0
    gamma: float = 0.0
    n_train: int = 0

    def fit(self, probs: dict[str, np.ndarray], y: np.ndarray, pat: np.ndarray | None = None) -> "PoolModelBinary":
        lg = [logit(np.clip(np.asarray(probs[s], dtype=float), EPS, 1 - EPS)) for s in self.sources]
        y = np.asarray(y).astype(float)
        k = len(lg)
        use_pat = self.use_patterns and pat is not None
        pat = np.nan_to_num(np.asarray(pat, dtype=float)) if pat is not None else None
        n = len(y)

        def f(th):
            z = th[k] + sum(th[i] * lg[i] for i in range(k)) + (th[k + 1] * pat if use_pat else 0.0)
            p = expit(z)
            nll = -np.mean(y * np.log(np.clip(p, 1e-12, 1)) + (1 - y) * np.log(np.clip(1 - p, 1e-12, 1)))
            g = (p - y) / n
            grad = np.array([np.sum(g * lg[i]) + 2 * self.l2 * th[i] for i in range(k)] + [g.sum()] +
                            ([np.sum(g * pat) + 2 * self.l2 * th[k + 1]] if use_pat else []))
            return nll + self.l2 * (np.sum(th[:k] ** 2) + (th[k + 1] ** 2 if use_pat else 0)), grad

        x0 = np.r_[np.full(k, 1.0 / k), 0.0, [0.0] if use_pat else []]
        bounds = [(0.0, 5.0)] * k + [(None, None)] + ([(-50.0, 50.0)] if use_pat else [])
        th = minimize(f, x0, jac=True, method="L-BFGS-B", bounds=bounds).x
        self.weights = {s: float(th[i]) for i, s in enumerate(self.sources)}
        self.bias = float(th[k])
        self.gamma = float(th[k + 1]) if use_pat else 0.0
        self.use_patterns = use_pat
        self.n_train = n
        return self

    def predict(self, probs: dict[str, np.ndarray], pat: np.ndarray | None = None) -> np.ndarray:
        z = self.bias + sum(self.weights[s] * logit(np.clip(np.asarray(probs[s], dtype=float), EPS, 1 - EPS))
                            for s in self.sources)
        if self.use_patterns and pat is not None:
            z = z + self.gamma * np.nan_to_num(np.asarray(pat, dtype=float))
        return expit(z)

    def describe(self) -> dict[str, Any]:
        tot = sum(abs(v) for v in self.weights.values()) or 1.0
        return {"weights": dict(self.weights), "shares": {s: abs(v) / tot for s, v in self.weights.items()},
                "bias": self.bias, "pattern_gamma": self.gamma if self.use_patterns else None, "n_train": self.n_train}


# ------------------------------------------------------------------ tablo düzeyinde yardımcılar

X12 = ["H", "D", "A"]


def frame_probs(df, prefix: str) -> np.ndarray:
    return df[[f"{prefix}_{c}" for c in X12]].to_numpy(dtype=float)


def available(df, prefix: str) -> np.ndarray:
    return np.isfinite(frame_probs(df, prefix)).all(axis=1)


@dataclass
class ModelBCombiner:
    """Tüm alt modelleri (kaynak bulunurluğuna göre) bir arada tutar."""
    variant: str = "full"   # full | no_knn | no_patterns | no_market | market_and_a
    l2: float = 1e-3
    x12: dict[str, PoolModel1X2] = field(default_factory=dict)
    ou: dict[str, PoolModelBinary] = field(default_factory=dict)
    btts: PoolModelBinary | None = None

    def _sources(self) -> tuple[list[str], bool]:
        src = ["model_a", "market", "knn"]
        pats = True
        if self.variant == "no_knn":
            src.remove("knn")
        elif self.variant == "no_patterns":
            pats = False
        elif self.variant == "no_market":
            src.remove("market")
        elif self.variant == "market_and_a":
            src.remove("knn")
            pats = False
        return src, pats

    @staticmethod
    def _probs(df, sources: list[str]) -> dict[str, np.ndarray]:
        pre = {"model_a": "pA", "market": "mkt", "knn": "knn"}
        return {s: frame_probs(df, pre[s]) for s in sources}

    def fit(self, df) -> "ModelBCombiner":
        """df: model_a_oos ⨝ odds_oos satırları (oynanmış, eğitim katmanları)."""
        src, pats = self._sources()
        y = df["y"].to_numpy(dtype=int)
        pat = df[[f"pat_{c}" for c in X12]].to_numpy(dtype=float) if pats and "pat_H" in df else None
        ok_full = np.ones(len(df), bool)
        for s in src:
            ok_full &= available(df, {"model_a": "pA", "market": "mkt", "knn": "knn"}[s])
        self.x12["full"] = PoolModel1X2(src, use_patterns=pats, l2=self.l2).fit(
            self._probs(df[ok_full], src), y[ok_full], pat[ok_full] if pat is not None else None)
        if "knn" in src:
            src2 = [s for s in src if s != "knn"]
            ok2 = available(df, "pA") & available(df, "mkt")
            self.x12["no_knn"] = PoolModel1X2(src2, use_patterns=pats, l2=self.l2).fit(
                self._probs(df[ok2], src2), y[ok2], pat[ok2] if pat is not None else None)
        # Üst 2.5
        if "over25" in df:
            yo = df["over25"].to_numpy(dtype=float)
            cols = {"model_a": "pA_over25", "market": "mkt_O25", "knn": "knn_O25"}
            osrc = [s for s in src if cols[s] in df]
            for name, ss in (("full", osrc), ("no_market", [s for s in osrc if s != "market"])):
                if not ss:
                    continue
                m = np.isfinite(yo)
                for s in ss:
                    m &= np.isfinite(df[cols[s]].to_numpy(dtype=float))
                if m.sum() < 200:
                    continue
                po = df["pat_O25"].to_numpy(dtype=float)[m] if pats and "pat_O25" in df else None
                self.ou[name] = PoolModelBinary(ss, use_patterns=pats, l2=self.l2).fit(
                    {s: df[cols[s]].to_numpy(dtype=float)[m] for s in ss}, yo[m], po)
        if "btts" in df and "pA_btts" in df:
            yb = df["btts"].to_numpy(dtype=float)
            ss = ["model_a"] + (["knn"] if "knn" in src and "knn_btts" in df else [])
            cols = {"model_a": "pA_btts", "knn": "knn_btts"}
            m = np.isfinite(yb)
            for s in ss:
                m &= np.isfinite(df[cols[s]].to_numpy(dtype=float))
            if m.sum() >= 200:
                self.btts = PoolModelBinary(ss, use_patterns=False, l2=self.l2).fit(
                    {s: df[cols[s]].to_numpy(dtype=float)[m] for s in ss}, yb[m])
        return self

    def predict(self, df) -> dict[str, np.ndarray]:
        """Dönüş: pB (n,3), pB_over25 (n,), pB_btts (n,) — hesaplanamayan satırlar NaN."""
        n = len(df)
        out = np.full((n, 3), np.nan)
        full = self.x12["full"]
        ok = np.ones(n, bool)
        for s in full.sources:
            ok &= available(df, {"model_a": "pA", "market": "mkt", "knn": "knn"}[s])
        pat = df[[f"pat_{c}" for c in X12]].to_numpy(dtype=float) if "pat_H" in df else None
        if ok.any():
            out[ok] = full.predict(self._probs(df[ok], full.sources), pat[ok] if pat is not None else None)
        if "no_knn" in self.x12:
            rest = ~ok & available(df, "pA") & available(df, "mkt")
            if rest.any():
                sub = self.x12["no_knn"]
                out[rest] = sub.predict(self._probs(df[rest], sub.sources), pat[rest] if pat is not None else None)
        res = {"pB": out}
        cols = {"model_a": "pA_over25", "market": "mkt_O25", "knn": "knn_O25"}
        o = np.full(n, np.nan)
        for name in ("full", "no_market"):
            mdl = self.ou.get(name)
            if mdl is None:
                continue
            m = np.isnan(o)
            for s in mdl.sources:
                m &= np.isfinite(df[cols[s]].to_numpy(dtype=float)) if cols[s] in df else False
            if m.any():
                po = df["pat_O25"].to_numpy(dtype=float)[m] if "pat_O25" in df else None
                o[m] = mdl.predict({s: df[cols[s]].to_numpy(dtype=float)[m] for s in mdl.sources}, po)
        res["pB_over25"] = o
        b = np.full(n, np.nan)
        if self.btts is not None:
            bc = {"model_a": "pA_btts", "knn": "knn_btts"}
            m = np.ones(n, bool)
            for s in self.btts.sources:
                m &= np.isfinite(df[bc[s]].to_numpy(dtype=float))
            if m.any():
                b[m] = self.btts.predict({s: df[bc[s]].to_numpy(dtype=float)[m] for s in self.btts.sources})
        res["pB_btts"] = b
        return res

    def describe(self) -> dict[str, Any]:
        return {"variant": self.variant,
                "x12": {k: v.describe() for k, v in self.x12.items()},
                "over25": {k: v.describe() for k, v in self.ou.items()},
                "btts": self.btts.describe() if self.btts else None}
