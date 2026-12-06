"""Piyasa (konsensüs) olasılıkları: şirket + marj yöntemi seçimi ve uygulanması.

* Aday konsensüs şirketleri: AVG (piyasa ortalaması), PS (Pinnacle), B365, MAX (piyasa en yükseği),
  BFE (Betfair Exchange). Kapsam: erken AVG/MAX/B365 tüm dönem; PS 2012+; BFE 2024+;
  kapanış AVG/B365/MAX ana liglerde 2019/20+, PS kapanış 2012+; ek liglerde yalnızca kapanış.
* Şirket ve yöntem, geçmiş veride log-loss ile seçilir: her (şirket, yöntem) çifti başvuru
  (AVG, çarpımsal) ile AYNI maçlarda karşılaştırılır (eşleşik log-loss farkı). Seçim katman başına
  yalnızca katman başlangıcından önceki veriyle yapılır.
* Seçilen şirketin oranı olmayan maçlarda yedek şirketlere düşülür (sıra: geçmiş performansa göre);
  hangi şirketin kullanıldığı `mkt_bk` sütununda saklanır.
"""
from __future__ import annotations

from dataclasses import asdict, dataclass, field
from typing import Any

import numpy as np
import pandas as pd

from .common import fold_of, fold_start, to_ts
from .margin import METHOD_LABELS, METHODS, devig, overround

CANDIDATE_BOOKMAKERS: tuple[str, ...] = ("AVG", "PS", "B365", "MAX", "BFE")
DEFAULT_ORDER: tuple[str, ...] = ("AVG", "PS", "B365", "MAX", "BFE")
BOOKMAKER_NAMES = {
    "AVG": "Piyasa ortalaması", "MAX": "Piyasa en yükseği", "PS": "Pinnacle", "B365": "Bet365",
    "BFE": "Betfair Exchange", "BW": "Bwin", "IW": "Interwetten", "WH": "William Hill", "VC": "BetVictor (VC)",
    "BV": "BetVictor", "LB": "Ladbrokes", "CL": "Coral", "BFD": "Betfred", "BMGM": "BetMGM", "PP": "Paddy Power",
    "SKB": "Skybet", "SK": "Skybet (eski)", "1XB": "1XBet", "GB": "Gamebookers", "SB": "Sportingbet",
    "SJ": "Stan James", "SY": "Stanleybet", "SO": "Sporting Odds", "BS": "Blue Square", "BF": "Betfair (bahis)",
}
REF = ("AVG", "multiplicative")
EPS = 1e-12
# Geçerli bir 1X2 / AÜ fiyat satırı için kabul edilen marj aralığı (veri hatalarını ayıklar:
# ör. yer değiştirmiş ya da ondalığı kaymış oranlar). MAX ve borsa fiyatlarında marj negatif olabilir.
OVR_RANGE = (-0.10, 0.40)


def bk_odds(odds_wide: pd.DataFrame, phase: str, bk: str) -> np.ndarray:
    cols = [f"{phase}_{bk}_{s}" for s in ("H", "D", "A")]
    if not all(c in odds_wide.columns for c in cols):
        return np.full((len(odds_wide), 3), np.nan)
    return np.array(odds_wide[cols].to_numpy(dtype=float), dtype=float, copy=True)


def ou_odds(odds_wide: pd.DataFrame, phase: str, bk: str) -> np.ndarray:
    cols = [f"{phase}_{bk}_{s}" for s in ("O", "U")]
    if not all(c in odds_wide.columns for c in cols):
        return np.full((len(odds_wide), 2), np.nan)
    return np.array(odds_wide[cols].to_numpy(dtype=float), dtype=float, copy=True)


def valid_quote(odds: np.ndarray) -> np.ndarray:
    """Satır geçerli mi: tüm oranlar > 1 ve marj OVR_RANGE içinde."""
    ov = overround(odds)
    with np.errstate(invalid="ignore"):
        return np.isfinite(ov) & (ov >= OVR_RANGE[0]) & (ov <= OVR_RANGE[1])


