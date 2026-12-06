"""Analiz yükünün modelden bağımsız parçaları: karşılaştırma, veri kalitesi, açıklamalar."""
from __future__ import annotations

from typing import Any

import numpy as np

OUT = ("home", "draw", "away")
OUT_TR = {"home": "ev sahibi galibiyeti", "draw": "beraberlik", "away": "deplasman galibiyeti"}


def pct(x: float | None, nd: int = 1) -> str:
    if x is None or not np.isfinite(x):
        return "—"
    return f"%{100 * x:.{nd}f}".replace(".", ",")


def pp(x: float | None, nd: int = 1) -> str:
    if x is None or not np.isfinite(x):
        return "—"
    s = f"{100 * x:+.{nd}f}".replace(".", ",")
    return f"{s} puan"


def _num(x: float | None, nd: int = 1) -> str:
    if x is None or not np.isfinite(x):
        return "—"
    return f"{x:.{nd}f}".replace(".", ",")


def comparison(a: dict[str, Any], b: dict[str, Any] | None, reason: str | None = None) -> dict[str, Any]:
    if not b:
        return {"diff": None, "markets_diff": None, "max_abs_diff": None, "agreement": None,
                # Ayrıntılı neden analiz yükünde ayrıca `model_b_unavailable_reason` olarak verilir.
                "summary": ("Model B bu maç için hesaplanamadı; yalnızca Model A gösteriliyor." if reason
                            else "Model B bu maç için hesaplanamadı (oran verisi yok).")}
    diff = {k: float(b["probs"][k] - a["probs"][k]) for k in OUT}
    mk = {}
    for k in ("over_2_5", "btts_yes", "over_1_5", "over_3_5"):
        va, vb = (a.get("markets") or {}).get(k), (b.get("markets") or {}).get(k)
        mk[k] = float(vb - va) if va is not None and vb is not None else None
    mx = max(abs(v) for v in diff.values())
    fav_a = max(OUT, key=lambda k: a["probs"][k])
    fav_b = max(OUT, key=lambda k: b["probs"][k])
    if fav_a == fav_b and mx < 0.05:
        agr = "yüksek"
    elif fav_a == fav_b or mx < 0.10:
        agr = "orta"
    else:
        agr = "düşük"
    if fav_a == fav_b:
        kmax = max(OUT, key=lambda k: abs(diff[k]))
        s = (f"İki model de en olası sonucu {OUT_TR[fav_a]} olarak görüyor; en büyük fark "
             f"{pp(diff[kmax])} ({OUT_TR[kmax]}).")
    else:
        s = (f"Modeller ayrışıyor: Model A en olası sonucu {OUT_TR[fav_a]} ({pct(a['probs'][fav_a])}), "
             f"Model B {OUT_TR[fav_b]} ({pct(b['probs'][fav_b])}) olarak görüyor.")
    return {"diff": diff, "markets_diff": mk, "max_abs_diff": float(mx), "agreement": agr, "summary": s}


_RANK = {"ok": 2, "kismi": 1, "yok": 0}
PHASE_TR = {"early": "erken", "closing": "kapanış"}
ODDS_TR = {"early": "erken oran", "closing": "kapanış oranı"}


def _odds_item(odds_summary: dict[str, dict[str, int]], mode: str, played: bool) -> tuple[dict[str, Any], float]:
    """Maçın KENDİ oran verisi (odds_quotes) — Model B bloğundan bağımsız. Puan katkısı moddan bağımsızdır."""
    phase = "closing" if mode == "closing" else "early"
    other = "early" if phase == "closing" else "closing"
    get = lambda ph, k: int(((odds_summary or {}).get(ph) or {}).get(k) or 0)  # noqa: E731
    n_cur, a_cur = get(phase, "n_bk"), get(phase, "n_agg")
    n_oth, a_oth = get(other, "n_bk"), get(other, "n_agg")
    n_best = max(n_cur, n_oth)
    pts = 25 * min(n_best, 6) / 6 if n_best else (25 / 6 if (a_cur or a_oth) else 0.0)
    agg_txt = lambda a: f" + {a} toplu kaynak (piyasa ortalaması/en yüksek)" if a else ""  # noqa: E731
    if n_cur >= 3:
        st, d = "ok", f"{n_cur} şirketten {ODDS_TR[phase]}{agg_txt(a_cur)}"
    elif n_cur > 0:
        st, d = "kismi", f"{n_cur} şirketten {ODDS_TR[phase]}{agg_txt(a_cur)}"
    elif a_cur > 0:
        st, d = "kismi", (f"Yalnızca piyasa ortalaması/en yüksek oran (toplu kaynak, {ODDS_TR[phase]}); "
                          "bireysel şirket oranı yok")
    else:
        if phase == "closing" and not played:
            d = "Kapanış oranı henüz yok (maç başlarken oluşur)"
        else:
            d = f"Bu maçın kaynağında {ODDS_TR[phase]} yok"
        if n_oth or a_oth:
            st = "kismi"
            src = f"{n_oth} şirketten" if n_oth else "yalnızca toplu kaynaktan"
            d += (f"; {src} {ODDS_TR[other]} mevcut — Model B için {PHASE_TR[other]} analiz modunu kullanın"
                  if not (other == "closing" and not played) else "")
        else:
            st = "yok"
            d += "; maçın hiç oranı yok"
    return {"key": "odds", "label": "Oranlar", "status": st, "detail": d}, pts


