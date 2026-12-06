"""Bütünleştirme katmanının veriye bağlı olmayan birimleri (SENTETİK girdiler): veri kalitesi, açıklama metinleri,
örüntü etkisi, anlık görüntü dizin koruması, atomik yazım, geriye dönük test sonuç metinleri, oran görüntüleme."""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np
import pandas as pd
import pytest

from futbol_analiz.service.compare import data_quality, explanation_b

BASE = dict(n_home=100, n_away=100, xg_kind_home="sut_tabanli", xg_kind_away="sut_tabanli", has_stats=True)
ODDS = {"early": {"n_bk": 7, "n_agg": 2}, "closing": {"n_bk": 0, "n_agg": 0}, "collected": {"n_bk": 0, "n_agg": 0}}


def _items(dq):
    return {i["key"]: i for i in dq["items"]}


def test_data_quality_keys_unique_and_xg_merged():
    unav = [{"key": "xg", "label": "Gerçek xG", "reason": "yalnızca 2026/27"},
            {"key": "injuries", "label": "Sakatlık", "reason": "kaynak yok"}]
    dq = data_quality(**BASE, odds_summary=ODDS, mode="early", played=False, model_b_available=True,
                      validation={"evaluated": True, "reason": "Bu lig erken modda değerlendirildi."},
                      knn_eff_n=50.0, unavailable=unav, is_extra_league=False)
    keys = [i["key"] for i in dq["items"]]
    assert len(keys) == len(set(keys))
    assert "Gerçek xG" in _items(dq)["xg"]["detail"] and _items(dq)["xg"]["status"] == "kismi"


def test_odds_item_uses_match_odds_not_model_b():
    # gelecek maç, kapanış modu: Model B yok ama maçın erken oranı var → "Oran yok" yazılmaz
    dq_c = data_quality(**BASE, odds_summary=ODDS, mode="closing", played=False, model_b_available=False,
                        model_b_reason="kapanış oranı yok", unavailable=[], is_extra_league=False)
    o = _items(dq_c)["odds"]
    assert o["status"] == "kismi" and "henüz yok" in o["detail"] and "7 şirketten erken oran" in o["detail"]
    assert _items(dq_c)["model_b"]["status"] == "yok"
    dq_e = data_quality(**BASE, odds_summary=ODDS, mode="early", played=False, model_b_available=True,
                        validation={"evaluated": True, "reason": "x"}, unavailable=[], is_extra_league=False)
    assert dq_e["score"] == dq_c["score"]  # oran puanı moddan bağımsız
    # yalnızca toplu kaynak (AVG/MAX) → kısmi, sıfır değil
    agg = {"early": {"n_bk": 0, "n_agg": 0}, "closing": {"n_bk": 0, "n_agg": 2}}
    dq_a = data_quality(**BASE, odds_summary=agg, mode="closing", played=True, model_b_available=True,
                        validation={"evaluated": True, "reason": "x"}, unavailable=[], is_extra_league=True)
    assert _items(dq_a)["odds"]["status"] == "kismi" and "toplu kaynak" in _items(dq_a)["odds"]["detail"]
    none = {"early": {"n_bk": 0, "n_agg": 0}, "closing": {"n_bk": 0, "n_agg": 0}}
    dq_n = data_quality(**BASE, odds_summary=none, mode="early", played=True, model_b_available=False,
                        model_b_reason="r", unavailable=[], is_extra_league=False)
    assert _items(dq_n)["odds"]["status"] == "yok"


def test_extra_league_item_depends_on_phase():
    dq = data_quality(**BASE, odds_summary=ODDS, mode="early", played=False, model_b_available=True,
                      validation={"evaluated": False, "reason": "Bu ligde geçmiş erken oran olmadığından ..."},
                      unavailable=[], is_extra_league=True)
    assert "fikstür dosyasından" in _items(dq)["league"]["detail"]
    assert _items(dq)["model_b"]["status"] == "kismi"
    dq2 = data_quality(**BASE, odds_summary={"closing": {"n_bk": 3, "n_agg": 1}}, mode="closing", played=True,
                       model_b_available=True, validation={"evaluated": True, "reason": "x"}, unavailable=[],
                       is_extra_league=True)
    assert "erken oran ve" in _items(dq2)["league"]["detail"]


