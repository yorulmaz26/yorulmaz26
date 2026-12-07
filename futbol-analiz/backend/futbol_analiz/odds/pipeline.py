"""Oran araştırma motoru hattı: araştırma raporu, walk-forward örneklem dışı çıktılar, canlı model.

* run_research(...)      -> API.md §7 sözlüğü; artifacts/research_{mode}.json + DB (research_runs, odds_patterns;
                            yalnızca INSERT)
* generate_odds_oos(...) -> artifacts/odds_oos_{mode}.parquet (+ _meta.json); Model B birleştiricisinin girdisi
* fit_live(...)          -> artifacts/odds_live_{mode}.joblib (report.py blokları bunu okur)
* run_research_cli(), run_odds_oos(), run_odds_live() -> CLI'ye bağlanacak sarmalayıcılar

Zaman içinde nokta: katman Y = [Y-07-01, (Y+1)-07-01). Katman Y'deki maçların piyasa yapılandırması,
lig istatistikleri, ani hareket eşikleri Y-07-01 öncesi veriden; örüntüler keşif (Y−2)-07-01 öncesi +
holdout [(Y−2)-07-01, Y-07-01) ile; kNN aylık indeksle (ay başı öncesi maçlar) hesaplanır.
"""
from __future__ import annotations

import argparse
import json
import logging
import sys
import time
from dataclasses import dataclass, field
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import joblib
import numpy as np
import pandas as pd

from ..config import get_settings
from ..fsutil import joblib_dump_atomic, to_parquet_atomic, write_text_atomic
from .common import MODE_LABELS, clean, fold_of, fold_start, to_ts
from .margin import METHOD_LABELS
from .market import BOOKMAKER_NAMES

log = logging.getLogger(__name__)

# Örneklem dışı çıktıların ilk katmanı (moda göre). Son katman sabit değildir: verilmezse en son oynanmış maçın
# katmanıdır (`oos_fold_range`; sezon geçişinde kendiliğinden ilerler).
OOS_FIRST_FOLD = {"early": 2010, "closing": 2014}
KNN_VAL_FOLDS = 2          # kNN yapılandırması ilk test katmanından önceki 2 katmanda seçilir
MAX_THREADS = 2


def _say(msg: str) -> None:
    log.info(msg)
    print(f"[odds] {msg}", file=sys.stderr, flush=True)


def _art(name: str) -> Path:
    s = get_settings()
    s.artifacts_dir.mkdir(parents=True, exist_ok=True)
    return s.artifacts_dir / name


def _limits():
    try:
        from threadpoolctl import threadpool_limits
        return threadpool_limits(MAX_THREADS)
    except Exception:  # pragma: no cover
        import contextlib
        return contextlib.nullcontext()


def _now() -> str:
    return datetime.now(UTC).strftime("%Y-%m-%dT%H:%M:%SZ")


def _season(y: int) -> str:
    return f"{y}/{(y + 1) % 100:02d}"


def write_json(path: Path, data: Any) -> None:
    write_text_atomic(path, json.dumps(clean(data), ensure_ascii=False))


# ----------------------------------------------------------------------------- girdiler

def load_inputs(engine=None):
    """(Dataset, elo_df). Elo parametreleri features.builder.load_elo_params (2008 öncesi ayarlı) ile."""
    from ..data.loader import load_dataset
    from ..features.elo import EloParams, compute_elo

    ds = load_dataset(engine)
    try:
        from ..features.builder import load_elo_params
        params = load_elo_params()
    except Exception:  # pragma: no cover
        params = EloParams()
    return ds, compute_elo(ds.matches, params)


@dataclass
class Prepared:
    mode: str
    profiles: pd.DataFrame
    info: Any
    evaluators: dict = field(default_factory=dict)


