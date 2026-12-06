"""Model B walk-forward geriye dönük testi ve A / B / Piyasa karşılaştırma raporu (docs/API.md §6).

Girdiler (önceki adımların örneklem dışı çıktıları):
  artifacts/model_a_oos.parquet          — Model A (oranları görmez)
  artifacts/odds_oos_{early,closing}.parquet — piyasa, kNN ve örüntü kaynakları

Katman Y için birleştirici yalnızca Y'den ÖNCEKİ katmanların OOS satırlarıyla eğitilir.
Tüm modeller aynı maç kümesinde (üçünün de tahmini olan maçlar) karşılaştırılır.
"""
from __future__ import annotations

import logging
from datetime import datetime, timezone
from typing import Any

import numpy as np
import pandas as pd

from ..evaluation import metrics as M
from ..model_b.combiner import ModelBCombiner, available

log = logging.getLogger(__name__)
X12 = ["H", "D", "A"]
OUTCOME_KEYS = {"H": "home", "D": "draw", "A": "away"}
MODEL_LABELS = {"A": "Model A", "B": "Model B", "MARKET": "Piyasa referansı"}
MODE_LABELS = {"early": "Erken analiz", "closing": "Kapanış analizi"}
VARIANTS = {
    "no_knn": "B (benzer maçlar olmadan)",
    "no_patterns": "B (örüntüler olmadan)",
    "no_market": "B (piyasa olmadan: A + benzer maçlar + örüntüler)",
    "market_and_a": "B (yalnızca A + piyasa)",
}


def tr(x: float, nd: int = 3) -> str:
    if x is None or not np.isfinite(x):
        return "—"
    return f"{x:.{nd}f}".replace(".", ",")


def fold_label(y: int) -> str:
    return f"{y}/{(y + 1) % 100:02d}"


def period_of(df: pd.DataFrame) -> str:
    return f"{fold_label(int(df['fold'].min()))}–{fold_label(int(df['fold'].max()))}" if len(df) else "—"


def _blocks(df: pd.DataFrame) -> np.ndarray:
    iso = pd.to_datetime(df["match_date"]).dt.isocalendar()
    return (df["league_code"].astype(str) + ":" + iso["year"].astype(str) + "-" + iso["week"].astype(str)).to_numpy()


def merge_sources(model_a: pd.DataFrame, odds: pd.DataFrame) -> pd.DataFrame:
    odds = odds.drop(columns=[c for c in odds.columns if c in model_a.columns and c != "match_id"])
    df = model_a.merge(odds, on="match_id", how="inner")
    df = df[df["y"].notna()].copy()
    df["y"] = df["y"].astype(int)
    return df


def walk_forward_b(df: pd.DataFrame, *, first_eval_fold: int, last_fold: int | None = None,
                   train_window: int | None = None, variants: tuple[str, ...] = tuple(VARIANTS),
                   l2: float = 1e-3) -> tuple[pd.DataFrame, list[dict[str, Any]]]:
    """Her katman için birleştiriciyi önceki katmanlarla eğitip o katmanı tahmin eder."""
    last_fold = last_fold or int(df["fold"].max())
    preds, weights = [], []
    for Y in range(first_eval_fold, last_fold + 1):
        tr_mask = (df["fold"] < Y) & available(df, "pA") & available(df, "mkt")
        if train_window:
            tr_mask &= df["fold"] >= Y - train_window
        te = df[df["fold"] == Y]
        train = df[tr_mask]
        if len(te) == 0 or len(train) < 500:
            continue
        out = te[["match_id"]].copy()
        main = ModelBCombiner("full", l2=l2).fit(train)
        r = main.predict(te)
        out[[f"pB_{c}" for c in X12]] = r["pB"]
        out["pB_over25"] = r["pB_over25"]
        out["pB_btts"] = r["pB_btts"]
        for v in variants:
            rv = ModelBCombiner(v, l2=l2).fit(train).predict(te)
            out[[f"pB_{v}_{c}" for c in X12]] = rv["pB"]
        preds.append(out)
        d = main.describe()
        weights.append({"fold": Y, "season": fold_label(Y), "n_train": int(len(train)),
                        "weights": d["x12"]["full"]["shares"],
                        "pattern_gamma": d["x12"]["full"].get("pattern_gamma"),
                        "over25_weights": (d["over25"].get("full") or {}).get("shares"),
                        "btts_weights": (d["btts"] or {}).get("shares"), "raw": d})
    if not preds:
        return pd.DataFrame(columns=["match_id"]), weights
    return pd.concat(preds, ignore_index=True), weights


