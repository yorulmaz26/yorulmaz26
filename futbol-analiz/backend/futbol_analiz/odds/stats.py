"""İstatistiksel yardımcılar: Wilson GA, Poisson-binom testleri, çoklu test düzeltmeleri,
ki-kare uyum, Cochran Q / heterojenlik ve bootstrap.

Poisson-binom testi: n bağımsız Bernoulli denemesi, her birinin olasılığı p_i (maçın kendi marjsız
olasılığı). Gözlenen başarı sayısı O, beklenen E = Σ p_i, varyans V = Σ p_i(1 − p_i).
Normal yaklaşım: z = (O − E)/√V. Beklenen sayı küçükse (E < 10 veya n − E < 10) yaklaşımsız p değeri
hesaplanır: varsayılan `small_method="mc"` Monte Carlo simülasyonu; `"exact"` ise Poisson-binom dağılımının
kesilmiş dinamik programlama ile kesin hesabı (MC gürültüsü ve 1/(n_sim+1) tabanı olmadan).
"""
from __future__ import annotations

from collections.abc import Callable

import numpy as np
from scipy import stats as st

Z95 = 1.959963984540054


# ----------------------------------------------------------------------------- güven aralıkları

def wilson_ci(k, n, z: float = Z95) -> tuple[np.ndarray, np.ndarray]:
    """Vektörleştirilmiş Wilson skor aralığı. n <= 0 olan yerlerde NaN."""
    k = np.asarray(k, dtype=float)
    n = np.asarray(n, dtype=float)
    with np.errstate(invalid="ignore", divide="ignore"):
        ph = np.where(n > 0, k / n, np.nan)
        den = 1 + z * z / n
        c = (ph + z * z / (2 * n)) / den
        h = z * np.sqrt(ph * (1 - ph) / n + z * z / (4 * n * n)) / den
        lo = np.where(n > 0, np.maximum(0.0, c - h), np.nan)
        hi = np.where(n > 0, np.minimum(1.0, c + h), np.nan)
    return lo, hi


def dirichlet_ci(alpha_vec: np.ndarray, level: float = 0.95) -> tuple[np.ndarray, np.ndarray]:
    """Dirichlet(α) marjinallerinin (Beta(α_j, α0 − α_j)) eşit kuyruklu aralığı. α biçimi (n, k)."""
    a = np.asarray(alpha_vec, dtype=float)
    a0 = a.sum(axis=-1, keepdims=True)
    lo_q = (1 - level) / 2
    with np.errstate(invalid="ignore"):
        lo = st.beta.ppf(lo_q, a, a0 - a)
        hi = st.beta.ppf(1 - lo_q, a, a0 - a)
    return lo, hi


# ----------------------------------------------------------------------------- Poisson-binom

def poisson_binomial_pmf(p: np.ndarray) -> np.ndarray:
    """Kesin Poisson-binom olasılık kütlesi (dinamik programlama, O(n²))."""
    p = np.asarray(p, dtype=float)
    pmf = np.zeros(len(p) + 1)
    pmf[0] = 1.0
    for i, pi in enumerate(p):
        pmf[1:i + 2] = pmf[1:i + 2] * (1 - pi) + pmf[0:i + 1] * pi
        pmf[0] *= (1 - pi)
    return pmf


def _p_from_z(z: np.ndarray, alternative: str) -> np.ndarray:
    if alternative == "greater":
        return st.norm.sf(z)
    if alternative == "less":
        return st.norm.cdf(z)
    return 2 * st.norm.sf(np.abs(z))


