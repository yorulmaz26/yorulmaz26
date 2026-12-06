"""Telefon bülteni: yapı, olasılık aralıkları ve radar girdileri."""
from __future__ import annotations

import json

import pytest

from akilli_tahmin import bulletin
from akilli_tahmin.radar import window_radar as W

NOW = "2026-11-21T17:05:00Z"


def test_bulletin_structure(demo_conn, tmp_path):
    out = tmp_path / "b.json"
    data = bulletin.write(demo_conn, out, now=NOW)
    loaded = json.loads(out.read_text(encoding="utf-8"))
    assert loaded == data and data["schema"] == 1
    assert {"fixtures", "selections", "modes", "radar_model", "performance", "disclaimer"} <= set(data)
    assert data["fixtures"], "demo veritabanında yaklaşan maç olmalı"
    for f in data["fixtures"]:
        assert f["kickoff_at"] > NOW and f["home"]["name"] and f["away"]["display"]
        assert f["apif_league_id"] is not None
        ids = [m["id"] for m in f["markets"]]
        assert ids[0] == "1X2" and set(ids) <= set(bulletin.SHOWN_MARKETS)
        for m in f["markets"]:
            for o in m["outcomes"]:
                assert 0.0 <= o["p"] <= 1.0 and isinstance(o["ok"], bool)
        rd = f["radar"]
        assert rd and rd["lam_home"] > 0 and 0.2 <= rd["ht_share"] <= 0.8
        assert rd["prematch"]["H1"] == pytest.approx(
            W.prematch_window_probability(rd["lam_home"], rd["lam_away"], rd["ht_share"], W.WINDOWS["H1"]), abs=1e-3)
    win = data["radar_model"]["windows"]
    assert win["H1"]["start"] == 30 and win["H2"]["market_id"] == 25
    assert set(data["modes"]) == {"highest_probability", "best_value", "balanced"}
    fx_ids = {f["id"] for f in data["fixtures"]}
    assert all(s["fixture_id"] in fx_ids for s in data["selections"])
    # Anahtar veya kişisel veri içermez.
    text = out.read_text(encoding="utf-8").lower()
    assert "apisports" not in text and "x-apisports-key" not in text
