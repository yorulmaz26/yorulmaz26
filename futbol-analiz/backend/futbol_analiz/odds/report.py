"""API.md §5 `model_b` içindeki oran blokları: market, odds_history, similar, cluster, patterns.

Canlı artefakt (`odds_live_{mode}.joblib`, pipeline.fit_live) okunur. Oynanmış (geçmiş) bir maç için de
çalışır: maçın analiz anındaki bilgiyle — komşular yalnızca maç tarihinin ay başından önce oynanmış maçlar,
küme sonuç istatistikleri yalnızca maç tarihinden önceki maçlar, örüntüler maçın katmanının kaydı;
`early` modunda kapanış oranı ve sonuç hiçbir blokta kullanılmaz/gösterilmez.
"""
from __future__ import annotations

from functools import lru_cache
from typing import Any

import joblib
import numpy as np
import pandas as pd

from ..config import get_settings
from .common import fmt_p, fmt_pct, fold_of, iso
from .margin import METHOD_LABELS, METHODS, devig, overround
from .market import BOOKMAKER_NAMES
from .patterns import PatternRegistry, discover, pattern_record
from .profiles import FEATURE_LABELS
from .similarity import (
    METRIC_LABELS,
    KnnConfig,
    KnnEngine,
    dirichlet_interval,
    raw_interval,
)

PROFILE_KEYS = {
    "early": ["fav_prob", "log_ha_ratio", "draw_pos", "margin", "disp_mean", "maxavg_mean", "ps_b365_H", "p_O25",
              "elo_diff", "elo_gap", "lg_goals", "lg_home_adv", "tier", "n_bk"],
}
PROFILE_KEYS["closing"] = PROFILE_KEYS["early"] + ["mv_H", "mv_D", "mv_A", "mv_abs", "sharp_any"]
PHASE_LABEL = {"early": "Erken", "closing": "Kapanış", "collected": "Toplandı", "opening": "Açılış"}


def _f(x: Any, nd: int = 5) -> float | None:
    try:
        v = float(x)
    except (TypeError, ValueError):
        return None
    return round(v, nd) if np.isfinite(v) else None


def _probs(a) -> dict[str, float | None]:
    a = np.asarray(a, dtype=float)
    return {"home": _f(a[0]), "draw": _f(a[1]), "away": _f(a[2])}


class LiveOdds:
    """Yüklenmiş canlı artefakt + tembel kNN motoru."""

    def __init__(self, art: dict[str, Any]):
        self.art = art
        self.mode: str = art["mode"]
        self.profiles: pd.DataFrame = art["profiles"]
        self._by_id = pd.Series(np.arange(len(self.profiles)), index=self.profiles["match_id"].to_numpy())
        self._engine: KnnEngine | None = None
        self.cfg = KnnConfig.from_dict(art["knn"]["config"])

    @classmethod
    def load(cls, mode: str) -> LiveOdds:
        return _load(mode)

    def row(self, match_id: int) -> pd.Series | None:
        i = self._by_id.get(int(match_id))
        if i is None:
            return None
        if isinstance(i, pd.Series):
            i = i.iloc[0]
        return self.profiles.iloc[int(i)]

    @property
    def engine(self) -> KnnEngine:
        if self._engine is None:
            self._engine = KnnEngine(self.profiles, self.mode, self.cfg)
        return self._engine

    def registry(self, fold: int) -> PatternRegistry:
        regs = self.art.get("registries", {})
        if int(fold) not in regs:
            from .common import fold_start
            r = discover(self.profiles, self.mode, fold_start(fold - 2), fold_start(fold))
            r.table = r.table[r.table["status"].isin(["dogrulandi", "dogrulanamadi"])].reset_index(drop=True)
            regs[int(fold)] = r
        return regs[int(fold)]


@lru_cache(maxsize=2)
def _load(mode: str) -> LiveOdds:
    p = get_settings().artifacts_dir / f"odds_live_{mode}.joblib"
    if not p.exists():
        raise FileNotFoundError(str(p))
    return LiveOdds(joblib.load(p))


def clear_cache() -> None:
    _load.cache_clear()


def _live(mode: str, live: LiveOdds | None) -> LiveOdds:
    return live if live is not None else _load(mode)


