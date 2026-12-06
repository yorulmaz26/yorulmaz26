"""/api/matches/{id}/analysis hata eşlemesi (veritabanı ve model gerektirmez; analiz fonksiyonu taklit edilir)."""
from fastapi.testclient import TestClient


def _client(monkeypatch, exc):
    from futbol_analiz.api.app import app
    from futbol_analiz.service import analysis

    def boom(match_id, mode="early"):
        raise exc

    monkeypatch.setattr(analysis, "analyze", boom)
    return TestClient(app, raise_server_exceptions=False)


def test_not_found_is_404(monkeypatch):
    from futbol_analiz.service import analysis

    r = _client(monkeypatch, analysis.MatchNotFound("Maç bulunamadı: 1")).get("/api/matches/1/analysis")
    assert r.status_code == 404 and "bulunamadı" in r.json()["detail"]


def test_internal_key_error_is_not_reported_as_not_found(monkeypatch):
    r = _client(monkeypatch, KeyError("pB_over25")).get("/api/matches/1/analysis")
    assert r.status_code == 503
    assert "KeyError" in r.json()["detail"] and "bulunamadı" not in r.json()["detail"]


def test_unavailable_is_503(monkeypatch):
    from futbol_analiz.service import analysis

    r = _client(monkeypatch, analysis.AnalysisUnavailable("örneklem dışı tahmini yok")).get("/api/matches/1/analysis")
    assert r.status_code == 503 and "örneklem dışı" in r.json()["detail"]
