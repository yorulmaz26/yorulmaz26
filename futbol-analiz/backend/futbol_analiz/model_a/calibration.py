"""Sıcaklık ölçekleme (çok sınıflı ve ikili) ve kalibrasyon özetleri.

Çok sınıflı: p' = softmax(log p / T). İkili: p' = σ(logit p / T). T > 1 olasılıkları yumuşatır (aşırı güveni
düzeltir), T < 1 keskinleştirir. T, yalnızca verilen (örneklem dışı) tahminlerle log-loss en küçüklenerek bulunur.
"""
from __future__ import annotations

import numpy as np
from scipy.optimize import minimize_scalar

from ..evaluation import metrics as M

EPS = 1e-12
T_BOUNDS = (0.5, 3.0)


def softmax(z: np.ndarray) -> np.ndarray:
    z = z - z.max(axis=1, keepdims=True)
    e = np.exp(z)
    return e / e.sum(axis=1, keepdims=True)


def logit(p: np.ndarray) -> np.ndarray:
    p = np.clip(np.asarray(p, dtype=float), 1e-6, 1 - 1e-6)
    return np.log(p) - np.log1p(-p)


def sigmoid(z: np.ndarray) -> np.ndarray:
    return 1.0 / (1.0 + np.exp(-np.asarray(z, dtype=float)))


def apply_temperature(p: np.ndarray, T: float) -> np.ndarray:
    p = np.asarray(p, dtype=float)
    if T == 1.0:
        return p
    if p.ndim == 1:
        return sigmoid(logit(p) / T)
    return softmax(np.log(np.clip(p, EPS, 1.0)) / T)


def fit_temperature(p: np.ndarray, y: np.ndarray) -> float:
    p = np.asarray(p, dtype=float)
    y = np.asarray(y).astype(int)
    if p.ndim == 1:
        f = lambda T: float(M.binary_logloss_per(apply_temperature(p, T), y).mean())  # noqa: E731
    else:
        f = lambda T: float(M.logloss_per(apply_temperature(p, T), y).mean())  # noqa: E731
    r = minimize_scalar(f, bounds=T_BOUNDS, method="bounded", options={"xatol": 1e-4})
    return float(r.x)


def temperature_if_needed(p: np.ndarray, y: np.ndarray, min_gain: float = 5e-4) -> tuple[float, dict]:
    """T'yi uydurur; log-loss kazancı `min_gain`'den küçükse T = 1 (ölçekleme uygulanmaz)."""
    p = np.asarray(p, dtype=float)
    y = np.asarray(y).astype(int)
    ll = (M.binary_logloss_per if p.ndim == 1 else M.logloss_per)
    base = float(ll(p, y).mean())
    T = fit_temperature(p, y)
    new = float(ll(apply_temperature(p, T), y).mean())
    used = (base - new) >= min_gain
    return (T if used else 1.0), {"T_fit": T, "logloss_before": base, "logloss_after": new,
                                  "applied": bool(used), "n": int(len(y))}


def calibration_table(p: np.ndarray, y: np.ndarray, labels=("home", "draw", "away"), n_bins: int = 10) -> list[dict]:
    p = np.asarray(p, dtype=float)
    y = np.asarray(y).astype(int)
    if p.ndim == 1:
        return [{"outcome": labels[0], "bins": M.reliability(p, y == 1, n_bins=n_bins)}]
    return [{"outcome": labels[k], "bins": M.reliability(p[:, k], y == k, n_bins=n_bins)} for k in range(p.shape[1])]
