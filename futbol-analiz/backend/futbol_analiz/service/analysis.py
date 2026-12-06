"""Tek maç analiz yükü (docs/API.md §5): Model A + Model B + karşılaştırma + veri kalitesi.

İki yol vardır ve ikisi de zaman içinde nokta kuralına uyar:

* **Gelecek maç** (status = scheduled): canlı modeller — `model_a_live.joblib` (Model A), `odds_live_{mode}.joblib`
  (piyasa, benzer maçlar, örüntüler) ve `model_b_live_{mode}.joblib` (öğrenilmiş birleştirici).
* **Oynanmış maç**: walk-forward örneklem dışı tahminler — `model_a_oos.parquet`, `odds_oos_{mode}.parquet` ve
  `model_b_oos_{mode}.parquet`. Bu satırlar maçın katmanından önceki verilerle eğitilmiş modellerden gelir;
  maçın sonucu yalnızca `match.score` alanında karşılaştırma için gösterilir.

Model B'nin skor matrisi, Model A'nın Dixon-Coles matrisinin Model B'nin 1X2 / Üst 2.5 / KG olasılıklarına
IPF ile uydurulmasıyla elde edilir (MIMARI §5.2).
"""
from __future__ import annotations

import json
import logging
import threading
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any

import joblib
import numpy as np
import pandas as pd

from ..config import get_settings
from . import catalog
from .compare import comparison, data_quality, explanation_b

log = logging.getLogger(__name__)
MODES = ("early", "closing")
X12 = ("H", "D", "A")
OUT = {"H": "home", "D": "draw", "A": "away"}
MODE_NOTES = {
    "early": "Erken analiz: yalnızca erken oranlar kullanıldı; kapanış oranı ve oran hareketi hiçbir hesaba girmedi.",
    "closing": "Kapanış analizi: erken ve kapanış oranları ile erken→kapanış hareketi kullanıldı (yalnızca kapanış "
               "oranı yayımlanmış oynanmış maçlarda mümkündür).",
}


class AnalysisUnavailable(RuntimeError):
    """Analiz üretilemiyor (model dosyası yok, maç kapsam dışı vb.). API 503 + `detail` olarak döner."""


class MatchNotFound(LookupError):
    pass


def _f(x: Any, nd: int = 4) -> float | None:
    try:
        v = float(x)
    except (TypeError, ValueError):
        return None
    return round(v, nd) if np.isfinite(v) else None


def _probs(a) -> dict[str, float | None]:
    a = np.asarray(a, dtype=float)
    return {"home": _f(a[0]), "draw": _f(a[1]), "away": _f(a[2])}


def _art(name: str) -> Path:
    return get_settings().artifacts_dir / name


def _iso_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


# --------------------------------------------------------------------------- bağlam (önbellek)

@dataclass
class _Ctx:
    matches: pd.DataFrame
    features: pd.DataFrame
    a_live: Any
    a_oos: pd.DataFrame
    a_report: dict
    league_kind: dict[str, str]
    b_live: dict[str, Any] = field(default_factory=dict)
    b_oos: dict[str, pd.DataFrame] = field(default_factory=dict)
    odds_oos: dict[str, pd.DataFrame] = field(default_factory=dict)
    fold_combiners: dict[tuple[str, int], dict] = field(default_factory=dict)


_LOCK = threading.RLock()
_CTX: _Ctx | None = None
_CTX_STAMP: tuple | None = None
_WATCHED = ("model_a_live.joblib", "model_a_oos.parquet", "features.parquet", "model_b_live_early.joblib",
            "model_b_live_closing.joblib", "model_b_oos_early.parquet", "model_b_oos_closing.parquet",
            "odds_oos_early.parquet", "odds_oos_closing.parquet", "odds_live_early.joblib",
            "odds_live_closing.joblib", "backtest.json")


def _stamp() -> tuple:
    out = []
    for n in _WATCHED:
        p = _art(n)
        out.append(p.stat().st_mtime_ns if p.exists() else 0)
    return tuple(out)


