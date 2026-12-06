"""Olasılık kalitesi ölçüleri (ortak). Sonuç kodlaması: 0=ev, 1=beraberlik, 2=deplasman.

Tüm fonksiyonlar numpy dizileri alır; `p` biçimi (n, k), `y` biçimi (n,) tamsayı.
"""
from __future__ import annotations

import numpy as np
from scipy import stats

EPS = 1e-12


def _check(p: np.ndarray, y: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    p = np.asarray(p, dtype=float)
    y = np.asarray(y).astype(int)
    if p.ndim != 2 or p.shape[0] != y.shape[0]:
        raise ValueError("p (n,k) ve y (n,) uyumsuz")
    return p, y


def onehot(y: np.ndarray, k: int) -> np.ndarray:
    out = np.zeros((len(y), k))
    out[np.arange(len(y)), np.asarray(y).astype(int)] = 1.0
    return out


def logloss_per(p: np.ndarray, y: np.ndarray) -> np.ndarray:
    p, y = _check(p, y)
    return -np.log(np.clip(p[np.arange(len(y)), y], EPS, 1.0))


def brier_per(p: np.ndarray, y: np.ndarray) -> np.ndarray:
    """Çok sınıflı Brier (sınıflar üzerinden toplam; 1X2 için 0–2 aralığı)."""
    p, y = _check(p, y)
    return ((p - onehot(y, p.shape[1])) ** 2).sum(axis=1)


def rps_per(p: np.ndarray, y: np.ndarray) -> np.ndarray:
    """Sıralı olasılık skoru (Ranked Probability Score), 1X2 sıralı kabul edilir (ev < beraberlik < dep.)."""
    p, y = _check(p, y)
    k = p.shape[1]
    cp = np.cumsum(p, axis=1)[:, :-1]
    co = np.cumsum(onehot(y, k), axis=1)[:, :-1]
    return ((cp - co) ** 2).sum(axis=1) / (k - 1)


def binary_logloss_per(p: np.ndarray, y: np.ndarray) -> np.ndarray:
    p = np.clip(np.asarray(p, dtype=float), EPS, 1 - EPS)
    y = np.asarray(y).astype(float)
    return -(y * np.log(p) + (1 - y) * np.log(1 - p))


def binary_brier_per(p: np.ndarray, y: np.ndarray) -> np.ndarray:
    return (np.asarray(p, dtype=float) - np.asarray(y, dtype=float)) ** 2


def summary(p: np.ndarray, y: np.ndarray) -> dict[str, float]:
    p, y = _check(p, y)
    return {
        "n": int(len(y)),
        "brier": float(brier_per(p, y).mean()),
        "logloss": float(logloss_per(p, y).mean()),
        "rps": float(rps_per(p, y).mean()) if p.shape[1] > 2 else float("nan"),
        "accuracy": float((p.argmax(axis=1) == y).mean()),
        "ece": float(ece(p, y)),
    }


def binary_summary(p: np.ndarray, y: np.ndarray) -> dict[str, float]:
    p = np.asarray(p, dtype=float)
    y = np.asarray(y).astype(int)
    return {
        "n": int(len(y)),
        "brier": float(binary_brier_per(p, y).mean()),
        "logloss": float(binary_logloss_per(p, y).mean()),
        "accuracy": float(((p >= 0.5).astype(int) == y).mean()),
        "ece": float(ece(np.c_[1 - p, p], y)),
    }


def wilson(k: float, n: float, z: float = 1.959963984540054) -> tuple[float, float]:
    if n <= 0:
        return (float("nan"), float("nan"))
    ph = k / n
    den = 1 + z * z / n
    c = (ph + z * z / (2 * n)) / den
    h = z * np.sqrt(ph * (1 - ph) / n + z * z / (4 * n * n)) / den
    return (float(max(0.0, c - h)), float(min(1.0, c + h)))


def reliability(p_col: np.ndarray, hit: np.ndarray, n_bins: int = 10, strategy: str = "uniform",
                min_count: int = 1) -> list[dict[str, float]]:
    """Tek bir sonuç için güvenilirlik eğrisi kovaları (Wilson %95 GA ile)."""
    p_col = np.asarray(p_col, dtype=float)
    hit = np.asarray(hit).astype(float)
    if strategy == "quantile":
        edges = np.unique(np.quantile(p_col, np.linspace(0, 1, n_bins + 1)))
    else:
        edges = np.linspace(0, 1, n_bins + 1)
    idx = np.clip(np.searchsorted(edges, p_col, side="right") - 1, 0, len(edges) - 2)
    out = []
    for b in range(len(edges) - 1):
        m = idx == b
        n = int(m.sum())
        if n < min_count:
            continue
        k = float(hit[m].sum())
        lo, hi = wilson(k, n)
        out.append({"lo": float(edges[b]), "hi": float(edges[b + 1]), "n": n,
                    "mean_pred": float(p_col[m].mean()), "obs": k / n, "ci": [lo, hi]})
    return out


def ece(p: np.ndarray, y: np.ndarray, n_bins: int = 10) -> float:
    """Beklenen kalibrasyon hatası (sınıf başına ortalama, eşit genişlikli kovalar)."""
    p = np.asarray(p, dtype=float)
    y = np.asarray(y).astype(int)
    total = 0.0
    for c in range(p.shape[1]):
        bins = reliability(p[:, c], (y == c), n_bins=n_bins)
        total += sum(b["n"] * abs(b["mean_pred"] - b["obs"]) for b in bins) / max(len(y), 1)
    return total / p.shape[1]


def paired_bootstrap(loss_a: np.ndarray, loss_b: np.ndarray, groups: np.ndarray | None = None,
                     n_boot: int = 2000, seed: int = 0) -> dict[str, float]:
    """Eşleşik kayıp farkı (a − b) için blok bootstrap GA ve Diebold–Mariano tipi test.

    groups: blok kimlikleri (ör. lig+hafta); verilmezse gözlem başına bootstrap.
    Negatif fark = a daha iyi (kayıp daha düşük).
    """
    d = np.asarray(loss_a, dtype=float) - np.asarray(loss_b, dtype=float)
    rng = np.random.default_rng(seed)
    if groups is None:
        groups = np.arange(len(d))
    uniq, inv = np.unique(groups, return_inverse=True)
    g_sum = np.bincount(inv, weights=d)
    g_n = np.bincount(inv)
    G = len(uniq)
    boots = np.empty(n_boot)
    for i in range(n_boot):
        pick = rng.integers(0, G, G)
        boots[i] = g_sum[pick].sum() / g_n[pick].sum()
    mean = float(d.mean())
    se = float(boots.std(ddof=1))
    z = mean / se if se > 0 else 0.0
    return {
        "diff": mean,
        "ci": [float(np.quantile(boots, 0.025)), float(np.quantile(boots, 0.975))],
        "se": se,
        "z": float(z),
        "p_value": float(2 * stats.norm.sf(abs(z))),
        "n": int(len(d)),
        "n_blocks": int(G),
    }
