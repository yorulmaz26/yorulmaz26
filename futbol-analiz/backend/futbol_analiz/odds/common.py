"""Oran motorunun ortak yardımcıları: katman (fold) tarihleri, etiketler, Türkçe sayı biçimi.

Walk-forward katmanı Y = [Y-07-01, (Y+1)-07-01). Katman Y için tüm uydurma yalnızca Y-07-01'den
önceki veriyle yapılır. Sezon etiketleri yalnızca raporlama içindir.
"""
from __future__ import annotations

import math
from typing import Any

import numpy as np
import pandas as pd

OUTCOMES = ("H", "D", "A")
OUTCOME_INDEX = {"H": 0, "D": 1, "A": 2}
OUTCOME_LABELS = {"H": "Ev sahibi galibiyeti", "D": "Beraberlik", "A": "Deplasman galibiyeti",
                  "O25": "Üst 2.5 gol"}
OUTCOME_SHORT = {"H": "Ev", "D": "Beraberlik", "A": "Deplasman", "O25": "Üst 2.5"}
MODES = ("early", "closing")
MODE_LABELS = {"early": "Erken analiz", "closing": "Kapanış analizi"}


def fold_of(dates: Any) -> np.ndarray:
    """Tarih(ler)in katman yılı: Temmuz ve sonrası -> aynı yıl, öncesi -> önceki yıl."""
    d = pd.to_datetime(pd.Series(np.atleast_1d(dates)))
    y = d.dt.year.to_numpy()
    m = d.dt.month.to_numpy()
    return np.where(m >= 7, y, y - 1).astype(int)


def fold_start(y: int) -> pd.Timestamp:
    return pd.Timestamp(year=int(y), month=7, day=1)


def fold_end(y: int) -> pd.Timestamp:
    return pd.Timestamp(year=int(y) + 1, month=7, day=1)


def to_ts(x: Any) -> pd.Timestamp:
    return pd.Timestamp(x).tz_localize(None) if pd.Timestamp(x).tzinfo else pd.Timestamp(x)


def iso(x: Any) -> str | None:
    if x is None or (isinstance(x, float) and math.isnan(x)):
        return None
    return pd.Timestamp(x).strftime("%Y-%m-%d")


def month_starts(start: Any, end: Any) -> list[pd.Timestamp]:
    """[start, end) aralığındaki ay başları (start ay başı değilse o ayın başından)."""
    s = to_ts(start)
    s = pd.Timestamp(year=s.year, month=s.month, day=1)
    e = to_ts(end)
    out = []
    cur = s
    while cur < e:
        out.append(cur)
        cur = cur + pd.offsets.MonthBegin(1)
    return out


def fmt_num(x: float | None, nd: int = 2) -> str:
    """Türkçe ondalık: 0.453 -> '0,45'."""
    if x is None or not np.isfinite(x):
        return "—"
    s = f"{x:.{nd}f}"
    return s.replace(".", ",")


def fmt_int(x: float | int | None) -> str:
    """Türkçe binlik ayırıcı: 12345 -> '12.345'."""
    if x is None or (isinstance(x, float) and not np.isfinite(x)):
        return "—"
    return f"{int(round(float(x))):,}".replace(",", ".")


def fmt_pct(x: float | None, nd: int = 1) -> str:
    """0.453 -> '%45,3'."""
    if x is None or not np.isfinite(x):
        return "—"
    return "%" + f"{100 * x:.{nd}f}".replace(".", ",")


def fmt_pp(x: float | None, nd: int = 1) -> str:
    """Olasılık farkı puan olarak: 0.021 -> '+2,1 puan'."""
    if x is None or not np.isfinite(x):
        return "—"
    return f"{100 * x:+.{nd}f}".replace(".", ",") + " puan"


def fmt_p(p: float | None) -> str:
    if p is None or not np.isfinite(p):
        return "—"
    if p < 0.0001:
        return "<0,0001"
    return fmt_num(p, 4)


def clean(obj: Any) -> Any:
    """JSON'a güvenli dönüştürme: numpy tipleri, NaN -> None."""
    if isinstance(obj, dict):
        return {str(k): clean(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [clean(v) for v in obj]
    if isinstance(obj, np.ndarray):
        return [clean(v) for v in obj.tolist()]
    if isinstance(obj, (np.integer,)):
        return int(obj)
    if isinstance(obj, (np.floating, float)):
        v = float(obj)
        return None if not math.isfinite(v) else v
    if isinstance(obj, (np.bool_,)):
        return bool(obj)
    if isinstance(obj, pd.Timestamp):
        return obj.isoformat()
    if obj is pd.NaT:
        return None
    return obj


def outcome_matrix(y: np.ndarray) -> np.ndarray:
    """y (0/1/2, NaN olabilir) -> (n,3) 0/1 matris; NaN satırlar NaN."""
    y = np.asarray(y, dtype=float)
    out = np.full((len(y), 3), np.nan)
    ok = np.isfinite(y)
    out[ok] = 0.0
    out[np.where(ok)[0], y[ok].astype(int)] = 1.0
    return out