def _model_probs(df: pd.DataFrame) -> dict[str, np.ndarray]:
    return {"A": df[[f"pA_{c}" for c in X12]].to_numpy(float),
            "B": df[[f"pB_{c}" for c in X12]].to_numpy(float),
            "MARKET": df[[f"mkt_{c}" for c in X12]].to_numpy(float)}


def _verdict(cmp: dict[str, Any], a: str, b: str) -> str:
    lo, hi = cmp["ci"]
    if hi < 0:
        return f"{MODEL_LABELS[a]} daha iyi"
    if lo > 0:
        return f"{MODEL_LABELS[b]} daha iyi"
    return "Anlamlı fark yok"


def evaluate_mode(df: pd.DataFrame, mode: str, n_boot: int = 1000) -> dict[str, Any]:
    """df: birleştirilmiş kaynaklar + pB sütunları (yalnızca değerlendirme katmanları)."""
    probs_all = _model_probs(df)
    common = np.ones(len(df), bool)
    for p in probs_all.values():
        common &= np.isfinite(p).all(axis=1)
    d = df[common].reset_index(drop=True)
    probs = {k: v[common] for k, v in probs_all.items()}
    y = d["y"].to_numpy(int)
    blocks = _blocks(d)
    period = period_of(d)
    results, calibration = [], []

    # ---- 1X2
    models = []
    for k, p in probs.items():
        s = M.summary(p, y)
        models.append({"model": k, "label": MODEL_LABELS[k], **s})
        for i, c in enumerate(X12):
            calibration.append({"mode": mode, "model": k, "market": "1X2", "outcome": OUTCOME_KEYS[c],
                                "bins": M.reliability(p[:, i], y == i, n_bins=10, min_count=30)})
    losses = {k: {"logloss": M.logloss_per(p, y), "brier": M.brier_per(p, y), "rps": M.rps_per(p, y)}
              for k, p in probs.items()}
    comps = []
    for a, b in (("B", "A"), ("B", "MARKET"), ("A", "MARKET")):
        for metric in ("logloss", "brier", "rps"):
            c = M.paired_bootstrap(losses[a][metric], losses[b][metric], blocks, n_boot=n_boot)
            comps.append({"a": a, "b": b, "metric": metric, "diff": c["diff"], "ci": c["ci"],
                          "p_value": c["p_value"], "verdict": _verdict(c, a, b)})
    results.append({"mode": mode, "mode_label": MODE_LABELS[mode], "market": "1X2", "period": period,
                    "n": int(len(d)), "models": models, "comparisons": comps})

    # ---- Üst 2.5
    yo = d["over25"].to_numpy(float) if "over25" in d else np.full(len(d), np.nan)
    ou = {"A": d.get("pA_over25"), "B": d.get("pB_over25"), "MARKET": d.get("mkt_O25")}
    if all(v is not None for v in ou.values()):
        ou = {k: v.to_numpy(float) for k, v in ou.items()}
        m = np.isfinite(yo)
        for v in ou.values():
            m &= np.isfinite(v)
        if m.sum() > 200:
            mods, ll = [], {}
            for k, v in ou.items():
                mods.append({"model": k, "label": MODEL_LABELS[k], **M.binary_summary(v[m], yo[m])})
                ll[k] = M.binary_logloss_per(v[m], yo[m])
                calibration.append({"mode": mode, "model": k, "market": "OU25", "outcome": "over",
                                    "bins": M.reliability(v[m], yo[m] == 1, n_bins=10, min_count=30)})
            cmps = []
            for a, b in (("B", "A"), ("B", "MARKET"), ("A", "MARKET")):
                c = M.paired_bootstrap(ll[a], ll[b], blocks[m], n_boot=n_boot)
                cmps.append({"a": a, "b": b, "metric": "logloss", "diff": c["diff"], "ci": c["ci"],
                             "p_value": c["p_value"], "verdict": _verdict(c, a, b)})
            results.append({"mode": mode, "mode_label": MODE_LABELS[mode], "market": "OU25", "period": period,
                            "n": int(m.sum()), "models": mods, "comparisons": cmps})

    # ---- KG (piyasa oranı yok: yalnızca A ve B)
    if "btts" in d and "pA_btts" in d and "pB_btts" in d:
        yb = d["btts"].to_numpy(float)
        pa, pb = d["pA_btts"].to_numpy(float), d["pB_btts"].to_numpy(float)
        m = np.isfinite(yb) & np.isfinite(pa) & np.isfinite(pb)
        if m.sum() > 200:
            mods = [{"model": "A", "label": MODEL_LABELS["A"], **M.binary_summary(pa[m], yb[m])},
                    {"model": "B", "label": MODEL_LABELS["B"], **M.binary_summary(pb[m], yb[m])}]
            c = M.paired_bootstrap(M.binary_logloss_per(pb[m], yb[m]), M.binary_logloss_per(pa[m], yb[m]),
                                   blocks[m], n_boot=n_boot)
            for k, v in (("A", pa), ("B", pb)):
                calibration.append({"mode": mode, "model": k, "market": "BTTS", "outcome": "yes",
                                    "bins": M.reliability(v[m], yb[m] == 1, n_bins=10, min_count=30)})
            results.append({"mode": mode, "mode_label": MODE_LABELS[mode], "market": "BTTS", "period": period,
                            "n": int(m.sum()), "models": mods,
                            "comparisons": [{"a": "B", "b": "A", "metric": "logloss", "diff": c["diff"], "ci": c["ci"],
                                             "p_value": c["p_value"], "verdict": _verdict(c, "B", "A")}],
                            "note": "KG piyasası için tarihsel oran yok; piyasa referansı hesaplanamaz."})

    # ---- lig / sezon dökümü
    def group_rows(key: str) -> list[dict[str, Any]]:
        rows = []
        for g, sub_idx in d.groupby(key).groups.items():
            idx = np.asarray(list(sub_idx))
            if len(idx) < 100:
                continue
            row = {key if key != "fold" else "season": (fold_label(int(g)) if key == "fold" else g),
                   "mode": mode, "n": int(len(idx))}
            for k, p in probs.items():
                s = M.summary(p[idx], y[idx])
                row[k] = {"logloss": s["logloss"], "brier": s["brier"], "rps": s["rps"], "accuracy": s["accuracy"]}
            rows.append(row)
        return rows

    by_league = [{"league_code": r.pop("league_code"), **r} for r in group_rows("league_code")]
    by_season = group_rows("fold")

    # ---- ablasyon
    ablation = []
    base_ll = losses["B"]["logloss"]
    for v, label in VARIANTS.items():
        cols = [f"pB_{v}_{c}" for c in X12]
        if not all(c in d for c in cols):
            continue
        pv = d[cols].to_numpy(float)
        ok = np.isfinite(pv).all(axis=1)
        if ok.sum() < 100:
            continue
        llv = M.logloss_per(pv[ok], y[ok])
        c = M.paired_bootstrap(llv, base_ll[ok], blocks[ok], n_boot=n_boot)
        ablation.append({"mode": mode, "variant": v, "label": label, "n": int(ok.sum()),
                         "logloss": float(llv.mean()), "diff_vs_B": c["diff"], "ci": c["ci"], "p_value": c["p_value"]})
    return {"results": results, "calibration": calibration, "by_league": by_league, "by_season": by_season,
            "ablation": ablation, "n_common": int(len(d))}


