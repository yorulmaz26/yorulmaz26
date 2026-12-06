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
    path.write_text(json.dumps(_clean(data), ensure_ascii=False, default=_json_default), encoding="utf-8")


def load_oos() -> tuple[pd.DataFrame, dict[str, pd.DataFrame]]:
    a = pd.read_parquet(_art("model_a_oos.parquet"))
    odds = {}
    for m in MODES:
        p = _art(f"odds_oos_{m}.parquet")
        if p.exists():
            odds[m] = pd.read_parquet(p)
    if not odds:
        raise FileNotFoundError("odds_oos_*.parquet bulunamadı (önce odds-oos komutu)")
    return a, odds


def run_backtest(*, n_boot: int = 1000, leagues: list[str] | None = None, engine=None) -> dict[str, Any]:
    a, odds = load_oos()
    first = {m: FIRST_EVAL_FOLD[m] for m in odds}
    # Katman kapsamına göre ilk değerlendirme katmanını veriye uyarla (en az 2 eğitim katmanı)
    for m, df in odds.items():
        folds = sorted(set(df["fold"].dropna().astype(int)) & set(a.loc[a["pA_H"].notna(), "fold"].astype(int)))
        if len(folds) >= 3:
            first[m] = max(first[m], folds[2])
    summary, preds = wf.run(a, odds, first_eval_fold=first, leagues=leagues, n_boot=n_boot)
    for m, p in preds.items():
        p.to_parquet(_art(f"model_b_oos_{m}.parquet"), index=False)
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


def fit_live(*, train_window_folds: int | None = None) -> dict[str, Any]:
    """Tüm OOS geçmişiyle (en güncel katmanlar dahil) canlı birleştiricileri eğitir."""
    a, odds = load_oos()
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
        joblib.dump({"combiner": comb, "meta": meta}, _art(f"model_b_live_{m}.joblib"))
        out[m] = meta
    return out
