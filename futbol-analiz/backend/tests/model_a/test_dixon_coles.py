"""Dixon-Coles / Poisson: gradyan kontrolü, SENTETİK veride parametre geri kazanımı, skor matrisi, walk-forward
zaman içinde nokta davranışı."""
from __future__ import annotations

import numpy as np
import pandas as pd
import pytest
from scipy.optimize import approx_fprime

from futbol_analiz.model_a import dixon_coles as dc
from tests.model_a.synth import make_matches, perturb_after


def _data(seed=0, n=12, m=400):
    rng = np.random.default_rng(seed)
    hi = rng.integers(0, n, m)
    ai = (hi + rng.integers(1, n, m)) % n
    x = rng.poisson(1.4, m).astype(float)
    y = rng.poisson(1.1, m).astype(float)
    w = rng.uniform(0.2, 1.0, m)
    return dc._Data(hi, ai, x, y, w, n), rng


@pytest.mark.parametrize("fit_rho", [True, False])
def test_gradient_matches_finite_differences(fit_rho):
    d, rng = _data()
    n = d.n_teams
    head = [0.1, 0.27, -0.07] if fit_rho else [0.1, 0.27]
    theta = np.concatenate([head, rng.normal(0, 0.2, 2 * n)])
    f = lambda t: dc.nll_and_grad(t, d, 0.7, fit_rho)[0]
    g = dc.nll_and_grad(theta, d, 0.7, fit_rho)[1]
    num = approx_fprime(theta, f, 1e-7)
    assert np.max(np.abs(num - g)) < 1e-5


def _simulate_dc(n_teams=16, n_rounds=8, home=0.3, rho=-0.12, seed=1):
    rng = np.random.default_rng(seed)
    att = rng.normal(0, 0.3, n_teams)
    dfn = rng.normal(0, 0.25, n_teams)
    att -= att.mean()
    dfn -= dfn.mean()
    mu = 0.1
    rows = []
    for r in range(n_rounds):
        for h in range(n_teams):
            for a in range(n_teams):
                if h == a:
                    continue
                lh = np.exp(mu + home + att[h] + dfn[a])
                la = np.exp(mu + att[a] + dfn[h])
                m = dc.score_matrix(lh, la, rho)
                k = rng.choice(m.size, p=m.ravel())
                rows.append((h, a, *divmod(k, m.shape[0])))
    arr = np.array(rows)
    return arr, att, dfn, mu


def test_parameter_recovery_on_synthetic_dc():
    arr, att, dfn, mu = _simulate_dc()
    days = np.zeros(len(arr), dtype=np.int64)
    prm = dc.fit_dc(arr[:, 0], arr[:, 1], arr[:, 2], arr[:, 3], days, 1, xi=0.0, l2=1e-3)
    assert prm.home == pytest.approx(0.3, abs=0.05)
    assert prm.rho == pytest.approx(-0.12, abs=0.06)
    assert prm.mu == pytest.approx(mu, abs=0.06)
    assert np.corrcoef(prm.att, att)[0, 1] > 0.95
    assert np.corrcoef(prm.dfn, dfn)[0, 1] > 0.93
    assert abs(prm.att.sum()) < 1e-3 and abs(prm.dfn.sum()) < 1e-3  # kimlik kısıtı
    # Poisson (ρ = 0) aynı veride ρ'yu sabit tutar
    p0 = dc.fit_dc(arr[:, 0], arr[:, 1], arr[:, 2], arr[:, 3], days, 1, xi=0.0, l2=1e-3, fit_rho=False)
    assert p0.rho == 0.0 and p0.home == pytest.approx(0.3, abs=0.05)


def test_laplace_variance_shrinks_with_more_data():
    arr, *_ = _simulate_dc(n_rounds=2, seed=2)
    arr2, *_ = _simulate_dc(n_rounds=10, seed=2)
    p_small = dc.fit_dc(arr[:, 0], arr[:, 1], arr[:, 2], arr[:, 3], np.zeros(len(arr), np.int64), 1, xi=0.0)
    p_big = dc.fit_dc(arr2[:, 0], arr2[:, 1], arr2[:, 2], arr2[:, 3], np.zeros(len(arr2), np.int64), 1, xi=0.0)
    v_small = p_small.predict([0], [1])["var_lh"][0]
    v_big = p_big.predict([0], [1])["var_lh"][0]
    assert 0 < v_big < v_small
    # bilinmeyen takım: önsel varyans, λ lig ortalaması
    pr = p_big.predict([999], [1])
    assert pr["var_lh"][0] > v_big and pr["h_n"][0] == 0


