"""Oran profili kümeleri (açıklayıcı) — KMeans (k silüetle) ve GMM (k BIC ile).

Özellikler: marjsız 1X2 + Üst 2.5 olasılığı (eksikse eğitim ortalaması; oran kaydı tutulur) ve closing
modunda hareket büyüklüğü. Küme etiketleri merkezden otomatik Türkçe üretilir. Küme başına gözlenen
sonuç dağılımı vs ima edilen (maçların kendi marjsız olasılıkları ortalaması) hesaplanır; istenirse
yalnızca belirli bir tarihten ÖNCEKİ maçlarla (zaman içinde nokta).
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any

import numpy as np
import pandas as pd
from sklearn.cluster import KMeans
from sklearn.metrics import silhouette_score
from sklearn.mixture import GaussianMixture

from .stats import pb_multinomial_test, wilson_ci

BASE_FEATURES = ["p_H", "p_D", "p_A", "p_O25"]
CLUSTER_FEATURES = {"early": BASE_FEATURES, "closing": BASE_FEATURES + ["mv_abs"]}


def cluster_label(c: dict[str, float], o25_reliable: bool = True) -> str:
    """Merkez olasılıklarından Türkçe küme adı."""
    h, d, a = c["p_H"], c["p_D"], c["p_A"]
    if h >= 0.65:
        base = "Güçlü ev sahibi favorisi"
    elif a >= 0.55:
        base = "Güçlü deplasman favorisi"
    elif h >= 0.50:
        base = "Ev sahibi favorisi"
    elif a >= 0.42:
        base = "Deplasman favorisi"
    elif h - a >= 0.10:
        base = "Hafif ev sahibi favorisi"
    elif a - h >= 0.05:
        base = "Hafif deplasman favorisi"
    else:
        base = "Dengeli maç"
    extra = []
    if d >= 0.29:
        extra.append("yüksek beraberlik olasılığı")
    o = c.get("p_O25")
    if o25_reliable and o is not None and np.isfinite(o):
        if o >= 0.57:
            extra.append("gollü beklenti")
        elif o <= 0.44:
            extra.append("düşük gol beklentisi")
    mv = c.get("mv_abs")
    if mv is not None and np.isfinite(mv) and mv >= 0.045:
        extra.append("belirgin oran hareketi")
    return base + (", " + ", ".join(extra) if extra else "")


@dataclass
class ClusterModel:
    mode: str
    features: list[str]
    mean: np.ndarray
    sd: np.ndarray
    fill: dict[str, float]
    model: Any
    method: str
    k: int
    labels: dict[int, str] = field(default_factory=dict)
    centers: list[dict[str, float]] = field(default_factory=list)
    selection: list[dict[str, Any]] = field(default_factory=list)
    imputed_share: dict[int, float] = field(default_factory=dict)
    fit_end: str | None = None

    def _X(self, df: pd.DataFrame) -> tuple[np.ndarray, np.ndarray]:
        cols = []
        imputed = np.zeros(len(df), dtype=bool)
        for f in self.features:
            v = pd.to_numeric(df[f], errors="coerce").to_numpy(dtype=float) if f in df else np.full(len(df), np.nan)
            miss = ~np.isfinite(v)
            imputed |= miss
            cols.append(np.where(miss, self.fill[f], v))
        X = np.column_stack(cols)
        return (X - self.mean) / self.sd, imputed

    def predict(self, df: pd.DataFrame) -> np.ndarray:
        Z, _ = self._X(df)
        ok = np.isfinite(df["p_H"].to_numpy(dtype=float))
        out = np.full(len(df), -1, dtype=int)
        if ok.any():
            out[ok] = self.model.predict(Z[ok])
        return out

    def label(self, c: int) -> str:
        return self.labels.get(int(c), f"Küme {c}")


def fit_clusters(profiles: pd.DataFrame, mode: str, *, k_range=range(3, 11), method: str = "kmeans",
                 sample: int = 20000, seed: int = 0, fit_end: Any | None = None) -> ClusterModel:
    """KMeans (k silüet ile) ya da GMM (k BIC ile) kümeleme. fit_end verilirse yalnızca öncesi kullanılır."""
    df = profiles
    if fit_end is not None:
        df = df[pd.to_datetime(df["match_date"]) < pd.Timestamp(fit_end)]
    feats = [f for f in CLUSTER_FEATURES[mode] if f in df.columns and pd.to_numeric(df[f], errors="coerce").notna().any()]
    df = df[np.isfinite(df["p_H"].to_numpy(dtype=float))]
    raw = np.column_stack([pd.to_numeric(df[f], errors="coerce").to_numpy(dtype=float) for f in feats])
    fill = {f: float(np.nanmean(raw[:, i])) for i, f in enumerate(feats)}
    X = np.where(np.isfinite(raw), raw, np.array([fill[f] for f in feats]))
    mu = X.mean(axis=0)
    sd = X.std(axis=0)
    sd = np.where(sd > 1e-9, sd, 1.0)
    Z = (X - mu) / sd
    rng = np.random.default_rng(seed)
    idx = rng.choice(len(Z), size=min(sample, len(Z)), replace=False)
    Zs = Z[idx]
    sel = []
    best = None
    for k in k_range:
        if k >= len(Zs):
            break
        if method == "gmm":
            m = GaussianMixture(n_components=k, covariance_type="full", random_state=seed, n_init=2).fit(Zs)
            score = float(m.bic(Zs))
            lab = m.predict(Zs)
            sil = float(silhouette_score(Zs, lab, sample_size=min(5000, len(Zs)), random_state=seed)) \
                if len(np.unique(lab)) > 1 else float("nan")
            sel.append({"k": k, "bic": score, "silhouette": sil})
            key = score
        else:
            m = KMeans(n_clusters=k, n_init=4, random_state=seed).fit(Zs)
            sil = float(silhouette_score(Zs, m.labels_, sample_size=min(5000, len(Zs)), random_state=seed))
            sel.append({"k": k, "silhouette": sil, "inertia": float(m.inertia_)})
            key = -sil
        if best is None or key < best[0]:
            best = (key, k, m)
    _, k, model = best
    cm = ClusterModel(mode, feats, mu, sd, fill, model, method, k, selection=sel,
                      fit_end=None if fit_end is None else str(pd.Timestamp(fit_end).date()))
    centers_z = model.cluster_centers_ if method != "gmm" else model.means_
    centers = centers_z * sd + mu
    lab_all = cm.predict(df)
    _, imputed = cm._X(df)
    labels = {}
    used: dict[str, int] = {}
    for c in range(k):
        cd = {f: float(centers[c, i]) for i, f in enumerate(feats)}
        # olasılık merkezini simplekse geri getir
        s = cd["p_H"] + cd["p_D"] + cd["p_A"]
        for f in ("p_H", "p_D", "p_A"):
            cd[f] /= s
        share = float(imputed[lab_all == c].mean()) if (lab_all == c).any() else 0.0
        cm.imputed_share[c] = share
        name = cluster_label(cd, o25_reliable=share < 0.2)
        if name in used:
            used[name] += 1
            name = f"{name} ({used[name]})"
        else:
            used[name] = 1
        labels[c] = name
        cd["id"] = c
        cd["label"] = name
        cd["n_fit"] = int((lab_all == c).sum())
        cm.centers.append(cd)
    cm.labels = labels
    return cm


def cluster_outcomes(cm: ClusterModel, df: pd.DataFrame, labels: np.ndarray | None = None,
                     before: Any | None = None) -> list[dict[str, Any]]:
    """Küme başına gözlenen vs ima edilen sonuç dağılımı (oynanmış maçlar; before verilirse öncesi)."""
    lab = cm.predict(df) if labels is None else labels
    played = df["hit_H"].notna().to_numpy() if "hit_H" in df else np.zeros(len(df), dtype=bool)
    if before is not None:
        played = played & (pd.to_datetime(df["match_date"]).to_numpy() < np.datetime64(pd.Timestamp(before)))
    out = []
    for c in range(cm.k):
        m = played & (lab == c)
        n = int(m.sum())
        row: dict[str, Any] = {"id": c, "label": cm.label(c), "n": n}
        if n:
            obs = np.array([df["hit_H"].to_numpy(dtype=float)[m].sum(), df["hit_D"].to_numpy(dtype=float)[m].sum(),
                            df["hit_A"].to_numpy(dtype=float)[m].sum()])
            exp = np.array([df["p_H"].to_numpy(dtype=float)[m].sum(), df["p_D"].to_numpy(dtype=float)[m].sum(),
                            df["p_A"].to_numpy(dtype=float)[m].sum()])
            lo, hi = wilson_ci(obs, np.full(3, n))
            # maç bazında olasılıklarla Poisson-multinom ki-kare (sd = 2); sabit olasılıklı Pearson'dan doğru
            test = pb_multinomial_test(df[["p_H", "p_D", "p_A"]].to_numpy(dtype=float)[m],
                                       df[["hit_H", "hit_D", "hit_A"]].to_numpy(dtype=float)[m])
            row.update({
                "outcome_dist": {"home": obs[0] / n, "draw": obs[1] / n, "away": obs[2] / n},
                "outcome_ci": {"home": [lo[0], hi[0]], "draw": [lo[1], hi[1]], "away": [lo[2], hi[2]]},
                "implied_dist": {"home": exp[0] / n, "draw": exp[1] / n, "away": exp[2] / n},
                "chi2": test["statistic"], "p_value": test["p_value"],
            })
            if "o25" in df:
                ok = m & np.isfinite(df["o25"].to_numpy(dtype=float)) & np.isfinite(df["p_O25"].to_numpy(dtype=float))
                if ok.any():
                    row["over25_rate"] = float(df["o25"].to_numpy(dtype=float)[ok].mean())
                    row["over25_implied"] = float(df["p_O25"].to_numpy(dtype=float)[ok].mean())
        out.append(row)
    return out
