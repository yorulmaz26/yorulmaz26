"""FastAPI uygulaması (docs/API.md). Çalıştırma: uvicorn futbol_analiz.api.app:app --port 8000"""
from __future__ import annotations

import json
import logging
from typing import Any

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from .. import __version__
from ..config import get_settings
from ..service import catalog

log = logging.getLogger(__name__)
settings = get_settings()

app = FastAPI(title="Çift Modelli Futbol Analiz API", version=__version__,
              description="Model A (istatistik) ve Model B (istatistik + tarihsel oran örüntüsü) olasılıkları.")
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=False,
    allow_methods=["GET"],
    allow_headers=["*"],
)


def _artifact_json(name: str) -> Any | None:
    p = settings.artifacts_dir / name
    if not p.exists():
        return None
    return json.loads(p.read_text(encoding="utf-8"))


def _analysis_service():
    try:
        from ..service import analysis
    except ImportError:  # pragma: no cover - modeller henüz kurulmadı
        return None
    return analysis


@app.get("/api/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/api/meta")
def meta() -> dict[str, Any]:
    svc = _analysis_service()
    trained = svc.models_trained_at() if svc and hasattr(svc, "models_trained_at") else None
    return catalog.meta(models_trained_at=trained)


@app.get("/api/leagues")
def leagues() -> list[dict[str, Any]]:
    return catalog.leagues()


@app.get("/api/leagues/{code}/teams")
def teams(code: str) -> list[dict[str, Any]]:
    # Önce lig kodunu doğrula: bilinmeyen kod için model bağlamı (~1 GB) yüklenmesin
    if code not in {lg["code"] for lg in catalog.leagues()}:
        raise HTTPException(404, "Lig bulunamadı")
    svc = _analysis_service()
    try:
        elo = svc.current_elo() if svc and hasattr(svc, "current_elo") else None
    except Exception:  # Elo yalnızca ek bilgi; hesaplanamazsa liste yine döner
        log.exception("Takım Elo değerleri hesaplanamadı")
        elo = None
    out = catalog.teams(code, elo=elo)
    if not out:
        raise HTTPException(404, "Lig bulunamadı veya maç yok")
    return out


@app.get("/api/matches")
def matches(league: str | None = None, team_id: int | None = None,
            status: str = Query("upcoming", pattern="^(upcoming|played)$"),
            limit: int = Query(50, ge=1, le=500)) -> list[dict[str, Any]]:
    svc = _analysis_service()
    ids = None
    if svc is not None and hasattr(svc, "available_ids"):
        try:
            # has_analysis: oynanmış maçta örneklem dışı tahmin, gelecek maçta özellik satırı varsa true
            ids = svc.available_ids()
        except Exception:
            log.exception("Analiz kapsamı hesaplanamadı; has_analysis null döner")
            ids = None
    return catalog.matches(league=league, team_id=team_id, status=status, limit=limit, analysis_ids=ids)


@app.get("/api/matches/{match_id}/analysis")
def analysis(match_id: int, mode: str = Query("early", pattern="^(early|closing)$")):
    svc = _analysis_service()
    if svc is None or not hasattr(svc, "analyze"):
        return JSONResponse(status_code=503, content={"detail": "Modeller henüz eğitilmedi (train-live komutunu çalıştırın)."})
    try:
        return svc.analyze(match_id, mode=mode)
    except svc.MatchNotFound as e:  # yalnızca gerçekten bulunamayan maç 404 olur (KeyError/IndexError değil)
        raise HTTPException(404, str(e)) from e
    except FileNotFoundError as e:
        return JSONResponse(status_code=503, content={"detail": f"Model dosyası yok: {e}"})
    except svc.AnalysisUnavailable as e:
        return JSONResponse(status_code=503, content={"detail": str(e)})
    except Exception as e:  # beklenmeyen hata: gizlemeden kaydet, istemciye Türkçe açıklama ver
        log.exception("Analiz üretilemedi (maç %s, mod %s)", match_id, mode)
        return JSONResponse(status_code=503, content={
            "detail": f"Analiz şu anda üretilemedi (sunucu hatası: {type(e).__name__}). Ayrıntı sunucu günlüğünde."})


@app.get("/api/backtest/summary")
def backtest_summary():
    data = _artifact_json("backtest.json")
    if data is None:
        return JSONResponse(status_code=503, content={"detail": "Geriye dönük test henüz çalıştırılmadı."})
    return data


@app.get("/api/research/summary")
def research_summary(mode: str = Query("early", pattern="^(early|closing)$")):
    data = _artifact_json(f"research_{mode}.json")
    if data is None:
        return JSONResponse(status_code=503, content={"detail": "Oran araştırması henüz çalıştırılmadı."})
    from ..odds.report import research_payload

    return research_payload(data)


@app.get("/api/data-quality")
def data_quality() -> dict[str, Any]:
    return catalog.data_quality()