def prepare(dataset, elo_df: pd.DataFrame | None, mode: str) -> Prepared:
    from .profiles import attach_outcomes, build_profiles

    t = time.time()
    evs: dict = {}
    prof, info = build_profiles(dataset.matches, dataset.odds, elo_df, mode, evaluators=evs, return_info=True)
    prof = attach_outcomes(prof, dataset.matches)
    names = dataset.matches[["match_id", "home", "away", "home_id", "away_id", "kickoff_utc"]]
    prof = prof.merge(names, on="match_id", how="left")
    _say(f"{mode}: {len(prof)} profil ({time.time() - t:.0f} sn)")
    return Prepared(mode, prof, info, evs)


def _current_fold(profiles: pd.DataFrame) -> int:
    """En son OYNANMIŞ maçın katmanı (araştırma pencereleri ve OOS son katmanı buna göre kurulur)."""
    played = profiles[profiles["hit_H"].notna()]
    return int(fold_of(played["match_date"].max())[0])


def oos_fold_range(profiles: pd.DataFrame, mode: str, first_fold: int | None = None,
                   last_fold: int | None = None) -> tuple[int, int]:
    """Örneklem dışı katman aralığı [ilk, son]. İlk: `OOS_FIRST_FOLD[mode]`; son: en son oynanmış maçın katmanı
    (sezon geçişi: Y-07-01'den sonra yeni katmanın ilk maçı oynanınca tam hat onu da kapsar). Açıkça verilen
    değerler olduğu gibi kullanılır."""
    first = int(first_fold or OOS_FIRST_FOLD[mode])
    if last_fold:
        return first, int(last_fold)
    if not profiles["hit_H"].notna().any():
        return first, first
    return first, _current_fold(profiles)


# ----------------------------------------------------------------------------- araştırma

