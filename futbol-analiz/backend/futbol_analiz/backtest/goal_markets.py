"""Gol pazarları (Alt/Üst 1.5, Alt/Üst 3.5) ve kesin skor olasılıklarının örneklem dışı değerlendirmesi.

Maç ekranındaki Ü1.5/Ü3.5 ve "en olası skorlar" doğrudan bir modelden gelmez: Dixon-Coles skor matrisi, modelin
nihai 1X2, Üst 2.5 ve KG olasılıklarına IPF ile uydurulur ve bu pazarlar uyarlanmış matristen okunur
(model_a/score_matrix.py). Bu modül, arayüzde gösterilen matrislerin AYNISINI (aynı IPF ayarlarıyla) Model B'nin
değerlendirme kümesindeki her oynanmış maç için (A, B ve DC'nin hepsinin örneklem dışı tahmini olan maçlar: erken
modda 2012/13+, kapanışta 2016/17+) yeniden kurar ve gerçek skorla karşılaştırır. Model A'nın 2009/10–2011/12 ve
oran satırı olmayan maçları bu kümeye girmez.

Değerlendirilen olasılık kaynakları (hepsi örneklem dışı; ilgili maç için geleceği görmez):
  DC    — ham Dixon-Coles matrisi (haftalık yeniden uydurma, yalnızca maçtan önceki maçlarla)
  A     — Model A matrisi: DC → IPF(pA 1X2, pA Üst 2.5, pA KG)          (Model A sekmesinde gösterilen)
  B     — Model B matrisi: DC → IPF(pB 1X2, pB Üst 2.5, pB KG)          (Model B sekmesinde gösterilen)
  TABAN — ligin önceki katmanlarındaki (sezonlarındaki) skor frekansları; tüm liglerin önceki katman
          frekanslarına doğru sabit güçlü (önceden seçilmiş, ayarlanmamış) Dirichlet düzgünleştirmesi.

Kesin skor uzayı 0..MAX_GOALS × 0..MAX_GOALS'tur (DC matrisi bu boyutta kesilip normalleştirilir); daha yüksek
skorlar son satır/sütuna kırpılır ve sayısı raporlanır. Piyasa referansı yoktur: football-data.co.uk Ü1.5/Ü3.5
ve kesin skor oranı yayınlamaz.

Anlamlılık: lig × ISO hafta blok bootstrap (eşleşik log-loss farkı) + bu ailedeki tüm karşılaştırmalar
üzerinde Holm düzeltmesi.
"""
from __future__ import annotations

import logging
from typing import Any

import numpy as np
import pandas as pd

from ..evaluation import metrics as M
from ..model_a import dixon_coles as dc
from ..model_a.score_matrix import ipf_adjust

log = logging.getLogger(__name__)

G = dc.MAX_GOALS + 1
BASE_PRIOR_STRENGTH = 200.0   # TABAN: lig frekanslarının küresel frekansa doğru düzgünleştirme gücü (sabit)
CHUNK = 4000
CELL_TOP = 8                  # hücre bazında kalibrasyon: en sık gerçekleşen 8 skor
MODEL_LABELS = {"A": "Model A", "B": "Model B", "DC": "Dixon-Coles (ham)", "TABAN": "Lig taban frekansı"}
MARKET_LABELS = {"OU15": "Alt/Üst 1.5", "OU35": "Alt/Üst 3.5", "SCORE": "Kesin skor"}
COMPARISONS = (("B", "A"), ("A", "DC"), ("A", "TABAN"))
_I, _J = np.indices((G, G))
_TOT = _I + _J


def _cells(hg: np.ndarray, ag: np.ndarray) -> np.ndarray:
    return np.clip(hg, 0, G - 1).astype(int) * G + np.clip(ag, 0, G - 1).astype(int)