def _odds_long(match_id: int, odds_long: pd.DataFrame | None) -> pd.DataFrame:
    if odds_long is not None:
        return odds_long[odds_long["match_id"] == match_id]
    from ..data.loader import load_odds_long
    return load_odds_long(match_ids=[int(match_id)])


def _allowed_phases(mode: str) -> tuple[str, ...]:
    return ("early", "collected", "closing", "opening") if mode == "closing" else ("early", "collected", "opening")


def unavailable_reason(match_id: int, mode: str, live: LiveOdds | None = None) -> str | None:
    lv = _live(mode, live)
    if lv.row(match_id) is not None:
        return None
    if mode == "closing":
        return "Bu maç için kapanış oranı yok (gelecek maçlarda kapanış oranı yayımlanmaz); erken analiz modunu kullanın."
    return "Bu maç için erken oran yok."


# ----------------------------------------------------------------------------- market

def build_market_block(match_id: int, mode: str = "early", live: LiveOdds | None = None,
                       odds_long: pd.DataFrame | None = None) -> dict[str, Any] | None:
    lv = _live(mode, live)
    r = lv.row(match_id)
    if r is None:
        return None
    phase = "closing" if mode == "closing" else "early"
    o = np.array([r["o_H"], r["o_D"], r["o_A"]], dtype=float)
    methods = []
    if np.all(np.isfinite(o)):
        for m in METHODS:
            methods.append({"method": m, "label": METHOD_LABELS[m], "probs": _probs(devig(o, m))})
    ol = _odds_long(match_id, odds_long)
    bks = []
    ou = None
    if len(ol):
        x = ol[(ol["market"] == "1X2") & ol["phase"].isin(_allowed_phases(mode))]
        for _, q in x.sort_values(["phase", "bk"]).iterrows():
            oo = np.array([q["o1"], q["ox"], q["o2"]], dtype=float)
            ok = np.all(np.isfinite(oo) & (oo > 1))
            bks.append({"code": q["bk"], "name": BOOKMAKER_NAMES.get(q["bk"], q.get("bk_name") or q["bk"]),
                        "phase": q["phase"], "captured_at": None if pd.isna(q["captured_at"]) else
                        pd.Timestamp(q["captured_at"]).strftime("%Y-%m-%dT%H:%M:%SZ"),
                        "odds": {"home": _f(oo[0]), "draw": _f(oo[1]), "away": _f(oo[2])},
                        "overround": _f(overround(oo)) if ok else None,
                        "fair": _probs(devig(oo, "multiplicative")) if ok else None})
        ouq = ol[(ol["market"] == "OU") & (ol["line"] == 2.5) & (ol["phase"] == phase)]
        if len(ouq):
            pref = [r["mkt_bk"], "AVG", "PS", "B365", "MAX", "BFE"]
            ouq = ouq.assign(_o=ouq["bk"].map({b: i for i, b in enumerate(pref)}).fillna(99)).sort_values("_o")
            q = ouq.iloc[0]
            oo = np.array([q["o1"], q["o2"]], dtype=float)
            if np.all(np.isfinite(oo) & (oo > 1)):
                pp = devig(oo, r["mkt_method"] if isinstance(r["mkt_method"], str) else "multiplicative")
                ou = {"odds": {"over": _f(oo[0]), "under": _f(oo[1])}, "probs": {"over": _f(pp[0]), "under": _f(pp[1])},
                      "bookmaker": q["bk"], "phase": phase}
    if ou is None and np.isfinite(r.get("p_O25", np.nan)):
        ou = {"odds": None, "probs": {"over": _f(r["p_O25"]), "under": _f(1 - r["p_O25"])},
              "bookmaker": r.get("p_O25_bk"), "phase": phase}
    prof = []
    for k in PROFILE_KEYS[mode]:
        if k in r.index:
            v = _f(r[k])
            prof.append({"key": k, "label": FEATURE_LABELS.get(k, k), "value": v})
    cons = {"bookmaker": r["mkt_bk"], "bookmaker_name": BOOKMAKER_NAMES.get(r["mkt_bk"], r["mkt_bk"]),
            "method": r["mkt_method"], "method_label": METHOD_LABELS.get(r["mkt_method"], r["mkt_method"]),
            "overround": _f(r["overround"]), "probs": _probs([r["p_H"], r["p_D"], r["p_A"]]),
            "odds": {"home": _f(o[0]), "draw": _f(o[1]), "away": _f(o[2])},
            "selection_note": "Şirket ve marj yöntemi, maçın katmanından önceki verilerde log-loss ile seçildi."}
    out = {"phase": phase, "consensus": cons, "methods": methods, "bookmakers": bks, "ou25": ou, "profile": prof,
           "n_bookmakers": int(r["n_bk"]) if np.isfinite(r.get("n_bk", np.nan)) else 0}
    if mode == "closing":
        out["early_consensus"] = {"probs": _probs([r["pe_H"], r["pe_D"], r["pe_A"]]), "bookmaker": r.get("pe_bk"),
                                  "method": r.get("pe_method")}
        out["movement"] = {"bookmaker": r.get("mv_bk"), "probs_change": _probs([r.get("mv_H"), r.get("mv_D"),
                                                                                r.get("mv_A")]),
                           "magnitude": _f(r.get("mv_abs")), "sharp": None if not np.isfinite(r.get("sharp_any", np.nan))
                           else bool(r["sharp_any"] == 1)}
    return out


