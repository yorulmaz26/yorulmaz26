"""Statik anlık görüntü dışa aktarımı (docs/API.md §9) — APK / sunucusuz mod için.

Yalnızca gerçek veriden üretilmiş yanıtlar yazılır; her dosya `meta.json`daki üretim tarihine aittir.
"""
from __future__ import annotations

import json
import logging
import os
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


class SnapshotError(RuntimeError):
    """Anlık görüntü üretilemedi (güvensiz hedef dizin, boş çıktı, çok fazla başarısız analiz)."""


def _guard_out_dir(out_dir: Path, force: bool) -> None:
    """Hedef dizin silinmeden önce denetlenir: ev dizini, kök, depo/proje kökü asla; içi dolu ve önceki bir anlık
    görüntü (meta.json, data_mode=snapshot) olmayan dizin yalnızca force=True ile değiştirilir."""
    r = out_dir.resolve()
    forbidden = {Path("/").resolve(), Path.home().resolve(), Path.cwd().resolve()}
    here = Path(__file__).resolve()
    forbidden |= {here.parents[i] for i in range(min(len(here.parents), 5))}  # service, paket, backend, proje, depo
    if r in forbidden:
        raise SnapshotError(f"Güvenlik: {r} anlık görüntü dizini olarak kullanılamaz (proje/depo kökü, ev dizini ya da "
                            "kök). Ayrı bir alt dizin verin (ör. ./snapshot).")
    if not r.exists():
        return
    if not r.is_dir():
        raise SnapshotError(f"{r} bir dizin değil.")
    if not any(r.iterdir()):
        return
    meta = r / "meta.json"
    is_snap = False
    if meta.exists():
        try:
            is_snap = json.loads(meta.read_text(encoding="utf-8")).get("data_mode") == "snapshot"
        except (OSError, ValueError):
            is_snap = False
    if not is_snap and not force:
        raise SnapshotError(f"{r} boş değil ve önceki bir anlık görüntü değil (meta.json/data_mode=snapshot yok); "
                            "içeriği silinmeyecek. Başka bir dizin verin ya da --force kullanın.")


def export(out_dir: Path, *, played_per_league: int = 30, modes: tuple[str, ...] = ("early", "closing"),
           leagues: list[str] | None = None, played_analyses: int = 10, force: bool = False,
           max_fail_ratio: float = 0.5) -> dict[str, Any]:
    """Anlık görüntü: gelecek maçların analizleri (`modes`; kapanış dosyası gelecek maçta Model A + gerekçe içerir)
    + lig başına, Model A örneklem dışı tahmini olan en son `played_analyses` oynanmış maçın analizleri (erken ve
    kapanış). Yeni oynanmış maçların örneklem dışı tahmini haftalık tam hatta üretilir; o zamana dek atlanırlar.

    Çıktı önce aynı dizin düzeyinde geçici bir dizine yazılır; yalnızca başarıyla biterse eski anlık görüntünün
    yerine geçer (yarıda kalırsa eski anlık görüntü korunur). Beklenmeyen bir hata (programlama hatası) dışa
    aktarımı durdurur; yalnızca analiz edilemeyen maçlar (AnalysisUnavailable) atlanır."""
    from . import analysis  # modeller gerekir

    out_dir = Path(out_dir)
    _guard_out_dir(out_dir, force)
    if "early" not in modes:
        raise SnapshotError("Anlık görüntüde erken mod zorunludur (arayüz maç ekranını erken analizle açar).")
    lgs_all = catalog.leagues()
    unknown = sorted(set(leagues or []) - {lg["code"] for lg in lgs_all})
    if unknown:
        raise SnapshotError(f"Bilinmeyen lig kodu: {', '.join(unknown)}")
    lgs = [lg for lg in lgs_all if not leagues or lg["code"] in leagues]
    if not lgs:
        raise SnapshotError("Dışa aktarılacak lig yok.")
    tmp = out_dir.with_name(f".{out_dir.name}.tmp-{os.getpid()}")
    if tmp.exists():
        shutil.rmtree(tmp)
    tmp.mkdir(parents=True)
    try:
        stats = _export_into(tmp, analysis, lgs, played_per_league=played_per_league, modes=modes,
                             played_analyses=played_analyses)
        attempted = stats["analyses"] + len(stats["failed"])
        if attempted and len(stats["failed"]) / attempted > max_fail_ratio:
            raise SnapshotError(f"Analizlerin {len(stats['failed'])}/{attempted} kadarı başarısız; anlık görüntü "
                                "yazılmadı (eski anlık görüntü korundu).")
        if stats["analyses"] == 0:
            raise SnapshotError("Hiç analiz üretilemedi; anlık görüntü yazılmadı.")
        old = out_dir.with_name(f".{out_dir.name}.old-{os.getpid()}")
        if out_dir.exists():
            out_dir.rename(old)
        tmp.rename(out_dir)
        if old.exists():
            shutil.rmtree(old)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return stats


