"""Model B hattı: geriye dönük test (A / B / piyasa) ve canlı birleştirici eğitimi."""
from __future__ import annotations

import json
import logging
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import joblib
import numpy as np
import pandas as pd

from ..config import get_settings
from ..fsutil import joblib_dump_atomic, to_parquet_atomic, write_text_atomic
from ..backtest import walk_forward as wf
from ..model_b.combiner import ModelBCombiner, available

log = logging.getLogger(__name__)
MODES = ("early", "closing")
# Birleştirici değerlendirmesinin başladığı ilk katman (öncesi eğitim için gerekir)
FIRST_EVAL_FOLD = {"early": 2012, "closing": 2016}


def _art(name: str) -> Path:
    s = get_settings()
    s.artifacts_dir.mkdir(parents=True, exist_ok=True)
    return s.artifacts_dir / name


def _json_default(o):
    if isinstance(o, (np.floating,)):
        return None if not np.isfinite(o) else float(o)
    if isinstance(o, (np.integer,)):
        return int(o)
    if isinstance(o, np.ndarray):
        return o.tolist()
    if isinstance(o, (pd.Timestamp, datetime)):
        return o.isoformat()
    raise TypeError(type(o))


def _clean(o):
    """NaN/inf -> None (geçerli JSON)."""
    if isinstance(o, dict):
        return {k: _clean(v) for k, v in o.items()}
    if isinstance(o, (list, tuple)):
        return [_clean(v) for v in o]
    if isinstance(o, float) and not np.isfinite(o):
        return None
    if isinstance(o, np.floating):
        return None if not np.isfinite(o) else float(o)
    if isinstance(o, np.integer):
        return int(o)
    return o


def write_json(path: Path, data: Any) -> None:
    write_text_atomic(path, json.dumps(_clean(data), ensure_ascii=False, default=_json_default))


def load_oos(modes: list[str] | tuple[str, ...] | None = None) -> tuple[pd.DataFrame, dict[str, pd.DataFrame]]:
    """`modes` verilirse yalnızca o modların OOS dosyaları yüklenir (ör. `run-all --modes early` diğer modun
    eski dosyasıyla yeniden eğitim yapmasın)."""
    a = pd.read_parquet(_art("model_a_oos.parquet"))
    odds = {}
    for m in (modes or MODES):
        p = _art(f"odds_oos_{m}.parquet")
        if p.exists():
            odds[m] = pd.read_parquet(p)
    if not odds:
        raise FileNotFoundError("odds_oos_*.parquet bulunamadı (önce odds-oos komutu)")
    return a, odds


def run_backtest(*, n_boot: int = 1000, leagues: list[str] | None = None, engine=None,
                 modes: list[str] | tuple[str, ...] | None = None) -> dict[str, Any]:
    """`leagues` geriye dönük testi o liglere daraltır (yalnızca bilinçli deneyler için: canlı birleştirici her
    zaman tüm liglerle eğitilir, analiz servisi kapsam dışı liglerde bunu ayrıca belirtir). `modes` verilirse
    yalnızca o modlar yeniden hesaplanır; diğer modların önceki sonuçları backtest.json'da korunur."""
    a, odds = load_oos(modes)
    first = {m: FIRST_EVAL_FOLD[m] for m in odds}
    # Katman kapsamına göre ilk değerlendirme katmanını veriye uyarla (en az 2 eğitim katmanı)
    for m, df in odds.items():
        folds = sorted(set(df["fold"].dropna().astype(int)) & set(a.loc[a["pA_H"].notna(), "fold"].astype(int)))
        if len(folds) >= 3:
            first[m] = max(first[m], folds[2])
    summary, preds = wf.run(a, odds, first_eval_fold=first, leagues=leagues, n_boot=n_boot)
    prev_p = _art("backtest.json")
    if modes and prev_p.exists():  # yeniden hesaplanmayan modların sonuçlarını koru
        prev = json.loads(prev_p.read_text(encoding="utf-8"))
        keep = [m for m in prev.get("config", {}).get("modes", []) if m not in odds]
        for k in ("results", "calibration", "by_league", "by_season", "ablation", "combiner_weights", "goal_markets"):
            summary[k] = [r for r in prev.get(k, []) if r.get("mode") in keep] + summary.get(k, [])
        for k in ("first_eval_fold", "test_seasons"):
            summary["config"][k] = {**{m: v for m, v in (prev.get("config", {}).get(k) or {}).items() if m in keep},
                                    **summary["config"][k]}
        summary["config"]["modes"] = keep + list(odds)
        wf.annotate_multiplicity(summary)
        summary["conclusion"] = wf.conclusions(summary)
    for m, p in preds.items():
        to_parquet_atomic(p, _art(f"model_b_oos_{m}.parquet"), index=False)
    if engine is not None:
        from ..db import schema as s
        with engine.begin() as conn:
            rid = conn.execute(s.backtest_runs.insert().values(
                created_at=datetime.now(timezone.utc), status="ok", config=_clean(summary["config"]),
                summary=_clean({"results": summary["results"], "conclusion": summary["conclusion"]}),
            )).inserted_primary_key[0]
        summary["run_id"] = int(rid)
    write_json(_art("backtest.json"), summary)
    return summary