def bk_probs(odds_wide: pd.DataFrame, phase: str, bk: str, method: str) -> tuple[np.ndarray, np.ndarray]:
    """Bir şirketin marjsız 1X2 olasılıkları ve marjı; geçersiz satırlar NaN."""
    o = bk_odds(odds_wide, phase, bk)
    ok = valid_quote(o)
    p = devig(o, method)
    ov = overround(o)
    p[~ok] = np.nan
    ov = np.where(ok, ov, np.nan)
    return p, ov


def bk_ou_probs(odds_wide: pd.DataFrame, phase: str, bk: str, method: str) -> np.ndarray:
    """Bir şirketin marjsız Üst 2.5 olasılığı; geçersiz satırlar NaN."""
    o = ou_odds(odds_wide, phase, bk)
    ok = valid_quote(o)
    p = devig(o, method)[:, 0]
    return np.where(ok, p, np.nan)


@dataclass
class MarketConfig:
    phase: str
    bookmaker: str = "AVG"
    method: str = "multiplicative"
    fallback: list[str] = field(default_factory=lambda: [b for b in DEFAULT_ORDER if b != "AVG"])
    period_start: str | None = None
    period_end: str | None = None
    n: int = 0
    default: bool = True
    table: list[dict[str, Any]] = field(default_factory=list)
    method_table: list[dict[str, Any]] = field(default_factory=list)

    @property
    def order(self) -> list[str]:
        return [self.bookmaker] + [b for b in self.fallback if b != self.bookmaker]

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, d: dict[str, Any]) -> MarketConfig:
        return cls(**d)


def _apply(odds_wide: pd.DataFrame, phase: str, method: str, order: list[str],
           cache: dict | None = None) -> pd.DataFrame:
    n = len(odds_wide)
    probs = np.full((n, 3), np.nan)
    ovr = np.full(n, np.nan)
    used = np.full(n, None, dtype=object)
    p_o = np.full(n, np.nan)
    used_o = np.full(n, None, dtype=object)
    for bk in order:
        need = np.isnan(probs[:, 0])
        if need.any():
            key = ("x12", phase, bk, method)
            if cache is not None and key in cache:
                p, ov = cache[key]
            else:
                p, ov = bk_probs(odds_wide, phase, bk, method)
                if cache is not None:
                    cache[key] = (p, ov)
            take = need & np.isfinite(p[:, 0])
            probs[take] = p[take]
            ovr[take] = ov[take]
            used[take] = bk
        need_o = np.isnan(p_o)
        if need_o.any():
            key = ("ou", phase, bk, method)
            if cache is not None and key in cache:
                po = cache[key]
            else:
                po = bk_ou_probs(odds_wide, phase, bk, method)
                if cache is not None:
                    cache[key] = po
            take = need_o & np.isfinite(po)
            p_o[take] = po[take]
            used_o[take] = bk
    nbk_col = f"{phase}_n_bk"
    out = pd.DataFrame({
        "match_id": odds_wide["match_id"].to_numpy(),
        "mkt_H": probs[:, 0], "mkt_D": probs[:, 1], "mkt_A": probs[:, 2],
        "mkt_overround": ovr, "mkt_bk": used, "mkt_method": np.where(pd.isna(used), None, method),
        "mkt_O25": p_o, "mkt_O25_bk": used_o,
        "mkt_n_bk": odds_wide[nbk_col].to_numpy(dtype=float) if nbk_col in odds_wide else np.nan,
    })
    return out


def market_probs(odds_wide: pd.DataFrame, phase: str = "early", method: str = "multiplicative",
                 bookmaker: str = "AVG", fallback: list[str] | None = None) -> pd.DataFrame:
    """Konsensüs marjsız olasılıklar.

    Dönüş sütunları: match_id, mkt_H, mkt_D, mkt_A, mkt_overround, mkt_bk, mkt_method, mkt_O25,
    mkt_O25_bk, mkt_n_bk. Seçilen şirketin oranı yoksa `fallback` sırasıyla yedek şirket kullanılır.
    """
    if fallback is None:
        fallback = [b for b in DEFAULT_ORDER if b != bookmaker]
    order = [bookmaker] + [b for b in fallback if b != bookmaker]
    return _apply(odds_wide, phase, method, order)