# ----------------------------------------------------------------------------- oran geçmişi

def build_odds_history(match_id: int, mode: str = "early", odds_long: pd.DataFrame | None = None,
                       live: LiveOdds | None = None) -> dict[str, Any]:
    ol = _odds_long(match_id, odds_long)
    note = "Geçmiş maçlarda yalnızca erken ve kapanış noktaları vardır; gelecek maçlarda sistemin toplayıcısının " \
           "zaman damgalı anlık görüntüleri eklenir."
    if mode == "early":
        note += " Erken analiz modunda kapanış oranları gösterilmez."
    series = []
    if len(ol):
        x = ol[(ol["market"] == "1X2") & ol["phase"].isin(_allowed_phases(mode))].copy()
        order = {"opening": 0, "early": 1, "collected": 2, "closing": 3}
        x["_o"] = x["phase"].map(order)
        x["_t"] = pd.to_datetime(x["captured_at"], utc=True)
        for bk, g in x.groupby("bk"):
            g = g.sort_values(["_o", "_t"])
            pts = []
            for _, q in g.iterrows():
                ts = None if pd.isna(q["_t"]) else q["_t"].strftime("%Y-%m-%dT%H:%M:%SZ")
                lab = PHASE_LABEL.get(q["phase"], q["phase"])
                if q["phase"] == "collected" and ts:
                    lab = f"Toplandı {q['_t'].strftime('%d.%m %H:%M')}"
                pts.append({"label": lab, "phase": q["phase"], "captured_at": ts, "home": _f(q["o1"]),
                            "draw": _f(q["ox"]), "away": _f(q["o2"])})
            series.append({"bookmaker": bk, "name": BOOKMAKER_NAMES.get(bk, bk), "points": pts})
        pri = {"AVG": 0, "PS": 1, "B365": 2, "MAX": 3, "BFE": 4}
        series.sort(key=lambda s: (pri.get(s["bookmaker"], 9), s["bookmaker"]))
    return {"note": note, "series": series}


# ----------------------------------------------------------------------------- benzer maçlar