def baseline_matrices(ev: pd.DataFrame, history: pd.DataFrame) -> np.ndarray:
    """Her değerlendirme satırı için TABAN skor dağılımı (n, G, G): yalnızca maçın katmanından ÖNCEKİ katmanlar."""
    h = history[np.isfinite(history["fthg"]) & np.isfinite(history["ftag"]) & history["fold"].notna()]
    hc = _cells(h["fthg"].to_numpy(), h["ftag"].to_numpy())
    hf = h["fold"].astype(int).to_numpy()
    hl = h["league_code"].astype(str).to_numpy()
    out = np.empty((len(ev), G, G))
    ef = ev["fold"].astype(int).to_numpy()
    el = ev["league_code"].astype(str).to_numpy()
    for Y in np.unique(ef):
        prior = hf < Y
        g_cnt = np.bincount(hc[prior], minlength=G * G).astype(float)
        p_glob = (g_cnt + 0.5) / (g_cnt.sum() + 0.5 * G * G)
        for lg in np.unique(el[ef == Y]):
            rows = np.flatnonzero((ef == Y) & (el == lg))
            l_cnt = np.bincount(hc[prior & (hl == lg)], minlength=G * G).astype(float)
            p = (l_cnt + BASE_PRIOR_STRENGTH * p_glob) / (l_cnt.sum() + BASE_PRIOR_STRENGTH)
            out[rows] = p.reshape(G, G)
    return out


def model_matrices(ev: pd.DataFrame) -> dict[str, np.ndarray]:
    """DC, A ve B skor matrisleri (n, G, G) — arayüzdeki IPF ayarlarıyla (varsayılan max_iter/tol)."""
    n = len(ev)
    out = {k: np.empty((n, G, G)) for k in ("DC", "A", "B")}
    lh, la, rho = (ev[c].to_numpy(float) for c in ("dc_lam_h", "dc_lam_a", "dc_rho"))
    pa = ev[["pA_H", "pA_D", "pA_A"]].to_numpy(float)
    pb = ev[["pB_H", "pB_D", "pB_A"]].to_numpy(float)
    for s in range(0, n, CHUNK):
        sl = slice(s, s + CHUNK)
        m0 = dc.score_matrix(lh[sl], la[sl], rho[sl])
        out["DC"][sl] = m0 / m0.sum(axis=(1, 2), keepdims=True)
        out["A"][sl] = ipf_adjust(m0, pa[sl], ev["pA_over25"].to_numpy(float)[sl], ev["pA_btts"].to_numpy(float)[sl])[0]
        out["B"][sl] = ipf_adjust(m0, pb[sl], ev["pB_over25"].to_numpy(float)[sl], ev["pB_btts"].to_numpy(float)[sl])[0]
    return out


def _over(m: np.ndarray, line: float) -> np.ndarray:
    return (m * (_TOT > line)).sum(axis=(1, 2))


def _score_summary(m: np.ndarray, cell: np.ndarray, blocks: np.ndarray, n_boot: int,
                   with_cells: bool = False) -> tuple[dict[str, Any], np.ndarray, list[dict[str, Any]]]:
    """Kesin skor metrikleri. En olası skorun olasılığı dar bir aralıkta (≈ 0,08–0,30) toplandığından kalibrasyon
    eşit doluluklu (quantile) kovalarla ölçülür; eşit genişlikli kovalarda maçların ≈ %97'si tek kovaya düşer."""
    flat = m.reshape(len(m), -1)
    p_act = np.clip(flat[np.arange(len(m)), cell], 1e-15, 1.0)
    top = flat.argmax(axis=1)
    top_p = flat[np.arange(len(m)), top]
    top3 = np.argsort(-flat, axis=1)[:, :3]
    hit1 = top == cell
    s: dict[str, Any] = {"n": int(len(m)), "logloss": float(-np.log(p_act).mean()),
                         "top1_accuracy": float(hit1.mean()),
                         "top3_hit": float((top3 == cell[:, None]).any(axis=1).mean()),
                         "mean_p_actual": float(p_act.mean()), "mean_top1_p": float(top_p.mean())}
    bins = M.reliability(top_p, hit1, n_bins=10, strategy="quantile", min_count=1)
    s["top1_ece"] = float(sum(b["n"] * abs(b["mean_pred"] - b["obs"]) for b in bins) / max(len(m), 1))
    # aşırı güven: en olası skora verilen ortalama olasılık − tutma oranı (blok bootstrap GA)
    g = M.paired_bootstrap(top_p, hit1.astype(float), blocks, n_boot=n_boot)
    s["top1_gap"] = {"diff": g["diff"], "ci": g["ci"], "p_value": g["p_value"]}
    cells: list[dict[str, Any]] = []
    if with_cells:
        freq = np.bincount(cell, minlength=G * G)
        for c in np.argsort(-freq)[:CELL_TOP]:
            pred = flat[:, c]
            obs = (cell == c).astype(float)
            b = M.paired_bootstrap(pred, obs, blocks, n_boot=n_boot)
            i, j = divmod(int(c), G)
            cells.append({"score": f"{i}-{j}", "mean_pred": float(pred.mean()), "obs": float(obs.mean()),
                          "diff": b["diff"], "ci": b["ci"], "p_value": b["p_value"]})
    cal = M.reliability(top_p, hit1, n_bins=10, strategy="quantile", min_count=30)
    return s, -np.log(p_act), cal, cells