class MarketEvaluator:
    """Tüm (şirket, yöntem) çiftleri için satır bazında olasılık ve log-loss önbelleği.

    `select(before)` yalnızca `match_date < before` olan oynanmış maçları kullanır.
    """

    def __init__(self, odds_wide: pd.DataFrame, matches: pd.DataFrame, phase: str,
                 bookmakers: tuple[str, ...] = CANDIDATE_BOOKMAKERS, methods: tuple[str, ...] = METHODS):
        base = matches[["match_id", "match_date", "y"]].merge(odds_wide, on="match_id", how="inner")
        self.phase = phase
        self.odds = base
        self.match_id = base["match_id"].to_numpy()
        self.date = pd.to_datetime(base["match_date"]).to_numpy()
        y = pd.to_numeric(base["y"], errors="coerce").to_numpy(dtype=float)
        self.y = y
        self.bookmakers = tuple(b for b in bookmakers)
        self.methods = tuple(methods)
        self.cache: dict = {}
        self.ll: dict[tuple[str, str], np.ndarray] = {}
        idx = np.arange(len(base))
        yi = np.where(np.isfinite(y), y, 0).astype(int)
        for bk in self.bookmakers:
            for m in self.methods:
                p, ov = bk_probs(base, phase, bk, m)
                self.cache[("x12", phase, bk, m)] = (p, ov)
                ll = -np.log(np.clip(p[idx, yi], EPS, 1.0))
                ll[~np.isfinite(y) | ~np.isfinite(p[:, 0])] = np.nan
                self.ll[(bk, m)] = ll

    def select(self, before: Any, after: Any | None = None, min_common: int = 1000) -> MarketConfig:
        before = to_ts(before)
        mask = self.date < np.datetime64(before)
        if after is not None:
            mask &= self.date >= np.datetime64(to_ts(after))
        mask &= np.isfinite(self.y)
        ref = self.ll[REF]
        table = []
        best: dict[str, float] = {}
        for bk in self.bookmakers:
            for m in self.methods:
                ll = self.ll[(bk, m)]
                common = mask & np.isfinite(ll) & np.isfinite(ref)
                nc = int(common.sum())
                own = mask & np.isfinite(ll)
                row = {"bookmaker": bk, "method": m, "n_common": nc,
                       "logloss": float(ll[common].mean()) if nc else None,
                       "ref_logloss": float(ref[common].mean()) if nc else None,
                       "diff": float((ll[common] - ref[common]).mean()) if nc else None,
                       "n_own": int(own.sum()), "logloss_own": float(ll[own].mean()) if own.any() else None,
                       "eligible": nc >= min_common, "chosen": False}
                table.append(row)
                if row["eligible"]:
                    best[bk] = min(best.get(bk, np.inf), row["diff"])
        n_rows = int((mask & np.isfinite(ref)).sum())
        if not best:
            cfg = MarketConfig(phase=self.phase, period_start=None if after is None else str(to_ts(after).date()),
                               period_end=str(before.date()), n=n_rows, default=True, table=table)
            # başvuru da yoksa: kapsamı en geniş şirketi öne al
            cover = {bk: int((mask & np.isfinite(self.ll[(bk, 'multiplicative')])).sum()) for bk in self.bookmakers}
            if cover.get("AVG", 0) == 0 and any(cover.values()):
                top = max(cover, key=cover.get)
                cfg.bookmaker = top
                cfg.fallback = [b for b in DEFAULT_ORDER if b != top]
            cfg.method_table = self._method_table(mask, cfg.bookmaker, cfg.method)
            return cfg
        cand = [r for r in table if r["eligible"]]
        win = min(cand, key=lambda r: (r["diff"], r["bookmaker"], r["method"]))
        win["chosen"] = True
        ranked = sorted(best, key=lambda b: best[b])
        fallback = [b for b in ranked if b != win["bookmaker"]] + [
            b for b in DEFAULT_ORDER if b not in ranked]
        cfg = MarketConfig(phase=self.phase, bookmaker=win["bookmaker"], method=win["method"], fallback=fallback,
                           period_start=None if after is None else str(to_ts(after).date()),
                           period_end=str(before.date()), n=n_rows, default=False, table=table)
        cfg.method_table = self._method_table(mask, cfg.bookmaker, cfg.method)
        return cfg

    def _method_table(self, mask: np.ndarray, bk: str, chosen: str) -> list[dict[str, Any]]:
        out = []
        common = mask.copy()
        for m in self.methods:
            common &= np.isfinite(self.ll[(bk, m)])
        for m in self.methods:
            ll = self.ll[(bk, m)]
            out.append({"method": m, "label": METHOD_LABELS[m], "bookmaker": bk,
                        "logloss": float(ll[common].mean()) if common.any() else None,
                        "n": int(common.sum()), "chosen": m == chosen})
        return out

    def apply(self, config: MarketConfig, odds_wide: pd.DataFrame | None = None) -> pd.DataFrame:
        if odds_wide is None:
            return _apply(self.odds, self.phase, config.method, config.order, self.cache)
        return _apply(odds_wide, self.phase, config.method, config.order)