def trs(x: float | None) -> str:
    """Küçük farklar için yeterli basamakla biçimlendir (0,0001'in altı "0,0000" görünmesin)."""
    if x is None or not np.isfinite(x):
        return "—"
    ax = abs(x)
    if ax == 0:
        return "0"
    nd = 4 if ax >= 1e-3 else min(8, int(-np.floor(np.log10(ax))) + 1)
    return f"{x:.{nd}f}".replace(".", ",")


def _sig(ci) -> int:
    """+1: aralık tamamen pozitif, −1: tamamen negatif, 0: sıfırı içeriyor."""
    return 1 if ci[0] > 0 else (-1 if ci[1] < 0 else 0)


def _size(d: float) -> str:
    ad = abs(d)
    if ad < 1e-3:
        return "etki çok küçük; pratikte ihmal edilebilir"
    if ad < 5e-3:
        return "küçük ama ölçülebilir etki"
    return "belirgin etki"


MARKET_LABELS = {"1X2": "1X2", "OU25": "Üst/Alt 2.5", "BTTS": "KG (karşılıklı gol)"}


def _holm_map(items: list[tuple[Any, float | None]]) -> dict[Any, float]:
    """Holm düzeltmeli p değerleri (aile = verilen karşılaştırmalar)."""
    from ..odds.stats import holm

    keys = [k for k, _ in items]
    pv = np.array([np.nan if v is None else float(v) for _, v in items], dtype=float)
    if not len(pv):
        return {}
    adj = holm(pv)
    return {k: float(a) for k, a in zip(keys, adj)}


