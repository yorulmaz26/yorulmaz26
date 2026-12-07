"""API.md §5 "model_a" bloğu: olasılıklar, pazarlar, skor matrisi, bileşenler, stacking, belirsizlik,
takım durumu, H2H, stil eşleşmesi, kullanılan özellikler ve kullanılamayan değişkenler.

Gelecek maçlar için girdi canlı modelin satırıdır (`pipeline.predict_live_rows`); oynanmış maçlar için aynı blok
OOS satırından ve maç tarihindeki (as_of = maç tarihi) takım durumundan üretilir (`played_block`).
"""
from __future__ import annotations

import json
from typing import Any

import numpy as np
import pandas as pd

from ..features.availability import availability, real_xg_seasons
from ..features.common import fold_label
from ..features.snapshot import get_context, h2h, style_matchup, team_snapshot
from . import dixon_coles as dc
from .score_matrix import (
    display_matrix,
    expected_goals,
    ipf_adjust,
    markets,
    top_scores,
)
from .stacking import COMPONENT_LABELS

X12 = ["H", "D", "A"]
OUT_KEYS = {"H": "home", "D": "draw", "A": "away"}
COMP_ORDER = [("poisson", "Poisson", "comp_poisson"), ("dixon_coles", "Dixon-Coles", "comp_dc"),
              ("lightgbm", "LightGBM", "comp_lgb")]

FEATURE_LABELS: list[tuple[str, str]] = [
    ("elo_h", "Ev sahibi Elo (maç öncesi)"), ("elo_a", "Deplasman Elo (maç öncesi)"), ("elo_diff", "Elo farkı"),
    ("elo_rank_h", "Ev sahibinin lig içi Elo sırası"), ("elo_rank_a", "Deplasmanın lig içi Elo sırası"),
    ("dc_lam_h", "Dixon-Coles beklenen gol (ev)"), ("dc_lam_a", "Dixon-Coles beklenen gol (dep.)"),
    ("h_pts_10", "Ev: son 10 maç puan ort."), ("a_pts_10", "Dep.: son 10 maç puan ort."),
    ("h_v_pts_10", "Ev: iç sahada son 10 puan ort."), ("a_v_pts_10", "Dep.: deplasmanda son 10 puan ort."),
    ("h_gd_10", "Ev: son 10 maç gol farkı ort."), ("a_gd_10", "Dep.: son 10 maç gol farkı ort."),
    ("h_xgf_10", "Ev: son 10 xG/sxG lehine"), ("h_xga_10", "Ev: son 10 xG/sxG aleyhine"),
    ("a_xgf_10", "Dep.: son 10 xG/sxG lehine"), ("a_xga_10", "Dep.: son 10 xG/sxG aleyhine"),
    ("h_sh_10", "Ev: son 10 şut ort."), ("a_sh_10", "Dep.: son 10 şut ort."),
    ("h_trend", "Ev: form trendi (son 5 − son 20 puan)"), ("a_trend", "Dep.: form trendi (son 5 − son 20 puan)"),
    ("h_rest", "Ev: dinlenme günü (lig maçları)"), ("a_rest", "Dep.: dinlenme günü (lig maçları)"),
    ("h_m30", "Ev: son 30 günde lig maçı"), ("a_m30", "Dep.: son 30 günde lig maçı"),
    ("h_season_no", "Ev: sezonun kaçıncı maçı"), ("lg_home_rate", "Lig ev galibiyeti oranı (önceki 3 sezon)"),
    ("lg_draw_rate", "Lig beraberlik oranı (önceki 3 sezon)"), ("lg_goals", "Lig maç başı gol ort. (önceki 3 sezon)"),
    ("h2h_n", "Son kafa kafaya maç sayısı (en çok 6)"), ("h2h_hw", "H2H: ev sahibinin galibiyet oranı"),
    ("h2h_goals", "H2H: maç başı gol ort."),
]


def _f(x: Any, nd: int = 4) -> float | None:
    try:
        v = float(x)
    except (TypeError, ValueError):
        return None
    return round(v, nd) if np.isfinite(v) else None


def _p3(r: dict, prefix: str) -> np.ndarray:
    return np.array([r.get(f"{prefix}_{k}", np.nan) for k in X12], dtype=float)


def _probs_dict(p: np.ndarray) -> dict[str, float | None]:
    return {OUT_KEYS[k]: _f(p[i]) for i, k in enumerate(X12)}