def _load_ctx() -> _Ctx:
    """Model dosyalarını bir kez yükler; dosyalar yeniden yazılırsa (refresh / train-live) otomatik yeniler."""
    global _CTX, _CTX_STAMP
    with _LOCK:
        st = _stamp()
        if _CTX is not None and st == _CTX_STAMP:
            return _CTX
        if _CTX is not None:
            log.info("Model dosyaları değişti; analiz bağlamı yeniden yükleniyor")
            _CTX = None
            _clear_dependent_caches()
        from ..model_a import pipeline as ap

        need = [_art("model_a_live.joblib"), _art("model_a_oos.parquet")]
        missing = [p.name for p in need if not p.exists()]
        if missing:
            raise AnalysisUnavailable(
                "Model dosyaları bulunamadı (" + ", ".join(missing) + "). Sunucuda önce `python -m futbol_analiz "
                "run-all` (ya da features → model-a-oos → odds-oos → model-b-backtest → train-live) çalıştırılmalı.")
        matches, feats = ap._load_inputs(False)
        a_live = ap.load_live()
        a_oos = pd.read_parquet(_art("model_a_oos.parquet"))
        rp = _art("model_a_report.json")
        a_report = json.loads(rp.read_text(encoding="utf-8")) if rp.exists() else {}
        from ..leagues import ALL_LEAGUES

        kinds = {c: lg.kind for c, lg in ALL_LEAGUES.items()} if isinstance(ALL_LEAGUES, dict) else \
            {lg.code: lg.kind for lg in ALL_LEAGUES}
        ctx = _Ctx(matches=matches, features=feats, a_live=a_live, a_oos=a_oos, a_report=a_report,
                   league_kind=kinds)
        for m in MODES:
            p = _art(f"model_b_live_{m}.joblib")
            if p.exists():
                ctx.b_live[m] = joblib.load(p)
            p = _art(f"model_b_oos_{m}.parquet")
            if p.exists():
                ctx.b_oos[m] = pd.read_parquet(p)
            p = _art(f"odds_oos_{m}.parquet")
            if p.exists():
                ctx.odds_oos[m] = pd.read_parquet(p)
        bt = _art("backtest.json")
        if bt.exists():
            for w in json.loads(bt.read_text(encoding="utf-8")).get("combiner_weights", []):
                ctx.fold_combiners[(w["mode"], int(w["fold"]))] = w
        _CTX = ctx
        _CTX_STAMP = st
        return ctx


def _clear_dependent_caches() -> None:
    try:
        from ..odds import report as orep

        orep.clear_cache()
    except Exception:  # pragma: no cover
        pass
    _current_elo_cache.clear()
    catalog.clear_cache()


def reset_cache() -> None:
    """Yeni model dosyaları yazıldıktan sonra çağrılır (train-live, refresh)."""
    global _CTX
    with _LOCK:
        _CTX = None
    _clear_dependent_caches()


def models_trained_at() -> str | None:
    """En güncel canlı model eğitim zamanı (ISO, UTC)."""
    stamps = []
    for m in MODES:
        p = _art(f"model_b_live_{m}.joblib")
        if p.exists():
            stamps.append(datetime.fromtimestamp(p.stat().st_mtime, timezone.utc))
    for name in ("model_a_live.joblib", "odds_live_early.joblib"):
        p = _art(name)
        if p.exists():
            stamps.append(datetime.fromtimestamp(p.stat().st_mtime, timezone.utc))
    return max(stamps).strftime("%Y-%m-%dT%H:%M:%SZ") if stamps else None


_current_elo_cache: dict[str, dict[int, float]] = {}


def current_elo() -> dict[int, float]:
    """Takım başına son oynanmış maçtan sonraki Elo (takım listeleri için)."""
    if "v" in _current_elo_cache:
        return _current_elo_cache["v"]
    from ..features.builder import load_elo_params
    from ..features.elo import current_ratings

    try:
        ctx = _load_ctx()
        matches = ctx.matches
    except AnalysisUnavailable:
        from ..data.loader import load_matches

        matches = load_matches()
    cr = current_ratings(matches, load_elo_params())
    out = {int(t): round(float(e), 1) for t, e in zip(cr["team_id"], cr["elo"])}
    _current_elo_cache["v"] = out
    return out


# --------------------------------------------------------------------------- Model A