def data_quality(*, n_home: int, n_away: int, xg_kind_home: str | None, xg_kind_away: str | None,
                 has_stats: bool, odds_summary: dict[str, dict[str, int]] | None = None, mode: str = "early",
                 played: bool = False, model_b_available: bool = False, model_b_reason: str | None = None,
                 validation: dict[str, Any] | None = None, knn_eff_n: float | None = None,
                 unavailable: list[dict[str, Any]] | None = None, is_extra_league: bool = False) -> dict[str, Any]:
    """0–100 arası basit, şeffaf veri kalitesi puanı (bileşenleri listelenir). `items[].key` tekildir."""
    items, score = [], 0.0
    hist = min(n_home, n_away)
    st = "ok" if hist >= 60 else ("kismi" if hist >= 5 else "yok")
    score += 30 * min(hist, 60) / 60
    items.append({"key": "history", "label": "Takım geçmişi", "status": st,
                  "detail": f"Ev: {n_home} maç, Deplasman: {n_away} maç (sistemdeki tüm lig maçları)"})
    if has_stats:
        score += 15
    items.append({"key": "stats", "label": "Maç istatistikleri (şut vb.)", "status": "ok" if has_stats else "yok",
                  "detail": "Mevcut" if has_stats else "Bu ligde kaynakta şut/korner istatistiği yok"})
    kinds = {xg_kind_home, xg_kind_away}
    if kinds == {"gercek"}:
        score += 10
        xs, xd = "ok", "Gerçek xG (2026/27 kaynak verisi)"
    elif "yok" in kinds or None in kinds:
        xs, xd = "yok", "xG ve şut verisi yok"
    else:
        score += 6
        xs, xd = "kismi", "Şut tabanlı tahmin (sxG) — gerçek xG değil"
    items.append({"key": "xg", "label": "xG", "status": xs, "detail": xd})
    oi, pts = _odds_item(odds_summary or {}, mode, played)
    score += pts
    items.append(oi)
    if model_b_available:
        ev = (validation or {}).get("evaluated")
        if ev:
            items.append({"key": "model_b", "label": "Model B", "status": "ok",
                          "detail": "Hesaplandı; " + ((validation or {}).get("reason") or "").rstrip(".").lower()
                          if (validation or {}).get("reason") else "Hesaplandı"})
        else:
            r = (validation or {}).get("reason") or "bu lig/mod için geriye dönük doğrulama yok."
            items.append({"key": "model_b", "label": "Model B", "status": "kismi",
                          "detail": "Hesaplandı, ancak " + r[:1].lower() + r[1:]})
    else:
        items.append({"key": "model_b", "label": "Model B", "status": "yok",
                      "detail": model_b_reason or "Model B bu maç için hesaplanamadı."})
    if knn_eff_n is not None and np.isfinite(knn_eff_n):
        score += 10 * min(knn_eff_n, 100) / 100
        items.append({"key": "similar", "label": "Benzer tarihsel maçlar", "status": "ok" if knn_eff_n >= 50 else "kismi",
                      "detail": f"Etkin örnek sayısı ≈ {knn_eff_n:.0f}".replace(".", ",")})
    # Sakatlık/kadro/hava kaynakları yokken puan eklenmez; eksikler ayrı ayrı listelenir.
    # Aynı anahtar (ör. 'xg') zaten varsa yeni madde eklenmez, açıklaması mevcut maddeye birleştirilir.
    idx = {it["key"]: i for i, it in enumerate(items)}
    for u in unavailable or []:
        if u["key"] in idx:
            it = items[idx[u["key"]]]
            extra = f"{u['label']}: {u['reason']}"
            if u["reason"] not in (it.get("detail") or ""):
                it["detail"] = f"{it['detail']} — {extra}" if it.get("detail") else extra
            if it["status"] == "ok":
                it["status"] = "kismi"
            continue
        idx[u["key"]] = len(items)
        items.append({"key": u["key"], "label": u["label"], "status": "yok", "detail": u["reason"]})
    if is_extra_league:
        if mode == "early" and not played and ((odds_summary or {}).get("early") or {}).get("n_bk", 0) + \
                ((odds_summary or {}).get("early") or {}).get("n_agg", 0) > 0:
            d = ("Ek lig: geçmiş verilerde yalnızca sonuç ve kapanış oranı var (şut/korner istatistiği yok); bu maçın "
                 "erken oranı fikstür dosyasından geliyor, ancak Model B bu lig için erken modda geriye dönük "
                 "doğrulanmadı.")
        else:
            d = "Ek lig: kaynakta yalnızca sonuç ve kapanış oranı var; erken oran ve şut/korner istatistiği yok."
        items.append({"key": "league", "label": "Lig kapsamı", "status": "kismi", "detail": d})
    score = float(round(min(score, 100)))
    level = "iyi" if score >= 70 else ("orta" if score >= 45 else "zayıf")
    return {"score": score, "level": level, "items": items,
            "score_note": ("Puan maçın kendi verisine dayanır (takım geçmişi 30, istatistik 15, xG 10, oranlar 25 — "
                           "analiz modundan bağımsız —, benzer maçlar 10).")}