def stacking_block_from_report(stack_report: dict | None, folds: list[int] | None, live: bool = False) -> dict[str, Any]:
    """Stacking raporundan API biçimli özet. stack_report: {'multi': MultiStacker.report(), ...}."""
    if not stack_report:
        return {"method": None, "trained_on": None, "n_train": 0, "weights": [],
                "note": "Bu katman için stacking modeli yok (önceki örneklem dışı katman yok)."}
    rep = stack_report.get("multi") or stack_report.get("multi_lgb") or {}
    tf = rep.get("train_folds") or folds or []
    trained_on = (f"{fold_label(min(tf))}–{fold_label(max(tf))} örneklem dışı tahminleri" if tf else None)
    weights = [{"component": w["component"], "label": w["label"], "weight": _f(w.get("weight")),
                "coef": _f(w.get("pool_coef", w.get("coef")))} for w in rep.get("weights", [])]
    out = {"method": rep.get("method"), "trained_on": trained_on, "n_train": int(rep.get("n_train", 0)),
           "weights": weights, "C": rep.get("C"), "temperature": rep.get("temperature"),
           "weights_note": ("Ağırlıklar, stacking modelinin log-olasılık katsayılarından türetilen havuz eşdeğeri "
                            "paylardır (negatif katkılar sıfır sayılır).")}
    for t in ("over25", "btts"):
        b = stack_report.get(t)
        if b:
            out[f"{t}_weights"] = [{"component": w["component"], "label": w["label"], "weight": _f(w.get("weight")),
                                    "coef": _f(w.get("coef"))} for w in b.get("weights", [])]
    if live:
        out["mode"] = "canlı"
    return out


def _notes(r: dict, feature_row: dict, home_name: str | None, away_name: str | None, spread: float,
           unavailable: list[dict]) -> list[str]:
    notes = []
    src = r.get("pA_source")
    if src is None or (isinstance(src, float) and np.isnan(src)):
        notes.append("Bu maç için stacking modeli yok (ilk örneklem dışı katman); bileşen olasılıkları gösteriliyor.")
    elif src == "stack_lgb_only":
        notes.append("Dixon-Coles/Poisson bu lig için uydurulamadı (yeterli geçmiş yok); yalnızca LightGBM kullanıldı.")
    for side, name in (("h", home_name), ("a", away_name)):
        n = r.get(f"dc_{side}_n")
        if n is not None and np.isfinite(n) and n < 10:
            notes.append(f"{name or ('Ev sahibi' if side == 'h' else 'Deplasman')} bu ligde son ~3 yılda yalnızca "
                         f"{int(n)} maç oynamış (yeni yükselen ya da yeni takım olabilir); güç tahmini lig "
                         f"ortalamasına doğru büzüldü.")
    if np.isfinite(spread) and spread >= 0.10:
        notes.append(f"Bileşenler arasında belirgin ayrışma var (en büyük fark {spread * 100:.0f} puan).")
    hs = feature_row.get("h_sh_10")
    if hs is None or (isinstance(hs, float) and not np.isfinite(hs)):
        notes.append("Bu maçın takımları için şut/korner/faul istatistiği yok; sxG ve stil özellikleri kullanılamadı.")
    if unavailable:
        keys = {u["key"] for u in unavailable}
        if {"injuries", "lineups"} & keys:
            notes.append("Sakatlık, ceza ve ilk 11 verisi yok; model bu değişkenleri içermiyor.")
    return notes


