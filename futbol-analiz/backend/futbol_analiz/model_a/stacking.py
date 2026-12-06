"""Öğrenilen stacking: bileşen olasılıklarından nihai Model A olasılıkları.

1X2: bileşenlerin (Poisson, Dixon-Coles, LightGBM) log-olasılıkları (3 × 3 = 9 girdi) üzerinde L2
düzenlileştirilmiş çok sınıflı lojistik regresyon. C, eğitim katmanları içinde zaman serisi çapraz doğrulamasıyla
(genişleyen pencere: iç katman k için yalnızca k'den önceki katmanlarla eğit, k'yi tahmin et) seçilir. Aynı iç
örneklem dışı tahminlerle sıcaklık ölçekleme denenir ve yalnızca log-loss'u anlamlı düşürürse (≥ 0,0005)
uygulanır.

Üst 2.5 ve KG: bileşen olasılıklarının logit'leri üzerinde ikili lojistik regresyon (aynı C / sıcaklık seçimi).

Raporlama: "havuz eşdeğeri ağırlık" w_c = 1,5 · ort_k(B[k, (c,k)] − ort_j B[j, (c,k)]) — model saf bir
log-doğrusal havuz (logit_k = Σ_c w_c log p_ck) olsaydı bileşen c'nin ağırlığı. Ham katsayılar da saklanır.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any

import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression

from ..evaluation import metrics as M
from .calibration import apply_temperature, logit, temperature_if_needed

C_GRID = (0.01, 0.1, 1.0)
DEFAULT_C = 0.3
CV_INNER_FOLDS = 2
MIN_TRAIN_ROWS = 300
COMPONENT_LABELS = {"poisson": "Poisson", "dixon_coles": "Dixon-Coles", "lightgbm": "LightGBM"}
X12 = ["H", "D", "A"]


class SoftmaxLR:
    """L2 düzenlileştirilmiş çok sınıflı lojistik regresyon (sklearn ile aynı amaç: C·Σ kayıp + ½‖W‖²,
    kesişim cezasız, simetrik parametreleme). Analitik gradyan + L-BFGS; büyük n'de sklearn'den hızlıdır."""

    def __init__(self, C: float = 1.0, max_iter: int = 500, tol: float = 1e-8):
        self.C = float(C)
        self.max_iter = max_iter
        self.tol = tol
        self.coef_: np.ndarray | None = None
        self.intercept_: np.ndarray | None = None
        self.classes_ = np.array([0, 1, 2])

    def _obj(self, theta: np.ndarray, X: np.ndarray, y: np.ndarray, k: int) -> tuple[float, np.ndarray]:
        n, d = X.shape
        W = theta[: k * d].reshape(k, d)
        b = theta[k * d:]
        Z = X @ W.T
        Z += b
        Z -= Z.max(axis=1, keepdims=True)
        E = np.exp(Z)
        S = E.sum(axis=1)
        reg = 1.0 / (self.C * n)
        f = -(float(Z[np.arange(n), y].sum()) - float(np.log(S).sum())) / n + 0.5 * reg * float((W * W).sum())
        E /= S[:, None]
        E[np.arange(n), y] -= 1.0
        E /= n
        gW = E.T @ X + reg * W
        gb = E.sum(axis=0)
        return f, np.concatenate([gW.ravel(), gb])

    def fit(self, X: np.ndarray, y: np.ndarray, warm: "SoftmaxLR | None" = None) -> "SoftmaxLR":
        from scipy.optimize import minimize

        X = np.asarray(X, dtype=float)
        y = np.asarray(y).astype(int)
        k = 3
        n, d = X.shape
        Y = np.zeros((n, k))
        Y[np.arange(n), y] = 1.0
        if warm is not None and warm.coef_ is not None and warm.coef_.shape == (k, d):
            theta0 = np.concatenate([warm.coef_.ravel(), warm.intercept_])
        else:
            pri = np.log(np.clip(Y.mean(axis=0), 1e-6, 1))
            theta0 = np.concatenate([np.zeros(k * d), pri - pri.mean()])
        r = minimize(self._obj, theta0, args=(X, y, k), jac=True, method="L-BFGS-B",
                     options={"maxiter": self.max_iter, "gtol": self.tol, "ftol": 1e-12})
        self.coef_ = r.x[: k * d].reshape(k, d)
        b = r.x[k * d:]
        self.intercept_ = b - b.mean()
        self.n_iter_ = int(r.nit)
        return self

    def predict_proba(self, X: np.ndarray) -> np.ndarray:
        Z = np.asarray(X, dtype=float) @ self.coef_.T + self.intercept_
        Z -= Z.max(axis=1, keepdims=True)
        E = np.exp(Z)
        return E / E.sum(axis=1, keepdims=True)


def _lr(C: float, binary: bool = False):
    if binary:
        return LogisticRegression(C=C, max_iter=2000, tol=1e-7)
    return SoftmaxLR(C=C)


def multi_design(probs: dict[str, np.ndarray], components: list[str]) -> np.ndarray:
    return np.column_stack([np.log(np.clip(np.asarray(probs[c], dtype=float), 1e-6, 1.0)) for c in components])


def binary_design(probs: dict[str, np.ndarray], components: list[str]) -> np.ndarray:
    return np.column_stack([logit(np.asarray(probs[c], dtype=float)) for c in components])


def _ts_cv(X: np.ndarray, y: np.ndarray, folds: np.ndarray, grid, binary: bool,
           n_inner: int = CV_INNER_FOLDS) -> tuple[float, dict, np.ndarray | None, np.ndarray | None]:
    """Zaman serisi CV: son `n_inner` eğitim katmanının her biri için öncekilerle eğit, onu tahmin et."""
    uf = np.unique(folds)
    inner = [k for k in uf[1:] if (folds < k).sum() >= MIN_TRAIN_ROWS][-n_inner:]
    if len(inner) == 0 or len(np.unique(y)) < (2 if binary else 3):
        return DEFAULT_C, {"note": "İç CV için yeterli katman yok; varsayılan C kullanıldı.", "inner_folds": []}, None, None
    scores = {}
    preds = {}
    warm: dict[int, Any] = {}
    for C in sorted(grid):
        ll, pp, yy = [], [], []
        for k in inner:
            tr, te = folds < k, folds == k
            if len(np.unique(y[tr])) < (2 if binary else 3):
                continue
            m = _lr(C, binary)
            m = m.fit(X[tr], y[tr]) if binary else m.fit(X[tr], y[tr], warm=warm.get(k))
            warm[k] = m
            p = m.predict_proba(X[te])
            p = p[:, 1] if binary else p
            pp.append(p)
            yy.append(y[te])
        if not pp:
            continue
        p_all = np.concatenate(pp)
        y_all = np.concatenate(yy)
        scores[C] = float((M.binary_logloss_per(p_all, y_all) if binary else M.logloss_per(p_all, y_all)).mean())
        preds[C] = (p_all, y_all)
    if not scores:
        return DEFAULT_C, {"note": "İç CV başarısız; varsayılan C.", "inner_folds": []}, None, None
    best = min(scores, key=scores.get)
    return best, {"cv_logloss": {str(k): v for k, v in scores.items()}, "inner_folds": [int(k) for k in inner]}, \
        preds[best][0], preds[best][1]


@dataclass
class MultiStacker:
    components: list[str]
    C: float = DEFAULT_C
    T: float = 1.0
    model: Any = None
    info: dict = field(default_factory=dict)
    n_train: int = 0
    train_folds: list[int] = field(default_factory=list)

    def fit(self, probs: dict[str, np.ndarray], y: np.ndarray, folds: np.ndarray, grid=C_GRID) -> "MultiStacker":
        X = multi_design(probs, self.components)
        y = np.asarray(y).astype(int)
        folds = np.asarray(folds).astype(int)
        self.C, cv, p_in, y_in = _ts_cv(X, y, folds, grid, binary=False)
        self.T = 1.0
        temp = {"applied": False, "note": "İç CV tahmini yok"}
        if p_in is not None:
            self.T, temp = temperature_if_needed(p_in, y_in)
        self.model = _lr(self.C).fit(X, y)
        self.n_train = int(len(y))
        self.train_folds = sorted(int(f) for f in np.unique(folds))
        self.info = {"cv": cv, "temperature": temp}
        return self

    def predict(self, probs: dict[str, np.ndarray]) -> np.ndarray:
        X = multi_design(probs, self.components)
        return apply_temperature(self.model.predict_proba(X), self.T)

    def predict_X(self, X: np.ndarray) -> np.ndarray:
        return apply_temperature(self.model.predict_proba(X), self.T)

    def pool_weights(self) -> dict[str, float]:
        B = self.model.coef_  # (3 sınıf, 3·C)
        out = {}
        for ci, c in enumerate(self.components):
            vals = []
            for k in range(3):
                col = B[:, 3 * ci + k]
                vals.append(col[k] - col.mean())
            out[c] = float(1.5 * np.mean(vals))
        return out

    def report(self) -> dict[str, Any]:
        w = self.pool_weights()
        pos = {k: max(v, 0.0) for k, v in w.items()}
        tot = sum(pos.values())
        return {
            "method": "Çok sınıflı lojistik stacking" + (" + sıcaklık ölçekleme" if self.T != 1.0 else ""),
            "components": self.components, "C": self.C, "temperature": self.T, "n_train": self.n_train,
            "train_folds": self.train_folds,
            "weights": [{"component": c, "label": COMPONENT_LABELS.get(c, c), "weight": (pos[c] / tot if tot > 0 else None),
                         "pool_coef": w[c]} for c in self.components],
            "coef": self.model.coef_.tolist(), "intercept": self.model.intercept_.tolist(),
            "feature_names": [f"log_{c}_{k}" for c in self.components for k in X12],
            "info": self.info,
        }


@dataclass
class BinaryStacker:
    components: list[str]
    C: float = DEFAULT_C
    T: float = 1.0
    model: Any = None
    info: dict = field(default_factory=dict)
    n_train: int = 0
    train_folds: list[int] = field(default_factory=list)

    def fit(self, probs: dict[str, np.ndarray], y: np.ndarray, folds: np.ndarray, grid=C_GRID) -> "BinaryStacker":
        X = binary_design(probs, self.components)
        y = np.asarray(y).astype(int)
        folds = np.asarray(folds).astype(int)
        self.C, cv, p_in, y_in = _ts_cv(X, y, folds, grid, binary=True)
        self.T = 1.0
        temp = {"applied": False, "note": "İç CV tahmini yok"}
        if p_in is not None:
            self.T, temp = temperature_if_needed(p_in, y_in)
        self.model = _lr(self.C, binary=True).fit(X, y)
        self.n_train = int(len(y))
        self.train_folds = sorted(int(f) for f in np.unique(folds))
        self.info = {"cv": cv, "temperature": temp}
        return self

    def predict(self, probs: dict[str, np.ndarray]) -> np.ndarray:
        X = binary_design(probs, self.components)
        return apply_temperature(self.model.predict_proba(X)[:, 1], self.T)

    def report(self) -> dict[str, Any]:
        coef = self.model.coef_[0]
        pos = np.maximum(coef, 0.0)
        tot = pos.sum()
        return {"method": "İkili lojistik stacking" + (" + sıcaklık ölçekleme" if self.T != 1.0 else ""),
                "components": self.components, "C": self.C, "temperature": self.T, "n_train": self.n_train,
                "train_folds": self.train_folds,
                "weights": [{"component": c, "label": COMPONENT_LABELS.get(c, c),
                             "weight": (float(pos[i] / tot) if tot > 0 else None), "coef": float(coef[i])}
                            for i, c in enumerate(self.components)],
                "intercept": float(self.model.intercept_[0]), "info": self.info}


def probs_from_frame(df: pd.DataFrame, components: list[str], prefix: dict[str, str]) -> dict[str, np.ndarray]:
    """OOS tablosundan bileşen olasılıkları: prefix ör. {'poisson': 'comp_poisson', ...} -> (n, 3)."""
    return {c: df[[f"{prefix[c]}_{k}" for k in X12]].to_numpy(float) for c in components}