def explanation_b(model_a: dict[str, Any], model_b: dict[str, Any]) -> list[str]:
    out = []
    val = model_b.get("validation") or {}
    if val and not val.get("evaluated"):
        out.append("Doğrulama uyarısı: " + (val.get("reason") or "Bu lig/mod için geriye dönük doğrulama yok."))
    srcs = {s["key"]: s for s in model_b.get("sources", [])}
    src = sorted([s for s in model_b.get("sources", []) if s.get("weight") is not None],
                 key=lambda s: -(s.get("weight") or 0))
    sim = model_b.get("similar") or {}
    w_mkt = (srcs.get("market") or {}).get("weight") or 0.0
    w_knn = (srcs.get("knn") or {}).get("weight") or 0.0
    if src and src[0]["key"] in ("market", "knn") and w_knn > 0:
        n_eff, alpha = sim.get("effective_n"), sim.get("alpha")
        own = (n_eff / (n_eff + alpha)) if (n_eff is not None and alpha) else None
        out.append(f"Birleştiricide ağırlığın büyük bölümü piyasa kaynaklı bilgiye gitti (marjsız piyasa "
                   f"{pct(w_mkt, 0)} + piyasaya doğru düzgünleştirilmiş benzer maç olasılığı {pct(w_knn, 0)}). "
                   + (f"Benzer maç olasılığında komşu maçların payı yalnızca ≈ {pct(own, 0)}, kalanı bu maçın piyasa "
                      "olasılığıdır; " if own is not None else "")
                   + "bu iki ağırlık birbirinden ayrı yorumlanmamalı. Ağırlıklar geçmiş maçların örneklem dışı "
                   "tahminlerinden öğrenildi; elle verilmedi.")
    elif src:
        top = src[0]
        out.append(f"Birleştiricide en yüksek ağırlığı \"{top['label']}\" aldı (pay {pct(top.get('weight'), 0)}). "
                   "Ağırlıklar geçmiş maçların örneklem dışı tahminlerinden öğrenildi; elle verilmedi.")
    mkt = (model_b.get("market") or {}).get("consensus")
    if mkt and mkt.get("probs"):
        d = {k: model_a["probs"][k] - mkt["probs"][k] for k in OUT}
        k = max(OUT, key=lambda x: abs(d[x]))
        if abs(d[k]) >= 0.05:
            out.append(f"Model A ile piyasa {OUT_TR[k]} olasılığında belirgin ayrışıyor ({pp(d[k])}); "
                       "Model B bu iki kaynağı öğrenilmiş ağırlıklarla birleştirir.")
        else:
            out.append("Model A ve marjsız piyasa olasılıkları birbirine yakın (fark 5 puanın altında).")
    if sim:
        dt = sim.get("deviation_test") or {}
        if dt.get("text"):
            out.append(dt["text"])
    if val.get("ablation_note"):
        out.append(val["ablation_note"])
    pats = [p for p in model_b.get("patterns") or [] if p.get("applies")]
    vals = [p for p in pats if p.get("status") == "dogrulandi"]
    ps = srcs.get("patterns") or {}
    meta = (model_b.get("patterns_meta") or {}).get("holdout") or {}
    n_act = int(ps.get("n_active") or len(vals))
    if n_act:
        mx = ps.get("max_abs_effect")
        g = ps.get("gamma")
        if mx is None or not g or mx < 1e-3:
            out.append(f"Bu maça uyan {n_act} doğrulanmış oran örüntüsü var, ancak birleştiricinin öğrendiği katsayı "
                       "(γ) bu maçta Model B olasılıklarına ihmal edilebilir düzeyde (<0,1 puan) etki ediyor.")
        else:
            out.append(f"Bu maça uyan {n_act} doğrulanmış oran örüntüsü Model B olasılıklarını en fazla "
                       f"{_num(100 * mx, 2)} puan değiştirdi.")
    else:
        out.append("Bu maça uyan, çoklu test düzeltmesi ve bağımsız doğrulamadan geçmiş bir oran örüntüsü yok.")
    listed_val = any(p.get("status") == "dogrulandi" for p in model_b.get("patterns") or [])
    if listed_val and meta and meta.get("holdout_corrected") is False and meta.get("n_holdout_tested"):
        out.append(f"Örüntülerdeki 'Doğrulandı' etiketi, holdout döneminde çoklu test düzeltmesi olmadan p < 0,05 "
                   f"anlamına gelir: {meta['n_holdout_tested']} adayda şansla beklenen ≈ "
                   f"{_num(meta.get('expected_chance_holdout'), 1)}, gözlenen {meta.get('n_holdout_p05')}; "
                   f"düzeltmeyle geçen örüntü sayısı {meta.get('n_holdout_bh')}.")
    out.append("Oran örüntüleri kesin sonuç vermez; geçmişteki istatistiksel ilişkilerdir.")
    return out
