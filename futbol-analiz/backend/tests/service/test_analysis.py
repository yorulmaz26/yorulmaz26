"""Analiz servisi (service/analysis.py) — GERÇEK artefaktlar ve gerçek veritabanıyla uçtan uca.

Artefaktlar (backend/data/artifacts) ya da veritabanı yoksa testler atlanır; bu testler sentetik veriyle
sonuç uydurmaz. Doğrulananlar: docs/API.md §5 anahtarları, olasılık toplamları, JSON geçerliliği (NaN yok),
erken modda kapanış oranı/hareketi gösterilmemesi, canlı birleştirici girdisinin örneklem dışı eğitimdeki
tanımla aynı olması (mkt_O25 dahil), ek lig erken mod doğrulama uyarısı, veri kalitesi tutarlılığı.
"""
from __future__ import annotations

import json

import numpy as np
import pytest

from futbol_analiz.config import get_settings

ART = get_settings().artifacts_dir
NEEDED = ["features.parquet", "model_a_live.joblib", "model_a_oos.parquet", "odds_live_early.joblib",
          "odds_live_closing.joblib", "odds_oos_early.parquet", "model_b_live_early.joblib",
          "model_b_oos_early.parquet", "model_b_oos_closing.parquet", "backtest.json"]
pytestmark = pytest.mark.skipif(not all((ART / n).exists() for n in NEEDED),
                                reason="gerçek model artefaktları yok (backend/data/artifacts)")

TOP_KEYS = {"match", "generated_at", "data_cutoff", "analysis_mode", "analysis_basis", "mode_note", "model_a",
            "model_b", "model_b_unavailable_reason", "comparison", "data_quality", "disclaimer"}
A_KEYS = {"probs", "markets", "expected_goals", "top_scores", "score_matrix", "components", "stacking",
          "uncertainty", "team_stats", "h2h", "style_matchup", "features_used", "unavailable"}
B_KEYS = {"probs", "markets", "expected_goals", "top_scores", "score_matrix", "score_matrix_note", "sources",
          "combiner", "market", "odds_history", "similar", "cluster", "patterns", "patterns_meta", "markets_note",
          "uncertainty_note", "explanation", "validation"}


@pytest.fixture(scope="module")
def svc():
    try:
        from futbol_analiz.service import analysis, catalog

        catalog.leagues()
        analysis.reset_cache()
        ctx = analysis._load_ctx()
    except Exception as e:  # veritabanı ya da artefakt okunamıyor
        pytest.skip(f"gerçek veri yüklenemedi: {type(e).__name__}: {e}")
    yield analysis, catalog, ctx
    analysis.reset_cache()


def _pick(svc, league: str, status: str, n: int = 40) -> int:
    analysis, catalog, _ = svc
    ids = analysis.available_ids()
    for m in catalog.matches(league=league, status=status, limit=n):
        if m["id"] in ids and m["has_odds"]:
            return int(m["id"])
    pytest.skip(f"{league}/{status} için analiz edilebilir maç yok")


def _pick_extra_upcoming(svc) -> int:
    analysis, catalog, ctx = svc
    ids = analysis.available_ids()
    oo = ctx.odds_oos.get("early")
    for lg in catalog.leagues():
        if lg["kind"] != "extra":
            continue
        for m in catalog.matches(league=lg["code"], status="upcoming", limit=20):
            if m["id"] in ids and oo is not None and (oo["match_id"] == m["id"]).any():
                return int(m["id"])
    pytest.skip("erken oranı olan ek lig gelecek maçı yok")


def _check_common(p: dict) -> None:
    json.dumps(p, allow_nan=False)  # geçerli JSON (NaN/inf yok)
    assert TOP_KEYS <= set(p)
    assert A_KEYS <= set(p["model_a"])
    pa = p["model_a"]["probs"]
    assert abs(sum(pa.values()) - 1) < 1e-3 and all(0 <= v <= 1 for v in pa.values())
    for k, v in (p["model_a"]["markets"] or {}).items():
        assert v is None or 0 <= v <= 1, k
    keys = [i["key"] for i in p["data_quality"]["items"]]
    assert len(keys) == len(set(keys)), f"yinelenen veri kalitesi anahtarı: {keys}"
    assert 0 <= p["data_quality"]["score"] <= 100
    b = p["model_b"]
    if b is not None:
        assert B_KEYS <= set(b)
        pb = b["probs"]
        assert abs(sum(pb.values()) - 1) < 1e-3 and all(0 <= v <= 1 for v in pb.values())
        for k, v in (b["markets"] or {}).items():
            assert v is None or 0 <= v <= 1, k
        sm = np.array(b["score_matrix"], dtype=float)
        assert sm.shape == (7, 7) and 0.9 < np.nansum(sm) <= 1.0 + 1e-6
        w = [s["weight"] for s in b["sources"] if s["key"] != "patterns" and s["weight"] is not None]
        assert abs(sum(w) - 1) < 1e-3
        assert isinstance(b["validation"]["evaluated"], bool) and b["validation"]["reason"]
    else:
        assert p["model_b_unavailable_reason"]


def _no_closing_shown(b: dict) -> None:
    m = b["market"]
    assert m["phase"] == "early"
    assert {q["phase"] for q in m["bookmakers"]} <= {"early", "collected", "opening"}
    assert m.get("movement") is None and m.get("early_consensus") is None
    if m.get("ou25"):
        assert m["ou25"]["phase"] == "early"
    for s in (b["odds_history"] or {}).get("series") or []:
        assert all(pt["phase"] != "closing" for pt in s["points"])
    for nb in (b["similar"] or {}).get("matches") or []:
        assert nb["closing_odds"] is None