def _model_b(knn_w=0.51, mkt_w=0.48, gamma=0.02, eff=0.00007, n_active=2, evaluated=True):
    return {
        "sources": [{"key": "model_a", "label": "Model A", "weight": 1 - knn_w - mkt_w},
                    {"key": "market", "label": "Piyasa", "weight": mkt_w},
                    {"key": "knn", "label": "Benzer tarihsel maçlar", "weight": knn_w},
                    {"key": "patterns", "label": "Örüntüler", "weight": None, "gamma": gamma, "n_active": n_active,
                     "max_abs_effect": eff}],
        "similar": {"effective_n": 50.0, "alpha": 1600.0},
        "market": {"consensus": {"probs": {"home": 0.5, "draw": 0.25, "away": 0.25}}},
        "patterns": [{"applies": True, "status": "dogrulandi"}] * n_active,
        "validation": {"evaluated": evaluated, "reason": "Doğrulanmadı.", "ablation_note": "Ek katkı 0,00012."},
    }


def test_explanation_merges_market_and_knn_and_reports_pattern_effect():
    a = {"probs": {"home": 0.52, "draw": 0.25, "away": 0.23}}
    ex = explanation_b(a, _model_b())
    joined = " ".join(ex)
    assert "piyasa kaynaklı" in joined and "≈ %3" in joined
    assert "en yüksek ağırlığı \"Benzer" not in joined
    assert "ihmal edilebilir" in joined and "ölçülü biçimde kullanıldı" not in joined
    assert "Ek katkı" in joined
    ex2 = explanation_b(a, _model_b(evaluated=False))
    assert ex2[0].startswith("Doğrulama uyarısı")
    ex3 = explanation_b(a, _model_b(eff=0.004))
    assert any("0,40 puan" in e for e in ex3)


def test_pattern_effect_formula():
    from futbol_analiz.service.analysis import _pattern_effect

    z = np.log(np.array([0.5, 0.25, 0.25]))
    pat, g = np.array([0.0, 0.02, -0.01]), 0.5
    full = np.exp(z + g * pat) / np.exp(z + g * pat).sum()
    eff = _pattern_effect(full, g, pat)
    assert np.allclose(full - eff, np.exp(z) / np.exp(z).sum())
    assert _pattern_effect(full, 0.0, pat) is not None and np.allclose(_pattern_effect(full, 0.0, pat), 0)


def test_mode_note_reflects_inputs():
    from futbol_analiz.service.analysis import _mode_note

    assert "hiçbir hesaba girmedi" in _mode_note("early", True, None)
    assert "kullanıldı" not in _mode_note("closing", True, None)
    assert "yapılamaz" in _mode_note("closing", False, None)
    assert "ölçülemedi" in _mode_note("closing", True, {"market": {"movement": None}})
    assert "hareketi kullanıldı" in _mode_note("closing", True, {"market": {"movement": {"probs_change": {}}}})


def test_snapshot_guard_protects_foreign_dirs(tmp_path):
    from futbol_analiz.service.snapshot import SnapshotError, _guard_out_dir

    d = tmp_path / "onemli"
    d.mkdir()
    (d / "not.txt").write_text("silinmemeli")
    with pytest.raises(SnapshotError):
        _guard_out_dir(d, force=False)
    assert (d / "not.txt").exists()
    _guard_out_dir(d, force=True)  # açıkça istenirse izin
    snap = tmp_path / "snap"
    snap.mkdir()
    (snap / "meta.json").write_text(json.dumps({"data_mode": "snapshot"}))
    _guard_out_dir(snap, force=False)  # önceki anlık görüntü: değiştirilebilir
    _guard_out_dir(tmp_path / "yeni", force=False)  # yok: sorun değil
    proj = Path(__file__).resolve().parents[3]  # futbol-analiz proje kökü
    with pytest.raises(SnapshotError):
        _guard_out_dir(proj, force=True)
    with pytest.raises(SnapshotError):
        _guard_out_dir(Path.home(), force=True)


def test_atomic_write_keeps_old_file_on_error(tmp_path):
    from futbol_analiz.fsutil import atomic_path, write_text_atomic

    p = tmp_path / "a.json"
    write_text_atomic(p, "eski")
    with pytest.raises(RuntimeError):
        with atomic_path(p) as tmp:
            tmp.write_text("yarım")
            raise RuntimeError("kesildi")
    assert p.read_text() == "eski" and not list(tmp_path.glob(".a.json.tmp-*"))
    write_text_atomic(p, "yeni")
    assert p.read_text() == "yeni"