def run_research(dataset, elo_df: pd.DataFrame | None, mode: str, discovery_end: Any | None = None,
                 holdout_end: Any | None = None, *, analysis_end: Any | None = None, engine=None,
                 write: bool = True, write_db: bool = True, null_check: bool = True,
                 prepared: Prepared | None = None, bk1x2: pd.DataFrame | None = None) -> dict[str, Any]:
    """B1–B9, marj yöntemi seçimi, örüntü keşfi (+ sıfır hipotezi kontrolü), kümeler → API.md §7 sözlüğü.

    Varsayılan pencereler (mevcut katman Y için): keşif = (Y−2)-07-01 öncesi, holdout = [(Y−2)-07-01, Y-07-01).
    B analizleri analysis_end (varsayılan: tüm oynanmış maçlar) öncesindeki maçlarla yapılır."""
    from . import patterns as PT
    from .clustering import cluster_outcomes, fit_clusters
    from .research import ResearchInputs, margin_methods_block, run_analyses

    with _limits():
        prep = prepared or prepare(dataset, elo_df, mode)
        prof = prep.profiles
        Y = _current_fold(prof)
        h_end = to_ts(holdout_end) if holdout_end is not None else fold_start(Y)
        d_end = to_ts(discovery_end) if discovery_end is not None else fold_start(Y - 2) if holdout_end is None \
            else h_end - pd.DateOffset(years=2)
        played = prof[prof["hit_H"].notna()]
        if analysis_end is not None:
            played = played[pd.to_datetime(played["match_date"]) < to_ts(analysis_end)]
        played = played.reset_index(drop=True)
        phase = "closing" if mode == "closing" else "early"
        ev = prep.evaluators.get(phase)
        a_end = to_ts(analysis_end) if analysis_end is not None else pd.to_datetime(played["match_date"]).max() + \
            pd.Timedelta(days=1)
        mm = margin_methods_block(ev, a_end) if ev is not None else {"margin_methods": [], "market_selection": None}
        if bk1x2 is None:
            try:
                from .market import load_bookmaker_1x2
                bk1x2 = load_bookmaker_1x2(engine)
            except Exception as e:  # pragma: no cover - DB yoksa
                _say(f"şirket bazında oranlar yüklenemedi: {e}")
                bk1x2 = None
        try:
            cm = fit_clusters(played, mode)
        except Exception as e:  # pragma: no cover
            _say(f"kümeleme başarısız: {e}")
            cm = None
        chosen_method = (mm.get("market_selection") or {}).get("method")
        analyses = run_analyses(ResearchInputs(mode, played, bk1x2, cm, chosen_method), progress=_say)
        reg = PT.discover(prof, mode, d_end, h_end)
        mt = reg.summary()
        _say(f"örüntü: test={mt['n_tests']} BH-anlamlı={mt['n_significant_discovery']} doğrulanan={mt['n_validated']}")
        nc = PT.null_check(prof, mode, d_end, h_end) if null_check else []
        for r in nc:
            _say(f"sıfır hipotezi ({r['kind']}): anlamlı={r['n_significant_discovery']} doğrulanan={r['n_validated']}")
        pats = reg.records(("dogrulandi", "dogrulanamadi"))
        cfgs = prep.info.market_configs.get(phase, {})
        by_fold = [{"fold": int(y), "season": _season(int(y)), "bookmaker": c.bookmaker,
                    "bookmaker_name": BOOKMAKER_NAMES.get(c.bookmaker, c.bookmaker), "method": c.method,
                    "method_label": METHOD_LABELS[c.method], "n_history": c.n, "default": c.default}
                   for y, c in sorted(cfgs.items()) if int(y) in set(prof["fold"].unique().tolist())]
        clusters = None
        if cm is not None:
            clusters = {"method": "KMeans", "k": cm.k, "features": cm.features, "selection": cm.selection,
                        "centers": cm.centers, "outcomes": cluster_outcomes(cm, played)}
        knn_meta = None
        mp = _art(f"odds_oos_{mode}_meta.json")
        if mp.exists():
            try:
                knn_meta = json.loads(mp.read_text(encoding="utf-8")).get("knn")
            except Exception:  # pragma: no cover
                knn_meta = None
        dmin = pd.to_datetime(played["match_date"]).min()
        dmax = pd.to_datetime(played["match_date"]).max()
        disc_start = reg.discovery[0]
        summary = {
            "run_id": None, "created_at": _now(), "mode": mode, "mode_label": MODE_LABELS[mode],
            "periods": {"discovery": [disc_start, str((d_end - pd.Timedelta(days=1)).date())],
                        "holdout": [str(d_end.date()), str((h_end - pd.Timedelta(days=1)).date())],
                        "analysis": [str(dmin.date()), str(dmax.date())]},
            "data": {"n_matches": int(len(played)), "n_leagues": int(played["league_code"].nunique()),
                     "leagues": sorted(played["league_code"].unique().tolist()),
                     "source": "football-data.co.uk (erken ve kapanış oranları)"},
            **mm,
            "market_by_fold": by_fold,
            "analyses": analyses,
            "multiple_testing": mt,
            "null_check": nc,
            "patterns": pats,
            "clusters": clusters,
            "knn": knn_meta,
            "notes": [
                "Olasılıklar marjdan arındırılmış piyasa olasılıklarıdır; hiçbir bulgu kesin sonuç ya da bahis tavsiyesi değildir.",
                "Örüntüler keşif penceresinde BH-FDR, ardından keşiften sonraki dönemde bağımsız doğrulamadan geçmedikçe "
                "güvenilir sayılmaz.",
                "Beklenen küçük olduğunda Poisson-binom testinin kesin dağılımı kullanıldı.",
            ] + (["Erken modda kapanış oranı hiçbir hesapta kullanılmadı; B4, B5 ve B7 kapanış modunda raporlanır."]
                 if mode == "early" else
                 ["Ana liglerde 2012/13–2018/19 kapanış oranı yalnızca Pinnacle'dır; piyasa ortalaması kapanışı "
                  "2019/20'den itibaren vardır. Ek liglerde erken oran olmadığından hareket ölçülemez."]),
        }
        if write_db:
            try:
                rid = _write_db(summary, reg, mode, engine)
                summary["run_id"] = rid
            except Exception as e:  # pragma: no cover
                _say(f"veritabanına yazılamadı: {e}")
        if write:
            write_json(_art(f"research_{mode}.json"), summary)
    return summary