def evaluate(ev: pd.DataFrame, history: pd.DataFrame, mode: str, mode_label: str, period_fn,
             n_boot: int = 1000) -> dict[str, Any] | None:
    """ev: değerlendirme satırları (model_a_oos ⨝ model_b_oos). history: tüm oynanmış maçlar (model_a_oos)."""
    need = ["fthg", "ftag", "dc_lam_h", "dc_lam_a", "dc_rho", "pA_H", "pA_D", "pA_A", "pA_over25", "pA_btts",
            "pB_H", "pB_D", "pB_A", "pB_over25", "pB_btts"]
    if not all(c in ev for c in need):
        return None
    ok = np.ones(len(ev), bool)
    for c in need:
        ok &= np.isfinite(ev[c].to_numpy(float))
    d = ev[ok].reset_index(drop=True)
    if len(d) < 500:
        return None
    from .walk_forward import _blocks

    blocks = _blocks(d)
    hg, ag = d["fthg"].to_numpy(float), d["ftag"].to_numpy(float)
    cell = _cells(hg, ag)
    n_clipped = int(((hg > G - 1) | (ag > G - 1)).sum())
    mats = model_matrices(d)
    mats["TABAN"] = baseline_matrices(d, history)
    order = ["A", "B", "DC", "TABAN"]
    markets: list[dict[str, Any]] = []
    for mk, line in (("OU15", 1.5), ("OU35", 3.5)):
        y = ((hg + ag) > line).astype(float)
        probs = {k: _over(mats[k], line) for k in order}
        models, ll = [], {}
        for k in order:
            models.append({"model": k, "label": MODEL_LABELS[k], **M.binary_summary(probs[k], y)})
            ll[k] = M.binary_logloss_per(probs[k], y)
        cal = {k: M.reliability(probs[k], y == 1, n_bins=10, min_count=30) for k in ("A", "B")}
        markets.append({"market": mk, "label": MARKET_LABELS[mk], "models": models, "base_rate": float(y.mean()),
                        "comparisons": _compare(ll, blocks, n_boot), "calibration": cal})
    models, ll, cal, cells = [], {}, {}, {}
    for k in order:
        s, l_, c_bins, c_cells = _score_summary(mats[k], cell, blocks, n_boot, with_cells=k in ("A", "B"))
        models.append({"model": k, "label": MODEL_LABELS[k], **s})
        ll[k] = l_
        if k in ("A", "B"):
            cal[k] = c_bins
            cells[k] = c_cells
    markets.append({"market": "SCORE", "label": MARKET_LABELS["SCORE"], "models": models,
                    "comparisons": _compare(ll, blocks, n_boot), "calibration": cal, "cells": cells,
                    "calibration_note": ("En olası skorun olasılığı ile o skorun gerçekleşme sıklığı; eşit doluluklu "
                                         "(quantile) 10 kova, her kovada ≈ n/10 maç."),
                    "cells_note": (f"En sık gerçekleşen {CELL_TOP} skor için modelin ortalama olasılığı ile gerçekleşme "
                                   "sıklığı; fark = tahmin − gözlenen, %95 GA lig × hafta blok bootstrap."),
                    "n_clipped": n_clipped})
    return {"mode": mode, "mode_label": mode_label, "period": period_fn(d), "n": int(len(d)), "markets": markets,
            "note": ("Ü1.5/Ü3.5 ve skor olasılıkları modellerin 1X2, Üst 2.5 ve KG olasılıklarına IPF ile uydurulmuş "
                     "Dixon-Coles matrisinden okunur (arayüzde gösterilenle aynı hesap). Piyasa referansı yok: kaynakta "
                     "bu pazarlar için oran bulunmuyor. Taban: ligin önceki sezonlarındaki skor frekansları "
                     f"(küresel frekansa doğru α = {BASE_PRIOR_STRENGTH:g} sabit düzgünleştirme). Kesin skor uzayı "
                     f"0–{G - 1} gol; daha yüksek skorlar ({n_clipped} maç) sınıra kırpıldı.")}