def select_market_config(odds_wide: pd.DataFrame, matches: pd.DataFrame, phase: str, before: Any,
                         after: Any | None = None, min_common: int = 1000) -> MarketConfig:
    """Konsensüs şirketi ve marj yöntemini `before` tarihinden önceki veride log-loss ile seçer."""
    return MarketEvaluator(odds_wide, matches, phase).select(before, after, min_common)


def market_probs_pit(odds_wide: pd.DataFrame, matches: pd.DataFrame, phase: str,
                     evaluator: MarketEvaluator | None = None,
                     configs: dict[int, MarketConfig] | None = None) -> tuple[pd.DataFrame, dict[int, MarketConfig]]:
    """Zaman içinde nokta piyasa olasılıkları: katman Y'deki maçlar, Y-07-01 öncesi veriyle seçilmiş
    yapılandırmayla hesaplanır. Dönüş: (olasılık tablosu + fold sütunu, {fold: MarketConfig})."""
    ev = evaluator or MarketEvaluator(odds_wide, matches, phase)
    base = ev.odds[["match_id", "match_date"]].copy()
    folds = fold_of(base["match_date"].to_numpy())
    configs = dict(configs or {})
    parts = []
    by_cfg: dict[tuple, pd.DataFrame] = {}
    for y in np.unique(folds):
        if int(y) not in configs:
            configs[int(y)] = ev.select(fold_start(int(y)))
        cfg = configs[int(y)]
        key = (cfg.method, tuple(cfg.order))
        if key not in by_cfg:
            by_cfg[key] = ev.apply(cfg)
        res = by_cfg[key].loc[folds == y].copy()
        res["fold"] = int(y)
        parts.append(res)
    out = pd.concat(parts, ignore_index=True) if parts else pd.DataFrame()
    return out, configs


def load_bookmaker_1x2(engine=None, *, use_cache: bool = True) -> pd.DataFrame:
    """Şirket bazında 1X2 oranları (erken + kapanış), uzun biçim: match_id, bk, bk_kind, phase, o1, ox, o2.
    B6 (şirketler arası karşılaştırma) için. Salt okuma; parquet önbelleği kullanılır."""
    from sqlalchemy import text

    from ..data import loader as L
    from ..db.engine import get_engine

    engine = engine or get_engine()

    def build() -> pd.DataFrame:
        q = text("""
            SELECT q.match_id, b.code AS bk, b.kind AS bk_kind, q.phase, q.o1, q.ox, q.o2
            FROM odds_quotes q JOIN bookmakers b ON b.id = q.bookmaker_id
            WHERE q.market = '1X2' AND q.phase IN ('early', 'closing')
        """)
        frames = []
        with engine.connect() as conn:
            for chunk in pd.read_sql(q, conn, chunksize=500_000):
                frames.append(chunk)
        df = pd.concat(frames, ignore_index=True) if frames else pd.DataFrame(
            columns=["match_id", "bk", "bk_kind", "phase", "o1", "ox", "o2"])
        df["bk"] = df["bk"].astype(str)
        return df

    return L._cached("odds_bk1x2", engine, build, use_cache)
