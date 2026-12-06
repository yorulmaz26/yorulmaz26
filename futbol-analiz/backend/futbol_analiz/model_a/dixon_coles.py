"""Dixon-Coles skor modeli (ρ = 0 ile bağımsız Poisson / Maher modeli) — zaman ağırlıklı en çok olabilirlik.

Model (lig bazında):
    log λ_ev  = μ + γ + hücum[ev]  + savunma[dep]
    log λ_dep = μ     + hücum[dep] + savunma[ev]
    P(x, y) = τ_ρ(x, y; λ_ev, λ_dep) · Pois(x; λ_ev) · Pois(y; λ_dep)
`savunma` burada "savunma zaafı"dır (büyük değer = çok gol yer). γ = lig ev avantajı, ρ = düşük skor düzeltmesi.

Kestirim: ağırlıklı negatif log-olabilirlik, w_i = exp(−ξ · (t_uydurma − t_i)) (gün),
    + (l2/2)·Σ(hücum² + savunma²)   (yeni / az maçlı takımları lig ortalamasına doğru büzer)
    + (SP/2)·[(Σ hücum)² + (Σ savunma)²]   (kimlik kısıtı: toplamlar sıfır)
Vektörleştirilmiş NLL + analitik gradyan, scipy L-BFGS-B (ρ sınırlı). Laplace yaklaşımı: Poisson kısmının
Fisher bilgisi (+ ceza Hessian'ı) tersinden parametre kovaryansı → log λ varyansları (ρ sabit kabul edilir).

Walk-forward (`walk_forward`): her lig için HAFTALIK (Pazartesi başlangıçlı) yeniden uydurma; eğitim kümesi
yalnızca o haftanın başından ÖNCE oynanmış ve `window_days` içinde kalan lig maçlarıdır; bir önceki haftanın
çözümü sıcak başlangıç olarak kullanılır. Bu modül bahis oranlarına erişmez.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any

import numpy as np
import pandas as pd
from scipy import sparse
from scipy.optimize import minimize
from scipy.special import gammaln

MAX_GOALS = 10
RHO_BOUNDS = (-0.2, 0.2)
SUM_PENALTY = 50.0
TAU_FLOOR = 1e-3
MIN_TRAIN = 120          # haftalık uydurma için gereken en az eğitim maçı (lig içinde, pencerede)
DEFAULT_XI = 0.002       # gün başına zaman azalması (seçim: tune_dc; bkz. pipeline)
DEFAULT_WINDOW = 1095    # gün (~3 yıl)
DEFAULT_L2 = 1.0
EPOCH_MONDAY = 4         # 1970-01-05 Pazartesi (gün numarası 4)


# --------------------------------------------------------------------------- skor matrisi

def poisson_pmf_matrix(lam: np.ndarray, max_goals: int = MAX_GOALS) -> np.ndarray:
    lam = np.clip(np.asarray(lam, dtype=float), 1e-6, 50.0)
    k = np.arange(max_goals + 1)
    return np.exp(k[None, :] * np.log(lam)[:, None] - lam[:, None] - gammaln(k + 1)[None, :])


def score_matrix(lam_h, lam_a, rho=0.0, max_goals: int = MAX_GOALS) -> np.ndarray:
    """Skor olasılık matrisi; satır = ev golü 0..max_goals, sütun = deplasman golü. Toplam = 1 (kesme sonrası
    yeniden normalleştirilir). Skaler girdide (G+1, G+1), dizi girdide (n, G+1, G+1) döner."""
    scalar = np.ndim(lam_h) == 0
    lh = np.atleast_1d(np.asarray(lam_h, dtype=float))
    la = np.atleast_1d(np.asarray(lam_a, dtype=float))
    rho = np.broadcast_to(np.asarray(rho, dtype=float), lh.shape).astype(float)
    ph = poisson_pmf_matrix(lh, max_goals)
    pa = poisson_pmf_matrix(la, max_goals)
    m = ph[:, :, None] * pa[:, None, :]
    lh_c = np.clip(lh, 1e-6, 50)
    la_c = np.clip(la, 1e-6, 50)
    m[:, 0, 0] *= np.maximum(1.0 - lh_c * la_c * rho, TAU_FLOOR)
    m[:, 0, 1] *= np.maximum(1.0 + lh_c * rho, TAU_FLOOR)
    m[:, 1, 0] *= np.maximum(1.0 + la_c * rho, TAU_FLOOR)
    m[:, 1, 1] *= np.maximum(1.0 - rho, TAU_FLOOR)
    m /= m.sum(axis=(1, 2), keepdims=True)
    return m[0] if scalar else m


def outcome_probs(m: np.ndarray) -> np.ndarray:
    """Skor matrisinden [H, D, A]."""
    m3 = m[None] if m.ndim == 2 else m
    g = m3.shape[1]
    i, j = np.indices((g, g))
    h = (m3 * (i > j)).sum(axis=(1, 2))
    d = (m3 * (i == j)).sum(axis=(1, 2))
    a = (m3 * (i < j)).sum(axis=(1, 2))
    out = np.stack([h, d, a], axis=1)
    return out[0] if m.ndim == 2 else out


def over_prob(m: np.ndarray, line: float = 2.5) -> np.ndarray:
    m3 = m[None] if m.ndim == 2 else m
    g = m3.shape[1]
    i, j = np.indices((g, g))
    out = (m3 * ((i + j) > line)).sum(axis=(1, 2))
    return out[0] if m.ndim == 2 else out


def btts_prob(m: np.ndarray) -> np.ndarray:
    m3 = m[None] if m.ndim == 2 else m
    out = m3[:, 1:, 1:].sum(axis=(1, 2))
    return out[0] if m.ndim == 2 else out


# --------------------------------------------------------------------------- olabilirlik

@dataclass
class _Data:
    hi: np.ndarray
    ai: np.ndarray
    x: np.ndarray
    y: np.ndarray
    w: np.ndarray
    n_teams: int
    i00: np.ndarray = field(init=False)
    i01: np.ndarray = field(init=False)
    i10: np.ndarray = field(init=False)
    i11: np.ndarray = field(init=False)

    def __post_init__(self):
        self.i00 = np.flatnonzero((self.x == 0) & (self.y == 0))
        self.i01 = np.flatnonzero((self.x == 0) & (self.y == 1))
        self.i10 = np.flatnonzero((self.x == 1) & (self.y == 0))
        self.i11 = np.flatnonzero((self.x == 1) & (self.y == 1))
        self.W = float(self.w.sum())
        # sabit terimler (faktöriyeller) — NLL değerinin olasılık olarak yorumlanabilmesi için
        self.const = float((self.w * (gammaln(self.x + 1) + gammaln(self.y + 1))).sum())


def _unpack(theta: np.ndarray, n: int, fit_rho: bool, rho_fixed: float):
    mu, home = theta[0], theta[1]
    if fit_rho:
        rho, off = theta[2], 3
    else:
        rho, off = rho_fixed, 2
    return mu, home, rho, theta[off:off + n], theta[off + n:off + 2 * n], off


def nll_and_grad(theta: np.ndarray, d: _Data, l2: float, fit_rho: bool = True, rho_fixed: float = 0.0,
                 sum_penalty: float = SUM_PENALTY) -> tuple[float, np.ndarray]:
    """Ağırlık toplamına bölünmüş cezalı NLL ve analitik gradyanı."""
    n = d.n_teams
    mu, home, rho, att, dfn, off = _unpack(theta, n, fit_rho, rho_fixed)
    eh = mu + home + att[d.hi] + dfn[d.ai]
    ea = mu + att[d.ai] + dfn[d.hi]
    lh = np.exp(np.clip(eh, -10, 5))
    la = np.exp(np.clip(ea, -10, 5))
    ll = d.x * eh - lh + d.y * ea - la
    gh = d.x - lh
    ga = d.y - la
    log_tau = 0.0
    g_rho = 0.0
    if fit_rho or rho != 0.0:
        w = d.w
        # (0,0)
        i = d.i00
        t = 1.0 - lh[i] * la[i] * rho
        ok = t > TAU_FLOOR
        tc = np.where(ok, t, TAU_FLOOR)
        log_tau += float((w[i] * np.log(tc)).sum())
        dl = np.where(ok, -lh[i] * la[i] * rho / tc, 0.0)
        gh[i] += dl
        ga[i] += dl
        g_rho += float((w[i] * np.where(ok, -lh[i] * la[i] / tc, 0.0)).sum())
        # (0,1)
        i = d.i01
        t = 1.0 + lh[i] * rho
        ok = t > TAU_FLOOR
        tc = np.where(ok, t, TAU_FLOOR)
        log_tau += float((w[i] * np.log(tc)).sum())
        gh[i] += np.where(ok, lh[i] * rho / tc, 0.0)
        g_rho += float((w[i] * np.where(ok, lh[i] / tc, 0.0)).sum())
        # (1,0)
        i = d.i10
        t = 1.0 + la[i] * rho
        ok = t > TAU_FLOOR
        tc = np.where(ok, t, TAU_FLOOR)
        log_tau += float((w[i] * np.log(tc)).sum())
        ga[i] += np.where(ok, la[i] * rho / tc, 0.0)
        g_rho += float((w[i] * np.where(ok, la[i] / tc, 0.0)).sum())
        # (1,1)
        i = d.i11
        t = max(1.0 - rho, TAU_FLOOR)
        log_tau += float(w[i].sum() * np.log(t))
        g_rho += float(w[i].sum() * (-1.0 / t)) if 1.0 - rho > TAU_FLOOR else 0.0
    W = d.W
    f = -(float((d.w * ll).sum()) + log_tau)
    gh = d.w * gh
    ga = d.w * ga
    s_att, s_def = att.sum(), dfn.sum()
    pen = 0.5 * l2 * (float(att @ att) + float(dfn @ dfn)) + 0.5 * sum_penalty * (s_att ** 2 + s_def ** 2)
    f = (f + pen) / W
    g = np.empty_like(theta)
    g[0] = -(gh.sum() + ga.sum())
    g[1] = -gh.sum()
    if fit_rho:
        g[2] = -g_rho
    g[off:off + n] = -(np.bincount(d.hi, gh, n) + np.bincount(d.ai, ga, n)) + l2 * att + sum_penalty * s_att
    g[off + n:off + 2 * n] = -(np.bincount(d.ai, gh, n) + np.bincount(d.hi, ga, n)) + l2 * dfn + sum_penalty * s_def
    return f, g / W


def fisher_cov(mu: float, home: float, att: np.ndarray, dfn: np.ndarray, d: _Data, l2: float,
               sum_penalty: float = SUM_PENALTY) -> np.ndarray:
    """Laplace yaklaşımı: [μ, γ, hücum(n), savunma(n)] için kovaryans (ağırlıklı Fisher bilgisi + ceza)^-1."""
    n = d.n_teams
    P = 2 + 2 * n
    eh = mu + home + att[d.hi] + dfn[d.ai]
    ea = mu + att[d.ai] + dfn[d.hi]
    wh = d.w * np.exp(np.clip(eh, -10, 5))
    wa = d.w * np.exp(np.clip(ea, -10, 5))
    m = len(d.hi)
    rows = np.repeat(np.arange(m), 4)
    cu = np.column_stack([np.zeros(m, int), np.ones(m, int), 2 + d.hi, 2 + n + d.ai]).ravel()
    U = sparse.csr_matrix((np.ones(4 * m), (rows, cu)), shape=(m, P))
    rows3 = np.repeat(np.arange(m), 3)
    cv = np.column_stack([np.zeros(m, int), 2 + d.ai, 2 + n + d.hi]).ravel()
    V = sparse.csr_matrix((np.ones(3 * m), (rows3, cv)), shape=(m, P))
    H = (U.T @ sparse.diags(wh) @ U + V.T @ sparse.diags(wa) @ V).toarray()
    H[2:2 + n, 2:2 + n] += l2 * np.eye(n) + sum_penalty
    H[2 + n:, 2 + n:] += l2 * np.eye(n) + sum_penalty
    H[np.diag_indices(P)] += 1e-9
    try:
        return np.linalg.inv(H)
    except np.linalg.LinAlgError:
        return np.linalg.pinv(H)


# --------------------------------------------------------------------------- uydurma

@dataclass
class DCParams:
    teams: np.ndarray            # takım kimlikleri (sıralı)
    att: np.ndarray
    dfn: np.ndarray
    mu: float
    home: float
    rho: float
    team_n: np.ndarray           # eğitim penceresindeki (ağırlıksız) maç sayısı
    n_train: int
    fit_day: int                 # uydurma anı (1970'ten beri gün; bu günden önceki maçlar kullanıldı)
    xi: float
    l2: float
    fit_rho: bool
    converged: bool = True
    nll: float = float("nan")    # ağırlıklı ortalama NLL (faktöriyeller dahil, ceza hariç)
    cov: np.ndarray | None = None

    def team_index(self, ids) -> np.ndarray:
        ids = np.asarray(ids, dtype=np.int64)
        pos = np.searchsorted(self.teams, ids)
        pos = np.clip(pos, 0, max(len(self.teams) - 1, 0))
        ok = (len(self.teams) > 0) & (self.teams[pos] == ids) if len(self.teams) else np.zeros(len(ids), bool)
        return np.where(ok, pos, -1)

    def predict(self, home_ids, away_ids) -> dict[str, np.ndarray]:
        """λ'lar ve (varsa) Laplace log-λ varyansları. Bilinmeyen takım: hücum = savunma = 0 (lig ortalaması),
        varyansı ceza önselinden (1/l2)."""
        hi = self.team_index(home_ids)
        ai = self.team_index(away_ids)
        att = np.append(self.att, 0.0)
        dfn = np.append(self.dfn, 0.0)
        hk = np.where(hi >= 0, hi, len(self.att))
        ak = np.where(ai >= 0, ai, len(self.att))
        eh = self.mu + self.home + att[hk] + dfn[ak]
        ea = self.mu + att[ak] + dfn[hk]
        out = {"lam_h": np.exp(eh), "lam_a": np.exp(ea), "rho": np.full(len(hi), self.rho),
               "h_n": np.where(hi >= 0, self.team_n[np.maximum(hi, 0)], 0).astype(float),
               "a_n": np.where(ai >= 0, self.team_n[np.maximum(ai, 0)], 0).astype(float)}
        if self.cov is not None:
            n = len(self.att)
            C = self.cov
            prior = 1.0 / max(self.l2, 1e-6)
            # Bilinmeyen takım için sütun/satır: kovaryansı sıfır, varyansı önsel
            Cx = np.zeros((C.shape[0] + 2, C.shape[0] + 2))
            Cx[:C.shape[0], :C.shape[0]] = C
            Cx[-2, -2] = prior   # bilinmeyen hücum
            Cx[-1, -1] = prior   # bilinmeyen savunma
            ia = lambda k: np.where(k < n, 2 + k, C.shape[0])        # noqa: E731
            idf = lambda k: np.where(k < n, 2 + n + k, C.shape[0] + 1)  # noqa: E731
            m = len(hi)
            zero, one = np.zeros(m, int), np.ones(m, int)
            u = np.stack([zero, one, ia(hk), idf(ak)], axis=1)
            v = np.stack([zero, ia(ak), idf(hk)], axis=1)
            var_h = Cx[u[:, :, None], u[:, None, :]].sum(axis=(1, 2))
            var_a = Cx[v[:, :, None], v[:, None, :]].sum(axis=(1, 2))
            cov_ha = Cx[u[:, :, None], v[:, None, :]].sum(axis=(1, 2))
            out.update({"var_lh": var_h, "var_la": var_a, "cov_lhla": cov_ha})
        return out

    def to_dict(self) -> dict[str, Any]:
        return {"teams": self.teams.tolist(), "att": self.att.tolist(), "dfn": self.dfn.tolist(), "mu": self.mu,
                "home": self.home, "rho": self.rho, "team_n": self.team_n.tolist(), "n_train": self.n_train,
                "fit_day": self.fit_day, "xi": self.xi, "l2": self.l2, "fit_rho": self.fit_rho,
                "converged": self.converged, "nll": self.nll}


def fit_dc(home_ids, away_ids, hg, ag, days, fit_day: int, *, xi: float = DEFAULT_XI, l2: float = DEFAULT_L2,
           fit_rho: bool = True, extra_teams=None, warm: dict[int, tuple[float, float]] | None = None,
           warm_globals: tuple[float, float, float] | None = None, compute_cov: bool = True,
           maxiter: int = 500) -> DCParams:
    """Tek bir uydurma. Girdiler yalnızca `fit_day`'den önceki oynanmış maçlar olmalıdır (çağıran sağlar)."""
    home_ids = np.asarray(home_ids, dtype=np.int64)
    away_ids = np.asarray(away_ids, dtype=np.int64)
    days = np.asarray(days, dtype=np.int64)
    if len(days) and days.max() >= fit_day:
        raise ValueError("Dixon-Coles: uydurma gününden sonraki/aynı günkü maç eğitimde kullanılamaz")
    teams = np.unique(np.concatenate([home_ids, away_ids] + ([np.asarray(extra_teams, np.int64)]
                                                               if extra_teams is not None else [])))
    n = len(teams)
    hi = np.searchsorted(teams, home_ids)
    ai = np.searchsorted(teams, away_ids)
    x = np.asarray(hg, dtype=float)
    y = np.asarray(ag, dtype=float)
    w = np.exp(-xi * (fit_day - days).astype(float))
    d = _Data(hi, ai, x, y, w, n)
    team_n = (np.bincount(hi, minlength=n) + np.bincount(ai, minlength=n)).astype(np.int64)
    # başlangıç
    g = np.log(max((x * w).sum() + (y * w).sum(), 1e-3) / max(2 * w.sum(), 1e-9))
    mu0, home0, rho0 = (g, 0.25, -0.05)
    if warm_globals is not None:
        mu0, home0, rho0 = warm_globals
    att0 = np.zeros(n)
    def0 = np.zeros(n)
    if warm:
        for k, t in enumerate(teams.tolist()):
            if t in warm:
                att0[k], def0[k] = warm[t]
    if fit_rho:
        theta0 = np.concatenate([[mu0, home0, np.clip(rho0, *RHO_BOUNDS)], att0, def0])
        bounds = [(None, None), (None, None), RHO_BOUNDS] + [(None, None)] * (2 * n)
    else:
        theta0 = np.concatenate([[mu0, home0], att0, def0])
        bounds = None
    res = minimize(nll_and_grad, theta0, args=(d, l2, fit_rho, 0.0), jac=True, method="L-BFGS-B",
                   bounds=bounds, options={"maxiter": maxiter, "gtol": 1e-6, "ftol": 1e-10})
    th = res.x
    mu, home, rho, att, dfn, _ = _unpack(th, n, fit_rho, 0.0)
    # ortalama NLL (ceza hariç, faktöriyeller dahil)
    f_pen, _ = nll_and_grad(th, d, 0.0, fit_rho, 0.0, sum_penalty=0.0)
    nll = float(f_pen + d.const / d.W) if d.W > 0 else float("nan")
    cov = fisher_cov(mu, home, att, dfn, d, l2) if compute_cov else None
    return DCParams(teams=teams, att=att.copy(), dfn=dfn.copy(), mu=float(mu), home=float(home),
                    rho=float(rho), team_n=team_n, n_train=int(len(x)), fit_day=int(fit_day), xi=float(xi),
                    l2=float(l2), fit_rho=bool(fit_rho), converged=bool(res.success), nll=nll, cov=cov)


