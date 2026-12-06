"""Skor matrisi: Dixon-Coles matrisinin nihai olasılıklara IPF ile uydurulması ve pazar okumaları.

IPF (iteratif oransal uydurma): DC skor matrisi, sırasıyla
  (1) 1X2 bölgeleri (ev > dep., eşit, ev < dep.) → nihai p(H, D, A),
  (2) Alt/Üst 2.5 bölgeleri → nihai p(Üst 2.5),
  (3) KG var/yok bölgeleri → nihai p(KG)
oranlarına ölçeklenir ve bu döngü yakınsayana dek tekrarlanır. Sonuç, kısıtları sağlayan ve DC matrisine
(Kullback-Leibler anlamında) en yakın matristir. Üst 1.5/3.5, beklenen goller ve en olası skorlar bu
uyumlu matristen okunur.
"""
from __future__ import annotations

from typing import Any

import numpy as np

from .dixon_coles import (  # noqa: F401
    MAX_GOALS,
    btts_prob,
    outcome_probs,
    over_prob,
    score_matrix,
)

IPF_MAX_ITER = 200
IPF_TOL = 1e-9


def _masks(g: int) -> dict[str, np.ndarray]:
    i, j = np.indices((g, g))
    return {"H": i > j, "D": i == j, "A": i < j, "O25": (i + j) > 2.5, "U25": (i + j) < 2.5,
            "BY": (i >= 1) & (j >= 1), "BN": (i == 0) | (j == 0)}


def ipf_adjust(m: np.ndarray, p1x2: np.ndarray | None = None, p_over25: np.ndarray | float | None = None,
               p_btts: np.ndarray | float | None = None, max_iter: int = IPF_MAX_ITER,
               tol: float = IPF_TOL) -> tuple[np.ndarray, np.ndarray]:
    """Matrisi (n, G, G) ya da (G, G) hedef marjinallere uydurur. Dönüş: (uyarlanmış matris, en büyük kalan hata).

    Hedefi NaN olan kısıt atlanır. Matris toplamı 1'e normalleştirilir."""
    single = m.ndim == 2
    M = (m[None] if single else m).astype(float).copy()
    n, g, _ = M.shape
    M = np.maximum(M, 1e-15)
    M /= M.sum(axis=(1, 2), keepdims=True)
    mk = _masks(g)
    groups = []
    if p1x2 is not None:
        t = np.atleast_2d(np.asarray(p1x2, dtype=float)).reshape(n, 3)
        groups.append(([mk["H"], mk["D"], mk["A"]], t))
    if p_over25 is not None:
        t = np.broadcast_to(np.asarray(p_over25, dtype=float), (n,))
        groups.append(([mk["O25"], mk["U25"]], np.stack([t, 1.0 - t], axis=1)))
    if p_btts is not None:
        t = np.broadcast_to(np.asarray(p_btts, dtype=float), (n,))
        groups.append(([mk["BY"], mk["BN"]], np.stack([t, 1.0 - t], axis=1)))
    # NaN hedefli satırlarda o grup uygulanmaz. Yakınsama SATIR BAŞINA izlenir: yakınsayan satır dondurulur,
    # böylece bir satırın sonucu aynı partideki diğer satırlardan bağımsızdır.
    def residuals(Mx: np.ndarray, rows: np.ndarray) -> np.ndarray:
        r_ = np.zeros(len(rows))
        for regions, target in groups:
            ok = np.all(np.isfinite(target[rows]), axis=1)
            for r, region in enumerate(regions):
                s = (Mx * region).sum(axis=(1, 2))
                r_ = np.maximum(r_, np.where(ok, np.abs(s - target[rows, r]), 0.0))
        return r_

    resid = residuals(M, np.arange(n)) if groups else np.zeros(n)
    active = np.flatnonzero(resid >= tol)
    for _ in range(max_iter):
        if len(active) == 0:
            break
        A = M[active]
        for regions, target in groups:
            tg_a = target[active]
            ok = np.all(np.isfinite(tg_a), axis=1)
            tgt = np.clip(tg_a, 1e-9, 1.0)
            for r, region in enumerate(regions):
                s = (A * region).sum(axis=(1, 2))
                f = np.where(ok & (s > 0), tgt[:, r] / np.maximum(s, 1e-300), 1.0)
                A = np.where(region[None], A * f[:, None, None], A)
            A /= A.sum(axis=(1, 2), keepdims=True)
        M[active] = A
        ra = residuals(A, active)
        resid[active] = ra
        active = active[ra >= tol]
    return (M[0], resid[0]) if single else (M, resid)


def expected_goals(m: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    m3 = m[None] if m.ndim == 2 else m
    g = m3.shape[1]
    k = np.arange(g)
    eh = (m3.sum(axis=2) * k).sum(axis=1)
    ea = (m3.sum(axis=1) * k).sum(axis=1)
    return (eh[0], ea[0]) if m.ndim == 2 else (eh, ea)


def markets(m: np.ndarray) -> dict[str, float]:
    """Tek matris için pazar olasılıkları (API.md §5 model_a.markets)."""
    return {"over_1_5": float(over_prob(m, 1.5)), "over_2_5": float(over_prob(m, 2.5)),
            "over_3_5": float(over_prob(m, 3.5)), "btts_yes": float(btts_prob(m))}


def top_scores(m: np.ndarray, k: int = 10) -> list[dict[str, Any]]:
    g = m.shape[0]
    flat = np.argsort(m.ravel())[::-1][:k]
    out = []
    for f in flat:
        i, j = divmod(int(f), g)
        out.append({"score": f"{i}-{j}", "home": i, "away": j, "p": float(m[i, j])})
    return out


def display_matrix(m: np.ndarray, size: int = 7, nd: int = 4) -> list[list[float]]:
    """0..size-1 gollük kesit (satır = ev golü). Kesit dışındaki olasılık kütlesi gösterilmez."""
    return [[round(float(v), nd) for v in row] for row in m[:size, :size]]


def summarize(m: np.ndarray) -> dict[str, Any]:
    eh, ea = expected_goals(m)
    return {"probs": outcome_probs(m).tolist(), "markets": markets(m), "expected_goals": [float(eh), float(ea)],
            "top_scores": top_scores(m), "score_matrix": display_matrix(m)}
