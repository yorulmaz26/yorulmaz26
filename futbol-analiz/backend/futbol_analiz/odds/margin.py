"""Marj (overround) ve marjdan arındırma yöntemleri.

Girdi: ondalık oranlar, biçim (n, k) (k = 2 veya 3; tek satır için (k,) da kabul edilir).
Çıktı: (n, k) marjsız olasılıklar. Geçersiz satırlar (NaN, oran <= 1) NaN döner.

Yöntemler (π_i = 1/o_i, β = Σ π_i):
* multiplicative (çarpımsal / basit normalleştirme): p_i = π_i / β
* additive (toplamsal): p_i = π_i − (β − 1)/k  (negatif çıkarsa küçük pozitif değere kırpılıp normalleştirilir)
* shin: Shin (1993) içeriden bilgi modeli; p_i = [√(z² + 4(1−z)π_i²/β) − z] / (2(1−z)), Σ p_i = 1 olacak
  biçimde z sayısal çözülür (ikiye bölme).
* power (güç): p_i = π_i^κ, Σ π_i^κ = 1 olacak biçimde κ çözülür.
* odds_ratio: π_i/(1−π_i) = c · p_i/(1−p_i) (Cheung 2015); p_i = π_i / (c(1−π_i) + π_i), c çözülür.

Tüm çözücüler satır bazında vektörleştirilmiş ikiye bölme kullanır.
"""
from __future__ import annotations

from collections.abc import Callable

import numpy as np

METHODS: tuple[str, ...] = ("multiplicative", "additive", "shin", "power", "odds_ratio")
METHOD_LABELS = {
    "multiplicative": "Çarpımsal (normalleştirme)",
    "additive": "Toplamsal",
    "shin": "Shin",
    "power": "Güç (power)",
    "odds_ratio": "Odds-ratio",
}
_MIN_P = 1e-6


def _as2d(odds) -> tuple[np.ndarray, bool]:
    a = np.asarray(odds, dtype=float)
    single = a.ndim == 1
    if single:
        a = a[None, :]
    if a.ndim != 2 or a.shape[1] < 2:
        raise ValueError("oranlar (n, k) biçiminde olmalı, k >= 2")
    return a, single


def _ret(x: np.ndarray, single: bool) -> np.ndarray:
    return x[0] if single else x


def valid_rows(odds) -> np.ndarray:
    a, _ = _as2d(odds)
    with np.errstate(invalid="ignore"):
        return np.all(np.isfinite(a) & (a > 1.0), axis=1)


def implied(odds) -> np.ndarray:
    """Marjlı ima edilen olasılıklar 1/o (geçersiz satırlar NaN)."""
    a, single = _as2d(odds)
    ok = valid_rows(a)
    out = np.full(a.shape, np.nan)
    out[ok] = 1.0 / a[ok]
    return _ret(out, single)


def overround(odds) -> np.ndarray:
    """Σ 1/o − 1 (satır başına)."""
    a, single = _as2d(odds)
    pi = implied(a)
    out = pi.sum(axis=1) - 1.0
    return out[0] if single else out


def _bisect(f: Callable[[np.ndarray], np.ndarray], lo: np.ndarray, hi: np.ndarray,
            n_iter: int = 80) -> tuple[np.ndarray, np.ndarray]:
    """f(x) azalan; f(lo) >= 0 >= f(hi) olan satırlarda kök. (kök, bulundu_mu)."""
    lo = lo.astype(float).copy()
    hi = hi.astype(float).copy()
    flo = f(lo)
    fhi = f(hi)
    ok = np.isfinite(flo) & np.isfinite(fhi) & (flo >= 0) & (fhi <= 0)
    for _ in range(n_iter):
        mid = 0.5 * (lo + hi)
        fm = f(mid)
        pos = fm > 0
        lo = np.where(pos, mid, lo)
        hi = np.where(pos, hi, mid)
    return 0.5 * (lo + hi), ok


def multiplicative(odds) -> np.ndarray:
    a, single = _as2d(odds)
    pi = implied(a)
    return _ret(pi / pi.sum(axis=1, keepdims=True), single)


def additive(odds) -> np.ndarray:
    a, single = _as2d(odds)
    pi = implied(a)
    k = pi.shape[1]
    p = pi - (pi.sum(axis=1, keepdims=True) - 1.0) / k
    p = np.where(np.isfinite(p), np.maximum(p, _MIN_P), np.nan)
    return _ret(p / p.sum(axis=1, keepdims=True), single)


def _shin_p(pi: np.ndarray, beta: np.ndarray, z: np.ndarray) -> np.ndarray:
    z = z[:, None]
    return (np.sqrt(z * z + 4.0 * (1.0 - z) * pi * pi / beta[:, None]) - z) / (2.0 * (1.0 - z))