def _write_db(summary: dict[str, Any], reg, mode: str, engine=None) -> int:
    """research_runs + odds_patterns (yalnızca INSERT)."""
    from ..db import schema as s
    from ..db.engine import get_engine

    engine = engine or get_engine()
    cfg = {"mode": mode, "periods": summary["periods"], "market_selection": {
        k: v for k, v in (summary.get("market_selection") or {}).items() if k != "table"}}
    compact = {"periods": summary["periods"], "margin_methods": summary["margin_methods"],
               "multiple_testing": summary["multiple_testing"], "null_check": summary["null_check"],
               "findings": [{"code": a["code"], "title": a["title"], "finding": a["finding"]} for a in summary["analyses"]]}
    t = reg.table[reg.table["status"].isin(["dogrulandi", "dogrulanamadi"])]
    d0 = summary["periods"]["discovery"][0]
    with engine.begin() as conn:
        rid = conn.execute(s.research_runs.insert().values(created_at=datetime.now(UTC), config=clean(cfg),
                                                           summary=clean(compact))).inserted_primary_key[0]
        rows = []
        for _, r in t.iterrows():
            def f(x):
                return None if x is None or not np.isfinite(float(x)) else float(x)
            rows.append({
                "research_run_id": rid, "pattern_key": r["key"][:200], "mode": mode, "outcome": r["outcome"],
                "description": r["description"], "definition": clean(r["definition"]),
                "discovery_start": pd.Timestamp(d0).date() if d0 else None,
                "discovery_end": pd.Timestamp(summary["periods"]["discovery"][1]).date(),
                "n_discovery": int(r["n"]), "observed": f(r["observed"]), "expected": f(r["expected"]),
                "effect": f(r["effect"]), "p_value": f(r["p_value"]), "q_value": f(r["q_value"]),
                "holdout_start": pd.Timestamp(summary["periods"]["holdout"][0]).date(),
                "holdout_end": pd.Timestamp(summary["periods"]["holdout"][1]).date(),
                "n_holdout": int(r["n_holdout"]) if np.isfinite(r["n_holdout"]) else None,
                "holdout_effect": f(r["holdout_effect"]), "holdout_p": f(r["holdout_p"]), "status": r["status"]})
        if rows:
            conn.execute(s.odds_patterns.insert(), rows)
    return int(rid)


# ----------------------------------------------------------------------------- örneklem dışı çıktılar

OOS_MARKET_COLS = {"p_H": "mkt_H", "p_D": "mkt_D", "p_A": "mkt_A", "overround": "mkt_overround", "mkt_bk": "mkt_bk",
                   "mkt_method": "mkt_method", "p_O25": "mkt_O25", "p_O25_bk": "mkt_O25_bk", "n_bk": "mkt_n_bk"}


def _ll(P: np.ndarray, y: np.ndarray) -> float:
    return float(-np.log(np.clip(P[np.arange(len(y)), y.astype(int)], 1e-12, 1)).mean())


def _bll(p: np.ndarray, y: np.ndarray) -> float:
    p = np.clip(p, 1e-6, 1 - 1e-6)
    return float(-(y * np.log(p) + (1 - y) * np.log(1 - p)).mean())


