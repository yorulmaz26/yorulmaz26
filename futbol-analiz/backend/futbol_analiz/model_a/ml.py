"""LightGBM bileşeni: çok sınıflı 1X2, ikili Üst 2.5 ve ikili KG (karşılıklı gol).

* Tüm ligler birlikte eğitilir; lig özellikleri (kategorik `league_idx`, seviye, lig ortalamaları) dahildir.
* Girdi: `features.builder.model_feature_columns` (zaman içinde nokta özellikleri) + Dixon-Coles'un ÖRNEKLEM
  DIŞI λ'ları (`dc_lam_h`, `dc_lam_a`; haftalık walk-forward çıktısı — her satır için yalnızca o maçın
  haftasından önce uydurulmuş parametrelerden).
* Katman Y için: genişleyen pencere — yalnızca Y'den önceki katmanlar. Erken durdurma: eğitimin son katmanı
  (Y−1) doğrulama; ardından bulunan tur sayısıyla (veri oranına göre en çok %25 artırılarak) tüm Y öncesi veriyle
  yeniden eğitilir. Kutu (bin) sınırları da yalnızca eğitim satırlarından kurulur.
* En fazla 2 iş parçacığı (num_threads=2).
"""
from __future__ import annotations

import time
from dataclasses import dataclass, field
from typing import Any

import lightgbm as lgb
import numpy as np
import pandas as pd

from ..features.builder import model_feature_columns

LGB_PARAMS: dict[str, Any] = dict(
    learning_rate=0.05, num_leaves=15, min_data_in_leaf=500, feature_fraction=0.5, bagging_fraction=0.5,
    bagging_freq=1, lambda_l2=10.0, max_bin=31, num_threads=2, verbose=-1, seed=7, force_col_wise=True,
    deterministic=True,
)
TARGETS: dict[str, dict[str, Any]] = {
    "1x2": {"objective": "multiclass", "num_class": 3},
    "over25": {"objective": "binary"},
    "btts": {"objective": "binary"},
}
DC_FEATURES = ["dc_lam_h", "dc_lam_a"]
CATEGORICAL = ["league_idx"]
MAX_ROUNDS = 3000
EARLY_STOP = 30
MIN_ROUNDS = 10
REFIT_SCALE_CAP = 1.25


# Model A hattının ara çıktıları (bileşen olasılıkları, DC/Poisson meta sütunları, nihai olasılıklar, bayraklar).
# Bunlar özellik tablosunun parçası değildir; LightGBM girdisine yalnızca DC_FEATURES (λ'lar) açıkça eklenir.
# (Denetim düzeltmesi: önceden `played`, `dc_fit_day` (takvim zamanı), `comp_dc_*`, `comp_poisson_*` vb. OOS
# eğitimine kendiliğinden giriyor, canlı modele girmiyordu → OOS ve canlı LightGBM farklı modellerdi.)
PIPELINE_PREFIXES = ("comp_", "dc_", "pois_", "lgb_", "pA_", "unc_", "ipf_")
PIPELINE_COLUMNS = {"played", "fold", "y", "over25", "btts"}


def feature_columns(features: pd.DataFrame) -> list[str]:
    """LightGBM girdileri: zaman içinde nokta özellikleri (`model_feature_columns`) + DC örneklem dışı λ'ları.

    Girdi tablosunda hattın ara sütunları bulunsa bile sonuç aynıdır (OOS ve canlı model aynı özellik kümesi)."""
    cols = [c for c in model_feature_columns(features)
            if not c.startswith(PIPELINE_PREFIXES) and c not in PIPELINE_COLUMNS
            and not pd.api.types.is_bool_dtype(features[c])]
    return cols + [c for c in DC_FEATURES if c in features.columns]


def targets_from(fthg: np.ndarray, ftag: np.ndarray) -> dict[str, np.ndarray]:
    hg = np.asarray(fthg, dtype=float)
    ag = np.asarray(ftag, dtype=float)
    y = np.where(hg > ag, 0, np.where(hg == ag, 1, 2))
    return {"1x2": y, "over25": ((hg + ag) > 2.5).astype(int), "btts": ((hg > 0) & (ag > 0)).astype(int)}


