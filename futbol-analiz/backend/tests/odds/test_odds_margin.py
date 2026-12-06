"""Marj (overround) ve arındırma yöntemleri."""
import numpy as np
import pytest

from futbol_analiz.odds import margin as M


ODDS3 = np.array([[2.10, 3.40, 3.60], [1.25, 6.0, 12.0], [3.1, 3.2, 2.4], [1.05, 13.0, 34.0]])
ODDS2 = np.array([[1.90, 1.95], [1.50, 2.70], [1.08, 8.0]])


@pytest.mark.parametrize("method", M.METHODS)
def test_sums_to_one_and_positive(method):
    for odds in (ODDS3, ODDS2):
        p = M.devig(odds, method)
        assert p.shape == odds.shape
        assert np.allclose(p.sum(axis=1), 1.0, atol=1e-9)
        assert (p > 0).all()


@pytest.mark.parametrize("method", M.METHODS)
def test_zero_margin_all_methods_identical(method):
    p_true = np.array([[0.5, 0.3, 0.2], [0.7, 0.2, 0.1]])
    odds = 1.0 / p_true
    assert np.allclose(M.overround(odds), 0.0, atol=1e-12)
    assert np.allclose(M.devig(odds, method), p_true, atol=1e-7)


def test_overround_value():
    assert M.overround(np.array([2.0, 2.0])) == pytest.approx(0.0)
    assert M.overround(np.array([1.9, 1.9])) == pytest.approx(2 / 1.9 - 1)
    assert M.overround(ODDS3)[0] == pytest.approx(1 / 2.1 + 1 / 3.4 + 1 / 3.6 - 1)


def test_nan_and_invalid_rows():
    odds = np.array([[2.0, 3.5, np.nan], [2.0, 3.5, 4.0], [0.9, 3.0, 4.0], [np.nan] * 3])
    for m in M.METHODS:
        p = M.devig(odds, m)
        assert np.isnan(p[0]).all() and np.isnan(p[2]).all() and np.isnan(p[3]).all()
        assert np.isfinite(p[1]).all() and p[1].sum() == pytest.approx(1.0)


def test_vectorised_equals_rowwise():
    for m in M.METHODS:
        full = M.devig(ODDS3, m)
        for i in range(len(ODDS3)):
            assert np.allclose(full[i], M.devig(ODDS3[i], m))


def test_shin_known_example_forward_model():
    """Bilinen örnek: Shin (1993) ileri modeliyle (gerçek p ve z verilerek) üretilen oranlardan p ve z geri çözülür.
    Bahisçinin ima ettiği olasılık: π_i = √(z p_i + (1−z) p_i²) · Σ_j √(z p_j + (1−z) p_j²)."""
    for p_true, z_true in (([0.5, 0.3, 0.2], 0.03), ([0.72, 0.18, 0.10], 0.05), ([0.4, 0.6], 0.02)):
        p = np.array(p_true)
        s = np.sqrt(z_true * p + (1 - z_true) * p * p)
        pi = s * s.sum()
        odds = 1 / pi
        assert M.overround(odds) > 0
        assert np.allclose(M.shin(odds), p, atol=1e-8)
        assert M.shin_z(odds) == pytest.approx(z_true, abs=1e-8)


def test_shin_qualitative():
    """Oran 1,5 / 4,0 / 7,0 için Shin olasılıkları çarpımsala göre favoriyi yukarı, sürprizi aşağı çeker;
    z küçük pozitif bir sayıdır."""
    odds = np.array([1.5, 4.0, 7.0])
    ps = M.shin(odds)
    pm = M.multiplicative(odds)
    z = M.shin_z(odds)
    assert 0 < z < 0.1
    assert ps[0] > pm[0] and ps[2] < pm[2]


def test_two_way_shin_equals_additive():
    """İki sonuçlu piyasada Shin yöntemi toplamsal yöntemle aynı sonucu verir (bilinen özdeşlik)."""
    for odds in ODDS2:
        assert np.allclose(M.shin(odds), M.additive(odds), atol=1e-7)


def test_power_and_odds_ratio_forward_models():
    p = np.array([0.55, 0.25, 0.20])
    k = 1.08
    pi_pow = p ** (1 / k)  # p_i = π_i^k
    assert np.allclose(M.power(1 / pi_pow), p, atol=1e-8)
    assert M.power_k(1 / pi_pow) == pytest.approx(k, rel=1e-6)
    c = 1.15
    pi_or = c * p / (1 - p + c * p)  # π/(1−π) = c·p/(1−p)
    assert np.allclose(M.odds_ratio(1 / pi_or), p, atol=1e-8)
    assert M.odds_ratio_c(1 / pi_or) == pytest.approx(c, rel=1e-6)


def test_multiplicative_and_additive_formulae():
    o = np.array([2.0, 3.0, 5.0])
    pi = 1 / o
    assert np.allclose(M.multiplicative(o), pi / pi.sum())
    assert np.allclose(M.additive(o), pi - (pi.sum() - 1) / 3)


def test_favourite_longshot_ordering():
    """Pozitif marjda Shin/güç/odds-ratio uzun oranı çarpımsaldan daha çok düşürür."""
    o = np.array([1.30, 5.5, 11.0])
    pm = M.multiplicative(o)
    for m in ("shin", "power", "odds_ratio"):
        p = M.devig(o, m)
        assert p[2] < pm[2] and p[0] > pm[0]