def evaluate_oos(out: pd.DataFrame) -> dict[str, Any]:
    """Oynanmış OOS satırlarında piyasa ve kNN log-loss karşılaştırması (aynı maçlar)."""
    d = out[out["y"].notna() & out["knn_H"].notna() & out["mkt_H"].notna()]
    res: dict[str, Any] = {"n": int(len(d))}
    if not len(d):
        return res
    y = d["y"].to_numpy(dtype=float)
    M = d[["mkt_H", "mkt_D", "mkt_A"]].to_numpy(dtype=float)
    K = d[["knn_H", "knn_D", "knn_A"]].to_numpy(dtype=float)
    R = np.clip(d[["knn_raw_H", "knn_raw_D", "knn_raw_A"]].to_numpy(dtype=float), 1e-6, 1)
    A = d[["knn_adj_H", "knn_adj_D", "knn_adj_A"]].to_numpy(dtype=float)
    res.update({"market_logloss": _ll(M, y), "knn_logloss": _ll(K, y), "knn_raw_logloss": _ll(R / R.sum(1, keepdims=True), y),
                "knn_adj_logloss": _ll(A, y)})
    from .stats import mean_diff_test
    llm = -np.log(np.clip(M[np.arange(len(y)), y.astype(int)], 1e-12, 1))
    llk = -np.log(np.clip(K[np.arange(len(y)), y.astype(int)], 1e-12, 1))
    res["knn_minus_market"] = mean_diff_test(llk - llm)
    o = d[d["o25"].notna() & d["mkt_O25"].notna()]
    if len(o):
        yo = o["o25"].to_numpy(dtype=float)
        res["o25"] = {"n": int(len(o)), "market_logloss": _bll(o["mkt_O25"].to_numpy(dtype=float), yo),
                      "knn_logloss": _bll(o["knn_O25"].to_numpy(dtype=float), yo)}
    b = d[d["btts"].notna()]
    if len(b):
        yb = b["btts"].to_numpy(dtype=float)
        res["btts"] = {"n": int(len(b)), "knn_logloss": _bll(b["knn_btts"].to_numpy(dtype=float), yb)}
    per = []
    for fy, g in d.groupby("fold"):
        yy = g["y"].to_numpy(dtype=float)
        per.append({"fold": int(fy), "season": _season(int(fy)), "n": int(len(g)),
                    "market_logloss": _ll(g[["mkt_H", "mkt_D", "mkt_A"]].to_numpy(dtype=float), yy),
                    "knn_logloss": _ll(g[["knn_H", "knn_D", "knn_A"]].to_numpy(dtype=float), yy),
                    "n_with_patterns": int((g["n_active_patterns"] > 0).sum())})
    res["by_fold"] = per
    pa = d[d["n_active_patterns"] > 0]
    res["n_with_active_patterns"] = int(len(pa))
    if len(pa):
        # Tanısal (ayar YOK): piyasa olasılığına örüntü sapması doğrudan eklenip normalleştirilir.
        yp = pa["y"].to_numpy(dtype=float).astype(int)
        Mp = pa[["mkt_H", "mkt_D", "mkt_A"]].to_numpy(dtype=float)
        llb = -np.log(np.clip(Mp[np.arange(len(yp)), yp], 1e-12, 1))
        pat_eval: dict[str, Any] = {"n": int(len(pa)), "market_logloss": float(llb.mean()),
                                    "note": "Aktif örüntülü maçlarda p = piyasa + sapma (ölçek 1, normalleştirilmiş); "
                                            "Model B katsayısı ayrıca öğrenir."}
        for name, pref in (("mean", "pat_"), ("sum", "pat_sum_")):
            cols = [f"{pref}{c}" for c in ("H", "D", "A")]
            if not all(c in pa for c in cols):
                continue
            Q = np.clip(Mp + pa[cols].to_numpy(dtype=float), 1e-4, None)
            Q /= Q.sum(axis=1, keepdims=True)
            llq = -np.log(np.clip(Q[np.arange(len(yp)), yp], 1e-12, 1))
            pat_eval[name] = {"logloss": float(llq.mean()), "minus_market": mean_diff_test(llq - llb)}
        res["patterns"] = pat_eval
    return res


