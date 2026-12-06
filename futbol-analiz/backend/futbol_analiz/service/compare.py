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


def data_quality(*, n_home: int, n_away: int, xg_kind_home: str | None, xg_kind_away: str | None,
                 has_stats: bool, n_bookmakers: int, odds_phase: str | None, knn_eff_n: float | None,
                 unavailable: list[dict[str, Any]], is_extra_league: bool) -> dict[str, Any]:
    """0–100 arası basit, şeffaf veri kalitesi puanı (bileşenleri listelenir)."""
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
    if n_bookmakers > 0:
        score += 25 * min(n_bookmakers, 6) / 6
    items.append({"key": "odds", "label": "Oranlar", "status": "ok" if n_bookmakers >= 3 else ("kismi" if n_bookmakers else "yok"),
                  "detail": (f"{n_bookmakers} kaynak, {'erken' if odds_phase == 'early' else 'kapanış'} oran"
                             if n_bookmakers else "Oran yok — Model B hesaplanamaz")})
    if knn_eff_n is not None and np.isfinite(knn_eff_n):
        score += 10 * min(knn_eff_n, 100) / 100
        items.append({"key": "similar", "label": "Benzer tarihsel maçlar", "status": "ok" if knn_eff_n >= 50 else "kismi",
                      "detail": f"Etkin örnek sayısı ≈ {knn_eff_n:.0f}".replace(".", ",")})
    # Sakatlık/kadro/hava kaynakları yokken puan eklenmez; eksikler ayrı ayrı listelenir
    for u in unavailable:
        items.append({"key": u["key"], "label": u["label"], "status": "yok", "detail": u["reason"]})
    if is_extra_league:
        items.append({"key": "league", "label": "Lig kapsamı", "status": "kismi",
                      "detail": "Ek lig: yalnızca sonuç ve kapanış oranı; erken oran ve istatistik yok"})
    score = float(round(min(score, 100)))
    level = "iyi" if score >= 70 else ("orta" if score >= 45 else "zayıf")
    return {"score": score, "level": level, "items": items}


def explanation_b(model_a: dict[str, Any], model_b: dict[str, Any]) -> list[str]:
    out = []
    src = sorted(model_b.get("sources", []), key=lambda s: -(s.get("weight") or 0))
    if src:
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
    sim = model_b.get("similar")
    if sim:
        dt = sim.get("deviation_test") or {}
        if dt.get("text"):
            out.append(dt["text"])
    pats = [p for p in model_b.get("patterns") or [] if p.get("applies")]
    val = [p for p in pats if p.get("status") == "dogrulandi"]
    if val:
        out.append(f"Bu maça uyan {len(val)} doğrulanmış oran örüntüsü var; etkileri birleştiricide ölçülü biçimde kullanıldı.")
    else:
        out.append("Bu maça uyan, çoklu test düzeltmesi ve bağımsız doğrulamadan geçmiş bir oran örüntüsü yok.")
    out.append("Oran örüntüleri kesin sonuç vermez; geçmişteki istatistiksel ilişkilerdir.")
    return out