def shin_z(odds) -> np.ndarray:
    """Shin içeriden bilgi oranı z (satır başına; çözümsüz satırlar NaN)."""
    a, single = _as2d(odds)
    pi = implied(a)
    ok = np.all(np.isfinite(pi), axis=1)
    z = np.full(len(a), np.nan)
    if ok.any():
        p_ok = pi[ok]
        beta = p_ok.sum(axis=1)

        def f(zz: np.ndarray) -> np.ndarray:
            return _shin_p(p_ok, beta, zz).sum(axis=1) - 1.0

        n = len(p_ok)
        root, found = _bisect(f, np.full(n, -0.99), np.full(n, 0.99))
        zz = np.where(found, root, np.nan)
        z[ok] = zz
    return z[0] if single else z


def shin(odds) -> np.ndarray:
    a, single = _as2d(odds)
    pi = implied(a)
    z = shin_z(a)
    out = np.full(a.shape, np.nan)
    ok = np.isfinite(z)
    if ok.any():
        p = _shin_p(pi[ok], pi[ok].sum(axis=1), z[ok])
        out[ok] = p / p.sum(axis=1, keepdims=True)
    # çözüm bulunamayan geçerli satırlar: çarpımsala düş
    bad = ~ok & np.all(np.isfinite(pi), axis=1)
    if bad.any():
        out[bad] = pi[bad] / pi[bad].sum(axis=1, keepdims=True)
    return _ret(out, single)


def power_k(odds) -> np.ndarray:
    a, single = _as2d(odds)
    pi = implied(a)
    ok = np.all(np.isfinite(pi), axis=1)
    out = np.full(len(a), np.nan)
    if ok.any():
        lp = np.log(pi[ok])

        def f(logk: np.ndarray) -> np.ndarray:
            return np.exp(lp * np.exp(logk)[:, None]).sum(axis=1) - 1.0

        n = int(ok.sum())
        root, found = _bisect(f, np.full(n, np.log(0.05)), np.full(n, np.log(20.0)))
        out[ok] = np.where(found, np.exp(root), np.nan)
    return out[0] if single else out


def power(odds) -> np.ndarray:
    a, single = _as2d(odds)
    pi = implied(a)
    kk = power_k(a)
    out = np.full(a.shape, np.nan)
    ok = np.isfinite(kk)
    if ok.any():
        p = pi[ok] ** kk[ok, None]
        out[ok] = p / p.sum(axis=1, keepdims=True)
    bad = ~ok & np.all(np.isfinite(pi), axis=1)
    if bad.any():
        out[bad] = pi[bad] / pi[bad].sum(axis=1, keepdims=True)
    return _ret(out, single)


def odds_ratio_c(odds) -> np.ndarray:
    a, single = _as2d(odds)
    pi = implied(a)
    ok = np.all(np.isfinite(pi), axis=1) & np.all(pi < 1.0, axis=1)
    out = np.full(len(a), np.nan)
    if ok.any():
        p_ok = pi[ok]

        def f(logc: np.ndarray) -> np.ndarray:
            c = np.exp(logc)[:, None]
            return (p_ok / (c * (1.0 - p_ok) + p_ok)).sum(axis=1) - 1.0

        n = int(ok.sum())
        root, found = _bisect(f, np.full(n, np.log(0.05)), np.full(n, np.log(20.0)))
        out[ok] = np.where(found, np.exp(root), np.nan)
    return out[0] if single else out


def odds_ratio(odds) -> np.ndarray:
    a, single = _as2d(odds)
    pi = implied(a)
    c = odds_ratio_c(a)
    out = np.full(a.shape, np.nan)
    ok = np.isfinite(c)
    if ok.any():
        p = pi[ok] / (c[ok, None] * (1.0 - pi[ok]) + pi[ok])
        out[ok] = p / p.sum(axis=1, keepdims=True)
    bad = ~ok & np.all(np.isfinite(pi), axis=1)
    if bad.any():
        out[bad] = pi[bad] / pi[bad].sum(axis=1, keepdims=True)
    return _ret(out, single)


_FUNCS: dict[str, Callable[[np.ndarray], np.ndarray]] = {
    "multiplicative": multiplicative,
    "additive": additive,
    "shin": shin,
    "power": power,
    "odds_ratio": odds_ratio,
}


def devig(odds, method: str = "multiplicative") -> np.ndarray:
    """Seçilen yöntemle marjsız olasılıklar."""
    if method not in _FUNCS:
        raise ValueError(f"bilinmeyen yöntem: {method}")
    return _FUNCS[method](odds)


def devig_all(odds) -> dict[str, np.ndarray]:
    return {m: devig(odds, m) for m in METHODS}