def _summary(ba_diff, ba_ci, bm_diff, bm_ci, abl=None):
    comps = [{"a": "B", "b": "A", "metric": "logloss", "diff": ba_diff, "ci": ba_ci, "p_value": 1e-6 if ba_ci[1] < 0 or ba_ci[0] > 0 else 0.5},
             {"a": "B", "b": "MARKET", "metric": "logloss", "diff": bm_diff, "ci": bm_ci, "p_value": 0.4}]
    return {"results": [{"mode": "early", "market": "1X2", "period": "2012/13–2026/27", "n": 1000,
                         "models": [{"model": "A", "logloss": 1.0}, {"model": "B", "logloss": 1.0 + ba_diff}],
                         "comparisons": comps}],
            "ablation": abl or []}


def test_headline_is_conditional_on_results():
    from futbol_analiz.backtest.walk_forward import annotate_multiplicity, conclusions

    worse = conclusions(_summary(0.01, [0.005, 0.015], 0.012, [0.006, 0.02]))
    assert "iyileştiriyor" not in worse[0] and "daha kötü" in worse[0]
    better = conclusions(_summary(-0.01, [-0.012, -0.008], -0.00009, [-0.0002, 0.00002]))
    assert "neredeyse tamamı" in better[0]
    # sınırda anlamlı ablasyon: Holm düzeltmesinden sonra 'anlamlı' denmez
    abl = [{"mode": "early", "variant": v, "label": v, "n": 1000, "logloss": 1.0, "diff_vs_B": 6e-7,
            "ci": [7e-8, 1.2e-6], "p_value": 0.028} for v in ("no_knn", "no_patterns", "no_market", "market_and_a")]
    s = _summary(-0.01, [-0.012, -0.008], -0.00009, [-0.0002, 0.00002], abl)
    annotate_multiplicity(s)
    assert all(a["p_holm"] > 0.05 for a in s["ablation"])
    txt = [c for c in conclusions(s) if "örüntülerin katkısı" in c]
    assert txt and "anlamlı değil" in txt[0]


def test_filter_collected_drops_post_kickoff_snapshots():
    from futbol_analiz.odds.report import _filter_collected

    x = pd.DataFrame({"phase": ["early", "collected", "collected"],
                      "captured_at": [None, "2026-12-05T10:00:00Z", "2026-12-06T11:06:00Z"]})
    out = _filter_collected(x, "2026-12-05T15:00:00Z")
    assert list(out["phase"]) == ["early", "collected"]
    assert list(_filter_collected(x, None)["phase"]) == ["early"]


def test_unavailable_reason_distinguishes_played_matches():
    from futbol_analiz.odds.report import unavailable_reason

    class _Lv:
        def row(self, mid):
            return None

    played = unavailable_reason(1, "closing", _Lv(), played=True, other_mode_available=False)
    assert "oynanmış" in played and "gelecek" not in played and "Erken analiz" not in played
    up = unavailable_reason(1, "closing", _Lv(), played=False, other_mode_available=True)
    assert "maç başlarken" in up and "Erken analiz modunu" in up


def test_match_obj_has_analysis_unknown_without_ids():
    from datetime import date, datetime, timezone

    from futbol_analiz.service.catalog import _match_obj

    r = {"id": 5, "league_code": "E0", "league_name": "x", "country": "y", "season": "2026/27",
         "match_date": date(2026, 12, 5), "kickoff_utc": datetime(2026, 12, 5, 15, 0, tzinfo=timezone.utc),
         "home_id": 1, "home": "A", "away_id": 2, "away": "B", "status": "scheduled", "fthg": None, "ftag": None,
         "hthg": None, "htag": None, "has_odds": True}
    now = datetime(2026, 12, 6, 11, 0, tzinfo=timezone.utc)
    m = _match_obj(r, None, now)
    assert m["has_analysis"] is None and m["result_pending"] is True
    assert _match_obj(r, {5}, now)["has_analysis"] is True
    assert _match_obj(r, set(), now)["has_analysis"] is False