def _compare(ll: dict[str, np.ndarray], blocks: np.ndarray, n_boot: int) -> list[dict[str, Any]]:
    out = []
    for a, b in COMPARISONS:
        c = M.paired_bootstrap(ll[a], ll[b], blocks, n_boot=n_boot)
        out.append({"a": a, "b": b, "metric": "logloss", "diff": c["diff"], "ci": c["ci"], "p_value": c["p_value"]})
    return out


def annotate(goal: list[dict[str, Any]]) -> None:
    """Tüm gol pazarı karşılaştırmaları tek aile: Holm düzeltmeli p ve karar."""
    from .walk_forward import _holm_map, _sig_holm

    items = [((g["mode"], m["market"], c["a"], c["b"]), c.get("p_value"))
             for g in goal for m in g["markets"] for c in m["comparisons"]]
    hm = _holm_map(items)
    for g in goal:
        for m in g["markets"]:
            for c in m["comparisons"]:
                p = hm.get((g["mode"], m["market"], c["a"], c["b"]))
                c["p_holm"] = p
                s = _sig_holm(c, p)
                la, lb = MODEL_LABELS[c["a"]], MODEL_LABELS[c["b"]]
                c["verdict"] = (f"{la} daha iyi" if s < 0 else (f"{lb} daha iyi" if s > 0 else "Anlamlı fark yok"))


def conclusions(goal: list[dict[str, Any]]) -> list[str]:
    from .walk_forward import _p_txt, _sig, _sig_holm, _size, tr, trs

    out = []
    for g in goal:
        for m in g["markets"]:
            cm = {(c["a"], c["b"]): c for c in m["comparisons"]}
            ll = {x["model"]: x["logloss"] for x in m["models"]}
            parts = []
            for (a, b), name in ((("B", "A"), "B − A"), (("A", "DC"), "A − ham DC"), (("A", "TABAN"), "A − lig tabanı")):
                c = cm.get((a, b))
                if not c:
                    continue
                s = _sig_holm(c, c.get("p_holm"))
                txt = "anlamlı" if s else "anlamlı değil"
                parts.append(f"{name} {trs(c['diff'])} (GA {trs(c['ci'][0])} … {trs(c['ci'][1])}; Holm p "
                             f"{_p_txt(c.get('p_holm'))}; {txt}" + (f", {_size(c['diff'])})" if s else ")"))
            extra = ""
            if m["market"] == "SCORE":
                acc = {x["model"]: x["top1_accuracy"] for x in m["models"]}
                extra = (f" En olası skorun tutma oranı: A %{tr(acc.get('A', float('nan')) * 100, 1)}, "
                         f"B %{tr(acc.get('B', float('nan')) * 100, 1)}, lig tabanı %{tr(acc.get('TABAN', float('nan')) * 100, 1)}.")
                gaps = []
                for x in m["models"]:
                    gp = x.get("top1_gap")
                    if x["model"] in ("A", "B") and gp:
                        sg = _sig(gp["ci"])
                        state = ("aşırı güvenli" if sg > 0 else ("temkinli" if sg < 0 else "anlamlı sapma yok"))
                        gaps.append(f"{x['model']} {trs(gp['diff'])} (GA {trs(gp['ci'][0])} … {trs(gp['ci'][1])}; {state})")
                if gaps:
                    extra += " En olası skora verilen ortalama olasılık − tutma oranı: " + "; ".join(gaps) + "."
                for k in ("A", "B"):
                    dev = [c for c in (m.get("cells") or {}).get(k, []) if _sig(c["ci"])]
                    dev.sort(key=lambda c: -abs(c["diff"]))
                    if dev:
                        extra += (f" {k} tekil skor sapmaları (tahmin − gözlenen, düzeltmesiz GA, betimleyici): "
                                  + ", ".join(f"{c['score']} {trs(c['diff'])}" for c in dev[:4]) + ".")
            out.append(f"{g['mode_label']} — {m['label']} ({g['n']} maç): log-loss A {tr(ll.get('A'), 4)}, "
                       f"B {tr(ll.get('B'), 4)}, ham DC {tr(ll.get('DC'), 4)}, lig tabanı {tr(ll.get('TABAN'), 4)}. "
                       + "; ".join(parts) + "." + extra)
    return out
