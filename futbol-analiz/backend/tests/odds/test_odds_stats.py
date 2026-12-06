"""İstatistik yardımcıları ve çoklu test düzeltmesi (SENTETİK sıfır hipotezi verisiyle)."""
import numpy as np
import pytest

from futbol_analiz.odds import stats as S


def test_wilson_known_values():
    lo, hi = S.wilson_ci(5, 10)
    assert float(lo) == pytest.approx(0.2366, abs=1e-4)
    assert float(hi) == pytest.approx(0.7634, abs=1e-4)
    lo, hi = S.wilson_ci(0, 20)
    assert float(lo) == 0.0 and float(hi) == pytest.approx(0.1611, abs=1e-4)


def test_bh_bonferroni_holm_known():
    p = np.array([0.01, 0.04, 0.03, 0.005, np.nan])
    q = S.bh(p)
    # sıralı: 0.005, 0.01, 0.03, 0.04 (m=4) → 0.02, 0.02, 0.04, 0.04
    assert np.allclose(q[[3, 0, 2, 1]], [0.02, 0.02, 0.04, 0.04])
    assert np.isnan(q[4])
    assert np.allclose(S.bonferroni(p)[:4], [0.04, 0.16, 0.12, 0.02])
    assert np.allclose(S.holm(p)[[3, 0, 2, 1]], [0.02, 0.03, 0.06, 0.06])


def test_bh_limits_false_discoveries_on_null():
    """Tümü sıfır hipotezi olan 2000 testte BH (q<0,05) en fazla birkaç yanlış keşif üretir; ortalama
    'herhangi bir keşif' oranı ≈ α."""
    rng = np.random.default_rng(1)
    any_disc = 0
    total = 0
    for _ in range(200):
        p = rng.random(2000)
        k = int((S.bh(p) < 0.05).sum())
        total += k
        any_disc += k > 0
    assert any_disc / 200 <= 0.10
    assert total / 200 < 0.5


def test_poisson_binomial_null_fdr():
    """Sonuçlar maçların kendi olasılıklarından örneklendiğinde (sıfır), gruplanmış Poisson-binom testleri
    BH sonrası (neredeyse) hiç anlamlı çıkmaz; gerçek sapma eklenen gruplar yakalanır."""
    rng = np.random.default_rng(2)
    n = 60000
    p = rng.uniform(0.1, 0.7, n)
    g = rng.integers(0, 300, n)
    hits = (rng.random(n) < p).astype(float)
    r = S.pb_test_grouped(g, p, hits, small_method="exact")
    assert (S.bh(r["p_value"]) < 0.05).sum() <= 1
    # 5 gruba +0,20 gerçek etki (grup başına ~200 maç → z ≈ 6)
    p2 = p.copy()
    eff = np.isin(g, [0, 1, 2, 3, 4])
    hits2 = (rng.random(n) < np.clip(p + 0.20 * eff, 0, 1)).astype(float)
    r2 = S.pb_test_grouped(g, p2, hits2, small_method="exact")
    sig = np.flatnonzero(S.bh(r2["p_value"]) < 0.05)
    assert set([0, 1, 2, 3, 4]).issubset(set(sig.tolist()))


def test_exact_matches_monte_carlo_small_expected():
    rng = np.random.default_rng(3)
    p = rng.uniform(0.005, 0.04, 400)
    for obs in (1, 4, 8, 16):
        for alt in ("two-sided", "greater", "less"):
            ex = S.poisson_binomial_exact(p, obs, alt)
            mc = S.poisson_binomial_mc(p, obs, alt, n_sim=40000, seed=1)
            assert ex == pytest.approx(mc, abs=0.01)


def test_pb_test_uses_small_sample_method():
    p = np.full(200, 0.02)
    hits = np.zeros(200)
    hits[:9] = 1
    r = S.pb_test(p, hits, small_method="exact")
    assert r["method"] == "kesin"
    r2 = S.pb_test(p, hits, small_method="mc", n_sim=5000)
    assert r2["method"] == "monte_carlo"
    assert r["p_value"] == pytest.approx(r2["p_value"], abs=0.03)


def test_poisson_binomial_pmf_sums():
    pmf = S.poisson_binomial_pmf(np.array([0.2, 0.5, 0.9]))
    assert pmf.sum() == pytest.approx(1.0)
    assert pmf[0] == pytest.approx(0.8 * 0.5 * 0.1)


def test_cochran_q_homogeneous_and_heterogeneous():
    r = S.cochran_q([0.1, 0.1, 0.1], [0.05, 0.05, 0.05])
    assert r["Q"] == pytest.approx(0.0) and r["p_value"] == pytest.approx(1.0)
    r2 = S.cochran_q([0.0, 0.5, -0.5], [0.05, 0.05, 0.05])
    assert r2["p_value"] < 1e-6 and r2["I2"] > 0.9


def test_chi2_gof_and_bootstrap():
    c = S.chi2_gof([50, 30, 20], [50, 30, 20])
    assert c["statistic"] == 0 and c["df"] == 2
    rng = np.random.default_rng(0)
    v = rng.normal(1.0, 1.0, 2000)
    b = S.bootstrap_ci(v, n_boot=300)
    assert b["ci"][0] < 1.0 < b["ci"][1]
    d = S.mean_diff_test(v - 1.0)
    assert d["p_value"] > 0.001


def test_pb_multinomial_matches_pearson_for_constant_probs_and_is_calibrated():
    """Sabit olasılıklarda Poisson-multinom ki-kare = Pearson; değişken olasılıklarda sıfır altında p değerleri
    düzgün dağılır (SENTETİK)."""
    rng = np.random.default_rng(7)
    p = np.array([0.45, 0.27, 0.28])
    y = rng.choice(3, size=500, p=p)
    Y = np.eye(3)[y]
    P = np.tile(p, (500, 1))
    r = S.pb_multinomial_test(P, Y)
    obs = Y.sum(axis=0)
    pearson = ((obs - 500 * p) ** 2 / (500 * p)).sum()
    assert r["statistic"] == pytest.approx(pearson, rel=1e-9) and r["df"] == 2
    # sıfır: maç başına farklı olasılıklar, sonuçlar bu olasılıklardan
    n, G = 120_000, 400
    Pv = rng.dirichlet([4, 3, 3], n)
    yv = (rng.random(n)[:, None] > np.cumsum(Pv, axis=1)[:, :2]).sum(axis=1)
    g = rng.integers(0, G, n)
    res = S.pb_multinomial_grouped(g, Pv, np.eye(3)[yv])
    frac = float(np.mean(res["p_value"] < 0.05))
    assert 0.02 <= frac <= 0.09
    # gerçek sapma eklenen gruplar yakalanır
    Y2 = np.eye(3)[yv].copy()
    bad = g < 5
    flip = bad & (rng.random(n) < 0.40)
    Y2[flip] = [1.0, 0.0, 0.0]
    res2 = S.pb_multinomial_grouped(g, Pv, Y2)
    assert (res2["p_value"][:5] < 1e-3).all()


def test_bootstrap_mean_diff_groups_aligned_with_nan():
    rng = np.random.default_rng(3)
    a = rng.normal(0, 1, 1000)
    b = a - 0.5
    a[::7] = np.nan  # NaN satırlar atılınca bloklar kaymamalı
    groups = np.repeat(np.arange(100), 10)
    r = S.bootstrap_mean_diff(a, b, n_boot=200, groups=groups)
    assert r["n"] == int(np.isfinite(a).sum())
    assert r["diff"] == pytest.approx(0.5) and r["se"] == pytest.approx(0.0, abs=1e-12)