def poisson_binomial_mc(p: np.ndarray, observed: float, alternative: str = "two-sided",
                        n_sim: int = 20000, seed: int = 0) -> float:
    """Monte Carlo kesin test p değeri (iki yönlü: |O − E| en az gözlenen kadar uç)."""
    p = np.asarray(p, dtype=float)
    rng = np.random.default_rng(seed)
    e = p.sum()
    sims = np.empty(n_sim)
    chunk = max(1, int(2_000_000 // max(len(p), 1)))
    done = 0
    while done < n_sim:
        m = min(chunk, n_sim - done)
        sims[done:done + m] = (rng.random((m, len(p))) < p).sum(axis=1)
        done += m
    if alternative == "greater":
        cnt = (sims >= observed - 1e-9).sum()
    elif alternative == "less":
        cnt = (sims <= observed + 1e-9).sum()
    else:
        cnt = (np.abs(sims - e) >= abs(observed - e) - 1e-9).sum()
    return float((cnt + 1) / (n_sim + 1))


def poisson_binomial_exact(p: np.ndarray, observed: float, alternative: str = "two-sided") -> float:
    """Kesin Poisson-binom p değeri (kesilmiş DP). Beklenen küçükse hızlıdır; n − E küçükse tümleyen
    (başarısızlık sayısı) üzerinden hesaplanır. İki yönlü: P(|X − E| >= |O − E|)."""
    p = np.asarray(p, dtype=float)
    n = len(p)
    o = float(observed)
    e = float(p.sum())
    if n == 0:
        return float("nan")
    if n - e < e:  # tümleyen: başarısızlıklar
        p = 1.0 - p
        o = n - o
        e = n - e
        alternative = {"greater": "less", "less": "greater"}.get(alternative, alternative)
    d = abs(o - e)
    if alternative == "greater":
        top = int(np.ceil(o - 1e-9))
    elif alternative == "less":
        top = int(np.floor(o + 1e-9))
    else:
        top = int(np.ceil(e + d - 1e-9))
    sd = float(np.sqrt(max((p * (1 - p)).sum(), 1e-12)))
    K = int(min(n, max(top + 1, e + 12 * sd + 30)))
    pmf = np.zeros(K + 1)
    pmf[0] = 1.0
    for pi in p:
        pmf[1:] = pmf[1:] * (1 - pi) + pmf[:-1] * pi
        pmf[0] *= (1 - pi)
    cdf = np.cumsum(pmf)

    def cdf_at(x: int) -> float:
        if x < 0:
            return 0.0
        if x >= K:
            return 1.0
        return float(min(cdf[x], 1.0))

    if alternative == "greater":
        pv = 1.0 - cdf_at(top - 1)
    elif alternative == "less":
        pv = cdf_at(top)
    else:
        lo = int(np.floor(e - d + 1e-9))
        hi = int(np.ceil(e + d - 1e-9))
        pv = cdf_at(lo) + (1.0 - cdf_at(hi - 1))
        if d < 1e-9:
            pv = 1.0
    return float(min(max(pv, 0.0), 1.0))


def _small_p(p: np.ndarray, o: float, alternative: str, small_method: str, n_sim: int, seed: int) -> float:
    if small_method == "exact":
        return poisson_binomial_exact(p, o, alternative)
    return poisson_binomial_mc(p, o, alternative, n_sim=n_sim, seed=seed)


def pb_test(p: np.ndarray, hits: np.ndarray, alternative: str = "two-sided", small_expected: float = 10.0,
            n_sim: int = 20000, seed: int = 0, small_method: str = "mc") -> dict:
    """Tek grup için Poisson-binom testi."""
    p = np.asarray(p, dtype=float)
    hits = np.asarray(hits, dtype=float)
    ok = np.isfinite(p) & np.isfinite(hits)
    p, hits = p[ok], hits[ok]
    n = len(p)
    o = float(hits.sum())
    e = float(p.sum())
    v = float((p * (1 - p)).sum())
    if n == 0 or v <= 0:
        return {"n": n, "observed": o, "expected": e, "var": v, "z": float("nan"), "p_value": float("nan"),
                "method": "yok"}
    z = (o - e) / np.sqrt(v)
    if e < small_expected or (n - e) < small_expected:
        pv = _small_p(p, o, alternative, small_method, n_sim, seed)
        method = "monte_carlo" if small_method == "mc" else "kesin"
    else:
        pv = float(_p_from_z(np.array([z]), alternative)[0])
        method = "normal"
    return {"n": n, "observed": o, "expected": e, "var": v, "z": float(z), "p_value": pv, "method": method}


def pb_test_grouped(group: np.ndarray, p: np.ndarray, hits: np.ndarray, alternative="two-sided",
                    small_expected: float = 10.0, min_n: int = 1, n_sim: int = 20000,
                    seed: int = 0, small_method: str = "mc") -> dict[str, np.ndarray]:
    """Grup başına Poisson-binom testi (vektörleştirilmiş). group: 0..G-1 tamsayı (−1 = dışarıda).

    alternative: "two-sided" | "greater" | "less" ya da grup başına bu değerlerin dizisi (G,).
    Dönüş: n, observed, expected, var, z, p_value, mc (bool: küçük-örnek yöntemi kullanıldı mı) dizileri (G,).
    """
    group = np.asarray(group)
    p = np.asarray(p, dtype=float)
    hits = np.asarray(hits, dtype=float)
    ok = (group >= 0) & np.isfinite(p) & np.isfinite(hits)
    g = group[ok].astype(int)
    G = int(group.max()) + 1 if len(group) and group.max() >= 0 else 0
    n = np.bincount(g, minlength=G).astype(float)
    o = np.bincount(g, weights=hits[ok], minlength=G)
    e = np.bincount(g, weights=p[ok], minlength=G)
    v = np.bincount(g, weights=p[ok] * (1 - p[ok]), minlength=G)
    with np.errstate(invalid="ignore", divide="ignore"):
        z = np.where(v > 0, (o - e) / np.sqrt(v), np.nan)
    if isinstance(alternative, str):
        alt = np.full(G, alternative, dtype=object)
    else:
        alt = np.asarray(alternative, dtype=object)
    pv = np.full(G, np.nan)
    for a in ("two-sided", "greater", "less"):
        sel = alt == a
        if sel.any():
            pv[sel] = _p_from_z(z[sel], a)
    mc = np.zeros(G, dtype=bool)
    small = (n >= min_n) & ((e < small_expected) | ((n - e) < small_expected)) & (v > 0)
    if small.any():
        idx = np.where(small)[0]
        pos = np.where(ok)[0]
        order = np.argsort(g, kind="stable")
        starts = np.searchsorted(g[order], idx, side="left")
        ends = np.searchsorted(g[order], idx, side="right")
        for j, gi in enumerate(idx):
            rows = pos[order[starts[j]:ends[j]]]
            pv[gi] = _small_p(p[rows], o[gi], str(alt[gi]), small_method, n_sim, seed + int(gi))
            mc[gi] = True
    return {"n": n, "observed": o, "expected": e, "var": v, "z": z, "p_value": pv, "mc": mc}


# ----------------------------------------------------------------------------- çoklu test

def bh(pvals) -> np.ndarray:
    """Benjamini–Hochberg q değerleri (NaN'lar korunur, aileye girmez)."""
    p = np.asarray(pvals, dtype=float)
    q = np.full(p.shape, np.nan)
    ok = np.isfinite(p)
    m = int(ok.sum())
    if m == 0:
        return q
    pv = p[ok]
    order = np.argsort(pv)
    ranked = pv[order] * m / np.arange(1, m + 1)
    ranked = np.minimum.accumulate(ranked[::-1])[::-1]
    out = np.empty(m)
    out[order] = np.minimum(ranked, 1.0)
    q[ok] = out
    return q


def bonferroni(pvals) -> np.ndarray:
    p = np.asarray(pvals, dtype=float)
    m = int(np.isfinite(p).sum())
    return np.where(np.isfinite(p), np.minimum(p * max(m, 1), 1.0), np.nan)


def holm(pvals) -> np.ndarray:
    p = np.asarray(pvals, dtype=float)
    out = np.full(p.shape, np.nan)
    ok = np.isfinite(p)
    m = int(ok.sum())
    if m == 0:
        return out
    pv = p[ok]
    order = np.argsort(pv)
    adj = pv[order] * (m - np.arange(m))
    adj = np.minimum(np.maximum.accumulate(adj), 1.0)
    res = np.empty(m)
    res[order] = adj
    out[ok] = res
    return out


# ----------------------------------------------------------------------------- uyum / heterojenlik

def chi2_gof(observed, expected, ddof: int = 0) -> dict:
    """Ki-kare uyum testi: Σ (O − E)²/E, sd = (hücre sayısı − 1 − ddof)."""
    o = np.asarray(observed, dtype=float)
    e = np.asarray(expected, dtype=float)
    ok = np.isfinite(o) & np.isfinite(e) & (e > 0)
    stat = float(((o[ok] - e[ok]) ** 2 / e[ok]).sum())
    df = int(ok.sum()) - 1 - ddof
    p = float(st.chi2.sf(stat, df)) if df > 0 else float("nan")
    return {"statistic": stat, "df": df, "p_value": p}


def chi2_from_z(z) -> dict:
    """Bağımsız z'lerin kareleri toplamı ~ χ²(m)."""
    z = np.asarray(z, dtype=float)
    z = z[np.isfinite(z)]
    stat = float((z ** 2).sum())
    df = len(z)
    return {"statistic": stat, "df": df, "p_value": float(st.chi2.sf(stat, df)) if df > 0 else float("nan")}


def cochran_q(effects, ses) -> dict:
    """Ters varyans ağırlıklı Cochran Q heterojenlik testi + I² ve ortak etki."""
    eff = np.asarray(effects, dtype=float)
    se = np.asarray(ses, dtype=float)
    ok = np.isfinite(eff) & np.isfinite(se) & (se > 0)
    eff, se = eff[ok], se[ok]
    k = len(eff)
    if k < 2:
        return {"Q": float("nan"), "df": 0, "p_value": float("nan"), "I2": float("nan"),
                "pooled": float(eff[0]) if k == 1 else float("nan"), "pooled_se": float("nan"), "k": k}
    w = 1 / se ** 2
    pooled = float((w * eff).sum() / w.sum())
    q = float((w * (eff - pooled) ** 2).sum())
    df = k - 1
    i2 = max(0.0, (q - df) / q) if q > 0 else 0.0
    return {"Q": q, "df": df, "p_value": float(st.chi2.sf(q, df)), "I2": i2, "pooled": pooled,
            "pooled_se": float(np.sqrt(1 / w.sum())), "k": k}


def pb_multinomial_grouped(group: np.ndarray, P: np.ndarray, Y: np.ndarray) -> dict[str, np.ndarray]:
    """Grup başına 3 sonuçlu (H/D/A) Poisson-multinom uyum testi.

    Her maç i kendi olasılık vektörü p_i ile bağımsız tek denemedir. Grup içinde r = O − E (3 bileşen,
    Σr = 0) ve kovaryans Σ = Σ_i [diag(p_i) − p_i p_iᵀ] (rank 2). İstatistik r₁₂ᵀ Σ₁₂⁻¹ r₁₂ ~ χ²(2)
    (ilk iki bileşen yeterli; üçüncüsü doğrusal bağımlı). Olasılıklar maçtan maça değiştiğinden
    sabit olasılıklı Pearson ki-karesinden (Σ(O−E)²/E) daha doğrudur. group < 0 dışarıda.
    Dönüş: n, chi2, df (2), p_value (G,) dizileri.
    """
    group = np.asarray(group)
    P = np.asarray(P, dtype=float)
    Y = np.asarray(Y, dtype=float)
    ok = (group >= 0) & np.all(np.isfinite(P), axis=1) & np.all(np.isfinite(Y), axis=1)
    g = group[ok].astype(int)
    G = int(group.max()) + 1 if len(group) and group.max() >= 0 else 0
    p, y = P[ok], Y[ok]
    n = np.bincount(g, minlength=G).astype(float)
    r = np.column_stack([np.bincount(g, weights=y[:, j] - p[:, j], minlength=G) for j in range(2)])
    v11 = np.bincount(g, weights=p[:, 0] * (1 - p[:, 0]), minlength=G)
    v22 = np.bincount(g, weights=p[:, 1] * (1 - p[:, 1]), minlength=G)
    v12 = np.bincount(g, weights=-p[:, 0] * p[:, 1], minlength=G)
    det = v11 * v22 - v12 * v12
    with np.errstate(invalid="ignore", divide="ignore"):
        chi2 = np.where(det > 1e-12, (v22 * r[:, 0] ** 2 - 2 * v12 * r[:, 0] * r[:, 1] + v11 * r[:, 1] ** 2) / det,
                        np.nan)
    pv = np.where(np.isfinite(chi2), st.chi2.sf(chi2, 2), np.nan)
    return {"n": n, "chi2": chi2, "df": np.full(G, 2), "p_value": pv}


def pb_multinomial_test(P: np.ndarray, Y: np.ndarray) -> dict:
    """Tek grup için `pb_multinomial_grouped`. Dönüş: statistic, df, p_value, n."""
    P = np.asarray(P, dtype=float)
    if not len(P):
        return {"statistic": float("nan"), "df": 2, "p_value": float("nan"), "n": 0}
    r = pb_multinomial_grouped(np.zeros(len(P), dtype=int), P, Y)
    return {"statistic": float(r["chi2"][0]), "df": 2, "p_value": float(r["p_value"][0]), "n": int(r["n"][0])}


def weighted_chi2_deviation(obs_w: np.ndarray, exp_w: np.ndarray, eff_n: float) -> dict:
    """Ağırlıklı sayılar için ki-kare: sayılar etkin örnek sayısına ölçeklenir, sd = k − 1."""
    o = np.asarray(obs_w, dtype=float)
    e = np.asarray(exp_w, dtype=float)
    tot = e.sum()
    if tot <= 0 or not np.isfinite(eff_n) or eff_n <= 0:
        return {"chi2": float("nan"), "df": len(o) - 1, "p_value": float("nan")}
    scale = eff_n / tot
    o2, e2 = o * scale, e * scale
    ok = e2 > 0
    stat = float(((o2[ok] - e2[ok]) ** 2 / e2[ok]).sum())
    df = int(ok.sum()) - 1
    return {"chi2": stat, "df": df, "p_value": float(st.chi2.sf(stat, df)) if df > 0 else float("nan")}


# ----------------------------------------------------------------------------- bootstrap

def bootstrap_ci(values: np.ndarray, stat_fn: Callable[[np.ndarray], float] = np.mean, n_boot: int = 2000,
                 seed: int = 0, groups: np.ndarray | None = None, level: float = 0.95) -> dict:
    """Bir istatistik için (blok) bootstrap yüzdelik GA. groups verilirse blok yeniden örnekleme."""
    v = np.asarray(values, dtype=float)
    rng = np.random.default_rng(seed)
    est = float(stat_fn(v))
    boots = np.empty(n_boot)
    if groups is None:
        n = len(v)
        for b in range(n_boot):
            boots[b] = stat_fn(v[rng.integers(0, n, n)])
    else:
        uniq, inv = np.unique(groups, return_inverse=True)
        idx_by = [np.where(inv == g)[0] for g in range(len(uniq))]
        G = len(uniq)
        for b in range(n_boot):
            pick = rng.integers(0, G, G)
            boots[b] = stat_fn(v[np.concatenate([idx_by[i] for i in pick])])
    a = (1 - level) / 2
    return {"estimate": est, "ci": [float(np.quantile(boots, a)), float(np.quantile(boots, 1 - a))],
            "se": float(boots.std(ddof=1))}


def bootstrap_mean_diff(a: np.ndarray, b: np.ndarray, n_boot: int = 2000, seed: int = 0,
                        groups: np.ndarray | None = None) -> dict:
    """Eşleşik fark (a − b) ortalaması için bootstrap GA ve normal yaklaşımlı p değeri."""
    d = np.asarray(a, dtype=float) - np.asarray(b, dtype=float)
    fin = np.isfinite(d)
    d = d[fin]
    if groups is not None:
        groups = np.asarray(groups)[fin]  # bloklar farklarla hizalı kalmalı (NaN satırlar atılınca)
    if groups is None:
        rng = np.random.default_rng(seed)
        n = len(d)
        means = np.array([d[rng.integers(0, n, n)].mean() for _ in range(n_boot)]) if n else np.array([np.nan])
    else:
        res = bootstrap_ci(d, np.mean, n_boot, seed, groups)
        se = res["se"]
        z = res["estimate"] / se if se > 0 else 0.0
        return {"diff": res["estimate"], "ci": res["ci"], "se": se, "z": float(z),
                "p_value": float(2 * st.norm.sf(abs(z))), "n": int(len(d))}
    se = float(means.std(ddof=1)) if len(means) > 1 else float("nan")
    est = float(d.mean()) if len(d) else float("nan")
    z = est / se if se and se > 0 else 0.0
    return {"diff": est, "ci": [float(np.quantile(means, 0.025)), float(np.quantile(means, 0.975))],
            "se": se, "z": float(z), "p_value": float(2 * st.norm.sf(abs(z))), "n": int(len(d))}


def mean_diff_test(d: np.ndarray) -> dict:
    """Eşleşik farklar için hızlı normal yaklaşımlı test (büyük n)."""
    d = np.asarray(d, dtype=float)
    d = d[np.isfinite(d)]
    n = len(d)
    if n < 2:
        return {"diff": float("nan"), "ci": [float("nan"), float("nan")], "se": float("nan"),
                "z": float("nan"), "p_value": float("nan"), "n": n}
    m = float(d.mean())
    se = float(d.std(ddof=1) / np.sqrt(n))
    z = m / se if se > 0 else 0.0
    return {"diff": m, "ci": [m - Z95 * se, m + Z95 * se], "se": se, "z": float(z),
            "p_value": float(2 * st.norm.sf(abs(z))), "n": n}