def _export_into(out_dir: Path, analysis, lgs: list[dict[str, Any]], *, played_per_league: int,
                 modes: tuple[str, ...], played_analyses: int) -> dict[str, Any]:
    settings = get_settings()
    expected = (analysis.AnalysisUnavailable, analysis.MatchNotFound)
    meta = catalog.meta(data_mode="snapshot", models_trained_at=analysis.models_trained_at())
    elo = analysis.current_elo()
    stats: dict[str, Any] = {"leagues": len(lgs), "analyses": 0, "failed": []}
    analysis_ids: set[int] = set()
    # Oynanmış maç analizi yalnızca Model A örneklem dışı tahmini varsa üretilebilir (available_ids). Son N oynanmış
    # maç alınsaydı, günlük hatta henüz tam hattan geçmemiş yeni maçların hepsi başarısız olurdu; bu yüzden sınırlı
    # bir pencere (son max(200, 20·N) maç) taranır ve tahmini olan en yeni N maç seçilir.
    played_analyses = max(0, int(played_analyses))  # negatif değer dilimde "sondan N hariç hepsi" olurdu
    oos_ids = analysis.available_ids() if played_analyses else set()
    window = max(200, played_analyses * 20)
    for lg in lgs:
        up = catalog.matches(league=lg["code"], status="upcoming", limit=200)
        for m in up:
            for mode in modes:
                try:
                    payload = analysis.analyze(m["id"], mode=mode)
                except expected as e:  # analiz edilemeyen maç: listede has_analysis=false
                    log.warning("Analiz yok %s (%s): %s", m["id"], mode, e)
                    stats["failed"].append({"id": m["id"], "mode": mode, "error": str(e)[:200]})
                    if mode == "early":
                        break  # erken analiz yoksa kapanış dosyası da yazılmaz
                    continue
                name = f"{m['id']}.json" if mode == "early" else f"{m['id']}-{mode}.json"
                _write(out_dir / "analysis" / name, payload)
                if mode == "early":  # arayüz maç ekranını erken dosyayla açar
                    analysis_ids.add(m["id"])
                stats["analyses"] += 1
        if played_analyses:
            recent = catalog.matches(league=lg["code"], status="played", limit=window)
            for m in [x for x in recent if x["id"] in oos_ids][:played_analyses]:
                for mode in ("early", "closing"):
                    try:
                        payload = analysis.analyze(m["id"], mode=mode)
                    except expected as e:  # kapsam dışı oynanmış maç
                        if mode == "early":
                            stats["failed"].append({"id": m["id"], "mode": mode, "error": str(e)[:200]})
                            break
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
    from ..odds.report import research_payload

    for name, src in (("backtest.json", "backtest.json"), ("research.json", "research_early.json"),
                      ("research-closing.json", "research_closing.json")):
        p = settings.artifacts_dir / src
        if p.exists():
            if name.startswith("research"):  # API ile aynı içerik (holdout şans karşılaştırması eklenir)
                _write(out_dir / name, research_payload(json.loads(p.read_text(encoding="utf-8"))))
            else:
                shutil.copyfile(p, out_dir / name)
    _write(out_dir / "meta.json", {**meta, "snapshot_stats": {"leagues": stats["leagues"], "analyses": stats["analyses"],
                                                              "n_failed": len(stats["failed"])}})
    return stats