def _model_a_live(ctx: _Ctx, match_id: int) -> tuple[dict[str, Any], dict[str, Any]]:
    """Canlı Model A: (API bloğu, ham satır)."""
    from ..features.availability import availability_batch
    from ..model_a import pipeline as ap
    from ..model_a.report import build_model_a_block, stacking_block_from_report

    if not (ctx.features["match_id"] == match_id).any():
        raise AnalysisUnavailable("Bu maç için özellik satırı yok (özellik önbelleği maçtan önce üretilmiş). "
                                  "Sunucuda `python -m futbol_analiz refresh` çalıştırılmalı.")
    rows = ap.predict_live_rows(ctx.a_live, ctx.matches, ctx.features, [match_id])
    if rows.empty:
        raise AnalysisUnavailable("Canlı Model A bu maç için tahmin üretemedi.")
    r = rows.iloc[0].to_dict()
    stk = stacking_block_from_report(ctx.a_live.stack_report, ctx.a_live.oos_folds, live=True)
    mrow = ctx.matches[ctx.matches["match_id"] == match_id]
    unav = availability_batch(mrow, None).get(match_id) if len(mrow) else None
    frow = ctx.features[ctx.features["match_id"] == match_id].iloc[0].to_dict()
    blk = build_model_a_block(r, matches=ctx.matches, feature_row=frow, stacking=stk, as_of=r["match_date"],
                              unavailable=unav)
    return blk, r


def _model_a_played(ctx: _Ctx, match_id: int) -> tuple[dict[str, Any], dict[str, Any]]:
    from ..model_a.report import played_block

    row = ctx.a_oos[ctx.a_oos["match_id"] == match_id]
    if row.empty or not np.isfinite(row.iloc[0].get("pA_H", np.nan)):
        raise AnalysisUnavailable(
            "Bu oynanmış maç için Model A'nın örneklem dışı (walk-forward) tahmini yok: maç değerlendirme döneminin "
            "(2009/10 ve sonrası) dışında ya da modelin ilk katmanında. Geçmişe dönük tahminler yalnızca maçtan "
            "önce eğitilmiş modellerden gösterilir.")
    blk = played_block(match_id, oos=ctx.a_oos, matches=ctx.matches, features=ctx.features, report=ctx.a_report)
    if blk is None:
        raise AnalysisUnavailable("Model A bloğu üretilemedi.")
    blk["stacking"]["mode"] = "örneklem dışı (walk-forward)"
    return blk, row.iloc[0].to_dict()


# --------------------------------------------------------------------------- Model B

def _score_block(r_a: dict[str, Any], pB: np.ndarray, p_o25: float | None, p_btts: float | None) -> dict[str, Any]:
    """Model A'nın DC matrisini Model B marjinallerine IPF ile uydur."""
    from ..model_a import dixon_coles as dc
    from ..model_a.score_matrix import display_matrix, expected_goals, ipf_adjust, markets, top_scores

    lam_h, lam_a, rho = (float(r_a.get("dc_lam_h", np.nan)), float(r_a.get("dc_lam_a", np.nan)),
                         float(r_a.get("dc_rho", np.nan)))
    if not (np.isfinite(lam_h) and np.isfinite(lam_a) and np.isfinite(rho)):
        return {"markets": {"over_1_5": None, "over_2_5": _f(p_o25), "over_3_5": None, "btts_yes": _f(p_btts)},
                "expected_goals": {"home": None, "away": None}, "top_scores": [], "score_matrix": None,
                "ipf_residual": None}
    m0 = dc.score_matrix(lam_h, lam_a, rho)
    ok = lambda v: v is not None and np.isfinite(v)  # noqa: E731
    m, resid = ipf_adjust(m0, pB, p_o25 if ok(p_o25) else None, p_btts if ok(p_btts) else None)
    mk = markets(m)
    eh, ea = expected_goals(m)
    return {"markets": {k: _f(v) for k, v in mk.items()},
            "expected_goals": {"home": _f(eh, 3), "away": _f(ea, 3)},
            "top_scores": [{**t, "p": _f(t["p"])} for t in top_scores(m, 10)],
            "score_matrix": display_matrix(m, 7),
            "score_matrix_note": "Model A'nın Dixon-Coles skor matrisi, Model B'nin 1X2, Üst 2.5 ve KG olasılıklarına "
                                 "IPF ile uyduruldu. Satır = ev sahibi golü 0..6.",
            "ipf_residual": _f(float(np.max(resid)) if np.ndim(resid) else resid, 8)}