def generate_odds_oos(dataset, elo_df: pd.DataFrame | None, mode: str, first_fold: int | None = None,
                      last_fold: int | None = None, *, prepared: Prepared | None = None, write: bool = True,
                      knn_grid: dict | None = None) -> pd.DataFrame:
    """Walk-forward örneklem dışı oran çıktıları (MIMARI §6). Sütunlar: match_id, fold, season, league_code,
    match_date, status, y, o25, btts, mkt_*, knn_*, pat_*, n_active_patterns."""
    from .patterns import patterns_by_fold
    from .similarity import KnnConfig, KnnEngine, knn_oos, select_knn_config

    with _limits():
        prep = prepared or prepare(dataset, elo_df, mode)
        prof = prep.profiles
        first_fold, last_fold = oos_fold_range(prof, mode, first_fold, last_fold)
        folds = list(range(first_fold, last_fold + 1))
        t = time.time()
        eng = KnnEngine(prof, mode)
        sel = select_knn_config(prof, mode, fold_start(first_fold - KNN_VAL_FOLDS), fold_start(first_fold),
                                grid=knn_grid, engine=eng, progress=_say)
        cfg = KnnConfig.from_dict(sel["config"])
        _say(f"{mode}: kNN seçimi {cfg} log-loss={sel.get('logloss')} piyasa={sel.get('market_logloss')} "
             f"({time.time() - t:.0f} sn)")
        t = time.time()
        kn = knn_oos(prof, mode, cfg, first_fold, last_fold, engine=eng, progress=_say)
        _say(f"{mode}: kNN OOS {len(kn)} satır ({time.time() - t:.0f} sn)")
        t = time.time()
        pf, regs = patterns_by_fold(prof, mode, folds, progress=_say)
        _say(f"{mode}: örüntü katmanları ({time.time() - t:.0f} sn)")
        base = prof[prof["fold"].isin(folds)]
        cols = ["match_id", "fold", "season", "league_code", "match_date", "status", "y", "o25", "btts"]
        out = base[cols + list(OOS_MARKET_COLS)].rename(columns=OOS_MARKET_COLS)
        out["mkt_phase"] = "closing" if mode == "closing" else "early"
        out["mode"] = mode
        out = out.merge(kn.drop(columns=["fold"]), on="match_id", how="left")
        out = out.merge(pf.drop(columns=["fold"]), on="match_id", how="left")
        for o in ("H", "D", "A", "O25"):
            out[f"pat_{o}"] = out[f"pat_{o}"].fillna(0.0)
            out[f"pat_sum_{o}"] = out[f"pat_sum_{o}"].fillna(0.0)
            out[f"n_active_{o}"] = out[f"n_active_{o}"].fillna(0).astype(int)
        out["n_active_patterns"] = out["n_active_patterns"].fillna(0).astype(int)
        if mode == "closing":
            extra = base[["match_id", "pe_H", "pe_D", "pe_A", "mv_H", "mv_D", "mv_A", "mv_abs", "sharp_any"]]
            out = out.merge(extra, on="match_id", how="left")
        out["knn_index_month"] = pd.to_datetime(out["knn_index_month"])
        out = out.sort_values(["match_date", "match_id"]).reset_index(drop=True)
        ev = evaluate_oos(out)
        meta = {
            "mode": mode, "created_at": _now(), "folds": [first_fold, last_fold], "n_rows": int(len(out)),
            "n_played": int(out["y"].notna().sum()),
            "market_configs": {int(y): {k: v for k, v in c.to_dict().items() if k not in ("table", "method_table")}
                               for y, c in prep.info.market_configs.get("closing" if mode == "closing" else "early",
                                                                       {}).items() if int(y) in folds},
            "knn": {"selection": {k: v for k, v in sel.items() if k != "table"},
                    "grid_top": sel.get("table", [])[:30], "config": cfg.to_dict()},
            "patterns_by_fold": {int(y): r.summary() for y, r in regs.items()},
            "evaluation": ev,
            "columns": list(out.columns),
        }
        if write:
            to_parquet_atomic(out, _art(f"odds_oos_{mode}.parquet"), index=False)
            write_json(_art(f"odds_oos_{mode}_meta.json"), meta)
        _say(f"{mode}: OOS değerlendirme {json.dumps(clean({k: v for k, v in ev.items() if k != 'by_fold'}), ensure_ascii=False)}")
    out.attrs["meta"] = meta
    return out


# ----------------------------------------------------------------------------- canlı model

