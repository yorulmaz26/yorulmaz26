"""Statik anlık görüntü dışa aktarımı (docs/API.md §9) — APK / sunucusuz mod için.

Yalnızca gerçek veriden üretilmiş yanıtlar yazılır; her dosya `meta.json`daki üretim tarihine aittir.
"""
from __future__ import annotations

import json
import logging
import shutil
from pathlib import Path
from typing import Any

import numpy as np

from ..config import get_settings
from . import catalog

log = logging.getLogger(__name__)


def _clean(o: Any) -> Any:
    if isinstance(o, dict):
        return {str(k): _clean(v) for k, v in o.items()}
    if isinstance(o, (list, tuple)):
        return [_clean(v) for v in o]
    if isinstance(o, (np.floating, float)):
        return None if not np.isfinite(o) else float(o)
    if isinstance(o, np.integer):
        return int(o)
    if isinstance(o, np.bool_):
        return bool(o)
    return o


def _write(path: Path, data: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(_clean(data), ensure_ascii=False, separators=(",", ":")), encoding="utf-8")


def export(out_dir: Path, *, played_per_league: int = 30, modes: tuple[str, ...] = ("early",),
           leagues: list[str] | None = None, played_analyses: int = 10) -> dict[str, Any]:
    """Anlık görüntü: gelecek maçların analizleri (`modes`) + lig başına son `played_analyses` oynanmış maçın
    örneklem dışı analizleri (erken ve kapanış) — böylece uygulamada tahmin ile gerçek sonuç karşılaştırılabilir."""
    from . import analysis  # modeller gerekir

    out_dir = Path(out_dir)
    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True)
    settings = get_settings()
    meta = catalog.meta(data_mode="snapshot", models_trained_at=analysis.models_trained_at())
    lgs = [lg for lg in catalog.leagues() if not leagues or lg["code"] in leagues]
    elo = analysis.current_elo()
    stats = {"leagues": len(lgs), "analyses": 0, "failed": []}
    analysis_ids: set[int] = set()
    for lg in lgs:
        up = catalog.matches(league=lg["code"], status="upcoming", limit=200)
        for m in up:
            for mode in modes:
                try:
                    payload = analysis.analyze(m["id"], mode=mode)
                except Exception as e:  # analiz edilemeyen maç: listede has_analysis=false
                    log.warning("Analiz başarısız %s: %s", m["id"], e)
                    stats["failed"].append({"id": m["id"], "error": str(e)[:200]})
                    continue
                name = f"{m['id']}.json" if mode == "early" else f"{m['id']}-{mode}.json"
                _write(out_dir / "analysis" / name, payload)
                analysis_ids.add(m["id"])
                stats["analyses"] += 1
        if played_analyses:
            for m in catalog.matches(league=lg["code"], status="played", limit=played_analyses):
                for mode in ("early", "closing"):
                    try:
                        payload = analysis.analyze(m["id"], mode=mode)
                    except Exception as e:  # kapsam dışı oynanmış maç
                        if mode == "early":
                            stats["failed"].append({"id": m["id"], "error": str(e)[:200]})
                        continue
                    name = f"{m['id']}.json" if mode == "early" else f"{m['id']}-{mode}.json"
                    _write(out_dir / "analysis" / name, payload)
                    if mode == "early":
                        analysis_ids.add(m["id"])
                    stats["analyses"] += 1
    for lg in lgs:
        up = catalog.matches(league=lg["code"], status="upcoming", limit=200, analysis_ids=analysis_ids)
        played = catalog.matches(league=lg["code"], status="played", limit=played_per_league, analysis_ids=analysis_ids)
        # API.md §9: gelecek maçlar + son oynanmış maçlar tek dosyada (arayüz status alanına göre süzer)
        _write(out_dir / "matches" / f"{lg['code']}.json", up + played)
        _write(out_dir / "teams" / f"{lg['code']}.json", catalog.teams(lg["code"], elo=elo))
    _write(out_dir / "leagues.json", lgs)
    _write(out_dir / "data-quality.json", catalog.data_quality())
    for name, src in (("backtest.json", "backtest.json"), ("research.json", "research_early.json"),
                      ("research-closing.json", "research_closing.json")):
        p = settings.artifacts_dir / src
        if p.exists():
            shutil.copyfile(p, out_dir / name)
    _write(out_dir / "meta.json", {**meta, "snapshot_stats": {k: v for k, v in stats.items() if k != "failed"}})
    return stats