def _sig_holm(c: dict[str, Any], p_adj: float | None, alpha: float = 0.05) -> int:
    """GA sıfırı dışlıyor VE Holm düzeltmeli p < alpha ise işaret; aksi hâlde 0."""
    s = _sig(c["ci"])
    if p_adj is None or not np.isfinite(p_adj):
        return s
    return s if p_adj < alpha else 0


def _p_txt(p: float | None) -> str:
    if p is None or not np.isfinite(p):
        return "—"
    return ("<0,001" if p < 1e-3 else f"{p:.3f}".replace(".", ","))


def _families(summary: dict[str, Any]) -> tuple[dict[Any, float], dict[Any, float]]:
    """Çoklu karşılaştırma aileleri: (1) sonuç metinlerinde kullanılan tüm log-loss karşılaştırmaları,
    (2) tüm ablasyon varyantları. Her ailede Holm düzeltmesi uygulanır."""
    comp = []
    for r in summary.get("results", []):
        for c in r.get("comparisons", []):
            if c["metric"] == "logloss":
                comp.append(((r["mode"], r["market"], c["a"], c["b"]), c.get("p_value")))
    abl = [((a["mode"], a["variant"]), a.get("p_value")) for a in summary.get("ablation", [])]
    return _holm_map(comp), _holm_map(abl)


def annotate_multiplicity(summary: dict[str, Any]) -> dict[str, Any]:
    """Log-loss karşılaştırmalarına ve ablasyon satırlarına Holm düzeltmeli p (`p_holm`) ekler; GA sıfırı
    dışlasa da düzeltilmiş p ≥ 0,05 olan karşılaştırmaların kararı "anlamlı fark yok" olarak güncellenir
    (düzeltmesiz karar `verdict_uncorrected` alanında kalır)."""
    hc, ha = _families(summary)
    for r in summary.get("results", []):
        for c in r.get("comparisons", []):
            if c["metric"] != "logloss":
                continue
            pa = hc.get((r["mode"], r["market"], c["a"], c["b"]))
            c["p_holm"] = pa
            if _sig(c["ci"]) and pa is not None and np.isfinite(pa) and pa >= 0.05:
                c.setdefault("verdict_uncorrected", c.get("verdict"))
                c["verdict"] = "Anlamlı fark yok (Holm düzeltmesi sonrası)"
    for a in summary.get("ablation", []):
        a["p_holm"] = ha.get((a["mode"], a["variant"]))
    from . import goal_markets as gm

    gm.annotate(summary.get("goal_markets") or [])
    return summary