def fit_live(dataset, elo_df: pd.DataFrame | None, mode: str, as_of: Any | None = None, *,
             prepared: Prepared | None = None, write: bool = True) -> dict[str, Any]:
    """Canlı oran motoru artefaktı: profiller (tüm maçlar, zaman içinde nokta), piyasa yapılandırmaları,
    kNN yapılandırması, katman başına örüntü kayıtları (yalnızca anlamlı/doğrulanmış satırlar), kümeler."""
    from .clustering import fit_clusters
    from .patterns import discover
    from .similarity import KnnConfig, KnnEngine, select_knn_config

    with _limits():
        prep = prepared or prepare(dataset, elo_df, mode)
        prof = prep.profiles
        as_of_ts = to_ts(as_of) if as_of is not None else pd.Timestamp(datetime.now(UTC).date())
        Y = int(fold_of(as_of_ts)[0])
        meta_p = _art(f"odds_oos_{mode}_meta.json")
        knn_sel = None
        if meta_p.exists():
            try:
                knn_sel = json.loads(meta_p.read_text(encoding="utf-8"))["knn"]
            except Exception:  # pragma: no cover
                knn_sel = None
        if knn_sel is None:
            eng = KnnEngine(prof, mode)
            s = select_knn_config(prof, mode, fold_start(Y - KNN_VAL_FOLDS), fold_start(Y), engine=eng)
            knn_sel = {"selection": {k: v for k, v in s.items() if k != "table"}, "config": s["config"]}
        cfg = KnnConfig.from_dict(knn_sel["config"])
        regs = {}
        f0 = OOS_FIRST_FOLD[mode]
        for y in range(min(f0, Y), Y + 1):
            r = discover(prof, mode, fold_start(y - 2), fold_start(y))
            keep = r.table["status"].isin(["dogrulandi", "dogrulanamadi"])
            r.table = r.table[keep].reset_index(drop=True)
            regs[int(y)] = r
        cm = fit_clusters(prof, mode, fit_end=as_of_ts)
        # Geçmiş maçların küme bloğu için zaman içinde nokta modeller: katman y'deki maçlar y-07-01 öncesi
        # profillerle (sonuç kullanılmadan) kurulan kümelere atanır.
        cms_by_fold: dict[int, Any] = {}
        pd_dates = pd.to_datetime(prof["match_date"])
        for y in range(int(prof["fold"].min()) + 1, Y + 1):
            if int((pd_dates < fold_start(y)).sum()) < 2000:
                continue
            try:
                cms_by_fold[int(y)] = fit_clusters(prof, mode, fit_end=fold_start(y))
            except Exception as e:  # pragma: no cover
                _say(f"katman {y} kümeleme başarısız: {e}")
        art = {
            "mode": mode, "as_of": str(as_of_ts.date()), "created_at": _now(), "fold": Y,
            "profiles": prof,
            "market_configs": {ph: {int(y): c.to_dict() for y, c in cf.items()}
                               for ph, cf in prep.info.market_configs.items()},
            "sharp_thresholds": prep.info.sharp_thresholds,
            "knn": {"config": cfg.to_dict(), "selection": knn_sel.get("selection")},
            "registries": regs,
            "clusters": cm,
            "clusters_by_fold": cms_by_fold,
        }
        meta = {"mode": mode, "as_of": art["as_of"], "created_at": art["created_at"], "fold": Y,
                "n_profiles": int(len(prof)), "n_upcoming": int((prof["status"] != "played").sum()),
                "knn": cfg.to_dict(), "clusters_k": cm.k,
                "clusters_by_fold": {int(y): c.k for y, c in cms_by_fold.items()},
                "patterns_validated_current": int((regs[Y].table["status"] == "dogrulandi").sum()) if Y in regs else 0}
        if write:
            joblib_dump_atomic(art, _art(f"odds_live_{mode}.joblib"), compress=3)
            write_json(_art(f"odds_live_{mode}_meta.json"), meta)
        try:
            from . import report
            report.clear_cache()
        except Exception:  # pragma: no cover
            pass
    return meta


# ----------------------------------------------------------------------------- CLI sarmalayıcıları

def _modes(args, modes) -> list[str]:
    m = modes or (getattr(args, "mode", None) if args is not None else None) or \
        (getattr(args, "modes", None) if args is not None else None)
    if m is None or m == "both" or m == "all":
        return ["early", "closing"]
    if isinstance(m, str):
        return [x.strip() for x in m.split(",") if x.strip()]
    return list(m)


def _arg(args, name, default=None):
    return getattr(args, name, default) if args is not None else default