def _sources(src_probs: dict[str, np.ndarray | None], desc: dict[str, Any], n_active: int,
             pat: np.ndarray | None) -> list[dict[str, Any]]:
    shares = desc.get("shares") or {}
    labels = {"model_a": "Model A (istatistik)", "market": "Piyasa (marjsız)", "knn": "Benzer tarihsel maçlar"}
    out = []
    for k in ("model_a", "market", "knn"):
        p = src_probs.get(k)
        out.append({"key": k, "label": labels[k],
                    "probs": _probs(p) if p is not None and np.all(np.isfinite(p)) else None,
                    "weight": _f(shares.get(k), 4) if k in shares else (0.0 if p is not None else None),
                    "raw_weight": _f((desc.get("weights") or {}).get(k), 4),
                    "used": k in shares})
    gamma = desc.get("pattern_gamma")
    out.append({"key": "patterns", "label": "Doğrulanmış oran örüntüleri", "probs": None,
                "weight": None, "gamma": _f(gamma, 4), "n_active": int(n_active),
                "deviation": _probs(pat) if pat is not None and n_active else None,
                "note": ("Örüntüler olasılık değil, marjsız piyasa olasılığına göre beklenen sapma olarak girer; "
                         "katsayısı (γ) geçmiş örneklem dışı tahminlerden öğrenildi. Bu maça uyan doğrulanmış örüntü "
                         f"sayısı: {n_active}.")})
    return out


def _combiner_info(mode: str, desc_fold: dict[str, Any] | None, live_meta: dict[str, Any] | None,
                   played: bool, sub: str) -> dict[str, Any]:
    base = {"method": "Öğrenilmiş logaritmik havuzlama (çok sınıflı lojistik birleştirici)",
            "submodel": "tam" if sub == "full" else "benzer maçlar olmadan",
            "note": "Ağırlıklar ve sınıf sabitleri yalnızca geçmiş katmanların örneklem dışı tahminlerinden öğrenildi; "
                    "hiçbir ağırlık elle verilmedi. Benzer maç olasılıkları piyasa olasılığına doğru düzgünleştirildiği "
                    "için piyasa ve benzer maç ağırlıkları birlikte yorumlanmalıdır."}
    if played and desc_fold:
        base.update({"trained_on": f"{desc_fold.get('season')} öncesi katmanlar", "n_train": desc_fold.get("n_train"),
                     "basis": "walk-forward"})
    elif live_meta:
        f = live_meta.get("folds") or ["?", "?"]
        base.update({"trained_on": f"{f[0]}–{f[1]}", "n_train": live_meta.get("n_train"),
                     "trained_at": live_meta.get("trained_at"), "basis": "canlı"})
    return base