def conclusions(summary: dict[str, Any]) -> list[str]:
    """Sayısal sonuçların Türkçe özeti. Farklar = (ilk model − ikinci model) log-loss; negatif = ilk model daha iyi.
    Anlamlılık: lig × ISO hafta blok bootstrap %95 GA sıfırı dışlamalı VE Holm düzeltmeli p < 0,05 olmalı
    (aile 1: tüm log-loss karşılaştırmaları; aile 2: tüm ablasyon varyantları)."""
    out = []
    hc, ha = _families(summary)
    for r in summary["results"]:
        mode = MODE_LABELS[r["mode"]]
        mk = MARKET_LABELS.get(r["market"], r["market"])
        cm = {(c["a"], c["b"], c["metric"]): c for c in r["comparisons"]}
        ll = {m["model"]: m["logloss"] for m in r["models"]}
        hk = lambda a, b: hc.get((r["mode"], r["market"], a, b))  # noqa: E731
        c = cm.get(("B", "A", "logloss"))
        if c:
            s = _sig_holm(c, hk("B", "A"))
            if r["market"] == "1X2":
                yon = "düşürdü" if c["diff"] < 0 else "artırdı"
                sig = "anlamlı" if s else "istatistiksel olarak anlamlı değil"
                out.append(f"{mode} — {mk} ({r['period']}, {r['n']} maç): Model B, Model A'ya göre log-loss'u "
                           f"{trs(abs(c['diff']))} {yon} (%95 GA: {trs(c['ci'][0])} … {trs(c['ci'][1])}; Holm p "
                           f"{_p_txt(hk('B', 'A'))}; {sig}; {_size(c['diff'])}). Log-loss: A {tr(ll.get('A'), 4)}, "
                           f"B {tr(ll.get('B'), 4)}" + (f", piyasa {tr(ll['MARKET'], 4)}" if 'MARKET' in ll else "") + ".")
            else:
                txt = ("Model B daha iyi" if s < 0 else ("Model A daha iyi" if s > 0 else "anlamlı fark yok"))
                out.append(f"{mode} — {mk} ({r['n']} maç): B − A log-loss farkı {trs(c['diff'])} "
                           f"(GA {trs(c['ci'][0])} … {trs(c['ci'][1])}; Holm p {_p_txt(hk('B', 'A'))}): {txt}"
                           + (f" ({_size(c['diff'])})." if s else "."))
        c = cm.get(("B", "MARKET", "logloss"))
        if c:
            s = _sig_holm(c, hk("B", "MARKET"))
            txt = {-1: "piyasa referansından anlamlı biçimde daha iyi", 1: "piyasa referansından anlamlı biçimde daha kötü",
                   0: "piyasa referansından anlamlı biçimde farklı değil"}[s]
            out.append(f"{mode} — {mk}: Model B {txt} (fark {trs(c['diff'])}, GA {trs(c['ci'][0])} … "
                       f"{trs(c['ci'][1])}; Holm p {_p_txt(hk('B', 'MARKET'))}" + (f"; {_size(c['diff'])})." if s else ")."))
        c = cm.get(("A", "MARKET", "logloss"))
        if c and r["market"] == "1X2":
            s = _sig_holm(c, hk("A", "MARKET"))
            out.append(f"{mode} — {mk}: Model A − piyasa log-loss farkı {trs(c['diff'])} "
                       f"(GA {trs(c['ci'][0])} … {trs(c['ci'][1])}; Holm p {_p_txt(hk('A', 'MARKET'))}); oran kullanmayan model "
                       f"{'piyasadan daha zayıf' if s > 0 else ('piyasadan daha iyi' if s < 0 else 'piyasayla benzer')}.")
    for a in summary.get("ablation", []):
        labels = {"no_knn": "Benzer maç motorunun", "no_patterns": "Doğrulanmış örüntülerin",
                  "no_market": "Doğrudan piyasa olasılığının (benzer maç olasılıkları piyasaya doğru "
                               "düzgünleştirildiği için piyasa bilgisi bu varyantta dolaylı olarak kalır)",
                  "market_and_a": "Benzer maçlar + örüntülerin (birlikte)"}
        if a["variant"] not in labels:
            continue
        lo, hi = a["ci"]
        d = a["diff_vs_B"]
        p_adj = ha.get((a["mode"], a["variant"]))
        s = _sig_holm(a, p_adj)
        if lo == hi == 0:
            eff = "katkısı yok (bu modda birleştiriciye giren doğrulanmış örüntü yok ya da ağırlığı sıfır)"
        elif s > 0:
            eff = f"katkısı anlamlı: çıkarılınca log-loss {trs(d)} kötüleşiyor ({_size(d)})"
        elif s < 0:
            eff = f"çıkarılması log-loss'u {trs(-d)} iyileştiriyor (katkı olumsuz; {_size(d)})"
        elif _sig(a["ci"]):
            eff = (f"katkısı ({trs(d)}) yalnızca düzeltmesiz GA'da sıfırdan ayrılıyor; çoklu karşılaştırma "
                   "düzeltmesinden sonra anlamlı değil")
        else:
            eff = "katkısı istatistiksel olarak ayırt edilemiyor"
        out.append(f"{MODE_LABELS[a['mode']]}: {labels[a['variant']]} {eff} (GA {trs(lo)} … {trs(hi)}; "
                   f"Holm p {_p_txt(p_adj)}).")
    from . import goal_markets as gm

    return _headline(summary, hc, ha) + out + gm.conclusions(summary.get("goal_markets") or [])


