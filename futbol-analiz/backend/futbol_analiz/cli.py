"""Komut satırı: python -m futbol_analiz <komut>.

Tam hat (gerçek veriyle):
    init-db → ingest → features → model-a-oos → odds-research → odds-oos → model-b-backtest → train-live
    (hepsi: run-all) ve isteğe bağlı export-snapshot (APK / sunucusuz mod).

Günlük güncelleme (CI, docs/GUNCELLEME.md):
    daily-update = init-db → (ilk kurulumda ingest | collect-odds) → features → [gerekirse model-a-oos →
    odds-research → odds-oos → model-b-backtest] → train-live → export-snapshot → pack-bundle (manifest + paket).
    Tam hat başarıyla bitince artifacts/full_run.json kaydı yazılır; kayıt yoksa, eskiyse ya da model kodu
    değiştiyse sonraki günlük güncelleme tam hattı kendiliğinden çalıştırır.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import logging
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable, NoReturn

log = logging.getLogger("futbol_analiz.cli")
MODES = ("early", "closing")


def _print(obj: Any) -> None:
    print(json.dumps(obj, ensure_ascii=False, indent=2, default=str))


def _csv(v: str | None) -> list[str] | None:
    xs = [x.strip() for x in (v or "").split(",") if x.strip()]
    return xs or None


def _modes(v: str | None) -> list[str]:
    ms = _csv(v) or list(MODES)
    bad = [m for m in ms if m not in MODES]
    if bad:
        raise SystemExit(f"Geçersiz mod: {bad} (early, closing)")
    return ms


# ---------------------------------------------------------------- veri toplama
def _init_db(args: argparse.Namespace) -> None:
    from .db.engine import init_db

    init_db()
    print("Veritabanı hazır.")


def _ingest(args: argparse.Namespace) -> None:
    from .ingest.football_data import ingest

    st = ingest(leagues=_csv(args.leagues), first_year=args.first_year, include_extra=not args.no_extra,
                include_fixtures=not args.no_fixtures)
    _print(st)


def _collect_odds(args: argparse.Namespace) -> None:
    """Yalnızca içinde bulunulan sezon + fikstür dosyaları: gelecek maç oranlarını zaman damgasıyla biriktirir."""
    from datetime import datetime, timezone

    from .ingest.football_data import ingest
    from .leagues import current_season_start_year

    today = datetime.now(timezone.utc).date()
    st = ingest(leagues=_csv(args.leagues), first_year=current_season_start_year(today),
                include_fixtures=True, current_max_age_s=args.max_age_min * 60)
    _print({k: st.get(k) for k in ("files", "downloaded", "matches", "odds", "fixtures",
                                   "stale_scheduled_removed", "duplicate_snapshots_removed", "missing")})


def _refresh(args: argparse.Namespace) -> None:
    """Gelecek maçlar için hızlı yenileme: oranları topla → özellikleri yeniden üret (Elo ayarı yeniden yapılmaz)
    → oran motorunun canlı profillerini güncelle. Canlı Model A ve Model B birleştiricisi yeniden eğitilmez
    (haftalık `train-live` önerilir). Çalışan API sunucusu değişen model dosyalarını kendiliğinden yeniden yükler."""
    from .features.builder import cache_features
    from .odds.pipeline import run_odds_live

    t = time.time()
    if not args.skip_collect:
        _collect_odds(argparse.Namespace(leagues=args.leagues, max_age_min=args.max_age_min))
    info = cache_features(tune=False)
    print(f"Özellikler: {info.get('n_rows')} satır ({info.get('total_seconds', 0):.0f} sn)", flush=True)
    _print(_short(run_odds_live(mode="early")))
    print(f"Yenileme tamamlandı ({time.time() - t:.0f} sn).")


def _collect_api_football(args: argparse.Namespace) -> None:
    from .ingest.api_football import collect

    _print(collect(days=args.days, leagues=_csv(args.leagues)))


def _collect_weather(args: argparse.Namespace) -> None:
    from .ingest.open_meteo import collect

    _print(collect())


def _import_xg(args: argparse.Namespace) -> None:
    from .ingest.xg_import import import_xg

    _print(import_xg(Path(args.path)))


def _import_venues(args: argparse.Namespace) -> None:
    from .ingest.open_meteo import import_venues

    print(f"{import_venues(Path(args.path))} stadyum kaydı yüklendi.")


# ---------------------------------------------------------------- modeller
def _features(args: argparse.Namespace) -> None:
    import pandas as pd

    from .features.builder import run_features

    res = run_features()
    if isinstance(res, pd.DataFrame):
        res = {"rows": len(res), "columns": res.shape[1],
               "first_date": str(res["match_date"].min()), "last_date": str(res["match_date"].max())}
    _print(res)


def _model_a_oos(args: argparse.Namespace) -> None:
    from .model_a.pipeline import run_model_a_oos

    # Ara sonuçlar artifacts/model_a_cache altında önbelleğe alınır; süre bütçesi verilirse parça parça ilerler.
    while True:
        res = run_model_a_oos(time_budget=args.time_budget)
        if res.get("status") != "partial" or not args.time_budget:
            break
        print("… kısmi ilerleme kaydedildi, devam ediliyor", flush=True)
    _print(_short(res))


def _odds_research(args: argparse.Namespace) -> None:
    from .odds.pipeline import run_research_cli

    for m in _modes(args.modes):
        res = run_research_cli(mode=m)
        _print({"mode": m, "summary": _short(res)})


def _odds_oos(args: argparse.Namespace) -> None:
    from .odds.pipeline import run_odds_oos

    for m in _modes(args.modes):
        _print({"mode": m, "result": _short(run_odds_oos(mode=m))})


def _model_b_backtest(args: argparse.Namespace) -> None:
    from .config import get_settings
    from .db.engine import get_engine
    from .model_b.pipeline import run_backtest

    modes = _modes(args.modes) if getattr(args, "modes", None) else None
    summary = run_backtest(n_boot=args.n_boot, leagues=_csv(getattr(args, "leagues", None)), modes=modes,
                           engine=get_engine(get_settings().database_url))
    _print({"conclusion": summary.get("conclusion"), "run_id": summary.get("run_id")})


def _goal_eval(args: argparse.Namespace) -> None:
    from .model_b.pipeline import run_goal_eval

    res = run_goal_eval(n_boot=args.n_boot, modes=_modes(args.modes) if getattr(args, "modes", None) else None)
    _print([{"mode": g["mode"], "n": g["n"], "period": g["period"],
             "logloss": {m["market"]: {x["model"]: round(x["logloss"], 5) for x in m["models"]} for m in g["markets"]}}
            for g in res])


def _train_live(args: argparse.Namespace) -> None:
    from .model_a.pipeline import run_model_a_live
    from .model_b.pipeline import fit_live as fit_b
    from .odds.pipeline import run_odds_live

    modes = _modes(args.modes)
    out: dict[str, Any] = {"model_a": _short(run_model_a_live())}
    for m in modes:
        out[f"odds_{m}"] = _short(run_odds_live(mode=m))
    out["model_b"] = _short(fit_b(modes=modes))
    from .service import analysis

    analysis.reset_cache()
    _print(out)


def _analyze(args: argparse.Namespace) -> None:
    from .service import analysis

    try:
        res = analysis.analyze(args.match_id, mode=args.mode)
    except (analysis.MatchNotFound, analysis.AnalysisUnavailable) as e:
        print(f"Analiz üretilemedi: {e}", file=sys.stderr)
        raise SystemExit(2) from None
    if args.full:
        _print(res)
        return
    a, b = res["model_a"], res.get("model_b")
    _print({
        "match": res["match"],
        "model_a": a and {"probs": a["probs"], "markets": a.get("markets"), "top_scores": a.get("top_scores", [])[:3]},
        "model_b": b and {"probs": b["probs"], "markets": b.get("markets"),
                          "sources": b.get("sources"), "similar_k": (b.get("similar") or {}).get("k")},
        "model_b_unavailable_reason": res.get("model_b_unavailable_reason"),
        "comparison": res.get("comparison"),
        "data_quality": {k: res["data_quality"][k] for k in ("score", "level")},
    })


def _export_snapshot(args: argparse.Namespace) -> None:
    from .service.snapshot import SnapshotError, export

    modes = tuple(_modes(args.modes)) if args.modes else ("early", "closing")
    try:
        st = export(Path(args.out), played_per_league=args.played, modes=modes, leagues=_csv(args.leagues),
                    played_analyses=args.played_analyses, force=bool(getattr(args, "force", False)))
    except SnapshotError as e:
        print(f"Anlık görüntü yazılmadı: {e}", file=sys.stderr)
        raise SystemExit(2) from None
    _print({"out": str(Path(args.out).resolve()), "leagues": st["leagues"], "analyses": st["analyses"],
            "failed": len(st["failed"]), "failed_examples": st["failed"][:5]})


# ---------------------------------------------------------------- günlük güncelleme / veri paketi
# Bunlardan biri eksikse günlük hat örneklem dışı katmanları da yeniden üretir (tam hat). model_a_wf.parquet
# model-a-oos ile birlikte yazılır ve canlı Model A eğitimi (train-live) için zorunludur.
BACKTEST_ARTIFACTS = ("model_a_oos.parquet", "model_a_wf.parquet", "research_early.json", "research_closing.json",
                      "odds_oos_early.parquet", "odds_oos_closing.parquet", "model_b_oos_early.parquet",
                      "model_b_oos_closing.parquet", "backtest.json")


# Tam hat kaydı: yalnızca tam hat (model-a-oos → odds-research → odds-oos → model-b-backtest) BAŞARIYLA bitince
# yazılır. daily-update kayıt yoksa, `--full-max-age-days`'ten eskiyse ya da örneklem dışı çıktıları üreten kod
# (aşağıdaki paketler) değiştiyse tam hattı kendiliğinden çalıştırır.
FULL_RUN_STAMP = "full_run.json"
FULL_RUN_CODE_DIRS = ("features", "model_a", "model_b", "odds", "backtest")
DEFAULT_FULL_MAX_AGE_DAYS = 6.5
_STAMP_TIME_FMT = "%Y-%m-%dT%H:%M:%SZ"


def model_code_fingerprint(root: Path | None = None) -> str:
    """sha256: futbol_analiz/{features,model_a,model_b,odds,backtest} altındaki .py dosyalarının göreli yolları
    (sıralı) ve içerikleri. Yol ve içerik uzunluk önekiyle yazılır (sınırlar karışamaz)."""
    root = root or Path(__file__).resolve().parent
    files = sorted((p.relative_to(root).as_posix(), p) for d in FULL_RUN_CODE_DIRS for p in (root / d).rglob("*.py")
                   if p.is_file())
    h = hashlib.sha256()
    for rel, p in files:
        data = p.read_bytes()
        name = rel.encode("utf-8")
        h.update(len(name).to_bytes(8, "big") + name + len(data).to_bytes(8, "big") + data)
    return h.hexdigest()


def write_full_run_stamp(art: Path, now: datetime | None = None) -> dict[str, Any]:
    """Tam hat kaydını atomik yazar (geçici dosya + os.replace) ve içeriğini döndürür."""
    from . import __version__
    from .fsutil import write_text_atomic

    stamp = {"completed_at": (now or datetime.now(timezone.utc)).astimezone(timezone.utc).strftime(_STAMP_TIME_FMT),
             "code_fingerprint": model_code_fingerprint(), "version": __version__}
    write_text_atomic(art / FULL_RUN_STAMP, json.dumps(stamp, ensure_ascii=False, indent=1) + "\n")
    return stamp


def full_run_reasons(art: Path, max_age_days: float, now: datetime | None = None) -> list[str]:
    """Tam hat kaydına göre tam hat gerekçeleri (boş liste: kayıt güncel)."""
    p = art / FULL_RUN_STAMP
    if not p.exists():
        return ["tam hat kaydı yok"]
    try:
        st = json.loads(p.read_text(encoding="utf-8"))
        done = datetime.strptime(st["completed_at"], _STAMP_TIME_FMT).replace(tzinfo=timezone.utc)
        code = st["code_fingerprint"]
        if not isinstance(code, str):
            raise TypeError(code)
    except (OSError, ValueError, KeyError, TypeError):
        return ["tam hat kaydı okunamadı"]
    out = []
    age = ((now or datetime.now(timezone.utc)) - done).total_seconds() / 86400
    if age > max_age_days:
        out.append(f"son tam hat {age:.1f} gün önce ({st['completed_at']}; sınır {max_age_days:g} gün)")
    if code != model_code_fingerprint():
        out.append("model kodu değişti")
    return out


def _bundle_fail(e: object) -> NoReturn:
    print(f"Veri paketi yazılmadı: {e}", file=sys.stderr)
    raise SystemExit(2) from None


def _pack_bundle(args: argparse.Namespace) -> None:
    from .bundle import BundleError, _pack, load_app_json

    t = time.time()
    try:
        app = load_app_json(args.app_json) if args.app_json else None
        manifest, rep = _pack(args.snapshot, args.out, keep=args.keep, min_app_version=args.min_app_version,
                              pipeline=args.pipeline, app=app, force=args.force)
    except BundleError as e:
        _bundle_fail(e)
    _print({"publish_dir": str(Path(args.out).resolve()), "version": manifest["version"],
            "generated_at": manifest["generated_at"], "data_cutoff": manifest["data_cutoff"],
            "pipeline": manifest["pipeline"], "bundle": manifest["bundle"], "app": manifest["app"],
            "previous_version": rep["previous_version"], "unchanged": rep["unchanged"], "pruned": rep["pruned"],
            "bundles": rep["bundles"], "seconds": round(time.time() - t, 1)})


def _db_has_matches() -> bool:
    """Veritabanında en az bir maç var mı (ucuz EXISTS sorgusu; boşsa günlük hat ilk kurulum indirmesi yapar)."""
    from sqlalchemy import text

    from .db.engine import get_engine

    with get_engine().connect() as conn:
        return bool(conn.execute(text("SELECT EXISTS (SELECT 1 FROM matches)")).scalar())


def _cache_features(tune: bool) -> None:
    from .features.builder import cache_features

    info = cache_features(tune=tune)
    print(f"Özellikler: {info.get('n_rows')} satır ({info.get('total_seconds', 0):.0f} sn"
          + ("; Elo parametreleri ayarlandı)" if tune else ")"), flush=True)


def _daily_update(args: argparse.Namespace) -> None:
    """Günlük güncelleme hattı (CI). Her adım zamanlanır; herhangi bir hata sıfırdan farklı çıkış kodu verir
    (geçersiz paket/yayın dizini: 2). Yayındaki veri yalnızca son adımda, paket hazır olunca değişir."""
    from .bundle import BundleError, _guard_publish_dir, _pack, check_semver, load_app_json, read_manifest
    from .config import get_settings
    from .service.snapshot import SnapshotError, _guard_out_dir

    def fail(e: BundleError) -> NoReturn:
        msg = str(e)
        if "--force" in msg:  # bundle.py iletileri pack-bundle'a göredir; daily-update'te --force yok
            msg += (" (daily-update --force kabul etmez: yayın dizinini düzeltin ya da gerekirse "
                    "`pack-bundle --force` ile elle yayımlayın.)")
        _bundle_fail(msg)

    t0 = time.time()
    snap, pub = Path(args.snapshot_out).resolve(), Path(args.publish_dir).resolve()
    # Saatler süren hesaplamadan önce ucuz denetimler: yanlış dizin, bozuk --app-json, geçersiz sürüm
    try:
        # export-snapshot adımı force=True ile çalışır; korunan dizinler (proje/depo kökü, ev dizini, kök, çalışma
        # dizini) saatler sonra değil, şimdi reddedilsin.
        _guard_out_dir(snap, True)
    except SnapshotError as e:
        print(f"Anlık görüntü yazılmadı: {e}", file=sys.stderr)
        raise SystemExit(2) from None
    try:
        if snap == pub or snap in pub.parents or pub in snap.parents:
            raise BundleError("--snapshot-out ve --publish-dir ayrı dizinler olmalı (biri diğerinin içinde olamaz).")
        if args.keep < 1:
            raise BundleError("--keep en az 1 olmalı.")
        check_semver(args.min_app_version)
        if not args.full_max_age_days > 0:
            raise BundleError("--full-max-age-days sıfırdan büyük olmalı.")
        app = load_app_json(args.app_json) if args.app_json else None
        _guard_publish_dir(pub, False)
        read_manifest(pub)
    except BundleError as e:
        fail(e)

    done: list[dict[str, Any]] = []

    def run(name: str, fn: Callable[..., Any], *a: Any, **kw: Any) -> Any:
        t = time.time()
        print(f"==> {name}", flush=True)
        try:
            res = fn(*a, **kw)
        except BaseException:
            print(f"!! {name} başarısız ({time.time() - t:.0f} sn)", file=sys.stderr, flush=True)
            raise
        dt = time.time() - t
        done.append({"step": name, "seconds": round(dt, 1)})
        print(f"<== {name} ({dt:.0f} sn)", flush=True)
        return res

    ns = argparse.Namespace(leagues=None, first_year=None, no_extra=False, no_fixtures=False,
                            max_age_min=args.max_age_min, modes=None, n_boot=args.n_boot, time_budget=None,
                            out=str(snap), played=30, played_analyses=10, force=True)
    run("init-db", _init_db, ns)
    bootstrap = not _db_has_matches()
    if bootstrap:  # boş veritabanı: tüm ligler, varsayılan ilk sezon, ek ligler ve fikstürler
        run("ingest", _ingest, ns)
    elif not args.skip_collect:
        run("collect-odds", _collect_odds, ns)
    art = get_settings().artifacts_dir
    run("features", _cache_features, not (art / "elo_params.json").exists())
    missing = [n for n in BACKTEST_ARTIFACTS if not (art / n).exists()]
    # İlk kurulum indirmesinden sonra maç kimlikleri yenidir: eski örneklem dışı dosyalar kullanılamaz. Tam hat
    # kaydı yoksa/eskiyse ya da örneklem dışı çıktıları üreten kod değiştiyse de tam hat çalışır (CI'daki Pazartesi
    # kuralı kaçsa bile örneklem dışı katmanlar en çok ~bir hafta eski kalır; sezon geçişini de bu yeniden hesap alır).
    reasons = (["--full"] if args.full else []) + (["ilk kurulum (boş veritabanı)"] if bootstrap else []) \
        + ([f"eksik dosya: {', '.join(missing)}"] if missing else []) \
        + full_run_reasons(art, args.full_max_age_days)
    stamp = None
    if reasons:
        print(f"Tam hat çalışacak: {'; '.join(reasons)}", flush=True)
        for name, fn in (("model-a-oos", _model_a_oos), ("odds-research", _odds_research), ("odds-oos", _odds_oos),
                         ("model-b-backtest", _model_b_backtest)):
            run(name, fn, ns)
        # Yalnızca dört adımın hepsi başarıyla bitince (bir adım hata verirse buraya gelinmez, eski kayıt kalır ve
        # sonraki çalıştırma tam hattı yeniden dener).
        stamp = write_full_run_stamp(art)
    run("train-live", _train_live, ns)
    run("export-snapshot", _export_snapshot, ns)
    try:
        manifest, rep = run("pack-bundle", _pack, snap, pub, keep=args.keep, min_app_version=args.min_app_version,
                            pipeline="full" if reasons else "daily", app=app)
    except BundleError as e:
        fail(e)
    if stamp is None and (art / FULL_RUN_STAMP).exists():
        try:
            stamp = json.loads((art / FULL_RUN_STAMP).read_text(encoding="utf-8"))
        except (OSError, ValueError):
            stamp = None
    _print({"pipeline": manifest["pipeline"], "full_reasons": reasons, "bootstrap": bootstrap,
            "full_run_completed_at": stamp.get("completed_at") if isinstance(stamp, dict) else None,
            "steps": done, "seconds": round(time.time() - t0, 1), "manifest_version": manifest["version"],
            "generated_at": manifest["generated_at"], "data_cutoff": manifest["data_cutoff"],
            "bundle_size": manifest["bundle"]["size"], "bundle_files": manifest["bundle"]["files"],
            "bundle_sha256": manifest["bundle"]["sha256"], "snapshot_stats": manifest["snapshot_stats"],
            "publish_dir": str(pub), "snapshot_out": str(snap), "previous_version": rep["previous_version"],
            "pruned": rep["pruned"]})


def _serve(args: argparse.Namespace) -> None:
    import uvicorn

    uvicorn.run("futbol_analiz.api.app:app", host=args.host, port=args.port, reload=False)


def _short(x: Any, limit: int = 40) -> Any:
    """Uzun sonuçları terminal için kısalt (tam sonuç artifacts/ altındaki dosyalardadır)."""
    if isinstance(x, dict):
        return {k: _short(v, limit) for k, v in list(x.items())[:limit]}
    if isinstance(x, list):
        return [_short(v, limit) for v in x[:8]] + ([f"... (+{len(x) - 8})"] if len(x) > 8 else [])
    return x


def _run_all(args: argparse.Namespace) -> None:
    steps: list[tuple[str, Callable[[argparse.Namespace], None]]] = [("init-db", _init_db)]
    if not args.skip_ingest:
        steps.append(("ingest", _ingest))
    steps += [("features", _features), ("model-a-oos", _model_a_oos), ("odds-research", _odds_research),
              ("odds-oos", _odds_oos), ("model-b-backtest", _model_b_backtest), ("train-live", _train_live)]
    if args.snapshot:
        steps.append(("export-snapshot", _export_snapshot))
    ns = argparse.Namespace(leagues=args.leagues, first_year=args.first_year, no_extra=args.no_extra,
                            no_fixtures=False, modes=args.modes, n_boot=args.n_boot, out=args.snapshot,
                            played=30, played_analyses=10, time_budget=None, force=False)
    # --leagues yalnızca veri toplama (ingest) ve anlık görüntüye uygulanır. Özellik, Model A, oran motoru ve
    # canlı birleştirici veritabanındaki TÜM liglerle çalışır; geriye dönük test de aynı kapsamda kalmalı ki
    # raporlanan sonuç canlı modeli temsil etsin.
    ns_bt = argparse.Namespace(**{**vars(ns), "leagues": None})
    for name, fn in steps:
        t = time.time()
        print(f"==> {name}", flush=True)
        fn(ns_bt if name == "model-b-backtest" else ns)
        print(f"<== {name} ({time.time() - t:.0f} sn)", flush=True)
        if name == "model-b-backtest" and set(_modes(args.modes)) == set(MODES):
            # Tam hat (iki mod) başarıyla bitti: sonraki daily-update bunu yeniden hesaplamaz (GUNCELLEME.md §2)
            from .config import get_settings

            write_full_run_stamp(get_settings().artifacts_dir)


# ---------------------------------------------------------------- ayrıştırıcı
def build_parser() -> argparse.ArgumentParser:
    from .bundle import DEFAULT_MIN_APP_VERSION

    p = argparse.ArgumentParser(prog="futbol_analiz", description="Çift Modelli Futbol Analiz Sistemi")
    p.add_argument("-v", "--verbose", action="store_true", help="Ayrıntılı günlük (INFO düzeyi)")
    sub = p.add_subparsers(dest="cmd", required=True)
    common = argparse.ArgumentParser(add_help=False)
    common.add_argument("-v", "--verbose", action="store_true", default=argparse.SUPPRESS,
                        help="Ayrıntılı günlük (INFO düzeyi); alt komuttan önce ya da sonra yazılabilir")

    def add(name: str, fn: Callable, help: str) -> argparse.ArgumentParser:
        sp = sub.add_parser(name, help=help, description=help, parents=[common])
        sp.set_defaults(fn=fn)
        return sp

    LG = "Virgülle lig kodları (ör. E0,T1); verilmezse tüm ligler"
    MD = "Virgülle analiz modları: early,closing (varsayılan: ikisi de)"

    add("init-db", _init_db, "Tabloları oluştur")
    sp = add("ingest", _ingest, "football-data.co.uk geçmiş + güncel sezon + fikstür verisini indir ve yükle")
    sp.add_argument("--leagues", help=LG)
    sp.add_argument("--first-year", type=int, default=None, help="İlk sezonun başlangıç yılı (ör. 2005)")
    sp.add_argument("--no-extra", action="store_true", help="Ek ligleri (yalnızca sonuç + kapanış oranı) atla")
    sp.add_argument("--no-fixtures", action="store_true", help="Gelecek maç fikstür dosyalarını atla")
    sp = add("collect-odds", _collect_odds,
             "Güncel sezon ve fikstür oranlarını topla (zaman damgalı anlık kayıtlar). Yalnızca oran yazar; "
             "yeni fikstürlerin analizi için `refresh` gerekir")
    sp.add_argument("--leagues", help=LG)
    sp.add_argument("--max-age-min", type=int, default=30, help="Önbellek yaşı (dakika)")
    sp = add("refresh", _refresh, "Gelecek maçlar için hızlı yenileme: oran topla → özellikler → canlı oran profilleri "
             "(cron ile ör. 3 saatte bir)")
    sp.add_argument("--leagues", help=LG)
    sp.add_argument("--max-age-min", type=int, default=30, help="İndirme önbelleği yaşı (dakika)")
    sp.add_argument("--skip-collect", action="store_true", help="Oran toplamayı atla, yalnızca yeniden üret")
    sp = add("collect-api-football", _collect_api_football,
             "API-Football: sakatlık, kadro, oran (hesap etkinse)")
    sp.add_argument("--days", type=int, default=3, help="Bugünden itibaren kaç günlük fikstür")
    sp.add_argument("--leagues", help=LG)
    add("collect-weather", _collect_weather, "Open-Meteo hava durumu (FA_OPEN_METEO=1 ve stadyum dosyası gerekir)")
    sp = add("import-xg", _import_xg, "Lisanslı gerçek xG CSV içe aktar (league_code,date,home,away,home_xg,away_xg)")
    sp.add_argument("path")
    sp = add("import-venues", _import_venues, "Stadyum koordinatları CSV (country,team,stadium,latitude,longitude)")
    sp.add_argument("path")

    add("features", _features, "Zaman içinde nokta özellik tablosunu üret")
    sp = add("model-a-oos", _model_a_oos, "Model A walk-forward örneklem dışı tahminleri")
    sp.add_argument("--time-budget", type=float, default=None, help="Saniye; aşılırsa önbellekten devam eder")
    sp = add("odds-research", _odds_research, "Tarihsel Oran Araştırma Motoru: B1–B9 + örüntü keşfi/doğrulama")
    sp.add_argument("--modes", help=MD)
    sp = add("odds-oos", _odds_oos, "Piyasa / benzer maç / örüntü kaynaklarının örneklem dışı tahminleri")
    sp.add_argument("--modes", help=MD)
    sp = add("model-b-backtest", _model_b_backtest, "Model A / Model B / piyasa referansı karşılaştırmalı geriye dönük test")
    sp.add_argument("--n-boot", type=int, default=1000, help="Blok bootstrap tekrar sayısı")
    sp.add_argument("--leagues", help="Yalnızca deney için: testi bu liglere daralt (canlı birleştirici yine tüm "
                                      "liglerle eğitilir; varsayılan: tüm ligler)")
    sp.add_argument("--modes", help=MD + "; verilmeyen modların önceki sonuçları korunur")
    sp = add("goal-eval", _goal_eval, "Alt/Üst 1.5–3.5 ve kesin skor olasılıklarının örneklem dışı değerlendirmesi "
                                      "(mevcut OOS dosyalarından; model-b-backtest bunu zaten içerir)")
    sp.add_argument("--n-boot", type=int, default=1000, help="Blok bootstrap tekrar sayısı")
    sp.add_argument("--modes", help=MD + "; verilmeyen modların önceki sonuçları korunur")
    sp = add("train-live", _train_live, "Canlı (güncel) Model A, oran motoru ve Model B birleştiricisini eğit")
    sp.add_argument("--modes", help=MD + ". Oran motoru ve Model B birleştiricisi yalnızca bu modlar için "
                                         "yeniden eğitilir; Model A her zaman eğitilir")
    sp = add("analyze", _analyze, "Tek maç analizi (API yanıtının aynısı)")
    sp.add_argument("match_id", type=int, help="Maç kimliği (matches.id)")
    sp.add_argument("--mode", default="early", choices=MODES, help="Analiz modu (varsayılan: early)")
    sp.add_argument("--full", action="store_true", help="Tam JSON yanıtını yazdır")
    sp = add("export-snapshot", _export_snapshot, "Statik anlık görüntü (APK / sunucusuz mod) dışa aktar")
    sp.add_argument("--out", required=True, help="Çıktı dizini (boş, yeni ya da önceki bir anlık görüntü olmalı)")
    sp.add_argument("--force", action="store_true",
                    help="Önceki anlık görüntü olmayan dolu bir dizinin içeriğini de değiştir (proje kökü vb. asla)")
    sp.add_argument("--played", type=int, default=30, help="Lig başına listelenecek son oynanmış maç sayısı")
    sp.add_argument("--played-analyses", type=int, default=10,
                    help="Lig başına analizi eklenecek oynanmış maç sayısı: Model A örneklem dışı tahmini olan "
                         "en son maçlar")
    sp.add_argument("--modes", help="Gelecek maçlar için modlar (varsayılan: early,closing; early zorunlu)")
    sp.add_argument("--leagues", help=LG)
    sp = add("pack-bundle", _pack_bundle,
             "Anlık görüntüyü günlük veri paketine dönüştür: bundles/fa-<DAMGA>.tar.gz + manifest.json + README.md "
             "(uygulamanın kendini güncellemesi için)")
    sp.add_argument("--snapshot", required=True, help="export-snapshot çıktı dizini")
    sp.add_argument("--out", required=True, help="Yayın dizini (futbol-analiz-veri dalının içeriği)")
    sp.add_argument("--keep", type=int, default=2, help="bundles/ altında tutulacak paket sayısı (geçerli dahil)")
    sp.add_argument("--min-app-version", default=DEFAULT_MIN_APP_VERSION,
                    help="Bu paketi okuyabilen en eski uygulama sürümü (X.Y.Z)")
    sp.add_argument("--pipeline", default="daily", choices=("daily", "full"),
                    help="Paketi üreten hat: daily (günlük) ya da full (örneklem dışı katmanlar dahil tam hat)")
    sp.add_argument("--app-json", help="manifest.app nesnesini (ya da null) içeren JSON dosyası: en yeni APK bilgisi")
    sp.add_argument("--force", action="store_true",
                    help="Bayatlık korumasını atla (yayındakinden eski veriyi bilerek yayımla) ve manifesti olmayan "
                         "dolu dizine yaz")
    sp = add("daily-update", _daily_update,
             "Günlük güncelleme hattı: veri → özellikler → (gerekirse örneklem dışı katmanlar) → canlı modeller → "
             "anlık görüntü → veri paketi")
    sp.add_argument("--snapshot-out", required=True, help="Anlık görüntünün yazılacağı dizin")
    sp.add_argument("--publish-dir", required=True, help="Yayın dizini (manifest.json, bundles/, README.md)")
    sp.add_argument("--full", action="store_true",
                    help="Örneklem dışı katmanları da yeniden hesapla (model-a-oos → odds-research → odds-oos → "
                         "model-b-backtest); dosyalardan biri eksikse, veritabanı boşsa, tam hat kaydı "
                         "(artifacts/full_run.json) yoksa ya da eskiyse veya model kodu değiştiyse kendiliğinden "
                         "yapılır")
    sp.add_argument("--full-max-age-days", type=float, default=DEFAULT_FULL_MAX_AGE_DAYS,
                    help="Son başarılı tam hat bundan eskiyse (gün) tam hat kendiliğinden çalışır "
                         f"(varsayılan {DEFAULT_FULL_MAX_AGE_DAYS:g})")
    sp.add_argument("--skip-collect", action="store_true",
                    help="Oran/sonuç toplamayı atla (veritabanı boşsa ilk kurulum indirmesi yine yapılır)")
    sp.add_argument("--max-age-min", type=int, default=30, help="İndirme önbelleği yaşı (dakika)")
    sp.add_argument("--min-app-version", default=DEFAULT_MIN_APP_VERSION,
                    help="Bu paketi okuyabilen en eski uygulama sürümü (X.Y.Z)")
    sp.add_argument("--app-json", help="manifest.app nesnesini (ya da null) içeren JSON dosyası")
    sp.add_argument("--n-boot", type=int, default=1000, help="Blok bootstrap tekrar sayısı (tam hatta)")
    sp.add_argument("--keep", type=int, default=2, help="bundles/ altında tutulacak paket sayısı (geçerli dahil)")
    sp = add("serve", _serve, "FastAPI sunucusunu başlat")
    sp.add_argument("--host", default="0.0.0.0", help="Dinlenecek adres")
    sp.add_argument("--port", type=int, default=8000, help="Port")
    sp = add("run-all", _run_all, "Tüm hat: veri → özellikler → Model A → oran motoru → Model B testi → canlı modeller")
    sp.add_argument("--leagues", help="Yalnızca veri toplama ve anlık görüntü için lig kodları; modeller ve geriye "
                                      "dönük test veritabanındaki tüm liglerle çalışır")
    sp.add_argument("--first-year", type=int, default=None, help="İlk sezonun başlangıç yılı (ör. 2005)")
    sp.add_argument("--no-extra", action="store_true", help="Ek ligleri atla")
    sp.add_argument("--skip-ingest", action="store_true", help="Veri toplama adımını atla")
    sp.add_argument("--modes", help=MD)
    sp.add_argument("--n-boot", type=int, default=1000, help="Blok bootstrap tekrar sayısı")
    sp.add_argument("--snapshot", help="Sonunda anlık görüntüyü bu dizine yaz")
    return p


def main(argv: list[str] | None = None) -> None:
    p = build_parser()
    args = p.parse_args(argv)
    logging.basicConfig(level=logging.INFO if args.verbose else logging.WARNING,
                        format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    args.fn(args)


if __name__ == "__main__":
    main(sys.argv[1:])