def fit_live(*, train_window_folds: int | None = None,
             modes: list[str] | tuple[str, ...] | None = None) -> dict[str, Any]:
    """Tüm OOS geçmişiyle (en güncel katmanlar dahil, tüm ligler) canlı birleştiricileri eğitir."""
    a, odds = load_oos(modes)
    out = {}
    for m, o in odds.items():
        df = wf.merge_sources(a, o)
        df = df[available(df, "pA") & available(df, "mkt")]
        if train_window_folds:
            df = df[df["fold"] >= df["fold"].max() - train_window_folds]
        comb = ModelBCombiner("full").fit(df)
        meta = {"mode": m, "trained_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                "n_train": int(len(df)), "folds": [wf.fold_label(int(df["fold"].min())), wf.fold_label(int(df["fold"].max()))],
                "describe": comb.describe()}
        joblib_dump_atomic({"combiner": comb, "meta": meta}, _art(f"model_b_live_{m}.joblib"))
        out[m] = meta
    return out


def run_goal_eval(*, n_boot: int = 1000, modes: list[str] | tuple[str, ...] | None = None) -> list[dict[str, Any]]:
    """Gol pazarları (Ü1.5/Ü3.5) ve kesin skor değerlendirmesini mevcut OOS dosyalarından yeniden hesaplar ve
    backtest.json'a yazar (birleştirici yeniden eğitilmez; model-b-backtest bunu zaten içerir)."""
    from ..backtest import goal_markets as gm

    p = _art("backtest.json")
    if not p.exists():
        raise FileNotFoundError("backtest.json yok (önce model-b-backtest)")
    summary = json.loads(p.read_text(encoding="utf-8"))
    a = pd.read_parquet(_art("model_a_oos.parquet"))
    done = []
    for m in (modes or MODES):
        bp = _art(f"model_b_oos_{m}.parquet")
        if not bp.exists():
            continue
        b = pd.read_parquet(bp)
        ev = a.merge(b.drop(columns=[c for c in b.columns if c in a.columns and c != "match_id"]), on="match_id")
        g = gm.evaluate(ev, a, m, wf.MODE_LABELS[m], wf.period_of, n_boot=n_boot)
        if g:
            done.append(g)
    keep = [g for g in summary.get("goal_markets", []) if g["mode"] not in {d["mode"] for d in done}]
    summary["goal_markets"] = keep + done
    wf.annotate_multiplicity(summary)
    summary["conclusion"] = wf.conclusions(summary)
    write_json(p, summary)
    return summary["goal_markets"]


def refresh_conclusions() -> list[str]:
    """backtest.json'daki Türkçe sonuç metinlerini mevcut sayısal sonuçlardan yeniden üretir (yeniden eğitim yok)."""
    p = _art("backtest.json")
    summary = json.loads(p.read_text(encoding="utf-8"))
    wf.annotate_multiplicity(summary)
    summary["conclusion"] = wf.conclusions(summary)
    write_json(p, summary)
    return summary["conclusion"]