def _headline(summary: dict[str, Any], hc: dict[Any, float] | None = None,
              ha: dict[Any, float] | None = None) -> list[str]:
    """Ana soru: Model B'deki oran analizi tahmin kalitesini artırıyor mu? (1X2, log-loss)

    Her ifade sonuçların işaretine ve (Holm düzeltmeli) anlamlılığına göre koşullu üretilir."""
    if hc is None or ha is None:
        hc, ha = _families(summary)
    out = []
    abl = {(a["mode"], a["variant"]): a for a in summary.get("ablation", [])}
    for r in summary["results"]:
        if r["market"] != "1X2":
            continue
        cm = {(c["a"], c["b"], c["metric"]): c for c in r["comparisons"]}
        ba, bm = cm.get(("B", "A", "logloss")), cm.get(("B", "MARKET", "logloss"))
        ma = abl.get((r["mode"], "market_and_a"))
        if not (ba and bm):
            continue
        s_ba = _sig_holm(ba, hc.get((r["mode"], "1X2", "B", "A")))
        s_bm = _sig_holm(bm, hc.get((r["mode"], "1X2", "B", "MARKET")))
        txt = f"ANA SONUÇ — {MODE_LABELS[r['mode']]}: "
        if s_ba < 0:
            txt += f"Model B (oran bilgisiyle) Model A'ya göre log-loss'u {trs(-ba['diff'])} iyileştiriyor"
            share_mkt = 1.0 - (bm["diff"] / ba["diff"]) if ba["diff"] else float("nan")
            if np.isfinite(share_mkt) and share_mkt >= 0.9:
                txt += ("; bu iyileşmenin neredeyse tamamı marjsız piyasa olasılığından geliyor (piyasa referansı "
                        f"Model A'ya göre iyileşmenin yaklaşık %{tr(min(share_mkt, 1.0) * 100, 1)} kadarını tek başına sağlıyor)")
            elif np.isfinite(share_mkt):
                txt += (f"; piyasa referansı tek başına bu iyileşmenin yaklaşık %{tr(share_mkt * 100, 1)} kadarını "
                        "sağlıyor")
        elif s_ba > 0:
            txt += f"Model B, Model A'dan log-loss'ta {trs(ba['diff'])} daha kötü"
        else:
            txt += f"Model B ile Model A arasındaki log-loss farkı ({trs(ba['diff'])}) istatistiksel olarak ayırt edilemiyor"
        if s_bm < 0:
            txt += f". Model B piyasa referansından {trs(-bm['diff'])} daha iyi (anlamlı; {_size(bm['diff'])})"
        elif s_bm > 0:
            txt += f". Model B piyasa referansından {trs(bm['diff'])} daha kötü (anlamlı; {_size(bm['diff'])})"
        else:
            txt += f". Model B ile piyasa referansı arasındaki fark ({trs(bm['diff'])}) istatistiksel olarak anlamlı değil"
        if ma:
            s_ma = _sig_holm(ma, ha.get((r["mode"], "market_and_a")))
            txt += (f"; tarihsel benzer maçlar ve doğrulanmış örüntülerin 'A + piyasa' varyantına göre katkısı "
                    f"{trs(ma['diff_vs_B'])} ({'anlamlı' if s_ma > 0 else ('olumsuz' if s_ma < 0 else 'istatistiksel olarak ayırt edilemiyor')})")
        if abs(bm["diff"]) < 1e-3:
            txt += (". Yani oran örüntüsü araştırması piyasanın zaten fiyatladığının ötesinde pratikte anlamlı bir "
                    "öngörü gücü göstermiyor.")
        else:
            txt += "."
        out.append(txt)
    return out