def build_model_a_block(r: dict, *, matches: pd.DataFrame, feature_row: dict | None, stacking: dict,
                        as_of=None, engine=None, with_context: bool = True, ctx=None,
                        unavailable: list[dict] | None = None) -> dict[str, Any]:
    """Tek maç için API.md §5 model_a sözlüğü.

    r: OOS satırı ya da canlı tahmin satırı (comp_*, dc_*, pois_*, lgb_*, pA_*, unc_* sütunları + match_id,
    home_id, away_id, league_code, season, match_date)."""
    feature_row = feature_row or {}
    pA = _p3(r, "pA")
    fallback = None
    if not np.all(np.isfinite(pA)):
        for pref in ("comp_dc", "comp_lgb", "comp_poisson"):
            q = _p3(r, pref)
            if np.all(np.isfinite(q)):
                pA, fallback = q, pref
                break
    p_o25 = r.get("pA_over25", np.nan)
    p_btts = r.get("pA_btts", np.nan)
    if not np.isfinite(p_o25 if p_o25 is not None else np.nan):
        p_o25 = r.get("dc_over25", r.get("lgb_over25", np.nan))
    if not np.isfinite(p_btts if p_btts is not None else np.nan):
        p_btts = r.get("dc_btts", r.get("lgb_btts", np.nan))
    lam_h, lam_a, rho = (float(r.get("dc_lam_h", np.nan)), float(r.get("dc_lam_a", np.nan)),
                         float(r.get("dc_rho", np.nan)))
    m = None
    ipf_resid = None
    if np.isfinite(lam_h) and np.isfinite(lam_a) and np.isfinite(rho) and np.all(np.isfinite(pA)):
        m0 = dc.score_matrix(lam_h, lam_a, rho)
        m, ipf_resid = ipf_adjust(m0, pA, p_o25 if np.isfinite(p_o25) else None,
                                  p_btts if np.isfinite(p_btts) else None)
    if m is not None:
        mk = markets(m)
        eh, ea = expected_goals(m)
        exp_goals = {"home": _f(eh, 3), "away": _f(ea, 3)}
        tops = [{**t, "p": _f(t["p"])} for t in top_scores(m, 10)]
        smat = display_matrix(m, 7)
    else:
        mk = {"over_1_5": None, "over_2_5": _f(p_o25), "over_3_5": None, "btts_yes": _f(p_btts)}
        exp_goals = {"home": None, "away": None}
        tops, smat = [], None
    markets_out = {k: _f(v) for k, v in mk.items()}

    comps = []
    comp_arr = []
    for key, label, pref in COMP_ORDER:
        q = _p3(r, pref)
        item: dict[str, Any] = {"key": key, "label": label,
                                "probs": _probs_dict(q) if np.all(np.isfinite(q)) else None}
        if key == "dixon_coles":
            item["extra"] = {"rho": _f(rho), "lambda_home": _f(lam_h, 3), "lambda_away": _f(lam_a, 3),
                             "over_2_5": _f(r.get("dc_over25")), "btts_yes": _f(r.get("dc_btts")),
                             "home_advantage_log": _f(r.get("dc_home_adv"))}
        elif key == "poisson":
            item["extra"] = {"lambda_home": _f(r.get("pois_lam_h"), 3), "lambda_away": _f(r.get("pois_lam_a"), 3),
                             "over_2_5": _f(r.get("pois_over25")), "btts_yes": _f(r.get("pois_btts"))}
        else:
            item["extra"] = {"over_2_5": _f(r.get("lgb_over25")), "btts_yes": _f(r.get("lgb_btts"))}
        comps.append(item)
        if np.all(np.isfinite(q)):
            comp_arr.append(q)
    spread = float(np.max(np.max(comp_arr, axis=0) - np.min(comp_arr, axis=0))) if len(comp_arr) >= 2 else float("nan")

    # takım durumu ve bağlam
    home_id, away_id = int(r["home_id"]), int(r["away_id"])
    as_of = pd.Timestamp(as_of if as_of is not None else r.get("match_date"))
    team_stats: dict[str, Any] = {"home": None, "away": None}
    h2h_out: dict[str, Any] | None = None
    if with_context:
        ctx = get_context(matches, ctx)
        lg, season = r.get("league_code"), r.get("season")
        team_stats["home"] = team_snapshot(matches, home_id, as_of, "home", ctx=ctx, league_code=lg, season=season,
                                           elo=feature_row.get("elo_h"))
        team_stats["away"] = team_snapshot(matches, away_id, as_of, "away", ctx=ctx, league_code=lg, season=season,
                                           elo=feature_row.get("elo_a"))
        h2h_out = h2h(matches, home_id, away_id, as_of, 6, ctx=ctx)
    if unavailable is None:
        mrow = matches.loc[matches["match_id"] == r["match_id"]]
        unavailable = availability(mrow.iloc[0] if len(mrow) else {"match_id": int(r["match_id"])}, engine,
                                   xg_seasons=real_xg_seasons(matches))
    home_name = (team_stats["home"] or {}).get("name") if team_stats["home"] else r.get("home")
    away_name = (team_stats["away"] or {}).get("name") if team_stats["away"] else r.get("away")

    intervals = {}
    for k in X12:
        lo, hi = r.get(f"unc_lo_{k}"), r.get(f"unc_hi_{k}")
        intervals[OUT_KEYS[k]] = [_f(lo), _f(hi)] if (lo is not None and np.isfinite(lo)) else None
    for k, key in (("over25", "over_2_5"), ("btts", "btts_yes")):
        lo, hi = r.get(f"unc_lo_{k}"), r.get(f"unc_hi_{k}")
        intervals[key] = [_f(lo), _f(hi)] if (lo is not None and np.isfinite(lo)) else None
    widths = [iv[1] - iv[0] for k, iv in intervals.items() if k in ("home", "draw", "away") and iv]
    width = max(widths) if widths else float("nan")
    p_c = np.clip(pA, 1e-12, 1)
    entropy = float(-(p_c * np.log(p_c)).sum()) if np.all(np.isfinite(pA)) else None
    from .pipeline import uncertainty_level

    min_n = np.nanmin([r.get("dc_h_n", np.nan), r.get("dc_a_n", np.nan)]) \
        if np.isfinite(r.get("dc_h_n", np.nan)) or np.isfinite(r.get("dc_a_n", np.nan)) else 0.0
    has_stats = feature_row.get("h_sh_10") is not None and np.isfinite(feature_row.get("h_sh_10") or np.nan)
    level = uncertainty_level(width, spread if np.isfinite(spread) else 0.0, min_n, has_stats)
    notes = _notes(r, feature_row, home_name, away_name, spread, unavailable)
    if fallback:
        notes.insert(0, f"Nihai (stacking) olasılık yok; {dict(comp_dc='Dixon-Coles', comp_lgb='LightGBM', comp_poisson='Poisson')[fallback]} olasılıkları gösteriliyor.")

    features_used = []
    for key, label in FEATURE_LABELS:
        v = r.get(key) if key.startswith("dc_") else feature_row.get(key)
        features_used.append({"key": key, "label": label, "value": _f(v, 3)})

    return {
        "probs": _probs_dict(pA) if np.all(np.isfinite(pA)) else {"home": None, "draw": None, "away": None},
        "markets": markets_out,
        "expected_goals": exp_goals,
        "top_scores": tops,
        "score_matrix": smat,
        "score_matrix_note": "Satır = ev sahibi golü 0..6, sütun = deplasman golü 0..6; 6'dan fazla gollü skorlar gösterilmez.",
        "components": comps,
        "stacking": stacking,
        "uncertainty": {"level": level, "entropy": _f(entropy), "component_spread": _f(spread),
                        "intervals": intervals, "interval_note": (
                            "%90 aralık: Dixon-Coles parametre belirsizliği (Laplace yaklaşımı) stacking modelinden "
                            "geçirilerek hesaplandı; LightGBM sabit tutuldu."),
                        "notes": notes},
        "team_stats": team_stats,
        "h2h": h2h_out,
        "style_matchup": style_matchup(feature_row),
        "features_used": features_used,
        "unavailable": unavailable,
        "ipf_residual": _f(ipf_resid, 8) if ipf_resid is not None else None,
        "pA_source": r.get("pA_source") if isinstance(r.get("pA_source"), str) else None,
    }