def build_similar_block(match_id: int, mode: str = "early", live: LiveOdds | None = None,
                        n_show: int = 25) -> dict[str, Any] | None:
    lv = _live(mode, live)
    r = lv.row(match_id)
    if r is None:
        return None
    res = lv.engine.neighbors_for(int(match_id), lv.cfg)
    if res is None:
        return None
    ag = res["agg"]
    df = lv.engine.df
    p_t = np.array([r["p_H"], r["p_D"], r["p_A"]], dtype=float)
    lo_r, hi_r = raw_interval(ag)
    lo_s, hi_s = dirichlet_interval(ag, p_t, lv.cfg.alpha)
    nb, dist, w = res["neighbors"], res["dist"], res["weights"]
    sub = df.iloc[nb]
    chi2, pdev = float(ag["dev_chi2"]), float(ag["dev_p"])
    sig = bool(np.isfinite(pdev) and pdev < 0.05)
    if sig:
        diff = np.asarray(ag["raw"]) - np.asarray(ag["impl"])
        j = int(np.argmax(np.abs(diff)))
        lab = ["ev sahibi galibiyeti", "beraberlik", "deplasman galibiyeti"][j]
        text = (f"Benzer maçların sonuçları, kendi oranlarının ima ettiğinden anlamlı biçimde sapıyor (p={fmt_p(pdev)}); "
                f"en büyük fark {lab}: gözlenen {fmt_pct(ag['raw'][j])}, ima edilen {fmt_pct(ag['impl'][j])}.")
    else:
        text = (f"Benzer maçların sonuçları, kendi oranlarının ima ettiğinden anlamlı biçimde sapmıyor "
                f"(p={fmt_p(pdev)}).")
    # skor dağılımı (ağırlıklı)
    sc = sub[["fthg", "ftag"]].to_numpy(dtype=float)
    okc = np.all(np.isfinite(sc), axis=1)
    scores = {}
    for (h, a), ww in zip(sc[okc].astype(int), w[okc]):
        scores[(h, a)] = scores.get((h, a), 0.0) + ww
    tot = sum(scores.values()) or 1.0
    score_dist = [{"score": f"{h}-{a}", "home": h, "away": a, "p": _f(v / tot)}
                  for (h, a), v in sorted(scores.items(), key=lambda t: -t[1])[:10]]
    matches = []
    for i in range(min(n_show, len(nb))):
        q = sub.iloc[i]
        if mode == "closing":
            odds = {"home": _f(q.get("oe_H")), "draw": _f(q.get("oe_D")), "away": _f(q.get("oe_A"))}
            closing = {"home": _f(q["o_H"]), "draw": _f(q["o_D"]), "away": _f(q["o_A"])}
        else:
            odds = {"home": _f(q["o_H"]), "draw": _f(q["o_D"]), "away": _f(q["o_A"])}
            closing = None
        y = q["y"]
        matches.append({"id": int(q["match_id"]), "date": iso(q["match_date"]), "league_code": q["league_code"],
                        "season": q["season"], "home": q.get("home"), "away": q.get("away"), "odds": odds,
                        "closing_odds": closing, "fair": _probs([q["p_H"], q["p_D"], q["p_A"]]),
                        "score": f"{int(q['fthg'])}-{int(q['ftag'])}" if np.isfinite(q["fthg"]) and np.isfinite(q["ftag"])
                        else None, "result": {0: "H", 1: "D", 2: "A"}.get(int(y)) if np.isfinite(y) else None,
                        "distance": _f(dist[i]), "weight": _f(w[i])})
    return {
        "n_candidates": int(res["n_candidates"]), "k": int(len(nb)), "metric": lv.cfg.metric,
        "metric_label": METRIC_LABELS[lv.cfg.metric], "kernel": lv.cfg.kernel, "alpha": lv.cfg.alpha,
        "features": [FEATURE_LABELS.get(c, c) for c in res["subset"]], "index_cutoff": iso(res["cutoff"]),
        "effective_n": _f(ag["eff_n"], 2), "mean_distance": _f(ag["mean_dist"], 4),
        "outcome_dist": _probs(ag["raw"]),
        "outcome_ci": {"home": [_f(lo_r[0]), _f(hi_r[0])], "draw": [_f(lo_r[1]), _f(hi_r[1])],
                       "away": [_f(lo_r[2]), _f(hi_r[2])]},
        "implied_dist": _probs(ag["impl"]),
        "smoothed": _probs(ag["smoothed"]),
        "smoothed_ci": {"home": [_f(lo_s[0]), _f(hi_s[0])], "draw": [_f(lo_s[1]), _f(hi_s[1])],
                        "away": [_f(lo_s[2]), _f(hi_s[2])]},
        "deviation_test": {"chi2": _f(chi2, 3), "df": 2, "p_value": _f(pdev, 4), "significant": sig, "text": text},
        "over25_rate": _f(ag["o25_raw"]), "over25_smoothed": _f(ag["o25"]),
        "btts_rate": _f(ag["btts_raw"]), "btts_smoothed": _f(ag["btts"]),
        "score_dist": score_dist, "matches": matches,
    }


# ----------------------------------------------------------------------------- küme