def _model_b(ctx: _Ctx, match_id: int, mode: str, played: bool, r_a: dict[str, Any],
             blk_a: dict[str, Any]) -> tuple[dict[str, Any] | None, str | None]:
    from ..odds import report as orep

    try:
        odds = orep.build_model_b_odds(match_id, mode)
    except FileNotFoundError:
        return None, ("Oran motoru modeli bulunamadı (odds_live_" + mode + ".joblib). Sunucuda `train-live` "
                      "çalıştırılmalı.")
    if odds.get("unavailable_reason"):
        return None, odds["unavailable_reason"]
    pA = np.array([r_a.get(f"pA_{c}", np.nan) for c in X12], dtype=float)
    n_active = 0
    pat = None
    if played:
        bo = ctx.b_oos.get(mode)
        oo = ctx.odds_oos.get(mode)
        brow = bo[bo["match_id"] == match_id] if bo is not None else pd.DataFrame()
        orow = oo[oo["match_id"] == match_id] if oo is not None else pd.DataFrame()
        if brow.empty or orow.empty or not np.isfinite(brow.iloc[0]["pB_H"]):
            first = {"early": "2012/13", "closing": "2016/17"}[mode]
            return None, (f"Bu oynanmış maç için Model B'nin örneklem dışı tahmini yok: {'erken' if mode == 'early' else 'kapanış'} "
                          f"modunda değerlendirme {first} sezonundan başlar (öncesi birleştiricinin eğitimi için "
                          "kullanılır) ya da maçın gerekli oranları eksik.")
        b, o = brow.iloc[0], orow.iloc[0]
        pB = np.array([b["pB_H"], b["pB_D"], b["pB_A"]], dtype=float)
        p_o25, p_btts = float(b["pB_over25"]), float(b["pB_btts"])
        mkt = np.array([o["mkt_H"], o["mkt_D"], o["mkt_A"]], dtype=float)
        knn = np.array([o["knn_H"], o["knn_D"], o["knn_A"]], dtype=float)
        pat = np.array([o["pat_H"], o["pat_D"], o["pat_A"]], dtype=float)
        n_active = int(o.get("n_active_patterns", 0) or 0)
        fc = ctx.fold_combiners.get((mode, int(b["fold"])))
        desc = {"shares": (fc or {}).get("weights") or {}, "pattern_gamma": (fc or {}).get("pattern_gamma")}
        sub = "full" if np.all(np.isfinite(knn)) else "no_knn"
        comb_info = _combiner_info(mode, fc, None, True, sub)
    else:
        bl = ctx.b_live.get(mode)
        if bl is None:
            return None, f"Model B birleştiricisi eğitilmemiş (model_b_live_{mode}.joblib yok)."
        comb = bl["combiner"]
        cons = odds["market"]["consensus"]["probs"]
        mkt = np.array([cons["home"], cons["draw"], cons["away"]], dtype=float)
        sim = odds.get("similar") or {}
        sm = sim.get("smoothed") or {}
        knn = np.array([sm.get("home", np.nan), sm.get("draw", np.nan), sm.get("away", np.nan)], dtype=float)
        lv = orep.LiveOdds.load(mode)
        prow = lv.row(match_id)
        from ..odds.common import fold_of
        from ..odds.patterns import pattern_features

        pf = pattern_features(lv.registry(int(fold_of(prow["match_date"])[0])), pd.DataFrame([prow]))
        pat = pf[["pat_H", "pat_D", "pat_A"]].to_numpy(dtype=float)[0]
        n_active = int(pf["n_active_patterns"].iloc[0])
        ou = (odds["market"].get("ou25") or {}).get("probs") or {}
        df = pd.DataFrame([{
            **{f"pA_{c}": pA[i] for i, c in enumerate(X12)},
            **{f"mkt_{c}": mkt[i] for i, c in enumerate(X12)},
            **{f"knn_{c}": knn[i] for i, c in enumerate(X12)},
            **{f"pat_{c}": pat[i] for i, c in enumerate(X12)},
            "pat_O25": float(pf["pat_O25"].iloc[0]),
            "pA_over25": r_a.get("pA_over25", np.nan), "pA_btts": r_a.get("pA_btts", np.nan),
            "mkt_O25": ou.get("over", np.nan) if ou.get("over") is not None else np.nan,
            "knn_O25": sim.get("over25_smoothed", np.nan) if sim.get("over25_smoothed") is not None else np.nan,
            "knn_btts": sim.get("btts_smoothed", np.nan) if sim.get("btts_smoothed") is not None else np.nan,
        }]).astype(float)
        res = comb.predict(df)
        pB = res["pB"][0]
        p_o25, p_btts = float(res["pB_over25"][0]), float(res["pB_btts"][0])
        if not np.all(np.isfinite(pB)):
            return None, "Model B kaynakları eksik (Model A ya da piyasa olasılığı hesaplanamadı)."
        sub = "full" if np.all(np.isfinite(knn)) else "no_knn"
        desc = comb.describe()["x12"].get(sub, {})
        comb_info = _combiner_info(mode, None, bl.get("meta"), False, sub)
    sc = _score_block(r_a, pB, p_o25 if np.isfinite(p_o25) else None, p_btts if np.isfinite(p_btts) else None)
    if not np.isfinite(p_btts):
        sc["markets"]["btts_yes"] = sc["markets"].get("btts_yes")
    blk = {
        "probs": _probs(pB),
        "markets": sc["markets"],
        "expected_goals": sc["expected_goals"],
        "top_scores": sc["top_scores"],
        "score_matrix": sc["score_matrix"],
        "score_matrix_note": sc.get("score_matrix_note"),
        "ipf_residual": sc.get("ipf_residual"),
        "sources": _sources({"model_a": pA, "market": mkt, "knn": knn if np.all(np.isfinite(knn)) else None},
                            desc, n_active, pat),
        "combiner": comb_info,
        "market": odds["market"],
        "odds_history": odds["odds_history"],
        "similar": odds["similar"],
        "cluster": odds["cluster"],
        "patterns": odds["patterns"],
        "markets_note": "KG (karşılıklı gol) için kaynakta bahis oranı yok; Model B'nin KG olasılığı Model A ve "
                        "benzer maçların KG sıklığından öğrenilmiş birleştirmedir.",
    }
    blk["explanation"] = explanation_b(blk_a, blk)
    return blk, None