def _dataset(X: np.ndarray, y: np.ndarray, cols: list[str], params: dict, reference=None) -> lgb.Dataset:
    cat = [c for c in CATEGORICAL if c in cols]
    return lgb.Dataset(X, label=y, feature_name=cols, categorical_feature=cat, free_raw_data=True,
                       reference=reference, params={"max_bin": params.get("max_bin", 255), "verbose": -1})


@dataclass
class LGBBundle:
    feature_cols: list[str]
    boosters: dict[str, lgb.Booster] = field(default_factory=dict)
    best_iter: dict[str, int] = field(default_factory=dict)
    rounds: dict[str, int] = field(default_factory=dict)
    info: dict[str, Any] = field(default_factory=dict)

    def matrix(self, df: pd.DataFrame) -> np.ndarray:
        X = np.empty((len(df), len(self.feature_cols)), dtype=np.float32)
        for j, c in enumerate(self.feature_cols):
            X[:, j] = df[c].to_numpy(np.float32) if c in df.columns else np.nan
        return X

    def predict(self, df: pd.DataFrame) -> dict[str, np.ndarray]:
        X = self.matrix(df)
        out = {}
        for t, b in self.boosters.items():
            p = b.predict(X)
            out[t] = np.asarray(p, dtype=float)
        return out

    def importance(self, target: str = "1x2", top: int = 25) -> list[dict[str, Any]]:
        b = self.boosters.get(target)
        if b is None:
            return []
        g = b.feature_importance("gain")
        tot = float(g.sum()) or 1.0
        order = np.argsort(g)[::-1][:top]
        return [{"feature": self.feature_cols[i], "gain_share": float(g[i] / tot)} for i in order]


def fit_bundle(train: pd.DataFrame, feature_cols: list[str], val_mask: np.ndarray, *,
               params: dict | None = None, targets: tuple[str, ...] = tuple(TARGETS),
               max_rounds: int = MAX_ROUNDS, early_stop: int = EARLY_STOP, refit: bool = True) -> LGBBundle:
    """train: oynanmış maçlar (fthg, ftag + özellik sütunları). val_mask: erken durdurma doğrulama satırları
    (eğitimin son katmanı). refit=True ise bulunan tur sayısıyla tüm satırlarla yeniden eğitilir."""
    params = {**LGB_PARAMS, **(params or {})}
    val_mask = np.asarray(val_mask, dtype=bool)
    bundle = LGBBundle(feature_cols=list(feature_cols))
    X_all = bundle.matrix(train)
    tg = targets_from(train["fthg"].to_numpy(), train["ftag"].to_numpy())
    tr_mask = ~val_mask
    for t in targets:
        t0 = time.time()
        p = {**params, **TARGETS[t]}
        y = tg[t]
        if val_mask.sum() >= 50 and tr_mask.sum() >= 200:
            dtr = _dataset(X_all[tr_mask], y[tr_mask], bundle.feature_cols, p)
            dva = _dataset(X_all[val_mask], y[val_mask], bundle.feature_cols, p, reference=dtr)
            b0 = lgb.train(p, dtr, max_rounds, valid_sets=[dva],
                           callbacks=[lgb.early_stopping(early_stop, verbose=False)])
            best = max(int(b0.best_iteration or b0.current_iteration()), MIN_ROUNDS)
            bundle.best_iter[t] = best
            if refit:
                scale = min(len(y) / max(tr_mask.sum(), 1), REFIT_SCALE_CAP)
                n_rounds = max(int(round(best * scale)), MIN_ROUNDS)
                d_all = _dataset(X_all, y, bundle.feature_cols, p)
                b = lgb.train(p, d_all, n_rounds)
            else:
                n_rounds = best
                b = b0
        else:
            n_rounds = 100
            bundle.best_iter[t] = n_rounds
            b = lgb.train(p, _dataset(X_all, y, bundle.feature_cols, p), n_rounds)
        bundle.boosters[t] = b
        bundle.rounds[t] = int(n_rounds)
        bundle.info[t] = {"seconds": round(time.time() - t0, 2), "n_train": len(y),
                          "n_val": int(val_mask.sum()), "best_iter": bundle.best_iter[t], "rounds": int(n_rounds)}
    return bundle