def run_research_cli(args: argparse.Namespace | None = None, *, mode: str | None = None, modes=None,
                     discovery_end=None, holdout_end=None, write_db: bool | None = None) -> dict[str, Any]:
    """`research` komutu: her mod için research_{mode}.json (+ DB). Dönüş: mod -> özet sayılar.
    cli.py `run_research_cli(mode=m)` biçiminde çağırır; `modes` birden fazla mod içindir."""
    modes = [mode] if mode else modes
    ds, elo = load_inputs()
    try:
        from .market import load_bookmaker_1x2
        bk = load_bookmaker_1x2()
    except Exception:  # pragma: no cover
        bk = None
    wdb = write_db if write_db is not None else not bool(_arg(args, "no_db", False))
    out = {}
    for m in _modes(args, modes):
        s = run_research(ds, elo, m, discovery_end or _arg(args, "discovery_end"),
                         holdout_end or _arg(args, "holdout_end"), write_db=wdb, bk1x2=bk)
        out[m] = {"run_id": s["run_id"], "periods": s["periods"], "multiple_testing": s["multiple_testing"],
                  "market_selection": {k: v for k, v in (s["market_selection"] or {}).items() if k != "table"},
                  "file": str(_art(f"research_{m}.json"))}
    return out


def run_odds_oos(args: argparse.Namespace | None = None, *, mode: str | None = None, modes=None, first_fold=None,
                 last_fold=None) -> dict[str, Any]:
    """`odds-oos` komutu: her mod için odds_oos_{mode}.parquet (cli.py: `run_odds_oos(mode=m)`)."""
    modes = [mode] if mode else modes
    ds, elo = load_inputs()
    out = {}
    for m in _modes(args, modes):
        df = generate_odds_oos(ds, elo, m, first_fold or _arg(args, "first_fold"), last_fold or _arg(args, "last_fold"))
        meta = df.attrs.get("meta", {})
        out[m] = {"rows": int(len(df)), "file": str(_art(f"odds_oos_{m}.parquet")),
                  "knn": meta.get("knn", {}).get("config"), "evaluation": {
                      k: v for k, v in meta.get("evaluation", {}).items() if k != "by_fold"}}
    return out


def run_odds_live(args: argparse.Namespace | None = None, *, mode: str | None = None, modes=None,
                  as_of=None) -> dict[str, Any]:
    """`odds-live` komutu: her mod için odds_live_{mode}.joblib (cli.py: `run_odds_live(mode=m)`)."""
    modes = [mode] if mode else modes
    ds, elo = load_inputs()
    out = {}
    for m in _modes(args, modes):
        out[m] = fit_live(ds, elo, m, as_of or _arg(args, "as_of"))
    return out


def run_all(modes=("early", "closing")) -> dict[str, Any]:
    """Tek seferde: OOS → araştırma → canlı (profiller her mod için bir kez kurulur)."""
    ds, elo = load_inputs()
    try:
        from .market import load_bookmaker_1x2
        bk = load_bookmaker_1x2()
    except Exception:  # pragma: no cover
        bk = None
    out = {}
    for m in modes:
        prep = prepare(ds, elo, m)
        oos = generate_odds_oos(ds, elo, m, prepared=prep)
        res = run_research(ds, elo, m, prepared=prep, bk1x2=bk)
        live = fit_live(ds, elo, m, prepared=prep)
        out[m] = {"oos": oos.attrs.get("meta", {}).get("evaluation"), "research_run": res["run_id"],
                  "multiple_testing": res["multiple_testing"], "live": live}
    return out


if __name__ == "__main__":  # python -m futbol_analiz.odds.pipeline [all|research|oos|live] [mod]
    logging.basicConfig(level=logging.INFO)
    cmd = sys.argv[1] if len(sys.argv) > 1 else "all"
    md = sys.argv[2] if len(sys.argv) > 2 else None
    if cmd == "research":
        r = run_research_cli(modes=md)
    elif cmd == "oos":
        r = run_odds_oos(modes=md)
    elif cmd == "live":
        r = run_odds_live(modes=md)
    else:
        r = run_all(tuple(_modes(None, md)))
    print(json.dumps(clean(r), ensure_ascii=False, indent=1, default=str))
