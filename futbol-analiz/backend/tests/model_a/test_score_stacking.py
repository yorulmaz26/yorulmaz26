"""Skor matrisi IPF uyumu, stacking ve kalibrasyon — SENTETİK veriyle."""
from __future__ import annotations

import numpy as np
import pytest
from sklearn.linear_model import LogisticRegression

from futbol_analiz.model_a import dixon_coles as dc
from futbol_analiz.model_a.calibration import (
    apply_temperature,
    fit_temperature,
    temperature_if_needed,
)
from futbol_analiz.model_a.score_matrix import (
    display_matrix,
    expected_goals,
    ipf_adjust,
    markets,
    top_scores,
)
from futbol_analiz.model_a.stacking import BinaryStacker, MultiStacker, SoftmaxLR


def test_ipf_hits_all_targets():
    m = dc.score_matrix(1.4, 1.2, -0.08)
    target = np.array([0.5, 0.25, 0.25])
    madj, resid = ipf_adjust(m, target, 0.55, 0.52)
    assert madj.sum() == pytest.approx(1.0)
    assert (madj >= 0).all()
    assert np.allclose(dc.outcome_probs(madj), target, atol=1e-6)
    assert dc.over_prob(madj, 2.5) == pytest.approx(0.55, abs=1e-6)
    assert dc.btts_prob(madj) == pytest.approx(0.52, abs=1e-6)
    assert resid < 1e-6


def test_ipf_identity_when_targets_match():
    m = dc.score_matrix(1.4, 1.2, -0.08)
    madj, _ = ipf_adjust(m, dc.outcome_probs(m), dc.over_prob(m), dc.btts_prob(m))
    assert np.allclose(madj, m, atol=1e-9)


def test_ipf_vectorized_and_nan_targets_skipped():
    m = dc.score_matrix(np.array([1.2, 2.0]), np.array([1.0, 0.7]), np.array([-0.05, -0.1]))
    t = np.array([[0.45, 0.3, 0.25], [0.6, 0.22, 0.18]])
    madj, resid = ipf_adjust(m, t, np.array([0.5, np.nan]), None)
    assert madj.shape == m.shape and np.allclose(madj.sum(axis=(1, 2)), 1)
    assert np.allclose(dc.outcome_probs(madj), t, atol=1e-6)
    assert dc.over_prob(madj[0]) == pytest.approx(0.5, abs=1e-6)


def test_market_readouts():
    m = dc.score_matrix(1.5, 1.1, -0.05)
    mk = markets(m)
    assert mk["over_1_5"] > mk["over_2_5"] > mk["over_3_5"]
    assert 0 < mk["btts_yes"] < 1
    eh, ea = expected_goals(m)
    assert eh == pytest.approx(1.5, abs=0.05) and ea == pytest.approx(1.1, abs=0.05)
    ts = top_scores(m, 10)
    assert len(ts) == 10 and ts[0]["p"] >= ts[-1]["p"] and ts[0]["score"] == f"{ts[0]['home']}-{ts[0]['away']}"
    dm = display_matrix(m, 7)
    assert len(dm) == 7 and all(len(r) == 7 for r in dm)


def _synthetic_components(n=6000, seed=0):
    rng = np.random.default_rng(seed)
    true = rng.dirichlet([6, 3.5, 3.5], size=n)
    y = np.array([rng.choice(3, p=p) for p in true])
    good = np.clip(true + rng.normal(0, 0.02, true.shape), 0.02, None)
    good /= good.sum(axis=1, keepdims=True)
    noisy = np.clip(true + rng.normal(0, 0.12, true.shape), 0.02, None)
    noisy /= noisy.sum(axis=1, keepdims=True)
    flat = np.tile([0.45, 0.27, 0.28], (n, 1))
    folds = np.repeat(np.arange(2010, 2016), n // 6)
    return {"dixon_coles": good, "poisson": noisy, "lightgbm": flat}, y, folds


def test_multi_stacker_shapes_and_weights():
    probs, y, folds = _synthetic_components()
    st = MultiStacker(["poisson", "dixon_coles", "lightgbm"]).fit(probs, y, folds)
    p = st.predict(probs)
    assert p.shape == (len(y), 3)
    assert np.allclose(p.sum(axis=1), 1.0)
    assert (p > 0).all()
    w = st.pool_weights()
    assert w["dixon_coles"] > w["poisson"]
    rep = st.report()
    assert {"method", "weights", "coef", "C", "temperature", "n_train"} <= set(rep)
    assert rep["n_train"] == len(y)
    assert len(rep["coef"]) == 3 and len(rep["coef"][0]) == 9
    assert st.C in (0.01, 0.1, 1.0)


def test_binary_stacker_shapes():
    rng = np.random.default_rng(1)
    n = 5000
    true = rng.uniform(0.2, 0.8, n)
    y = (rng.uniform(size=n) < true).astype(int)
    probs = {"dixon_coles": np.clip(true + rng.normal(0, 0.03, n), 0.01, 0.99), "lightgbm": np.full(n, 0.5)}
    folds = np.repeat(np.arange(2010, 2015), n // 5)
    st = BinaryStacker(["dixon_coles", "lightgbm"]).fit(probs, y, folds)
    p = st.predict(probs)
    assert p.shape == (n,) and ((p > 0) & (p < 1)).all()
    rep = st.report()
    assert rep["weights"][0]["weight"] > 0.9


def test_softmax_lr_matches_sklearn():
    rng = np.random.default_rng(2)
    X = rng.normal(size=(3000, 6))
    W = rng.normal(size=(3, 6))
    P = np.exp(X @ W.T)
    P /= P.sum(axis=1, keepdims=True)
    y = np.array([rng.choice(3, p=p) for p in P])
    for C in (0.01, 1.0):
        a = SoftmaxLR(C).fit(X, y).predict_proba(X)
        b = LogisticRegression(C=C, max_iter=5000, tol=1e-10).fit(X, y).predict_proba(X)
        assert np.max(np.abs(a - b)) < 1e-4


def test_temperature_scaling():
    rng = np.random.default_rng(3)
    n = 20000
    true = rng.dirichlet([4, 3, 3], size=n)
    y = np.array([rng.choice(3, p=p) for p in true])
    over = apply_temperature(true, 0.6)  # aşırı güvenli
    T = fit_temperature(over, y)
    assert T < 0.8 or T > 1.2
    assert T == pytest.approx(1 / 0.6, rel=0.1)
    assert np.allclose(apply_temperature(over, T).sum(axis=1), 1)
    T2, info = temperature_if_needed(true, y)
    assert T2 == 1.0 and not info["applied"]
    # ikili
    pb = rng.uniform(0.1, 0.9, n)
    yb = (rng.uniform(size=n) < pb).astype(int)
    Tb = fit_temperature(apply_temperature(pb, 0.5), yb)
    assert Tb == pytest.approx(2.0, rel=0.1)