def _cluster_model(lv: LiveOdds, r: pd.Series):
    """Maçın analiz anında kurulabilecek küme modeli: canlı kesimden (as_of) önceki maçlar için maçın
    katmanının başlangıcından önceki profillerle kurulan model; gelecek maçlar için as_of modeli."""
    art = lv.art
    if "clusters_by_fold" not in art:  # eski artefakt
        return art.get("clusters")
    md = pd.Timestamp(r["match_date"])
    as_of = pd.Timestamp(art.get("as_of")) if art.get("as_of") else None
    if as_of is not None and md >= as_of:
        return art.get("clusters")
    return art["clusters_by_fold"].get(int(fold_of(md)[0]))


def build_cluster_block(match_id: int, mode: str = "early", live: LiveOdds | None = None) -> dict[str, Any] | None:
    lv = _live(mode, live)
    r = lv.row(match_id)
    if r is None:
        return None
    cm = _cluster_model(lv, r)
    if cm is None:
        return None
    from .clustering import cluster_outcomes
    one = pd.DataFrame([r])
    c = int(cm.predict(one)[0])
    if c < 0:
        return None
    prof = lv.profiles
    before = pd.Timestamp(r["match_date"])
    labels = cm.predict(prof)
    stats = cluster_outcomes(cm, prof, labels, before=before)
    st = next((s for s in stats if s["id"] == c), {"n": 0})
    center = next((x for x in cm.centers if x["id"] == c), {})
    return {"id": c, "label": cm.label(c), "n": int(st.get("n", 0)), "outcome_dist": st.get("outcome_dist"),
            "outcome_ci": st.get("outcome_ci"), "implied_dist": st.get("implied_dist"),
            "chi2": _f(st.get("chi2")), "p_value": _f(st.get("p_value")),
            "over25_rate": _f(st.get("over25_rate")), "over25_implied": _f(st.get("over25_implied")),
            "center": {k: _f(v) for k, v in center.items() if k in cm.features},
            "fit_end": cm.fit_end,
            "note": (f"Küme merkezleri {cm.fit_end or 'mevcut'} öncesindeki oran profillerinden (sonuçlar "
                     "kullanılmadan) öğrenildi; küme sonuç istatistikleri yalnızca bu maçın tarihinden önce oynanmış "
                     "maçlardan hesaplandı. Kümeler açıklayıcıdır, kesin sonuç göstermez.")}


# ----------------------------------------------------------------------------- örüntüler

def build_patterns_block(match_id: int, mode: str = "early", live: LiveOdds | None = None,
                         max_items: int = 20) -> list[dict[str, Any]]:
    lv = _live(mode, live)
    r = lv.row(match_id)
    if r is None:
        return []
    fy = int(fold_of(r["match_date"])[0])
    reg = lv.registry(fy)
    t = reg.table
    if not len(t):
        return []
    one = pd.DataFrame([r])
    rows, M = reg.active_mask(one, t)
    applies = M[0]
    items = []
    for j, (_, pr) in enumerate(rows.iterrows()):
        if pr["status"] == "dogrulandi" or applies[j]:
            rec = pattern_record(pr)
            rec["applies"] = bool(applies[j])
            rec["used_in_model_b"] = bool(applies[j] and pr["status"] == "dogrulandi")
            rec["discovery_period"] = list(reg.discovery)
            rec["holdout_period"] = list(reg.holdout)
            items.append(rec)
    items.sort(key=lambda x: (not x["applies"], x["status"] != "dogrulandi", x["q_value"] or 1))
    return items[:max_items]


def build_model_b_odds(match_id: int, mode: str = "early", live: LiveOdds | None = None,
                       odds_long: pd.DataFrame | None = None) -> dict[str, Any]:
    """Tüm oran blokları tek sözlükte; maç profili yoksa `unavailable_reason` dolu döner."""
    lv = _live(mode, live)
    reason = unavailable_reason(match_id, mode, lv)
    if reason:
        return {"market": None, "odds_history": build_odds_history(match_id, mode, odds_long, lv), "similar": None,
                "cluster": None, "patterns": [], "unavailable_reason": reason}
    ol = _odds_long(match_id, odds_long)
    return {"market": build_market_block(match_id, mode, lv, ol),
            "odds_history": build_odds_history(match_id, mode, ol, lv),
            "similar": build_similar_block(match_id, mode, lv),
            "cluster": build_cluster_block(match_id, mode, lv),
            "patterns": build_patterns_block(match_id, mode, lv),
            "unavailable_reason": None}