def test_shrinkage_for_team_with_few_matches():
    arr, *_ = _simulate_dc(n_rounds=6, seed=4)
    # takım 0'ın maçlarının çoğunu at
    keep = ~((arr[:, 0] == 0) | (arr[:, 1] == 0)) | (np.arange(len(arr)) % 30 == 0)
    a = arr[keep]
    p_lo = dc.fit_dc(a[:, 0], a[:, 1], a[:, 2], a[:, 3], np.zeros(len(a), np.int64), 1, xi=0.0, l2=0.01)
    p_hi = dc.fit_dc(a[:, 0], a[:, 1], a[:, 2], a[:, 3], np.zeros(len(a), np.int64), 1, xi=0.0, l2=10.0)
    i = int(np.searchsorted(p_lo.teams, 0))
    assert abs(p_hi.att[i]) < abs(p_lo.att[i]) + 1e-9


def test_fit_rejects_same_or_future_day_training_rows():
    with pytest.raises(ValueError):
        dc.fit_dc([1, 2], [2, 1], [1, 0], [0, 1], [10, 11], 11)


def test_score_matrix_properties():
    m = dc.score_matrix(1.6, 1.1, -0.1)
    assert m.shape == (11, 11)
    assert m.sum() == pytest.approx(1.0)
    assert (m >= 0).all()
    p = dc.outcome_probs(m)
    assert p.sum() == pytest.approx(1.0)
    # ρ = 0 -> bağımsız Poisson
    m0 = dc.score_matrix(1.6, 1.1, 0.0)
    from scipy.stats import poisson

    ind = np.outer(poisson.pmf(np.arange(11), 1.6), poisson.pmf(np.arange(11), 1.1))
    assert np.allclose(m0, ind / ind.sum())
    # negatif ρ beraberliği (0-0, 1-1) artırır
    assert m[0, 0] > m0[0, 0] and m[1, 1] > m0[1, 1]
    # vektör girdisi
    mv = dc.score_matrix(np.array([1.0, 2.0]), np.array([1.0, 0.5]), np.array([0.0, -0.05]))
    assert mv.shape == (2, 11, 11) and np.allclose(mv.sum(axis=(1, 2)), 1)


def test_walk_forward_is_point_in_time():
    m = make_matches(seasons=(2005, 2006, 2007), n_teams=10, seed=7, n_scheduled=0)
    cutoff = pd.Timestamp("2007-03-01")
    kw = dict(xi=0.002, window_days=1095, l2=1.0, min_train=60, targets="all")
    a = dc.walk_forward(m, **kw).set_index("match_id")
    b = dc.walk_forward(perturb_after(m, cutoff), **kw).set_index("match_id")
    past = m.loc[m["match_date"] < cutoff, "match_id"]
    past = past[past.isin(a.index)]
    assert len(past) > 50
    assert np.allclose(a.loc[past, ["lam_h", "lam_a", "rho"]], b.loc[past, ["lam_h", "lam_a", "rho"]])
    # her tahmin, maçın haftasının başından (Pazartesi) önceki veriyle uydurulmuş olmalı
    md = dc._day(m.set_index("match_id").loc[a.index, "match_date"])
    assert (a["fit_day"].to_numpy() <= md).all()
    assert ((md - a["fit_day"].to_numpy()) < 7).all()
    assert (((a["fit_day"].to_numpy() - dc.EPOCH_MONDAY) % 7) == 0).all()
    # gelecekteki satırlar gerçekten değişti
    fut = m.loc[m["match_date"] > cutoff + pd.Timedelta(days=14), "match_id"]
    fut = fut[fut.isin(a.index)]
    assert not np.allclose(a.loc[fut, "lam_h"], b.loc[fut, "lam_h"])


def test_sample_lambdas_shape():
    lh, la = dc.sample_lambdas(1.5, 1.1, 0.01, 0.02, 0.001, n=50)
    assert lh.shape == (50,) and (lh > 0).all() and (la > 0).all()


def test_poisson_module_equals_dc_with_rho_zero():
    from futbol_analiz.model_a import poisson as pois

    arr, *_ = _simulate_dc(n_rounds=3, seed=5)
    days = np.zeros(len(arr), np.int64)
    a = pois.fit_poisson(arr[:, 0], arr[:, 1], arr[:, 2], arr[:, 3], days, 1, xi=0.0, l2=0.5)
    b = dc.fit_dc(arr[:, 0], arr[:, 1], arr[:, 2], arr[:, 3], days, 1, xi=0.0, l2=0.5, fit_rho=False,
                  compute_cov=False)
    assert a.rho == 0.0 and not a.fit_rho
    assert np.allclose(a.att, b.att) and np.allclose(a.dfn, b.dfn) and a.home == pytest.approx(b.home)
    m = make_matches(seasons=(2005, 2006), n_teams=8, seed=3, n_scheduled=0)
    wf = pois.walk_forward_poisson(m, min_train=40, targets="played")
    assert len(wf) > 0 and (wf["rho"] == 0).all()
    with pytest.raises(ValueError):
        pois.fit_poisson([1, 2], [2, 1], [1, 0], [0, 1], [10, 11], 11)
    from scipy.stats import poisson as sp

    ind = np.outer(sp.pmf(np.arange(11), 1.3), sp.pmf(np.arange(11), 0.9))
    assert np.allclose(pois.poisson_matrix(1.3, 0.9), ind / ind.sum())