def run(model_a_oos: pd.DataFrame, odds_oos: dict[str, pd.DataFrame], *, first_eval_fold: dict[str, int],
        leagues: list[str] | None = None, n_boot: int = 1000) -> tuple[dict[str, Any], dict[str, pd.DataFrame]]:
    from . import goal_markets as gm

    summary: dict[str, Any] = {"created_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                               "status": "ok", "results": [], "calibration": [], "by_league": [], "by_season": [],
                               "ablation": [], "combiner_weights": [], "goal_markets": []}
    preds_out: dict[str, pd.DataFrame] = {}
    cfg = {"modes": list(odds_oos), "first_eval_fold": first_eval_fold, "test_seasons": {}, "leagues": leagues}
    for mode, odds in odds_oos.items():
        df = merge_sources(model_a_oos, odds)
        if leagues:
            df = df[df["league_code"].isin(leagues)]
        preds, weights = walk_forward_b(df, first_eval_fold=first_eval_fold[mode])
        if preds.empty:
            continue
        ev = df.merge(preds, on="match_id", how="inner")
        res = evaluate_mode(ev, mode, n_boot=n_boot)
        for k in ("results", "calibration", "by_league", "by_season", "ablation"):
            summary[k].extend(res[k])
        goal = gm.evaluate(ev, model_a_oos, mode, MODE_LABELS[mode], period_of, n_boot=n_boot)
        if goal:
            summary["goal_markets"].append(goal)
        summary["combiner_weights"].extend([{"mode": mode, **{k: v for k, v in w.items() if k != "raw"}}
                                            for w in weights])
        cfg["test_seasons"][mode] = sorted({fold_label(int(f)) for f in ev["fold"].unique()})
        preds_out[mode] = preds.merge(df[["match_id", "fold"]], on="match_id")
    summary["config"] = cfg
    annotate_multiplicity(summary)
    summary["conclusion"] = conclusions(summary)
    return summary, preds_out