def played_block(match_id: int, *, oos: pd.DataFrame | None = None, matches: pd.DataFrame | None = None,
                 features: pd.DataFrame | None = None, report: dict | None = None, engine=None,
                 with_context: bool = True) -> dict[str, Any] | None:
    """Oynanmış (OOS'ta bulunan) maç için model_a bloğu: OOS satırı + maç tarihindeki takım durumu.

    Girdiler verilmezse artifacts ve veri önbelleğinden okunur. Maç OOS'ta yoksa None."""
    from .pipeline import artifacts_dir

    adir = artifacts_dir()
    if oos is None:
        oos = pd.read_parquet(adir / "model_a_oos.parquet")
    row = oos[oos["match_id"] == int(match_id)]
    if row.empty:
        return None
    if matches is None:
        from ..data.loader import load_matches

        matches = load_matches()
    if features is None:
        from ..features.builder import load_features

        features = load_features()
    if report is None:
        rp = adir / "model_a_report.json"
        report = json.loads(rp.read_text()) if rp.exists() else {}
    r = row.iloc[0].to_dict()
    mrow = matches[matches["match_id"] == int(match_id)]
    if len(mrow):
        for c in ("home", "away", "season"):
            r.setdefault(c, mrow.iloc[0][c])
    fold = int(r["fold"])
    st = (report.get("stacking") or {}).get(str(fold)) or (report.get("stacking") or {}).get(fold)
    stacking = stacking_block_from_report(st, None)
    frow_df = features[features["match_id"] == int(match_id)]
    frow = frow_df.iloc[0].to_dict() if len(frow_df) else {}
    return build_model_a_block(r, matches=matches, feature_row=frow, stacking=stacking, as_of=r["match_date"],
                               engine=engine, with_context=with_context)


def component_label(key: str) -> str:
    return COMPONENT_LABELS.get(key, key)
