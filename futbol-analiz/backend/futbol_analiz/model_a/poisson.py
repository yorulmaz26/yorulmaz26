"""Bağımsız Poisson bileşeni (Maher 1982): Dixon-Coles'un ρ = 0 özel hâli.

λ_ev = exp(μ + ev_avantajı + hücum_ev + savunma_dep), λ_dep = exp(μ + hücum_dep + savunma_ev); skorlar bağımsız
Poisson. Kestirim, Dixon-Coles ile AYNI zaman ağırlıklı, L2 büzülmeli olabilirlik ile yapılır (yalnızca ρ sabit 0);
bu yüzden kod tekrarı yerine `dixon_coles` fonksiyonları `fit_rho=False` ile çağrılır. Hiperparametreler
(ξ, pencere, L2) Dixon-Coles için seçilenlerle aynıdır (pipeline.select_dc_hyper).
"""
from __future__ import annotations

import pandas as pd

from . import dixon_coles as dc
from .dixon_coles import DCParams

__all__ = ["fit_league_at_poisson", "fit_poisson", "poisson_matrix", "walk_forward_poisson"]


def fit_poisson(home_ids, away_ids, hg, ag, days, fit_day: int, *, xi: float = dc.DEFAULT_XI,
                l2: float = dc.DEFAULT_L2, extra_teams=None, warm=None, warm_globals=None,
                compute_cov: bool = False, maxiter: int = 500) -> DCParams:
    """Tek Poisson uydurması (ρ = 0). Eğitim satırları `fit_day`'den önce olmalıdır; aksi hâlde ValueError."""
    return dc.fit_dc(home_ids, away_ids, hg, ag, days, fit_day, xi=xi, l2=l2, fit_rho=False,
                     extra_teams=extra_teams, warm=warm, warm_globals=warm_globals, compute_cov=compute_cov,
                     maxiter=maxiter)


def walk_forward_poisson(matches: pd.DataFrame, *, xi: float = dc.DEFAULT_XI,
                         window_days: int = dc.DEFAULT_WINDOW, l2: float = dc.DEFAULT_L2, start=None, end=None,
                         refit_days: int = 7, min_train: int = dc.MIN_TRAIN, leagues: list[str] | None = None,
                         compute_cov: bool = False, targets: str = "all", n_jobs: int = 1) -> pd.DataFrame:
    """Haftalık (Pazartesi hizalı) örneklem dışı Poisson λ tahminleri. Sütunlar: dixon_coles.PRED_COLUMNS
    (rho her satırda 0)."""
    return dc.walk_forward(matches, xi=xi, window_days=window_days, l2=l2, fit_rho=False, start=start, end=end,
                           refit_days=refit_days, min_train=min_train, leagues=leagues, compute_cov=compute_cov,
                           targets=targets, n_jobs=n_jobs)


def fit_league_at_poisson(lg: pd.DataFrame, as_of, *, xi: float = dc.DEFAULT_XI,
                          window_days: int = dc.DEFAULT_WINDOW, l2: float = dc.DEFAULT_L2, extra_teams=None,
                          min_train: int = dc.MIN_TRAIN) -> DCParams | None:
    """Canlı tahmin için tek lig uydurması: `as_of`'tan önce oynanmış maçlar (pencere içinde)."""
    return dc.fit_league_at(lg, as_of, xi=xi, window_days=window_days, l2=l2, fit_rho=False,
                            extra_teams=extra_teams, min_train=min_train)


def poisson_matrix(lam_h, lam_a, max_goals: int = dc.MAX_GOALS):
    """Bağımsız Poisson skor matrisi (0..max_goals, toplam 1'e normalleştirilmiş)."""
    return dc.score_matrix(lam_h, lam_a, 0.0, max_goals)
