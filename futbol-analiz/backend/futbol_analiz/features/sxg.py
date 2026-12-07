"""Şut tabanlı gol beklentisi (sxG) — gerçek xG DEĞİLDİR.

Model: takım-maç gözlemi başına Poisson GLM (log bağlantı)
    E[gol] = exp(b0 + b1·log(1+isabetli şut) + b2·log(1+isabetsiz şut)),   isabetsiz = şut − isabetli şut.
(log(1+·) dönüşümü, çok şutlu maçlarda üstel patlamayı önler; 2005–2007 verisinde doğrusal biçime göre
 daha düşük örneklem dışı sapma verdi — bkz. `compare_designs`.)

Zaman içinde nokta: katman Y'deki bir maçın sxG'si, yalnızca Y-07-01'den ÖNCE oynanmış maçlarla uydurulan
katsayılarla hesaplanır. Böylece katman Y'deki bir hedef maçın form pencerelerinde kullanılan her sxG değeri
hedef tarihten önceki veriyle üretilmiş katsayılara dayanır. İlk katmanda (önceki veri yok) sxG = NaN.

Gerçek xG (h_xg/a_xg; football-data yalnızca bazı lig/sezon dosyalarında verir — bu sürüm yazılırken yalnızca 2026/27
dosyalarında vardı) varsa o maçta gerçek değer kullanılır; hangi maçta olduğu yalnızca veriden okunur (sezon sabit
yazılmaz).
`xg_kind`: 'gercek' | 'sut_tabanli' | 'yok' (şut istatistiği yoksa, ör. ek ligler).
"""
from __future__ import annotations

import numpy as np
import pandas as pd

from .common import fold_of, fold_start, played_mask

MIN_OBS = 500


def design(shots: np.ndarray, sot: np.ndarray, kind: str = "log") -> np.ndarray:
    shots = np.asarray(shots, float)
    sot = np.asarray(sot, float)
    off = np.maximum(shots - sot, 0.0)
    if kind == "linear":
        return np.column_stack([np.ones_like(sot), sot, off])
    return np.column_stack([np.ones_like(sot), np.log1p(np.maximum(sot, 0.0)), np.log1p(off)])


def fit_poisson_glm(X: np.ndarray, y: np.ndarray, max_iter: int = 50, tol: float = 1e-10) -> np.ndarray:
    """Log bağlantılı Poisson GLM, Newton–Raphson (IRLS)."""
    beta = np.zeros(X.shape[1])
    beta[0] = np.log(max(y.mean(), 1e-6))
    for _ in range(max_iter):
        eta = np.clip(X @ beta, -20, 5)
        mu = np.exp(eta)
        grad = X.T @ (y - mu)
        hess = (X * mu[:, None]).T @ X + 1e-8 * np.eye(X.shape[1])
        step = np.linalg.solve(hess, grad)
        beta = beta + step
        if np.max(np.abs(step)) < tol:
            break
    return beta


def _team_obs(df: pd.DataFrame) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """(gol, şut, isabetli şut, tarih) takım-maç gözlemleri; istatistiği olmayanlar atılır."""
    g = np.concatenate([df["fthg"].to_numpy(float), df["ftag"].to_numpy(float)])
    sh = np.concatenate([df["h_shots"].to_numpy(float), df["a_shots"].to_numpy(float)])
    so = np.concatenate([df["h_sot"].to_numpy(float), df["a_sot"].to_numpy(float)])
    d = np.concatenate([df["match_date"].to_numpy(), df["match_date"].to_numpy()])
    ok = ~(np.isnan(g) | np.isnan(sh) | np.isnan(so)) & (sh >= so)
    return g[ok], sh[ok], so[ok], d[ok]


def sxg_coefficients(df: pd.DataFrame, folds: list[int] | np.ndarray, kind: str = "log") -> dict[int, np.ndarray | None]:
    """Her katman için katsayılar (yalnızca katman başlangıcından önce oynanmış maçlarla)."""
    played = df[played_mask(df)]
    g, sh, so, d = _team_obs(played)
    order = np.argsort(d, kind="mergesort")
    g, sh, so, d = g[order], sh[order], so[order], d[order]
    X = design(sh, so, kind)
    out: dict[int, np.ndarray | None] = {}
    for f in sorted({int(x) for x in folds}):
        k = np.searchsorted(d, np.datetime64(fold_start(f)), side="left")
        out[f] = fit_poisson_glm(X[:k], g[:k]) if k >= MIN_OBS else None
    return out


def match_xg(df: pd.DataFrame, kind: str = "log") -> pd.DataFrame:
    """Maç başına xG değerleri (maç SONRASI değerler; yalnızca sonraki maçların form pencerelerinde kullanılır).

    Çıktı: match_id, fold, h_xgv, a_xgv, xg_kind, xg_real (bool)
    """
    folds = fold_of(df["match_date"])
    coefs = sxg_coefficients(df, np.unique(folds), kind)
    n = len(df)
    hx = np.full(n, np.nan)
    ax = np.full(n, np.nan)
    hs, hso = df["h_shots"].to_numpy(float), df["h_sot"].to_numpy(float)
    as_, aso = df["a_shots"].to_numpy(float), df["a_sot"].to_numpy(float)
    played = played_mask(df)
    for f, beta in coefs.items():
        if beta is None:
            continue
        m = (folds == f) & played
        if not m.any():
            continue
        hx[m] = np.exp(np.clip(design(hs[m], hso[m], kind) @ beta, -20, 5))
        ax[m] = np.exp(np.clip(design(as_[m], aso[m], kind) @ beta, -20, 5))
    bad_h = np.isnan(hs) | np.isnan(hso) | (hs < hso)
    bad_a = np.isnan(as_) | np.isnan(aso) | (as_ < aso)
    hx[bad_h | bad_a] = np.nan
    ax[bad_h | bad_a] = np.nan
    real_h, real_a = df["h_xg"].to_numpy(float), df["a_xg"].to_numpy(float)
    real = ~np.isnan(real_h) & ~np.isnan(real_a) & played
    hx = np.where(real, real_h, hx)
    ax = np.where(real, real_a, ax)
    kind_lbl = np.where(real, "gercek", np.where(np.isnan(hx), "yok", "sut_tabanli"))
    return pd.DataFrame({"match_id": df["match_id"].to_numpy(), "fold": folds, "h_xgv": hx, "a_xgv": ax,
                         "xg_kind": kind_lbl, "xg_real": real})


def compare_designs(df: pd.DataFrame, train_end: str = "2007-07-01", test_end: str = "2008-07-01") -> dict:
    """Doğrusal ve log(1+·) tasarımlarını örneklem dışı Poisson sapmasıyla karşılaştırır (rapor için)."""
    played = df[played_mask(df)]
    g, sh, so, d = _team_obs(played)
    tr = d < np.datetime64(pd.Timestamp(train_end))
    te = (~tr) & (d < np.datetime64(pd.Timestamp(test_end)))
    res = {}
    for kind in ("linear", "log"):
        X = design(sh, so, kind)
        b = fit_poisson_glm(X[tr], g[tr])
        mu = np.exp(np.clip(X[te] @ b, -20, 5))
        y = g[te]
        with np.errstate(divide="ignore", invalid="ignore"):
            dev = 2 * np.sum(np.where(y > 0, y * np.log(y / mu), 0.0) - (y - mu))
        res[kind] = {"coef": b.tolist(), "deviance_per_obs": float(dev / max(te.sum(), 1)),
                     "n_train": int(tr.sum()), "n_test": int(te.sum())}
    return res