# --------------------------------------------------------------------------- walk-forward

PRED_COLUMNS = ["match_id", "lam_h", "lam_a", "rho", "var_lh", "var_la", "cov_lhla", "h_n", "a_n", "n_train",
                "fit_day", "mu", "home_adv"]


def anchor_day(days: np.ndarray, refit_days: int = 7) -> np.ndarray:
    """Pazartesi hizalı yeniden uydurma anı (refit_days 7'nin katı olmalı)."""
    days = np.asarray(days, dtype=np.int64)
    return EPOCH_MONDAY + ((days - EPOCH_MONDAY) // refit_days) * refit_days


def _day(dates) -> np.ndarray:
    return pd.to_datetime(pd.Series(dates)).to_numpy().astype("datetime64[D]").astype(np.int64)


def walk_forward_league(lg: pd.DataFrame, *, xi: float, window_days: int, l2: float, fit_rho: bool,
                        start_day: int | None = None, end_day: int | None = None, refit_days: int = 7,
                        min_train: int = MIN_TRAIN, compute_cov: bool = True,
                        targets: str = "all") -> pd.DataFrame:
    """Tek lig için haftalık yeniden uydurma. lg: match_id, match_date, home_id, away_id, status, fthg, ftag.

    targets: 'all' (oynanmış + planlanmış) | 'played'.
    """
    lg = lg.sort_values(["match_date", "match_id"], kind="mergesort")
    days = _day(lg["match_date"])
    played = ((lg["status"] == "played") & lg["fthg"].notna() & lg["ftag"].notna()).to_numpy()
    hid = lg["home_id"].to_numpy(np.int64)
    aid = lg["away_id"].to_numpy(np.int64)
    hg = lg["fthg"].to_numpy(float)
    ag = lg["ftag"].to_numpy(float)
    mids = lg["match_id"].to_numpy()
    tmask = np.ones(len(lg), bool) if targets == "all" else played.copy()
    if start_day is not None:
        tmask &= days >= start_day
    if end_day is not None:
        tmask &= days < end_day
    anchors = anchor_day(days, refit_days)
    pd_days = days[played]
    p_idx = np.flatnonzero(played)
    acc: dict[str, list] = {c: [] for c in PRED_COLUMNS}
    warm: dict[int, tuple[float, float]] = {}
    warm_g = None
    for A in np.unique(anchors[tmask]):
        t_idx = np.flatnonzero(tmask & (anchors == A))
        lo = np.searchsorted(pd_days, A - window_days, side="left")
        hi_ = np.searchsorted(pd_days, A, side="left")
        tr = p_idx[lo:hi_]
        if len(tr) < min_train:
            continue
        prm = fit_dc(hid[tr], aid[tr], hg[tr], ag[tr], days[tr], int(A), xi=xi, l2=l2, fit_rho=fit_rho,
                     extra_teams=np.concatenate([hid[t_idx], aid[t_idx]]), warm=warm, warm_globals=warm_g,
                     compute_cov=compute_cov)
        warm = {int(t): (float(a), float(b)) for t, a, b in zip(prm.teams, prm.att, prm.dfn)}
        warm_g = (prm.mu, prm.home, prm.rho if fit_rho else 0.0)
        pr = prm.predict(hid[t_idx], aid[t_idx])
        k = len(t_idx)
        nan = np.full(k, np.nan)
        acc["match_id"].append(mids[t_idx])
        for c in ("lam_h", "lam_a", "rho", "h_n", "a_n"):
            acc[c].append(pr[c])
        for c in ("var_lh", "var_la", "cov_lhla"):
            acc[c].append(pr.get(c, nan))
        acc["n_train"].append(np.full(k, prm.n_train))
        acc["fit_day"].append(np.full(k, int(A)))
        acc["mu"].append(np.full(k, prm.mu))
        acc["home_adv"].append(np.full(k, prm.home))
    if not acc["match_id"]:
        return pd.DataFrame(columns=PRED_COLUMNS)
    return pd.DataFrame({c: np.concatenate(v) for c, v in acc.items()})


def walk_forward(matches: pd.DataFrame, *, xi: float = DEFAULT_XI, window_days: int = DEFAULT_WINDOW,
                 l2: float = DEFAULT_L2, fit_rho: bool = True, start=None, end=None, refit_days: int = 7,
                 min_train: int = MIN_TRAIN, leagues: list[str] | None = None, compute_cov: bool = True,
                 targets: str = "all", n_jobs: int = 1) -> pd.DataFrame:
    """Tüm ligler için haftalık örneklem dışı λ tahminleri (her lig bağımsız uydurulur)."""
    cols = ["match_id", "league_code", "match_date", "home_id", "away_id", "status", "fthg", "ftag"]
    df = matches[cols]
    if leagues is not None:
        df = df[df["league_code"].isin(leagues)]
    sd = int(_day([start])[0]) if start is not None else None
    ed = int(_day([end])[0]) if end is not None else None
    kw = dict(xi=xi, window_days=window_days, l2=l2, fit_rho=fit_rho, start_day=sd, end_day=ed,
              refit_days=refit_days, min_train=min_train, compute_cov=compute_cov, targets=targets)
    groups = [g for _, g in df.groupby("league_code", sort=True)]
    # büyük ligleri önce dağıt (yük dengesi)
    groups.sort(key=len, reverse=True)
    if n_jobs and n_jobs > 1 and len(groups) > 1:
        from joblib import Parallel, delayed

        parts = Parallel(n_jobs=n_jobs, backend="loky")(delayed(walk_forward_league)(g, **kw) for g in groups)
    else:
        parts = [walk_forward_league(g, **kw) for g in groups]
    parts = [p for p in parts if len(p)]
    if not parts:
        return pd.DataFrame(columns=PRED_COLUMNS)
    return pd.concat(parts, ignore_index=True)


def fit_league_at(lg: pd.DataFrame, as_of, *, xi: float = DEFAULT_XI, window_days: int = DEFAULT_WINDOW,
                  l2: float = DEFAULT_L2, fit_rho: bool = True, extra_teams=None,
                  min_train: int = MIN_TRAIN) -> DCParams | None:
    """Canlı tahmin için tek uydurma: `as_of` gününden önce oynanmış lig maçları (pencere içinde)."""
    A = int(_day([as_of])[0])
    days = _day(lg["match_date"])
    played = ((lg["status"] == "played") & lg["fthg"].notna() & lg["ftag"].notna()).to_numpy()
    m = played & (days < A) & (days >= A - window_days)
    if m.sum() < min_train:
        return None
    return fit_dc(lg["home_id"].to_numpy()[m], lg["away_id"].to_numpy()[m], lg["fthg"].to_numpy()[m],
                  lg["ftag"].to_numpy()[m], days[m], A, xi=xi, l2=l2, fit_rho=fit_rho, extra_teams=extra_teams)


# --------------------------------------------------------------------------- belirsizlik

def sample_lambdas(lam_h: float, lam_a: float, var_lh: float, var_la: float, cov_lhla: float,
                   n: int = 400, seed: int = 0) -> tuple[np.ndarray, np.ndarray]:
    """Laplace yaklaşımı: (log λ_ev, log λ_dep) ~ N(ortalama, Σ) örnekleri."""
    rng = np.random.default_rng(seed)
    mean = np.log([lam_h, lam_a])
    S = np.array([[var_lh, cov_lhla], [cov_lhla, var_la]], dtype=float)
    if not np.all(np.isfinite(S)):
        return np.full(n, lam_h), np.full(n, lam_a)
    S = (S + S.T) / 2 + 1e-12 * np.eye(2)
    try:
        z = rng.multivariate_normal(mean, S, size=n, method="cholesky")
    except np.linalg.LinAlgError:
        z = rng.multivariate_normal(mean, S, size=n, method="eigh")
    return np.exp(z[:, 0]), np.exp(z[:, 1])