def test_upcoming_match_early(svc):
    analysis, catalog, ctx = svc
    mid = _pick(svc, "E0", "upcoming")
    p = analysis.analyze(mid, "early")
    _check_common(p)
    assert p["analysis_basis"] == "live_model" and p["match"]["status"] != "played"
    b = p["model_b"]
    assert b is not None
    _no_closing_shown(b)
    assert b["validation"]["evaluated"] is True
    assert "yalnızca erken oranlar" in p["mode_note"]
    odds = next(i for i in p["data_quality"]["items"] if i["key"] == "odds")
    assert odds["status"] in ("ok", "kismi") and "erken oran" in odds["detail"]


def test_live_combiner_inputs_match_oos_definition(svc):
    """Planlanmış maçta canlı birleştirici girdisi = odds_oos satırı (eğitimdeki tanım), Üst 2.5 dahil."""
    analysis, catalog, ctx = svc
    from futbol_analiz.odds import report as orep

    oo = ctx.odds_oos["early"]
    mid = _pick(svc, "E0", "upcoming")
    orow = oo[oo["match_id"] == mid]
    if orow.empty:
        pytest.skip("bu gelecek maç odds_oos_early içinde yok")
    o = orow.iloc[0]
    p = analysis.analyze(mid, "early")
    b = p["model_b"]
    src = {s["key"]: s for s in b["sources"]}
    for c, k in zip("HDA", ("home", "draw", "away")):
        assert abs(src["market"]["probs"][k] - o[f"mkt_{c}"]) < 2e-4
        if np.isfinite(o[f"knn_{c}"]):
            assert abs(src["knn"]["probs"][k] - o[f"knn_{c}"]) < 2e-4
    prow = orep.LiveOdds.load("early").row(mid)
    if np.isfinite(o["mkt_O25"]):
        assert abs(float(prow["p_O25"]) - float(o["mkt_O25"])) < 1e-6
        assert abs(b["market"]["ou25"]["probs"]["over"] - float(o["mkt_O25"])) < 2e-4
        assert b["market"]["ou25"]["bookmaker"] == o["mkt_O25_bk"]


def test_upcoming_match_closing_has_no_model_b(svc):
    analysis, catalog, ctx = svc
    mid = _pick(svc, "E0", "upcoming")
    p = analysis.analyze(mid, "closing")
    _check_common(p)
    assert p["model_b"] is None
    assert "kapanış" in p["model_b_unavailable_reason"].lower()
    assert "kullanıldı" not in p["mode_note"]
    odds = next(i for i in p["data_quality"]["items"] if i["key"] == "odds")
    assert odds["status"] != "yok" and "Oran yok" not in odds["detail"]
    mb = next(i for i in p["data_quality"]["items"] if i["key"] == "model_b")
    assert mb["status"] == "yok"
    # veri kalitesi puanının oran bileşeni moda bağlı değil (yalnızca benzer maç bileşeni değişebilir)
    p_e = analysis.analyze(mid, "early")
    assert abs(p_e["data_quality"]["score"] - p["data_quality"]["score"]) <= 10


@pytest.mark.parametrize("mode", ["early", "closing"])
def test_played_match(svc, mode):
    analysis, catalog, ctx = svc
    mid = _pick(svc, "E0", "played")
    p = analysis.analyze(mid, mode)
    _check_common(p)
    assert p["analysis_basis"] == "walk_forward_oos" and p["match"]["score"] is not None
    assert "Oynanmış maç" in p["mode_note"]
    b = p["model_b"]
    if b is None:
        assert "kullanıldı" not in p["mode_note"]
        return
    assert b["combiner"]["basis"] == "walk-forward"
    if mode == "early":
        _no_closing_shown(b)
    elif b["market"].get("movement") is None:
        assert "ölçülemedi" in p["mode_note"]
    # oynanmış maçta Model B olasılığı walk-forward OOS satırından gelir
    bo = ctx.b_oos[mode]
    r = bo[bo["match_id"] == mid].iloc[0]
    assert abs(b["probs"]["home"] - r["pB_H"]) < 1e-3


def test_extra_league_upcoming_early_flags_unvalidated(svc):
    analysis, catalog, ctx = svc
    mid = _pick_extra_upcoming(svc)
    p = analysis.analyze(mid, "early")
    _check_common(p)
    b = p["model_b"]
    assert b is not None and b["validation"]["evaluated"] is False
    assert "doğrulanmadı" in b["validation"]["reason"]
    assert b["explanation"][0].startswith("Doğrulama uyarısı")
    league = next(i for i in p["data_quality"]["items"] if i["key"] == "league")
    assert "erken oran ve" not in league["detail"] and "fikstür dosyasından" in league["detail"]
    mb = next(i for i in p["data_quality"]["items"] if i["key"] == "model_b")
    assert mb["status"] == "kismi"


def test_available_ids_matches_analysis_coverage(svc):
    analysis, catalog, ctx = svc
    ids = analysis.available_ids()
    a = ctx.a_oos
    no_oos = a.loc[~np.isfinite(a["pA_H"].to_numpy(dtype=float)), "match_id"]
    played_ids = set(ctx.matches.loc[ctx.matches["status"] == "played", "match_id"].astype(int))
    missing = [int(m) for m in no_oos if int(m) in played_ids][:3]
    for m in missing:
        assert m not in ids
        with pytest.raises(analysis.AnalysisUnavailable):
            analysis.analyze(m, "early")


def test_unknown_match_is_not_found(svc):
    analysis, catalog, ctx = svc
    with pytest.raises(analysis.MatchNotFound):
        analysis.analyze(999_999_999, "early")