# --------------------------------------------------------------------------- ana giriş

def analyze(match_id: int, mode: str = "early") -> dict[str, Any]:
    if mode not in MODES:
        raise ValueError(f"Geçersiz mod: {mode}")
    match = catalog.match_by_id(match_id)
    if match is None:
        raise MatchNotFound(f"Maç bulunamadı: {match_id}")
    ctx = _load_ctx()
    played = match["status"] == "played"
    if played:
        blk_a, r_a = _model_a_played(ctx, match_id)
    else:
        blk_a, r_a = _model_a_live(ctx, match_id)
    blk_b, reason = _model_b(ctx, match_id, mode, played, r_a, blk_a)

    md = pd.Timestamp(match["date"]).date()
    if played:
        cutoff = (md - timedelta(days=1)).isoformat()
    else:
        mm = ctx.matches
        prev = mm[(mm["status"] == "played") & (pd.to_datetime(mm["match_date"]).dt.date < md)]["match_date"]
        cutoff = pd.Timestamp(prev.max()).date().isoformat() if len(prev) else None
    note = MODE_NOTES[mode]
    if mode == "closing" and not played:
        note = ("Kapanış analizi gelecek maçlarda yapılamaz (kapanış oranı maç başlarken oluşur); Model A gösterilir, "
                "Model B için erken analiz modunu kullanın.")
    if played:
        note += " Oynanmış maç: tahminler maçtan önce eğitilmiş modellerin örneklem dışı çıktılarıdır."

    ts = (blk_a.get("team_stats") or {})
    th, ta = ts.get("home") or {}, ts.get("away") or {}

    def _xg_kind(t):
        for w in t.get("windows") or []:
            if w.get("window") in ("last10", "son10"):
                return w.get("xg_kind")
        ws = t.get("windows") or []
        return ws[0].get("xg_kind") if ws else None

    lg_kind = ctx.league_kind.get(match["league_code"], "main")
    has_stats = any((w.get("shots_avg") is not None) for w in (th.get("windows") or []))
    mk = (blk_b or {}).get("market") or {}
    sim = (blk_b or {}).get("similar") or {}
    dq = data_quality(
        n_home=int(th.get("n_matches_total") or 0), n_away=int(ta.get("n_matches_total") or 0),
        xg_kind_home=_xg_kind(th), xg_kind_away=_xg_kind(ta), has_stats=has_stats,
        n_bookmakers=int(mk.get("n_bookmakers") or 0), odds_phase=mk.get("phase"),
        knn_eff_n=sim.get("effective_n"), unavailable=blk_a.get("unavailable") or [],
        is_extra_league=lg_kind == "extra")
    return _clean({
        "match": {**match, "has_analysis": True},
        "generated_at": _iso_now(),
        "data_cutoff": cutoff,
        "analysis_mode": mode,
        "mode_note": note,
        "analysis_basis": "walk_forward_oos" if played else "live_model",
        "model_a": blk_a,
        "model_b": blk_b,
        "model_b_unavailable_reason": reason,
        "comparison": comparison(blk_a, blk_b, reason),
        "data_quality": dq,
        "disclaimer": catalog.DISCLAIMER,
    })


def _clean(o: Any) -> Any:
    """numpy türleri → Python, NaN/inf → None (geçerli JSON)."""
    if isinstance(o, dict):
        return {str(k): _clean(v) for k, v in o.items()}
    if isinstance(o, (list, tuple)):
        return [_clean(v) for v in o]
    if isinstance(o, np.ndarray):
        return [_clean(v) for v in o.tolist()]
    if isinstance(o, (bool, np.bool_)):
        return bool(o)
    if isinstance(o, (np.integer,)):
        return int(o)
    if isinstance(o, (float, np.floating)):
        return float(o) if np.isfinite(o) else None
    if isinstance(o, (pd.Timestamp, datetime)):
        return o.isoformat()
    if o is pd.NaT:
        return None
    return o
