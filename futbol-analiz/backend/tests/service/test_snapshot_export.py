"""Anlık görüntü dışa aktarımı (service/snapshot.py) — oynanmış maç analizlerinin seçimi. Katalog ve analiz
servisi SENTETİK yer tutucularla değiştirilir (veritabanı/model gerekmez).

Günlük hatta yeni oynanmış maçların Model A örneklem dışı tahmini henüz yoktur (haftalık tam hatta üretilir).
Dışa aktarım lig başına son N oynanmış maçı değil, tahmini olan (available_ids) en yeni N maçı almalı; liste
dosyalarında has_analysis anlamı değişmemeli.
"""
from __future__ import annotations

import json
import types

import pytest

from futbol_analiz.config import Settings, get_settings, set_settings
from futbol_analiz.service import catalog, snapshot


class _Unavailable(RuntimeError):
    pass


class _NotFound(LookupError):
    pass


@pytest.fixture()
def fake(tmp_path, monkeypatch):
    prev = get_settings()
    set_settings(Settings(data_dir=tmp_path / "data"))  # artifacts/ boş: backtest/research kopyalanmaz
    played = [{"id": 1000 - i, "status": "played"} for i in range(400)]  # en yeni önce (catalog sırası)
    upcoming = [{"id": 5001, "status": "scheduled"}]
    state = {"oos": set(), "limits": [], "calls": []}

    def matches(*, league=None, status="upcoming", limit=50, analysis_ids=None, **kw):
        rows = played if status == "played" else upcoming
        if status == "played":
            state["limits"].append(limit)
        rows = rows[:min(max(limit, 1), 500)]  # catalog.matches ile aynı üst sınır
        return [{**r, "league_code": league,
                 "has_analysis": None if analysis_ids is None else r["id"] in analysis_ids} for r in rows]

    monkeypatch.setattr(catalog, "matches", matches)
    monkeypatch.setattr(catalog, "meta", lambda **kw: {"data_mode": kw["data_mode"],
                                                       "generated_at": "2026-12-06T06:00:00Z"})
    monkeypatch.setattr(catalog, "teams", lambda code, elo=None: [])
    monkeypatch.setattr(catalog, "data_quality", lambda: {"leagues": []})

    def analyze(mid, mode="early"):
        state["calls"].append((mid, mode))
        if mid not in state["oos"] and mid != 5001:
            raise _Unavailable("örneklem dışı tahmin yok")
        return {"match": {"id": mid}, "analysis_mode": mode}

    svc = types.SimpleNamespace(AnalysisUnavailable=_Unavailable, MatchNotFound=_NotFound,
                                models_trained_at=lambda: None, current_elo=dict,
                                available_ids=lambda: state["oos"] | {5001}, analyze=analyze)
    yield svc, state
    set_settings(prev)


def _export(tmp_path, svc, played_analyses=10):
    out = tmp_path / "snap"
    stats = snapshot._export_into(out, svc, [{"code": "E0"}], played_per_league=30, modes=("early", "closing"),
                                  played_analyses=played_analyses)
    return out, stats


def test_played_analyses_skip_matches_without_oos(tmp_path, fake):
    svc, state = fake
    # En yeni 15 oynanmış maçın (1000..986) ve 980'in örneklem dışı tahmini yok (günlük hatta yeni eklenenler)
    state["oos"] = {1000 - i for i in range(15, 400)} - {980}
    out, stats = _export(tmp_path, svc)
    expected = [985, 984, 983, 982, 981, 979, 978, 977, 976, 975]
    assert stats["failed"] == []                       # eski davranışta 10 maçın 10'u başarısız olurdu
    assert stats["analyses"] == 2 + 2 * len(expected)  # gelecek maç (erken + kapanış) + oynanmışlar
    played_calls = sorted({mid for mid, _ in state["calls"] if mid != 5001}, reverse=True)
    assert played_calls == expected                    # örneklem dışı tahmini olmayan maç denenmedi bile
    for mid in expected:
        assert (out / "analysis" / f"{mid}.json").exists() and (out / "analysis" / f"{mid}-closing.json").exists()
    assert state["limits"][0] == 200                   # sınırlı pencere: max(200, 20·N)
    listing = json.loads((out / "matches" / "E0.json").read_text(encoding="utf-8"))
    played = [m for m in listing if m["status"] == "played"]
    assert len(played) == 30                            # liste dosyası: son 30 oynanmış maç, değişmedi
    has = {m["id"]: m["has_analysis"] for m in listing}
    assert has[5001] is True
    assert all(has[mid] is False for mid in range(986, 1001))   # yeni maçlar listede, analizsiz
    assert all(has[mid] is True for mid in expected) and has[980] is False
    meta = json.loads((out / "meta.json").read_text(encoding="utf-8"))
    assert meta["snapshot_stats"] == {"leagues": 1, "analyses": stats["analyses"], "n_failed": 0}


def test_played_analyses_window_is_bounded(tmp_path, fake):
    svc, state = fake
    state["oos"] = {1000 - i for i in range(250, 400)}  # tahmini olanlar pencerenin (200) dışında
    _, stats = _export(tmp_path, svc)
    assert stats["failed"] == [] and stats["analyses"] == 2
    assert {mid for mid, _ in state["calls"]} == {5001}
    _, stats2 = _export(tmp_path / "b", svc, played_analyses=15)  # pencere 20·15 = 300
    assert state["limits"][-2] == 300
    assert stats2["analyses"] == 2 + 2 * 15


def test_played_analyses_zero_exports_only_upcoming(tmp_path, fake):
    svc, state = fake
    state["oos"] = {1000 - i for i in range(400)}
    _, stats = _export(tmp_path, svc, played_analyses=0)
    assert stats["analyses"] == 2 and {mid for mid, _ in state["calls"]} == {5001}
    # Negatif değer 0 sayılır (dilimde "sondan N hariç hepsi" olup yüzlerce analiz üretmez)
    _, stats = _export(tmp_path / "neg", svc, played_analyses=-5)
    assert stats["analyses"] == 2 and {mid for mid, _ in state["calls"]} == {5001}
