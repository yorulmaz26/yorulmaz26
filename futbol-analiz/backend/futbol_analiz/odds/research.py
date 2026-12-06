"""Tarihsel oran araştırmaları B1–B9 (MIMARI §5.1). Her fonksiyon API.md §7 "analyses" öğesi döndürür:
{code, title, question, method, table{columns, rows}, chart, tests, finding, available}.

"finding" cümleleri tablodaki sayılardan OTOMATİK üretilir; hiçbir sonuç önceden yazılmaz.
Girdi `df`: build_profiles + attach_outcomes, yalnızca sonucu bilinen maçlar (analiz penceresi).
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Any

import numpy as np
import pandas as pd
from scipy import stats as st

from ..leagues import ALL_LEAGUES
from .common import OUTCOME_SHORT, fmt_int, fmt_num, fmt_p, fmt_pct, fmt_pp
from .margin import METHOD_LABELS, METHODS, devig
from .market import BOOKMAKER_NAMES, valid_quote
from .stats import (
    bh,
    chi2_from_z,
    cochran_q,
    mean_diff_test,
    pb_multinomial_grouped,
    pb_multinomial_test,
    pb_test_grouped,
    wilson_ci,
)

O3 = ("H", "D", "A")
EPS = 1e-12
LABEL_TR = {"H": "ev sahibi galibiyeti", "D": "beraberlik", "A": "deplasman galibiyeti"}


def _col(key: str, label: str) -> dict[str, str]:
    return {"key": key, "label": label}


def _f(x: Any, nd: int = 5) -> Any:
    if x is None:
        return None
    if isinstance(x, (np.integer, int)):
        return int(x)
    try:
        v = float(x)
    except (TypeError, ValueError):
        return x
    return round(v, nd) if np.isfinite(v) else None


def _analysis(code: str, title: str, question: str, method: str, columns: list[dict], rows: list[dict],
              tests: list[dict], finding: str, chart: dict | None = None, available: bool = True,
              extra: dict | None = None) -> dict[str, Any]:
    out = {"code": code, "title": title, "question": question, "method": method, "available": available,
           "table": {"columns": columns, "rows": rows}, "chart": chart, "tests": tests, "finding": finding}
    if extra:
        out.update(extra)
    return out


def _unavailable(code: str, title: str, question: str, method: str, reason: str) -> dict[str, Any]:
    return _analysis(code, title, question, method, [], [], [], reason, None, available=False)


def _grouped(codes: np.ndarray, p: np.ndarray, hit: np.ndarray, alternative="two-sided") -> pd.DataFrame:
    codes = np.asarray(codes)
    if not len(codes) or codes.max() < 0:
        return pd.DataFrame(columns=["n", "observed", "expected", "var", "z", "p_value"])
    r = pb_test_grouped(codes, p, hit, alternative=alternative, small_method="exact", min_n=1)
    return pd.DataFrame({k: r[k] for k in ("n", "observed", "expected", "var", "z", "p_value")})


def _ll3(P: np.ndarray, y: np.ndarray) -> np.ndarray:
    return -np.log(np.clip(P[np.arange(len(y)), y.astype(int)], EPS, 1))


def _brier3(P: np.ndarray, y: np.ndarray) -> np.ndarray:
    Y = np.zeros_like(P)
    Y[np.arange(len(y)), y.astype(int)] = 1
    return ((P - Y) ** 2).sum(axis=1)


def _logit_fit(p: np.ndarray, h: np.ndarray, n_iter: int = 30, groups: np.ndarray | None = None) -> dict[str, float]:
    """hit ~ a + b·logit(p) lojistik regresyonu (Newton). b>1: favori–sürpriz yanlılığı (uzun oranlar
    olduğundan yüksek ima ediliyor).

    `groups` verilirse (ör. maç kimliği: bir maçın H/D/A satırları bağımsız DEĞİLDİR, tam olarak biri 1'dir)
    standart hatalar küme-dayanıklı (sandviç) varyansla hesaplanır; aksi halde bağımsızlık varsayılır."""
    p = np.clip(np.asarray(p, dtype=float), 1e-6, 1 - 1e-6)
    h = np.asarray(h, dtype=float)
    ok = np.isfinite(p) & np.isfinite(h)
    x = np.log(p[ok] / (1 - p[ok]))
    y = h[ok]
    X = np.column_stack([np.ones_like(x), x])
    beta = np.array([0.0, 1.0])
    H = np.eye(2)
    for _ in range(n_iter):
        eta = X @ beta
        mu = 1 / (1 + np.exp(-eta))
        W = mu * (1 - mu)
        g = X.T @ (y - mu)
        H = (X * W[:, None]).T @ X
        try:
            step = np.linalg.solve(H, g)
        except np.linalg.LinAlgError:
            break
        beta = beta + step
        if np.abs(step).max() < 1e-8:
            break
    se_naive = np.array([np.nan, np.nan])
    try:
        bread = np.linalg.inv(H)
        se_naive = np.sqrt(np.diag(bread))
        se = se_naive
        if groups is not None:
            gr = np.asarray(groups)[ok]
            _, inv = np.unique(gr, return_inverse=True)
            mu = 1 / (1 + np.exp(-(X @ beta)))
            sc = X * (y - mu)[:, None]
            Sg = np.zeros((int(inv.max()) + 1, 2))
            np.add.at(Sg, inv, sc)
            G = len(Sg)
            cov = bread @ (Sg.T @ Sg) @ bread * (G / max(G - 1, 1))
            se = np.sqrt(np.diag(cov))
    except np.linalg.LinAlgError:
        se = np.array([np.nan, np.nan])
    return {"intercept": float(beta[0]), "slope": float(beta[1]), "intercept_se": float(se[0]),
            "slope_se": float(se[1]), "slope_se_naive": float(se_naive[1]), "n": int(ok.sum()),
            "se_kind": "kume_dayanikli" if groups is not None else "bagimsiz"}


def _pooled(df: pd.DataFrame, P: np.ndarray | None = None) -> tuple[np.ndarray, np.ndarray]:
    """(n·3) olasılık–isabet çiftleri."""
    if P is None:
        P = df[["p_H", "p_D", "p_A"]].to_numpy(dtype=float)
    Hh = df[["hit_H", "hit_D", "hit_A"]].to_numpy(dtype=float)
    return P.ravel(), Hh.ravel()


def _ratio(p: np.ndarray, h: np.ndarray, lo: float, hi: float) -> tuple[float, int]:
    m = np.isfinite(p) & np.isfinite(h) & (p >= lo) & (p < hi)
    e = p[m].sum()
    return (float(h[m].sum() / e) if e > 0 else float("nan")), int(m.sum())


def _y(df: pd.DataFrame) -> np.ndarray:
    return df["y"].to_numpy(dtype=float).astype(int)


# ============================================================================ B1

def b1_probability_bins(df: pd.DataFrame, width: float = 0.05, min_n: int = 50) -> dict[str, Any]:
    title = "Oran aralıklarına göre sonuç dağılımı"
    question = ("Marjsız piyasa olasılığı belirli bir aralıktaki maçlarda sonuçlar, olasılığın ima ettiği "
                "sıklıkta mı gerçekleşiyor?")
    method = ("Her sonuç (ev, beraberlik, deplasman) için marjsız olasılık 0,05 genişliğinde kovalara ayrıldı "
              f"(kova başına en az {min_n} maç). Gözlenen sayı, maçların kendi olasılıkları toplamıyla "
              "Poisson-binom z testiyle (beklenen küçükse kesin dağılım) karşılaştırıldı; Wilson %95 GA; "
              "tüm kova×sonuç testlerine Benjamini–Hochberg düzeltmesi.")
    nb = int(round(1 / width))
    rows, chart_series = [], []
    zs = {o: [] for o in O3}
    for o in O3:
        p = df[f"p_{o}"].to_numpy(dtype=float)
        h = df[f"hit_{o}"].to_numpy(dtype=float)
        b = np.clip(np.floor(p / width), 0, nb - 1).astype(int)
        b[~np.isfinite(p)] = -1
        g = _grouped(b, p, h)
        pts = []
        for bi in range(len(g)):
            r = g.iloc[bi]
            if r["n"] < min_n:
                continue
            lo, hi = wilson_ci(r["observed"], r["n"])
            rows.append({"outcome": o, "outcome_label": OUTCOME_SHORT[o],
                         "bin": f"{fmt_num(bi * width)}–{fmt_num((bi + 1) * width)}", "lo": bi * width,
                         "hi": (bi + 1) * width, "n": int(r["n"]), "mean_pred": r["expected"] / r["n"],
                         "observed": r["observed"] / r["n"], "ci_lo": float(lo), "ci_hi": float(hi),
                         "diff": (r["observed"] - r["expected"]) / r["n"], "z": r["z"], "p_value": r["p_value"]})
            zs[o].append(r["z"])
            pts.append({"x": _f(r["expected"] / r["n"]), "y": _f(r["observed"] / r["n"]), "lo": _f(lo),
                        "hi": _f(hi), "n": int(r["n"])})
        chart_series.append({"name": OUTCOME_SHORT[o], "points": pts})
    q = bh([r["p_value"] for r in rows])
    for r, qq in zip(rows, q):
        r["q_value"] = qq
    rows = [{k: _f(v) for k, v in r.items()} for r in rows]
    tests = []
    for o in O3:
        c = chi2_from_z(zs[o])
        tests.append({"name": f"Kova sapmaları ki-kare ({OUTCOME_SHORT[o]})", "statistic": _f(c["statistic"]),
                      "df": c["df"], "p_value": _f(c["p_value"])})
    sig = [r for r in rows if r["q_value"] is not None and r["q_value"] < 0.05]
    tests.append({"name": "BH sonrası anlamlı kova sayısı", "statistic": len(sig), "n_tests": len(rows),
                  "p_value": None})
    pp, hh = _pooled(df)
    r_lo, n_lo = _ratio(pp, hh, 0, 0.2)
    r_hi, n_hi = _ratio(pp, hh, 0.6, 1.01)
    txt = f"{len(rows)} olasılık aralığı testinin {len(sig)} tanesi BH düzeltmesinden sonra anlamlı (q<0,05). "
    if sig:
        top = max(sig, key=lambda r: abs(r["diff"]))
        txt += (f"En büyük anlamlı sapma: {OUTCOME_SHORT[top['outcome']].lower()} olasılığı {top['bin']} "
                f"aralığında gözlenen {fmt_pct(top['observed'])}, ima edilen {fmt_pct(top['mean_pred'])} "
                f"({fmt_pp(top['diff'])}, n={top['n']}). ")
    else:
        txt += "Marjsız olasılıklar tüm aralıklarda gözlenen sıklıklarla istatistiksel olarak uyumlu. "
    txt += (f"Olasılığı 0,20'nin altındaki sonuçlar ima edilenin {fmt_num(r_lo, 3)} katı (n={fmt_int(n_lo)}), "
            f"0,60'ın üstündekiler {fmt_num(r_hi, 3)} katı (n={fmt_int(n_hi)}) gerçekleşti.")
    return _analysis("B1", title, question, method,
                     [_col("outcome_label", "Sonuç"), _col("bin", "Olasılık aralığı"), _col("n", "Maç"),
                      _col("mean_pred", "İma edilen"), _col("observed", "Gözlenen"), _col("ci_lo", "GA alt"),
                      _col("ci_hi", "GA üst"), _col("diff", "Fark"), _col("z", "z"), _col("p_value", "p"),
                      _col("q_value", "q (BH)")],
                     rows, tests, txt, {"type": "calibration", "series": chart_series})


# ============================================================================ B2

def round_odds(o: np.ndarray) -> np.ndarray:
    o = np.asarray(o, dtype=float)
    step = np.where(o < 2.5, 0.05, np.where(o < 5, 0.1, np.where(o < 10, 0.25, 1.0)))
    return np.round(np.round(o / step) * step, 2)


def b2_repeated_triplets(df: pd.DataFrame, min_n: int = 150, show: int = 40) -> dict[str, Any]:
    title = "Aynı/yakın oran kombinasyonlarında sonuç tekrarı"
    question = "Aynı (yuvarlanmış) 1-X-2 oran üçlüsüne sahip maçlarda sonuçlar beklenenden farklı mı tekrar ediyor?"
    method = ("Piyasa ortalaması (AVG) oranları yuvarlandı (2,5 altı 0,05; 5 altı 0,1; 10 altı 0,25; üstü 1 adım). "
              f"En az {min_n} kez tekrarlanan üçlülerde her sonuç için gözlenen sayı, maçların kendi marjsız "
              "olasılıkları toplamıyla karşılaştırıldı (Poisson-binom); tüm testlere BH-FDR.")
    o = df[["avg_H", "avg_D", "avg_A"]].to_numpy(dtype=float) if "avg_H" in df else np.full((len(df), 3), np.nan)
    ok = np.all(np.isfinite(o), axis=1)
    if ok.sum() < min_n:
        return _unavailable("B2", title, question, method, "Bu dönemde piyasa ortalaması oranı olan yeterli maç yok.")
    r = round_odds(o[ok])
    keys = pd.Series([f"{a:.2f}|{b:.2f}|{c:.2f}" for a, b, c in r])
    codes, uniq = pd.factorize(keys)
    cnt = np.bincount(codes)
    freq = np.flatnonzero(cnt >= min_n)
    sub = df.loc[ok]
    rows = []
    allp = []
    if len(freq):
        remap = np.full(len(uniq), -1)
        remap[freq] = np.arange(len(freq))
        cc = remap[codes]
        res = {}
        for s in O3:
            res[s] = _grouped(cc, sub[f"p_{s}"].to_numpy(dtype=float), sub[f"hit_{s}"].to_numpy(dtype=float))
        # üçlü başına birleşik (H/D/A) test: bir maçın üç sonucu bağımsız olmadığından sd = 2
        mn = pb_multinomial_grouped(cc, sub[["p_H", "p_D", "p_A"]].to_numpy(dtype=float),
                                    sub[["hit_H", "hit_D", "hit_A"]].to_numpy(dtype=float))
        for j, gi in enumerate(freq):
            a, b, c = uniq[gi].split("|")
            row = {"triplet": f"{fmt_num(float(a))} – {fmt_num(float(b))} – {fmt_num(float(c))}", "n": int(cnt[gi]),
                   "chi2": float(mn["chi2"][j]), "p_joint": float(mn["p_value"][j])}
            for s in O3:
                g = res[s].iloc[j]
                row[f"obs_{s}"] = g["observed"] / g["n"]
                row[f"exp_{s}"] = g["expected"] / g["n"]
                row[f"p_{s}"] = g["p_value"]
                row[f"z_{s}"] = g["z"]
                allp.append(g["p_value"])
            rows.append(row)
    q = bh(allp)
    for i, row in enumerate(rows):
        qs = q[3 * i: 3 * i + 3]
        row["q_min"] = float(np.nanmin(qs)) if np.isfinite(qs).any() else None
        for s, qq in zip(O3, qs):
            row[f"q_{s}"] = qq
    rows.sort(key=lambda r: -r["n"])
    sig_cells = [(r, s) for r in rows for s in O3 if r[f"q_{s}"] is not None and r[f"q_{s}"] < 0.05]
    shown = rows[:show] + [r for r in rows[show:] if r["q_min"] is not None and r["q_min"] < 0.05]
    shown = [{k: _f(v) for k, v in r.items()} for r in shown]
    chis = np.array([r["chi2"] for r in rows], dtype=float)
    chis = chis[np.isfinite(chis)]
    c = {"statistic": float(chis.sum()), "df": int(2 * len(chis)),
         "p_value": float(st.chi2.sf(chis.sum(), 2 * len(chis))) if len(chis) else float("nan")}
    tests = [{"name": "Üçlü sapmaları toplu ki-kare (üçlü başına H/D/A birleşik, sd = 2)",
              "statistic": _f(c["statistic"]), "df": c["df"], "p_value": _f(c["p_value"])},
             {"name": "BH sonrası anlamlı üçlü×sonuç", "statistic": len(sig_cells), "n_tests": len(allp),
              "p_value": None}]
    txt = (f"{fmt_int(ok.sum())} maçta {fmt_int(len(uniq))} farklı yuvarlanmış oran üçlüsü bulundu; {len(rows)} "
           f"tanesi en az {min_n} kez tekrarlandı ({fmt_int(len(allp))} test). BH sonrası anlamlı sapma sayısı: "
           f"{len(sig_cells)}. ")
    if sig_cells:
        r0, s0 = max(sig_cells, key=lambda t: abs(t[0][f"obs_{t[1]}"] - t[0][f"exp_{t[1]}"]))
        txt += (f"En büyük: {r0['triplet']} üçlüsünde {LABEL_TR[s0]} gözlenen {fmt_pct(r0[f'obs_{s0}'])}, "
                f"ima edilen {fmt_pct(r0[f'exp_{s0}'])} (n={fmt_int(r0['n'])}). ")
    else:
        txt += ("Hiçbir tekrarlanan üçlüde sonuçlar, olasılıklarının ima ettiğinden anlamlı biçimde farklı tekrar "
                "etmiyor (bu, küçük sapmaların olmadığını kanıtlamaz). ")
    txt += f"Tüm üçlülerde toplu sapma testi: ki-kare={fmt_num(c['statistic'], 1)}, sd={c['df']}, p={fmt_p(c['p_value'])}."
    cols = [_col("triplet", "Oran üçlüsü (1–X–2)"), _col("n", "Maç")]
    for s in O3:
        cols += [_col(f"obs_{s}", f"{OUTCOME_SHORT[s]} gözlenen"), _col(f"exp_{s}", f"{OUTCOME_SHORT[s]} ima"),
                 _col(f"q_{s}", f"{OUTCOME_SHORT[s]} q")]
    chart = {"type": "scatter", "series": [{"name": OUTCOME_SHORT[s], "points": [
        {"x": _f(r[f"exp_{s}"]), "y": _f(r[f"obs_{s}"]), "n": r["n"]} for r in rows]} for s in O3]}
    return _analysis("B2", title, question, method, cols, shown, tests, txt, chart)


# ============================================================================ B3

def b3_odds_ratios(df: pd.DataFrame, min_n: int = 150) -> dict[str, Any]:
    title = "1-X-2 oranlarının birbirine oranları"
    question = ("Ev/deplasman oran oranı ve beraberlik oranının bu yayılım içindeki konumu, beraberlik sıklığını "
                "piyasanın ima ettiğinden farklı mı gösteriyor?")
    method = ("log(ev oranı/deplasman oranı) onda birliklere, beraberlik konumu ((log X − min)/(max − min)) üçte "
              "birliklere ayrıldı. Her hücrede beraberlik sayısı, marjsız beraberlik olasılıkları toplamıyla "
              f"karşılaştırıldı (Poisson-binom, n ≥ {min_n}); BH-FDR.")
    x = df["log_ha_ratio"].to_numpy(dtype=float)
    dp = df["draw_pos"].to_numpy(dtype=float)
    ok = np.isfinite(x) & np.isfinite(dp)
    if ok.sum() < min_n:
        return _unavailable("B3", title, question, method, "Yeterli veri yok.")
    e1 = np.unique(np.quantile(x[ok], np.linspace(0, 1, 11)[1:-1]))
    e2 = np.unique(np.quantile(dp[ok], [1 / 3, 2 / 3]))
    b1 = np.searchsorted(e1, x, side="right")
    b2 = np.searchsorted(e2, dp, side="right")
    n2 = len(e2) + 1
    code = np.where(ok, b1 * n2 + b2, -1)
    g = _grouped(code, df["p_D"].to_numpy(dtype=float), df["hit_D"].to_numpy(dtype=float))
    lab1 = ([f"< {fmt_num(e1[0])}"] + [f"{fmt_num(e1[i - 1])}–{fmt_num(e1[i])}" for i in range(1, len(e1))]
            + [f"≥ {fmt_num(e1[-1])}"])
    lab2 = ["düşük", "orta", "yüksek"][:n2]
    rows = []
    for c in range(len(g)):
        r = g.iloc[c]
        if r["n"] < min_n:
            continue
        i, j = divmod(c, n2)
        lo, hi = wilson_ci(r["observed"], r["n"])
        rows.append({"ha_bin": lab1[i], "draw_pos_bin": lab2[j], "n": int(r["n"]),
                     "draw_obs": r["observed"] / r["n"], "draw_exp": r["expected"] / r["n"], "ci_lo": float(lo),
                     "ci_hi": float(hi), "diff": (r["observed"] - r["expected"]) / r["n"], "z": r["z"],
                     "p_value": r["p_value"]})
    q = bh([r["p_value"] for r in rows])
    for r, qq in zip(rows, q):
        r["q_value"] = qq
    # dengeli maçlar
    bal = ok & (np.abs(x) < 0.2)
    gb = _grouped(np.where(bal, 0, -1), df["p_D"].to_numpy(dtype=float), df["hit_D"].to_numpy(dtype=float))
    sig = [r for r in rows if r["q_value"] < 0.05]
    c = chi2_from_z([r["z"] for r in rows])
    tests = [{"name": "Hücre sapmaları ki-kare (beraberlik)", "statistic": _f(c["statistic"]), "df": c["df"],
              "p_value": _f(c["p_value"])},
             {"name": "BH sonrası anlamlı hücre", "statistic": len(sig), "n_tests": len(rows), "p_value": None}]
    txt = f"{len(rows)} hücrenin {len(sig)} tanesinde beraberlik sıklığı ima edilenden anlamlı farklı (BH q<0,05). "
    if sig:
        t = max(sig, key=lambda r: abs(r["diff"]))
        txt += (f"En büyük: log(H/A) {t['ha_bin']} ve beraberlik konumu {t['draw_pos_bin']} hücresinde beraberlik "
                f"gözlenen {fmt_pct(t['draw_obs'])}, ima edilen {fmt_pct(t['draw_exp'])} (n={t['n']}). ")
    if len(gb) and gb.iloc[0]["n"] > 0:
        r0 = gb.iloc[0]
        txt += (f"Dengeli maçlarda (|log H/A| < 0,2; n={fmt_int(r0['n'])}) beraberlik gözlenen "
                f"{fmt_pct(r0['observed'] / r0['n'])}, ima edilen {fmt_pct(r0['expected'] / r0['n'])} "
                f"(p={fmt_p(r0['p_value'])}).")
    by_ha = []
    for i in range(len(lab1)):
        m = [r for r in rows if r["ha_bin"] == lab1[i]]
        if m:
            n = sum(r["n"] for r in m)
            by_ha.append({"x": lab1[i], "y": _f(sum(r["diff"] * r["n"] for r in m) / n), "n": n})
    rows = [{k: _f(v) for k, v in r.items()} for r in rows]
    return _analysis("B3", title, question, method,
                     [_col("ha_bin", "log(ev/dep. oranı)"), _col("draw_pos_bin", "Beraberlik konumu"), _col("n", "Maç"),
                      _col("draw_obs", "Beraberlik gözlenen"), _col("draw_exp", "Beraberlik ima"), _col("diff", "Fark"),
                      _col("p_value", "p"), _col("q_value", "q (BH)")],
                     rows, tests, txt, {"type": "bar", "series": [{"name": "Beraberlik farkı (gözlenen − ima)",
                                                                    "points": by_ha}]})


# ============================================================================ B4

MOVE_BINS = [-np.inf, -0.06, -0.04, -0.02, -0.005, 0.005, 0.02, 0.04, 0.06, np.inf]


def _move_labels() -> list[str]:
    out = []
    for i in range(len(MOVE_BINS) - 1):
        a, b = MOVE_BINS[i], MOVE_BINS[i + 1]
        if not np.isfinite(a):
            out.append(f"≤ {fmt_pp(b)}")
        elif not np.isfinite(b):
            out.append(f"≥ {fmt_pp(a)}")
        else:
            out.append(f"{fmt_pp(a)} … {fmt_pp(b)}")
    return out


def b4_movement(df: pd.DataFrame, mode: str, min_n: int = 100) -> dict[str, Any]:
    title = "Erken→kapanış oran değişimi"
    question = ("Erken orandan kapanışa olasılık değişimi büyüdükçe sonuçlar erken mi yoksa kapanış olasılığına mı "
                "daha yakın?")
    method = ("Aynı şirketin erken ve kapanış marjsız olasılıkları (çoğunlukla Pinnacle) farkı kovalara ayrıldı. "
              "Her kovada sonuç sıklığı hem erken hem kapanış olasılığıyla Poisson-binom testiyle karşılaştırıldı; "
              "BH-FDR. Erken ve kapanış olasılıklarının log-loss'u aynı maçlarda eşleşik olarak karşılaştırıldı.")
    if mode != "closing" or "mv_H" not in df or df["mv_H"].notna().sum() < min_n:
        return _unavailable("B4", title, question, method,
                            "Bu analiz kapanış oranı gerektirir; erken modda yapılmaz (kapanış modu raporuna bakın).")
    d = df[df["mv_H"].notna()]
    labels = _move_labels()
    rows = []
    for s in ("H", "A", "D"):
        mv = d[f"mv_{s}"].to_numpy(dtype=float)
        b = np.searchsorted(np.array(MOVE_BINS[1:-1]), mv, side="right")
        h = d[f"hit_{s}"].to_numpy(dtype=float)
        ge = _grouped(b, d[f"me_{s}"].to_numpy(dtype=float), h)
        gc = _grouped(b, d[f"mc_{s}"].to_numpy(dtype=float), h)
        for i in range(len(ge)):
            re, rc = ge.iloc[i], gc.iloc[i]
            if re["n"] < min_n:
                continue
            rows.append({"outcome": s, "outcome_label": OUTCOME_SHORT[s], "move_bin": labels[i], "n": int(re["n"]),
                         "observed": re["observed"] / re["n"], "early": re["expected"] / re["n"],
                         "closing": rc["expected"] / rc["n"], "diff_early": (re["observed"] - re["expected"]) / re["n"],
                         "diff_closing": (rc["observed"] - rc["expected"]) / rc["n"], "p_early": re["p_value"],
                         "p_closing": rc["p_value"]})
    qe = bh([r["p_early"] for r in rows])
    qc = bh([r["p_closing"] for r in rows])
    for r, a, b in zip(rows, qe, qc):
        r["q_early"], r["q_closing"] = a, b
    y = _y(d)
    ME = d[["me_H", "me_D", "me_A"]].to_numpy(dtype=float)
    MC = d[["mc_H", "mc_D", "mc_A"]].to_numpy(dtype=float)
    lle, llc = _ll3(ME, y), _ll3(MC, y)
    t = mean_diff_test(llc - lle)
    tests = [{"name": "Eşleşik log-loss farkı (kapanış − erken)", "statistic": _f(t["diff"]), "ci": [_f(v) for v in t["ci"]],
              "p_value": _f(t["p_value"]), "n": t["n"]},
             {"name": "Erken olasılığa göre anlamlı kova (BH)", "statistic": int(np.sum(qe < 0.05)), "n_tests": len(rows)},
             {"name": "Kapanış olasılığına göre anlamlı kova (BH)", "statistic": int(np.sum(qc < 0.05)),
              "n_tests": len(rows)}]
    if t["p_value"] < 0.05:
        better = "anlamlı biçimde daha isabetli" if t["diff"] < 0 else "anlamlı biçimde daha isabetsiz"
    else:
        better = "anlamlı bir isabet farkı göstermiyor"
    txt = (f"Hareketi ölçülebilen {fmt_int(len(d))} maçta kapanış olasılıkları erken olasılıklara göre {better}: "
           f"log-loss farkı {fmt_num(t['diff'], 4)} (GA %95: {fmt_num(t['ci'][0], 4)} … {fmt_num(t['ci'][1], 4)}, "
           f"p={fmt_p(t['p_value'])}). ")
    big = [r for r in rows if r["outcome"] == "H" and r["move_bin"] in (labels[-1], labels[-2])]
    if big:
        n = sum(r["n"] for r in big)
        ob = sum(r["observed"] * r["n"] for r in big) / n
        ea = sum(r["early"] * r["n"] for r in big) / n
        ca = sum(r["closing"] * r["n"] for r in big) / n
        txt += (f"Ev olasılığı en az 4 puan artan {fmt_int(n)} maçta ev galibiyeti {fmt_pct(ob)}; erken olasılık "
                f"{fmt_pct(ea)}, kapanış {fmt_pct(ca)}. ")
    txt += (f"Erken olasılığa göre {int(np.sum(qe < 0.05))}, kapanış olasılığına göre {int(np.sum(qc < 0.05))} kovada "
            f"anlamlı sapma var ({len(rows)} kova).")
    chart = {"type": "line", "series": [
        {"name": "Ev gözlenen", "points": [{"x": r["move_bin"], "y": _f(r["observed"])} for r in rows if r["outcome"] == "H"]},
        {"name": "Ev erken", "points": [{"x": r["move_bin"], "y": _f(r["early"])} for r in rows if r["outcome"] == "H"]},
        {"name": "Ev kapanış", "points": [{"x": r["move_bin"], "y": _f(r["closing"])} for r in rows if r["outcome"] == "H"]},
    ]}
    rows = [{k: _f(v) for k, v in r.items()} for r in rows]
    return _analysis("B4", title, question, method,
                     [_col("outcome_label", "Sonuç"), _col("move_bin", "Olasılık değişimi"), _col("n", "Maç"),
                      _col("observed", "Gözlenen"), _col("early", "Erken ima"), _col("closing", "Kapanış ima"),
                      _col("q_early", "q (erkene göre)"), _col("q_closing", "q (kapanışa göre)")],
                     rows, tests, txt, chart)


# ============================================================================ B5

def b5_sharp_moves(df: pd.DataFrame, mode: str, min_n: int = 50) -> dict[str, Any]:
    title = "Ani oran düşüşü/yükselişi"
    question = "Geçmiş hareket dağılımının uç %5'indeki ani hareketlerden sonra sonuçlar kapanış beklentisine uyuyor mu?"
    method = ("Ani hareket eşikleri her katmanda yalnızca önceki katmanların hareket dağılımından (alt/üst %5) "
              "belirlendi. Ani hareketli maçlarda ilgili sonucun sıklığı kapanış ve erken olasılıklarla Poisson-binom "
              "testiyle karşılaştırıldı; BH-FDR.")
    if mode != "closing" or "sharp_H" not in df or df["sharp_H"].notna().sum() < min_n:
        return _unavailable("B5", title, question, method,
                            "Bu analiz kapanış oranı gerektirir; erken modda yapılmaz (kapanış modu raporuna bakın).")
    d = df[df["sharp_H"].notna() & df["mv_H"].notna()]
    rows = []
    for s in O3:
        for sign, txt_ in ((1, "olasılığı ani arttı (oran ani düştü)"), (-1, "olasılığı ani azaldı (oran ani yükseldi)")):
            m = (d[f"sharp_{s}"] == sign).to_numpy()
            if m.sum() < min_n:
                continue
            h = d[f"hit_{s}"].to_numpy(dtype=float)
            ge = _grouped(np.where(m, 0, -1), d[f"me_{s}"].to_numpy(dtype=float), h).iloc[0]
            gc = _grouped(np.where(m, 0, -1), d[f"mc_{s}"].to_numpy(dtype=float), h).iloc[0]
            rows.append({"category": f"{OUTCOME_SHORT[s]} {txt_}", "outcome": s, "sign": sign, "n": int(ge["n"]),
                         "observed": ge["observed"] / ge["n"], "early": ge["expected"] / ge["n"],
                         "closing": gc["expected"] / gc["n"], "diff_closing": (gc["observed"] - gc["expected"]) / gc["n"],
                         "p_early": ge["p_value"], "p_closing": gc["p_value"]})
    m_any = (d["sharp_any"] == 1).to_numpy()
    q = bh([r["p_closing"] for r in rows])
    qe = bh([r["p_early"] for r in rows])
    for r, a, b in zip(rows, q, qe):
        r["q_closing"], r["q_early"] = a, b
    y = _y(d)
    MC = d[["mc_H", "mc_D", "mc_A"]].to_numpy(dtype=float)
    ME = d[["me_H", "me_D", "me_A"]].to_numpy(dtype=float)
    tests = []
    if m_any.sum() > 30:
        t = mean_diff_test(_ll3(MC[m_any], y[m_any]) - _ll3(ME[m_any], y[m_any]))
        tests.append({"name": "Ani hareketli maçlarda log-loss farkı (kapanış − erken)", "statistic": _f(t["diff"]),
                      "ci": [_f(v) for v in t["ci"]], "p_value": _f(t["p_value"]), "n": t["n"]})
    sig = [r for r in rows if r["q_closing"] < 0.05]
    txt = f"{fmt_int(m_any.sum())} maçta ani hareket (toplam hareket büyüklüğü uç %5) saptandı. "
    if tests:
        txt += (f"Bu maçlarda kapanış olasılıkları erken olasılıklara göre log-loss'u {fmt_num(tests[0]['statistic'], 4)} "
                f"değiştirdi (p={fmt_p(tests[0]['p_value'])}). ")
    if sig:
        t0 = max(sig, key=lambda r: abs(r["diff_closing"]))
        yon = "aşırı" if (t0["diff_closing"] * t0["sign"]) < 0 else "eksik"
        txt += (f"Kapanışa göre {len(sig)} kategoride anlamlı sapma var; en büyük: '{t0['category']}' (n={t0['n']}) "
                f"gözlenen {fmt_pct(t0['observed'])}, kapanış {fmt_pct(t0['closing'])} → piyasa {yon} tepki "
                "vermiş görünüyor.")
    else:
        txt += ("Hiçbir ani hareket kategorisinde sonuçlar kapanış olasılığından anlamlı sapmıyor "
                f"({len(rows)} kategori, BH). Bu, kapanış oranının ani hareketi fiyatladığıyla uyumludur; küçük "
                "sapmaların olmadığını kanıtlamaz.")
    rows = [{k: _f(v) for k, v in r.items()} for r in rows]
    return _analysis("B5", title, question, method,
                     [_col("category", "Kategori"), _col("n", "Maç"), _col("observed", "Gözlenen"),
                      _col("early", "Erken ima"), _col("closing", "Kapanış ima"), _col("diff_closing", "Fark (kapanış)"),
                      _col("q_closing", "q (kapanış)"), _col("q_early", "q (erken)")],
                     rows, tests, txt,
                     {"type": "bar", "series": [{"name": "Gözlenen − kapanış", "points": [
                         {"x": r["category"], "y": r["diff_closing"]} for r in rows]}]})


# ============================================================================ B6

def b6_bookmakers(df: pd.DataFrame, mode: str, bk1x2: pd.DataFrame | None, method: str = "multiplicative",
                  min_n: int = 3000) -> dict[str, Any]:
    title = "Şirketler arası farklar"
    question = "Hangi şirketin marjsız olasılıkları aynı maçlarda daha isabetli? Şirket yayılımı sonuçla ilişkili mi?"
    phase = "closing" if mode == "closing" else "early"
    method_txt = (f"Her şirketin {('kapanış' if phase == 'closing' else 'erken')} 1X2 oranları {METHOD_LABELS[method]} "
                  "yöntemiyle marjdan arındırıldı. Log-loss ve Brier hem kendi maçlarında hem piyasa ortalamasıyla "
                  "(AVG) aynı maçlarda eşleşik farkla, ayrıca en geniş kapsamlı şirketlerin TÜMÜNÜN fiyat verdiği ortak "
                  "maç kümesinde karşılaştırıldı; AVG'ye göre farklara BH-FDR. Yayılım (şirketlerin ima olasılıkları std.) "
                  "beşte birliklerinde sonuç dağılımı, maçların kendi olasılıklarıyla Poisson-multinom ki-kare "
                  "(sd = 2) testiyle karşılaştırıldı.")
    if bk1x2 is None or not len(bk1x2):
        return _unavailable("B6", title, question, method_txt, "Şirket bazında oran verisi yüklenemedi.")
    q = bk1x2[bk1x2["phase"] == phase]
    q = q[q["match_id"].isin(df["match_id"])]
    ymap = df.set_index("match_id")["y"]
    rows = []
    ll_by: dict[str, pd.Series] = {}
    for bk, g in q.groupby("bk"):
        if len(g) < min_n:
            continue
        o = g[["o1", "ox", "o2"]].to_numpy(dtype=float)
        ok = valid_quote(o)
        if ok.sum() < min_n:
            continue
        g = g.loc[ok]
        o = o[ok]
        P = devig(o, method)
        y = g["match_id"].map(ymap).to_numpy(dtype=float)
        okk = np.isfinite(y) & np.isfinite(P[:, 0])
        ll = _ll3(P[okk], y[okk])
        br = _brier3(P[okk], y[okk])
        ov = (1 / o[okk]).sum(axis=1) - 1
        s_ll = pd.Series(ll, index=g["match_id"].to_numpy()[okk])
        s_ll = s_ll[~s_ll.index.duplicated()]
        ll_by[bk] = s_ll
        rows.append({"group": "Kendi maçları", "bookmaker": bk, "name": BOOKMAKER_NAMES.get(bk, bk), "n": int(okk.sum()),
                     "logloss": float(ll.mean()), "brier": float(br.mean()), "overround": float(np.mean(ov))})
    if "AVG" in ll_by:
        ref = ll_by["AVG"]
        for r in rows:
            s = ll_by[r["bookmaker"]]
            com = s.index.intersection(ref.index)
            if len(com) >= 500 and r["bookmaker"] != "AVG":
                t = mean_diff_test(s.loc[com].to_numpy() - ref.loc[com].to_numpy())
                r.update({"n_common": int(len(com)), "diff_vs_avg": t["diff"], "ci_lo": t["ci"][0], "ci_hi": t["ci"][1],
                          "p_value": t["p_value"]})
    # ortak küme: en geniş kapsamlı (en çok 6) şirketin tamamı
    top = sorted(ll_by, key=lambda b: -len(ll_by[b]))[:6]
    common_rows = []
    if len(top) >= 2:
        com = None
        for b in top:
            com = ll_by[b].index if com is None else com.intersection(ll_by[b].index)
        if len(com) >= 1000:
            for b in top:
                v = ll_by[b].loc[com].to_numpy()
                common_rows.append({"group": "Ortak maç kümesi", "bookmaker": b, "name": BOOKMAKER_NAMES.get(b, b),
                                    "n": int(len(com)), "logloss": float(v.mean())})
            base = min(common_rows, key=lambda r: r["logloss"])
            for r in common_rows:
                if r is not base:
                    t = mean_diff_test(ll_by[r["bookmaker"]].loc[com].to_numpy() - ll_by[base["bookmaker"]].loc[com].to_numpy())
                    r.update({"diff_vs_best": t["diff"], "p_value": t["p_value"]})
    # yayılım kovaları
    tests = []
    disp_pts = []
    dm = df["disp_mean"].to_numpy(dtype=float)
    okd = np.isfinite(dm)
    if okd.sum() > 1000:
        e = np.quantile(dm[okd], [0.2, 0.4, 0.6, 0.8])
        b = np.where(okd, np.searchsorted(e, dm, side="right"), -1)
        P = df[["p_H", "p_D", "p_A"]].to_numpy(dtype=float)
        y = _y(df)
        ll = _ll3(P, y)
        pv = []
        for i in range(5):
            m = b == i
            c = pb_multinomial_test(P[m], df[["hit_H", "hit_D", "hit_A"]].to_numpy(dtype=float)[m])
            pv.append(c["p_value"])
            disp_pts.append({"x": f"Yayılım {i + 1}. beşte bir", "y": _f(float(ll[m].mean())), "n": int(m.sum()),
                             "chi2": _f(c["statistic"]), "p_value": _f(c["p_value"])})
        qd = bh(pv)
        for pt, qq in zip(disp_pts, qd):
            pt["q_value"] = _f(qq)
        tests.append({"name": "Yayılım beşte birliklerinde kalibrasyon ki-kare (BH anlamlı sayısı)",
                      "statistic": int(np.sum(qd < 0.05)), "n_tests": 5})
    own = sorted([r for r in rows if r.get("n_common")], key=lambda r: r["diff_vs_avg"])
    q_own = bh([r["p_value"] for r in own])
    for r, qq in zip(own, q_own):
        r["q_value"] = qq
    txt = ""
    if common_rows:
        best = min(common_rows, key=lambda r: r["logloss"])
        worst = max(common_rows, key=lambda r: r["logloss"])
        txt += (f"{fmt_int(common_rows[0]['n'])} ortak maçta en düşük log-loss {best['name']} "
                f"({fmt_num(best['logloss'], 4)}), en yüksek {worst['name']} ({fmt_num(worst['logloss'], 4)}). ")
    if own:
        b0 = own[0]
        sig_better = [r for r in own if r["diff_vs_avg"] < 0 and r["q_value"] < 0.05]
        txt += (f"Piyasa ortalamasına göre eşleşik karşılaştırmada {len(sig_better)}/{len(own)} şirket anlamlı biçimde "
                f"daha isabetli (BH q<0,05); "
                f"en iyisi {b0['name']} (fark {fmt_num(b0['diff_vs_avg'], 4)}, p={fmt_p(b0['p_value'])}). ")
    if disp_pts:
        txt += (f"Şirket yayılımı en düşük beşte birde piyasa log-loss'u {fmt_num(disp_pts[0]['y'], 4)}, en yüksekte "
                f"{fmt_num(disp_pts[-1]['y'], 4)}; yayılım kovalarının {tests[-1]['statistic']} tanesinde sonuç "
                "dağılımı ima edilenden anlamlı sapıyor (BH).")
    allrows = rows + common_rows
    allrows = [{k: _f(v) for k, v in r.items()} for r in allrows]
    return _analysis("B6", title, question, method_txt,
                     [_col("group", "Karşılaştırma"), _col("name", "Şirket"), _col("n", "Maç"), _col("logloss", "Log-loss"),
                      _col("brier", "Brier"), _col("overround", "Ort. marj"), _col("diff_vs_avg", "AVG'ye göre fark"),
                      _col("diff_vs_best", "En iyiye göre fark"), _col("p_value", "p"), _col("q_value", "q (BH)")],
                     allrows, tests, txt.strip() or "Karşılaştırma için yeterli şirket verisi yok.",
                     {"type": "bar", "series": [{"name": "Piyasa log-loss (yayılım beşte birlikleri)",
                                                  "points": disp_pts}]})


# ============================================================================ B7

def b7_league_movement(df: pd.DataFrame, mode: str, thr: float = 0.02, min_n: int = 60) -> dict[str, Any]:
    title = "Lig bazında hareket–sonuç ilişkisi"
    question = "Erken→kapanış hareketinin sonuç üzerindeki bilgisi ligden lige değişiyor mu?"
    method = (f"Ev olasılığı en az {fmt_num(thr * 100, 0)} puan artan (ev oranı düşen) ve azalan (ev oranı yükselen) "
              "maçlarda, her lig için ev galibiyeti sıklığı erken ve kapanış olasılıklarıyla karşılaştırıldı. Kapanışa "
              "göre kalan sapmanın ligler arası heterojenliği Cochran Q ve I² ile test edildi; lig testlerine BH-FDR.")
    if mode != "closing" or "mv_H" not in df or df["mv_H"].notna().sum() < 500:
        return _unavailable("B7", title, question, method,
                            "Bu analiz kapanış oranı gerektirir; erken modda yapılmaz (kapanış modu raporuna bakın).")
    d = df[df["mv_H"].notna()]
    rows = []
    for direction, sel, lab in ((1, d["mv_H"] >= thr, "Ev oranı düştü"), (-1, d["mv_H"] <= -thr, "Ev oranı yükseldi")):
        dd = d[sel]
        for lg, g in dd.groupby("league_code"):
            if len(g) < min_n:
                continue
            h = g["hit_H"].to_numpy(dtype=float)
            pe = g["me_H"].to_numpy(dtype=float)
            pc = g["mc_H"].to_numpy(dtype=float)
            n = len(g)
            O, Ee, Ec = h.sum(), pe.sum(), pc.sum()
            Vc = (pc * (1 - pc)).sum()
            z = (O - Ec) / np.sqrt(Vc) if Vc > 0 else np.nan
            info = ALL_LEAGUES.get(str(lg))
            rows.append({"direction": lab, "dir": direction, "league_code": lg,
                         "league": f"{info.name} ({info.country})" if info else lg, "n": n, "observed": O / n,
                         "early": Ee / n, "closing": Ec / n, "move_info": (Ec - Ee) / n, "resid_closing": (O - Ec) / n,
                         "se": np.sqrt(Vc) / n, "z": z, "p_value": float(2 * st.norm.sf(abs(z))) if np.isfinite(z) else None})
    q = bh([r["p_value"] if r["p_value"] is not None else np.nan for r in rows])
    for r, qq in zip(rows, q):
        r["q_value"] = qq
    tests = []
    for direction, lab in ((1, "Ev oranı düştü"), (-1, "Ev oranı yükseldi")):
        rr = [r for r in rows if r["dir"] == direction]
        if len(rr) >= 2:
            cq = cochran_q([r["resid_closing"] for r in rr], [r["se"] for r in rr])
            tests.append({"name": f"Cochran Q — kapanışa göre kalan sapma ({lab})", "statistic": _f(cq["Q"]),
                          "df": cq["df"], "p_value": _f(cq["p_value"]), "I2": _f(cq["I2"]), "pooled": _f(cq["pooled"]),
                          "pooled_se": _f(cq["pooled_se"])})
    sig = [r for r in rows if r["q_value"] < 0.05]
    txt = f"{len(rows)} lig×yön hücresi incelendi. "
    for t in tests:
        het = "anlamlı heterojenlik var" if (t["p_value"] or 1) < 0.05 else "anlamlı heterojenlik yok"
        txt += (f"{t['name'].split('(')[1].rstrip(')')}: ortak kalan sapma {fmt_pp(t['pooled'])}, ligler arasında "
                f"{het} (Q={fmt_num(t['statistic'], 1)}, sd={t['df']}, p={fmt_p(t['p_value'])}, "
                f"I²={fmt_pct(t['I2'], 0)}). ")
    if sig:
        t0 = max(sig, key=lambda r: abs(r["resid_closing"]))
        txt += (f"BH sonrası {len(sig)} hücrede kapanışa göre anlamlı sapma; en büyük {t0['league']} — {t0['direction']} "
                f"(n={t0['n']}, gözlenen {fmt_pct(t0['observed'])}, kapanış {fmt_pct(t0['closing'])}).")
    else:
        txt += "Hiçbir lig×yön hücresinde kapanış olasılığına göre anlamlı sapma yok (BH)."
    rows_o = [{k: _f(v) for k, v in r.items() if k != "dir"} for r in rows]
    return _analysis("B7", title, question, method,
                     [_col("league", "Lig"), _col("direction", "Hareket"), _col("n", "Maç"), _col("observed", "Ev gözlenen"),
                      _col("early", "Erken ima"), _col("closing", "Kapanış ima"), _col("resid_closing", "Kalan sapma"),
                      _col("q_value", "q (BH)")],
                     rows_o, tests, txt,
                     {"type": "bar", "series": [{"name": lab, "points": [
                         {"x": r["league_code"], "y": _f(r["resid_closing"]), "lo": _f(r["resid_closing"] - 1.96 * r["se"]),
                          "hi": _f(r["resid_closing"] + 1.96 * r["se"])} for r in rows if r["dir"] == d_]}
                         for d_, lab in ((1, "Ev oranı düştü"), (-1, "Ev oranı yükseldi"))]})


# ============================================================================ B8

def b8_cluster_consistency(df: pd.DataFrame, cluster_model, min_season_n: int = 50) -> dict[str, Any]:
    title = "Benzer profillerin sezonlar arası tutarlılığı"
    question = "Aynı oran profili kümesindeki maçların piyasaya göre sapması sezondan sezona tutarlı mı?"
    method = ("Oran profilleri KMeans ile kümelendi (k silüetle seçildi). Her küme × sonuç için sezon (katman) başına "
              "sapma (gözlenen − ima)/n ve standart hatası hesaplandı; sezonlar arası heterojenlik Cochran Q ve I² ile, "
              "ortak etki ters varyans ağırlıklı ortalamayla verildi; Q testlerine BH-FDR.")
    if cluster_model is None:
        return _unavailable("B8", title, question, method, "Kümeleme yapılamadı.")
    lab = cluster_model.predict(df)
    folds = df["fold"].to_numpy(dtype=int)
    rows, series = [], []
    for c in range(cluster_model.k):
        mc = lab == c
        if mc.sum() < 500:
            continue
        pts = []
        for s in O3:
            p = df[f"p_{s}"].to_numpy(dtype=float)
            h = df[f"hit_{s}"].to_numpy(dtype=float)
            effs, ses, labs = [], [], []
            for fy in np.unique(folds[mc]):
                m = mc & (folds == fy)
                n = m.sum()
                if n < min_season_n:
                    continue
                V = (p[m] * (1 - p[m])).sum()
                effs.append((h[m].sum() - p[m].sum()) / n)
                ses.append(np.sqrt(V) / n)
                labs.append(int(fy))
            cq = cochran_q(effs, ses)
            rows.append({"cluster": cluster_model.label(c), "cluster_id": c, "outcome": s,
                         "outcome_label": OUTCOME_SHORT[s], "n": int(mc.sum()), "n_seasons": len(effs),
                         "pooled_effect": cq["pooled"], "pooled_se": cq["pooled_se"], "Q": cq["Q"], "df": cq["df"],
                         "p_value": cq["p_value"], "I2": cq["I2"],
                         "min_effect": float(np.min(effs)) if effs else None,
                         "max_effect": float(np.max(effs)) if effs else None})
            if s == "H":
                pts = [{"x": f"{y}/{(y + 1) % 100:02d}", "y": _f(e)} for y, e in zip(labs, effs)]
        series.append({"name": cluster_model.label(c), "points": pts})
    q = bh([r["p_value"] for r in rows])
    for r, qq in zip(rows, q):
        r["q_value"] = qq
    sig = [r for r in rows if np.isfinite(r["q_value"]) and r["q_value"] < 0.05]
    pooled_sig = [r for r in rows if r["pooled_se"] and np.isfinite(r["pooled_se"]) and r["pooled_se"] > 0
                  and abs(r["pooled_effect"] / r["pooled_se"]) > 1.96]
    txt = (f"{cluster_model.k} küme × 3 sonuç = {len(rows)} heterojenlik testi yapıldı; BH sonrası {len(sig)} tanesinde "
           "sezonlar arası sapma anlamlı biçimde değişiyor. ")
    if sig:
        t0 = min(sig, key=lambda r: r["q_value"])
        txt += (f"En belirgin: '{t0['cluster']}' kümesinde {LABEL_TR[t0['outcome']]} sapması sezona göre "
                f"{fmt_pp(t0['min_effect'])} ile {fmt_pp(t0['max_effect'])} arasında değişiyor (I²={fmt_pct(t0['I2'], 0)}). ")
    if rows:
        big = max(rows, key=lambda r: abs(r["pooled_effect"]) if np.isfinite(r["pooled_effect"]) else 0)
        txt += (f"Ortak (tüm sezonlar) etkilerin en büyüğü '{big['cluster']}' kümesinde {LABEL_TR[big['outcome']]} için "
                f"{fmt_pp(big['pooled_effect'])}; nominal %5 düzeyinde sıfırdan farklı ortak etki sayısı "
                f"{len(pooled_sig)}/{len(rows)}.")
    rows = [{k: _f(v) for k, v in r.items()} for r in rows]
    return _analysis("B8", title, question, method,
                     [_col("cluster", "Küme"), _col("outcome_label", "Sonuç"), _col("n", "Maç"),
                      _col("n_seasons", "Sezon"), _col("pooled_effect", "Ortak sapma"), _col("Q", "Cochran Q"),
                      _col("I2", "I²"), _col("p_value", "p"), _col("q_value", "q (BH)"),
                      _col("min_effect", "En düşük sezon"), _col("max_effect", "En yüksek sezon")],
                     rows, [{"name": "BH sonrası anlamlı heterojenlik", "statistic": len(sig), "n_tests": len(rows)}],
                     txt, {"type": "line", "series": series})


# ============================================================================ B9

CAL_EDGES = [0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.3, 0.35, 0.4, 0.5, 0.6, 0.7, 0.8, 1.0001]


def _calib_points(p: np.ndarray, h: np.ndarray) -> list[dict[str, Any]]:
    ok = np.isfinite(p) & np.isfinite(h)
    b = np.searchsorted(np.array(CAL_EDGES[1:-1]), p[ok], side="right")
    pts = []
    for i in range(len(CAL_EDGES) - 1):
        m = b == i
        n = int(m.sum())
        if n < 30:
            continue
        k = h[ok][m].sum()
        lo, hi = wilson_ci(k, n)
        pts.append({"x": _f(p[ok][m].mean()), "y": _f(k / n), "lo": _f(lo), "hi": _f(hi), "n": n})
    return pts


def _ece(p: np.ndarray, h: np.ndarray) -> float:
    ok = np.isfinite(p) & np.isfinite(h)
    b = np.searchsorted(np.array(CAL_EDGES[1:-1]), p[ok], side="right")
    tot = 0.0
    for i in range(len(CAL_EDGES) - 1):
        m = b == i
        if m.any():
            tot += m.sum() * abs(p[ok][m].mean() - h[ok][m].mean())
    return tot / max(ok.sum(), 1)


def b9_calibration(df: pd.DataFrame, chosen_method: str | None = None, min_league_n: int = 1000) -> dict[str, Any]:
    title = "Piyasa olasılığı vs gerçek sıklık (favori–sürpriz yanlılığı)"
    question = ("Marjsız piyasa olasılıkları gerçek sıklıklarla uyumlu mu; uzun oranlı sonuçlar sistematik olarak fazla mı "
                "fiyatlanıyor? Bu, marj yöntemine ve lige göre değişiyor mu?")
    method = ("Konsensüs şirketinin ham oranları beş marj yöntemiyle arındırıldı. Tüm (maç, sonuç) çiftlerinde "
              "isabet ~ a + b·logit(p) lojistik regresyonu: b > 1 uzun oranların fazla, favorilerin eksik fiyatlandığını "
              "(favori–sürpriz yanlılığı) gösterir. Bir maçın üç sonucu bağımsız olmadığından standart hatalar maç "
              "bazında küme-dayanıklı (sandviç) varyansla hesaplandı. Ayrıca p<0,20 ve p>0,60 bölgelerinde gözlenen/ima oranı, ECE ve "
              "log-loss. Lig bazında (konsensüs yöntemi) eğimlerin heterojenliği Cochran Q ile test edildi.")
    o = df[["o_H", "o_D", "o_A"]].to_numpy(dtype=float)
    y = _y(df)
    Hh = df[["hit_H", "hit_D", "hit_A"]].to_numpy(dtype=float)
    rows, series = [], []
    for m in METHODS:
        P = devig(o, m)
        ok = np.isfinite(P[:, 0])
        pp, hh = P[ok].ravel(), Hh[ok].ravel()
        fit = _logit_fit(pp, hh, groups=np.repeat(np.arange(int(ok.sum())), 3))
        rl, nl = _ratio(pp, hh, 0, 0.2)
        rh, nh = _ratio(pp, hh, 0.6, 1.01)
        rows.append({"group": "Yöntem", "name": METHOD_LABELS[m], "key": m, "n": int(ok.sum()),
                     "logloss": float(_ll3(P[ok], y[ok]).mean()), "slope": fit["slope"], "slope_se": fit["slope_se"],
                     "intercept": fit["intercept"], "ece": _ece(pp, hh), "longshot_ratio": rl, "favorite_ratio": rh,
                     "chosen": m == chosen_method})
        series.append({"name": METHOD_LABELS[m], "points": _calib_points(pp, hh)})
    P = df[["p_H", "p_D", "p_A"]].to_numpy(dtype=float)
    lg_rows = []
    for lg, g in df.groupby("league_code"):
        if len(g) < min_league_n:
            continue
        pp = g[["p_H", "p_D", "p_A"]].to_numpy(dtype=float).ravel()
        hh = g[["hit_H", "hit_D", "hit_A"]].to_numpy(dtype=float).ravel()
        fit = _logit_fit(pp, hh, groups=np.repeat(np.arange(len(g)), 3))
        rl, _ = _ratio(pp, hh, 0, 0.2)
        rh, _ = _ratio(pp, hh, 0.6, 1.01)
        info = ALL_LEAGUES.get(str(lg))
        lg_rows.append({"group": "Lig", "name": f"{info.name} ({info.country})" if info else lg, "key": lg, "n": len(g),
                        "logloss": float(_ll3(g[["p_H", "p_D", "p_A"]].to_numpy(dtype=float), _y(g)).mean()),
                        "slope": fit["slope"], "slope_se": fit["slope_se"], "intercept": fit["intercept"],
                        "ece": _ece(pp, hh), "longshot_ratio": rl, "favorite_ratio": rh})
    tests = []
    cq = cochran_q([r["slope"] for r in lg_rows], [r["slope_se"] for r in lg_rows])
    tests.append({"name": "Cochran Q — lig eğimleri", "statistic": _f(cq["Q"]), "df": cq["df"],
                  "p_value": _f(cq["p_value"]), "I2": _f(cq["I2"]), "pooled": _f(cq["pooled"])})
    pooled = _logit_fit(P.ravel(), Hh.ravel(), groups=np.repeat(np.arange(len(P)), 3))
    zs = (pooled["slope"] - 1) / pooled["slope_se"] if pooled["slope_se"] else np.nan
    tests.append({"name": "Konsensüs eğimi = 1 testi (z)", "statistic": _f(zs),
                  "p_value": _f(2 * st.norm.sf(abs(zs))) if np.isfinite(zs) else None, "slope": _f(pooled["slope"])})
    best_ll = min(rows, key=lambda r: r["logloss"])
    mult = next(r for r in rows if r["key"] == "multiplicative")
    best_cal = min(rows, key=lambda r: abs(r["slope"] - 1))
    z_mult = (mult["slope"] - 1) / mult["slope_se"] if mult["slope_se"] and np.isfinite(mult["slope_se"]) else np.nan
    if np.isfinite(z_mult) and z_mult > 1.96:
        yan = ("uzun oranlı sonuçlar ima edilenden seyrek, favoriler ima edilenden sık gerçekleşme eğiliminde "
               "(favori–sürpriz yanlılığı; eğim 1'den anlamlı büyük)")
    elif np.isfinite(z_mult) and z_mult < -1.96:
        yan = "eğim 1'den anlamlı küçük: uzun oranlı sonuçlar ima edilenden sık gerçekleşme eğiliminde (ters yanlılık)"
    else:
        yan = "eğim 1'den anlamlı farklı değil; belirgin bir favori–sürpriz yanlılığı görülmüyor"
    txt = (f"Çarpımsal yöntemde eğim {fmt_num(mult['slope'], 3)} (SH {fmt_num(mult['slope_se'], 3)}); p<0,20 bölgesinde "
           f"gözlenen/ima oranı {fmt_num(mult['longshot_ratio'], 3)}, p>0,60 bölgesinde {fmt_num(mult['favorite_ratio'], 3)} "
           f"→ {yan}. Eğimi 1'e en yakın yöntem {best_cal['name']} ({fmt_num(best_cal['slope'], 3)}); en düşük "
           f"log-loss {best_ll['name']} ({fmt_num(best_ll['logloss'], 4)}). ")
    if lg_rows:
        hi = max(lg_rows, key=lambda r: r["slope"])
        lo = min(lg_rows, key=lambda r: r["slope"])
        het = "anlamlı" if (cq["p_value"] < 0.05) else "anlamlı değil"
        txt += (f"Konsensüs olasılıklarında lig eğimleri {fmt_num(lo['slope'], 2)} ({lo['name']}) ile "
                f"{fmt_num(hi['slope'], 2)} ({hi['name']}) arasında; ligler arası heterojenlik {het} "
                f"(Q={fmt_num(cq['Q'], 1)}, sd={cq['df']}, p={fmt_p(cq['p_value'])}).")
    out_rows = [{k: _f(v) for k, v in r.items()} for r in rows + lg_rows]
    return _analysis("B9", title, question, method,
                     [_col("group", "Grup"), _col("name", "Ad"), _col("n", "Maç"), _col("logloss", "Log-loss"),
                      _col("slope", "Kalibrasyon eğimi"), _col("slope_se", "SH"), _col("ece", "ECE"),
                      _col("longshot_ratio", "Gözlenen/ima (p<0,20)"), _col("favorite_ratio", "Gözlenen/ima (p>0,60)")],
                     out_rows, tests, txt, {"type": "calibration", "series": series})


# ============================================================================ marj yöntemleri

def margin_methods_block(evaluator, before: Any, after: Any | None = None) -> dict[str, Any]:
    """Konsensüs seçimi: (şirket, yöntem) log-loss tablosu, `before` öncesi veriyle."""
    cfg = evaluator.select(before, after)
    mm = [{"method": r["method"], "label": r["label"], "bookmaker": r["bookmaker"], "logloss": _f(r["logloss"], 6),
           "n": r["n"], "chosen": r["chosen"]} for r in cfg.method_table]
    tbl = [{k: (_f(v, 6) if isinstance(v, float) else v) for k, v in r.items()} for r in cfg.table]
    return {"margin_methods": mm,
            "market_selection": {"phase": cfg.phase, "bookmaker": cfg.bookmaker,
                                 "bookmaker_name": BOOKMAKER_NAMES.get(cfg.bookmaker, cfg.bookmaker),
                                 "method": cfg.method, "method_label": METHOD_LABELS[cfg.method],
                                 "fallback": cfg.fallback, "period": [cfg.period_start, cfg.period_end], "n": cfg.n,
                                 "criterion": "Başvuru (AVG, çarpımsal) ile aynı maçlarda eşleşik log-loss farkı",
                                 "table": tbl}}


@dataclass
class ResearchInputs:
    mode: str
    df: pd.DataFrame
    bk1x2: pd.DataFrame | None = None
    cluster_model: Any = None
    chosen_method: str | None = None


def run_analyses(inp: ResearchInputs, progress=None) -> list[dict[str, Any]]:
    out = []
    steps = [
        ("B1", lambda: b1_probability_bins(inp.df)),
        ("B2", lambda: b2_repeated_triplets(inp.df)),
        ("B3", lambda: b3_odds_ratios(inp.df)),
        ("B4", lambda: b4_movement(inp.df, inp.mode)),
        ("B5", lambda: b5_sharp_moves(inp.df, inp.mode)),
        ("B6", lambda: b6_bookmakers(inp.df, inp.mode, inp.bk1x2)),
        ("B7", lambda: b7_league_movement(inp.df, inp.mode)),
        ("B8", lambda: b8_cluster_consistency(inp.df, inp.cluster_model)),
        ("B9", lambda: b9_calibration(inp.df, inp.chosen_method)),
    ]
    for code, fn in steps:
        out.append(fn())
        if progress:
            progress(f"araştırma {code} tamam")
    return out
