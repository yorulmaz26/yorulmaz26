"""Günlük veri paketi (biçim 1): anlık görüntü dizini → `bundles/fa-<DAMGA>.tar.gz` + `manifest.json` + `README.md`.

Uygulama (APK) gömülü anlık görüntüyü her gün kendiliğinden günceller: yayın dizinindeki `manifest.json`ı okur,
daha yeni bir paket varsa indirir, boyut + SHA-256 ile doğrular, açar ve kullanır (docs/GUNCELLEME.md).

Paket biçimi (değişmez sözleşme):
* gzip ile sıkıştırılmış POSIX **ustar** tar; yalnızca düzenli dosya kayıtları (dizin kaydı yok), yola göre sıralı,
  kip 0o644, uid/gid 0, kullanıcı/grup adı boş, mtime = `meta.generated_at` (epoch saniye); gzip başlığında
  mtime 0 ve dosya adı yok. Aynı anlık görüntü dizini → bayt bayt aynı paket (deterministik).
* Kayıt adları anlık görüntü dizinine göre göreli POSIX yollarıdır (`meta.json`, `leagues.json`,
  `matches/<LİG>.json`, `analysis/<id>.json`, `analysis/<id>-closing.json` …); yalnızca ASCII, en çok 100 bayt.
  Sembolik bağ, düzenli olmayan dosya ya da tanınmayan ad paketlenmez: paketleme hatayla durur.
* `manifest.json`daki `bundle.uncompressed_size`, gzip açıldıktan sonraki tar akışının bayt sayısıdır (kayıt
  başlıkları ve dolgu dahil); `bundle.files` tar kayıt sayısıdır.

Bu modüldeki fonksiyonlar saftır: veritabanına ya da ağa erişmez, yalnızca verilen dizinleri okur/yazar.
"""
from __future__ import annotations

import gzip
import hashlib
import json
import logging
import os
import re
import stat
import tarfile
from datetime import date, datetime, timezone
from pathlib import Path
from typing import Any

from .fsutil import atomic_path, write_text_atomic

log = logging.getLogger(__name__)

FORMAT = 1
KIND = "futbol-analiz-veri"
PIPELINES = ("daily", "full")
DEFAULT_MIN_APP_VERSION = "0.2.0"
# Uygulamanın varsayılan manifest adresi (frontend: NEXT_PUBLIC_UPDATE_URL verilmezse bu kullanılır).
DEFAULT_MANIFEST_URL = "https://raw.githubusercontent.com/yorulmaz26/yorulmaz26/futbol-analiz-veri/manifest.json"

_TOP_LEVEL = frozenset({"meta.json", "leagues.json", "data-quality.json", "backtest.json", "research.json",
                        "research-closing.json"})
_SUB_RE = re.compile(r"(?:matches|teams)/[A-Z0-9]{1,8}\.json|analysis/[0-9]{1,12}(?:-closing)?\.json")
_BUNDLE_RE = re.compile(r"fa-([0-9]{8}T[0-9]{6}Z)\.tar\.gz")
_STAMP_RE = re.compile(r"[0-9]{8}T[0-9]{6}Z")
_SEMVER_RE = re.compile(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)")
_SHA_RE = re.compile(r"[0-9a-f]{64}")
_MAX_NAME = 100  # ustar `name` alanı (önek alanı kullanılmaz)


class BundleError(ValueError):
    """Veri paketi üretilemedi: anlık görüntü geçersiz, yayın dizini güvensiz ya da yayındaki veri daha yeni."""


# --------------------------------------------------------------------------- zaman damgaları

def _parse_ts(value: Any, what: str) -> datetime:
    if not isinstance(value, str) or not value.strip():
        raise BundleError(f"{what} boş ya da metin değil: {value!r}")
    try:
        dt = datetime.fromisoformat(value.strip())
    except ValueError:
        raise BundleError(f"{what} ISO 8601 biçiminde değil: {value!r}") from None
    if dt.tzinfo is None:
        raise BundleError(f"{what} saat dilimi içermiyor (UTC, 'Z' bekleniyor): {value!r}")
    return dt.astimezone(timezone.utc)


def _parse_date(value: Any, what: str) -> date | None:
    if value is None:
        return None
    if not isinstance(value, str):
        raise BundleError(f"{what} metin ya da null olmalı: {value!r}")
    try:
        return date.fromisoformat(value[:10])
    except ValueError:
        raise BundleError(f"{what} tarih (YYYY-AA-GG) değil: {value!r}") from None


def stamp_of(generated_at: str) -> str:
    """`meta.generated_at` → paket sürümü: "2026-12-06T15:29:59Z" → "20261206T152959Z" (UTC)."""
    return _parse_ts(generated_at, "generated_at").strftime("%Y%m%dT%H%M%SZ")


def _iso_z(dt: datetime) -> str:
    if dt.tzinfo is None:
        raise BundleError("Zaman saat dilimi içermeli (UTC).")
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


# --------------------------------------------------------------------------- anlık görüntü doğrulama

def _strict_json(data: bytes, rel: str) -> Any:
    """UTF-8 ve standart JSON (NaN/Infinity yok — uygulamadaki JSON.parse bunları kabul etmez)."""
    def _const(x: str) -> Any:
        raise ValueError(f"standart dışı sabit {x}")

    try:
        return json.loads(data.decode("utf-8"), parse_constant=_const)
    except (UnicodeDecodeError, ValueError) as e:
        raise BundleError(f"{rel} geçerli bir UTF-8 JSON dosyası değil: {e}") from None


def _scan(snapshot_dir: Path) -> tuple[dict[str, Any], list[tuple[str, Path]]]:
    """Anlık görüntü dizinini tarar ve doğrular; (meta, [(kayıt adı, dosya yolu)] — ada göre sıralı) döner."""
    root = Path(snapshot_dir)
    if root.is_symlink() or not root.is_dir():
        raise BundleError(f"{root} bir anlık görüntü dizini değil (yok, dizin değil ya da sembolik bağ).")
    entries: list[tuple[str, Path]] = []
    bad: list[str] = []
    for dirpath, dirnames, filenames in os.walk(root, followlinks=False):
        for d in sorted(dirnames):
            p = Path(dirpath) / d
            if p.is_symlink():
                bad.append(f"{p.relative_to(root).as_posix()} (sembolik bağ)")
        for f in sorted(filenames):
            p = Path(dirpath) / f
            rel = p.relative_to(root).as_posix()
            mode = os.lstat(p).st_mode
            if stat.S_ISLNK(mode):
                bad.append(f"{rel} (sembolik bağ)")
            elif not stat.S_ISREG(mode):
                bad.append(f"{rel} (düzenli dosya değil)")
            elif not rel.isascii() or len(rel.encode("ascii")) > _MAX_NAME:
                bad.append(f"{rel!r} (ASCII olmayan ya da {_MAX_NAME} bayttan uzun ad)")
            elif rel not in _TOP_LEVEL and not _SUB_RE.fullmatch(rel):
                bad.append(f"{rel} (tanınmayan dosya adı)")
            else:
                entries.append((rel, p))
    if bad:
        more = f" (+{len(bad) - 10} tane daha)" if len(bad) > 10 else ""
        raise BundleError("Anlık görüntüde paketlenemeyecek girdiler var: " + "; ".join(bad[:10]) + more)
    entries.sort(key=lambda x: x[0])
    names = {rel for rel, _ in entries}
    for req in ("meta.json", "leagues.json"):
        if req not in names:
            raise BundleError(f"{root} içinde {req} yok; bu bir export-snapshot çıktısı değil.")

    parsed: dict[str, Any] = {}
    for rel, p in entries:
        obj = _strict_json(p.read_bytes(), rel)
        if rel in ("meta.json", "leagues.json"):
            parsed[rel] = obj
    meta, leagues = parsed["meta.json"], parsed["leagues.json"]
    if not isinstance(meta, dict):
        raise BundleError("meta.json bir JSON nesnesi değil.")
    if meta.get("data_mode") != "snapshot":
        raise BundleError(f"meta.json data_mode='snapshot' olmalı (bulunan: {meta.get('data_mode')!r}).")
    stamp_of(meta.get("generated_at"))  # boş/geçersiz generated_at → BundleError
    _parse_date(meta.get("data_cutoff"), "meta.json data_cutoff")
    if meta.get("models_trained_at") is not None:
        _parse_ts(meta.get("models_trained_at"), "meta.json models_trained_at")
    if not isinstance(leagues, list) or not leagues:
        raise BundleError("leagues.json boş olmayan bir JSON dizisi olmalı.")
    codes = [lg.get("code") if isinstance(lg, dict) else None for lg in leagues]
    if not all(isinstance(c, str) and c for c in codes):
        raise BundleError("leagues.json içindeki her lig bir nesne olmalı ve 'code' alanı içermeli.")
    missing = [f"{d}/{c}.json" for c in codes for d in ("matches", "teams") if f"{d}/{c}.json" not in names]
    if missing:
        raise BundleError("leagues.json'daki ligler için liste dosyaları eksik: " + ", ".join(missing[:10]))
    st = meta.get("snapshot_stats")
    n_analysis = sum(1 for rel in names if rel.startswith("analysis/"))
    if isinstance(st, dict) and isinstance(st.get("analyses"), int) and st["analyses"] != n_analysis:
        raise BundleError(f"meta.json snapshot_stats.analyses={st['analyses']} ama analysis/ altında {n_analysis} "
                          "dosya var; anlık görüntü eksik ya da karışık kopyalanmış.")
    return meta, entries


def validate_snapshot(snapshot_dir: str | os.PathLike) -> dict[str, Any]:
    """Anlık görüntü dizinini doğrular ve `meta.json` içeriğini döner; sorun varsa BundleError."""
    return _scan(Path(snapshot_dir))[0]


# --------------------------------------------------------------------------- paket yazımı

def write_bundle(snapshot_dir: str | os.PathLike, path: str | os.PathLike, *,
                 _scanned: tuple[dict[str, Any], list[tuple[str, Path]]] | None = None) -> dict[str, Any]:
    """Deterministik `.tar.gz` yazar (önce geçici dosya, sonra yerine koyma) ve
    {"size", "sha256", "files", "uncompressed_size"} döner."""
    meta, entries = _scanned or _scan(Path(snapshot_dir))
    mtime = int(_parse_ts(meta["generated_at"], "generated_at").timestamp())
    path = Path(path)
    with atomic_path(path) as tmp:
        with open(tmp, "wb") as raw:
            # filename="" → gzip başlığına dosya adı yazılmaz; mtime=0 → başlık zamanı sabit
            with gzip.GzipFile(filename="", mode="wb", fileobj=raw, compresslevel=9, mtime=0) as gz:
                with tarfile.open(fileobj=gz, mode="w", format=tarfile.USTAR_FORMAT) as tar:
                    for rel, p in entries:
                        ti = tarfile.TarInfo(rel)
                        ti.size = p.stat().st_size
                        ti.mtime = mtime
                        ti.mode = 0o644
                        ti.uid = ti.gid = 0
                        ti.uname = ti.gname = ""
                        ti.type = tarfile.REGTYPE
                        with open(p, "rb") as f:
                            tar.addfile(ti, f)
                uncompressed = gz.tell()
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return {"size": path.stat().st_size, "sha256": h.hexdigest(), "files": len(entries),
            "uncompressed_size": int(uncompressed)}


# --------------------------------------------------------------------------- manifest

def check_semver(value: Any, what: str = "min_app_version") -> str:
    """"X.Y.Z" sürüm metnini doğrular (uygulama sürüm karşılaştırması bu biçimi bekler)."""
    if not isinstance(value, str) or not _SEMVER_RE.fullmatch(value):
        raise BundleError(f"{what} X.Y.Z biçiminde olmalı: {value!r}")
    return value


def validate_app(app: Any) -> dict[str, Any] | None:
    """`manifest.app` nesnesini doğrular ve sözleşmedeki biçime getirir (null geçerlidir)."""
    if app is None:
        return None
    if not isinstance(app, dict):
        raise BundleError("app bir JSON nesnesi ya da null olmalı.")
    allowed = {"version", "url", "page", "sha256", "published_at"}
    extra = sorted(set(app) - allowed)
    if extra:
        raise BundleError(f"app içinde tanınmayan alan: {', '.join(extra)} "
                          f"(izin verilenler: {', '.join(sorted(allowed))})")
    out: dict[str, Any] = {"version": check_semver(app.get("version"), "app.version")}
    for k, required in (("url", True), ("page", False)):
        v = app.get(k)
        if v is None and not required:
            out[k] = None
            continue
        if not isinstance(v, str) or not v.startswith("https://") or any(c.isspace() for c in v) or len(v) <= 8:
            raise BundleError(f"app.{k} https:// ile başlayan bir adres olmalı: {v!r}")
        out[k] = v
    sha = app.get("sha256")
    if sha is not None and (not isinstance(sha, str) or not _SHA_RE.fullmatch(sha.lower())):
        raise BundleError(f"app.sha256 64 haneli onaltılık değer ya da null olmalı: {sha!r}")
    out["sha256"] = sha.lower() if sha else None
    pub = app.get("published_at")
    out["published_at"] = _iso_z(_parse_ts(pub, "app.published_at")) if pub is not None else None
    return out


def load_app_json(path: str | os.PathLike) -> dict[str, Any] | None:
    """--app-json dosyasını okur: `app` nesnesi ya da `null`."""
    p = Path(path)
    try:
        data = p.read_bytes()
    except OSError as e:
        raise BundleError(f"--app-json okunamadı ({p}): {e.strerror or e}") from None
    return validate_app(_strict_json(data, str(p)))


def build_manifest(meta: dict[str, Any], bundle_info: dict[str, Any], *, bundle_path: str,
                   min_app_version: str = DEFAULT_MIN_APP_VERSION, pipeline: str = "daily",
                   app: dict[str, Any] | None = None, published_at: datetime | str | None = None) -> dict[str, Any]:
    """Sözleşmedeki `manifest.json` nesnesi (alan sırası sabit)."""
    check_semver(min_app_version)
    if pipeline not in PIPELINES:
        raise BundleError(f"pipeline 'daily' ya da 'full' olmalı: {pipeline!r}")
    if published_at is None:
        published_at = datetime.now(timezone.utc)
    if isinstance(published_at, datetime):
        published_at = _iso_z(published_at)
    st = meta.get("snapshot_stats")
    return {
        "format": FORMAT,
        "kind": KIND,
        "version": stamp_of(meta["generated_at"]),
        "generated_at": meta["generated_at"],
        "data_cutoff": meta.get("data_cutoff"),
        "models_trained_at": meta.get("models_trained_at"),
        "snapshot_stats": ({k: st.get(k) for k in ("leagues", "analyses", "n_failed")}
                           if isinstance(st, dict) else None),
        "min_app_version": min_app_version,
        "bundle": {"path": bundle_path, "size": int(bundle_info["size"]), "sha256": bundle_info["sha256"],
                   "files": int(bundle_info["files"]), "uncompressed_size": int(bundle_info["uncompressed_size"])},
        "published_at": published_at,
        "pipeline": pipeline,
        "app": validate_app(app),
    }


def read_manifest(publish_dir: str | os.PathLike) -> dict[str, Any] | None:
    """Yayın dizinindeki mevcut manifest (yoksa None). Okunamıyor ya da başka bir türdeyse BundleError."""
    p = Path(publish_dir) / "manifest.json"
    if not p.exists():
        return None
    try:
        m = json.loads(p.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, ValueError) as e:
        raise BundleError(f"Mevcut {p} okunamadı ({e}); üzerine yazmak için --force kullanın.") from None
    if not isinstance(m, dict) or m.get("kind") != KIND:
        raise BundleError(f"Mevcut {p} bir {KIND} manifesti değil; üzerine yazmak için --force kullanın.")
    return m


# --------------------------------------------------------------------------- yayın dizini

def _guard_publish_dir(out_dir: Path, force: bool) -> None:
    """Kök, ev dizini ve kod ağacı (paket, backend, proje, depo kökü) asla yayın dizini olamaz. Manifesti olmayan
    dolu bir dizine (ör. README.md içeren başka bir dizin) yalnızca force=True ile yazılır."""
    r = out_dir.resolve()
    here = Path(__file__).resolve()
    forbidden = {Path("/").resolve(), Path.home().resolve()}
    forbidden |= {here.parents[i] for i in range(min(len(here.parents), 4))}  # paket, backend, proje, depo kökü
    if r in forbidden:
        raise BundleError(f"Güvenlik: {r} yayın dizini olarak kullanılamaz (kod ağacı, ev dizini ya da kök). "
                          "Ayrı bir dizin verin (ör. ./yayin).")
    if not r.exists():
        return
    if not r.is_dir():
        raise BundleError(f"{r} bir dizin değil.")
    # .git: yayın dalının klonu; bundles/: manifest yazılmadan yarıda kalmış önceki bir paketleme
    content = [p for p in r.iterdir() if p.name not in (".git", "bundles")]
    if content and not (r / "manifest.json").exists() and not force:
        raise BundleError(f"{r} boş değil ve bir yayın dizini değil (manifest.json yok); README.md vb. dosyaların "
                          "üzerine yazılmayacak. Başka bir dizin verin ya da --force kullanın.")


def list_bundles(publish_dir: str | os.PathLike) -> list[str]:
    """`bundles/` altındaki paket dosyaları (yalnızca fa-<DAMGA>.tar.gz), yeniden eskiye."""
    d = Path(publish_dir) / "bundles"
    if not d.is_dir():
        return []
    names = [p.name for p in d.iterdir() if _BUNDLE_RE.fullmatch(p.name) and p.is_file() and not p.is_symlink()]
    return sorted(names, key=lambda n: _BUNDLE_RE.fullmatch(n).group(1), reverse=True)


def prune(publish_dir: str | os.PathLike, current: str, keep: int = 2) -> list[str]:
    """Geçerli paket her zaman ve en yeni `keep-1` eski paket kalır; desene uymayan dosyalara dokunulmaz.
    Silinen dosya adlarını döner."""
    if keep < 1:
        raise BundleError("--keep en az 1 olmalı.")
    others = [n for n in list_bundles(publish_dir) if n != current]
    removed = others[keep - 1:]
    for n in removed:
        (Path(publish_dir) / "bundles" / n).unlink()
        log.info("Eski paket silindi: %s", n)
    return removed


def _fmt_size(n: int) -> str:
    return f"{n / 1e6:.1f} MB".replace(".", ",") if n >= 1e5 else f"{n} bayt"


def render_readme(manifest: dict[str, Any], manifest_url: str = DEFAULT_MANIFEST_URL) -> str:
    """Yayın dalının README.md içeriği (Türkçe; kaynak ve lisans ifadesi db.engine.SOURCES ile aynıdır)."""
    from .db.engine import SOURCES
    from .service.catalog import DISCLAIMER

    fd = next(s for s in SOURCES if s["code"] == "football-data")
    b, st, app = manifest["bundle"], manifest.get("snapshot_stats") or {}, manifest.get("app")
    hat = {"daily": "günlük (`daily`): sonuçlar ve oranlar toplanır, özellikler ve canlı modeller yeniden üretilir; "
                    "örneklem dışı tahminler ve geriye dönük test önceki tam hattan gelir",
           "full": "tam (`full`): örneklem dışı tahminler, oran araştırması ve geriye dönük test de yeniden "
                   "hesaplanır"}[manifest["pipeline"]]
    lines = [
        f"# {KIND}",
        "",
        ("Bu dal, **Çift Modelli Futbol Analiz** uygulamasının günlük veri paketlerini içerir. İçerik otomatik "
         "üretilir (GitHub Actions, `python -m futbol_analiz daily-update`) ve her yayında tek bir commit olarak "
         "yeniden yazılır; geçmiş tutulmaz. Elle düzenlemeyin."),
        "",
        "## İçerik",
        "",
        "| Dosya | Açıklama |",
        "|---|---|",
        "| `manifest.json` | Güncel paketi tanımlar: sürüm, üretim ve veri kesim tarihleri, boyut, SHA-256 |",
        f"| `{b['path']}` | Güncel paket: `export-snapshot` çıktısının (JSON dosyaları) gzip'li ustar tar arşivi |",
        ("| `bundles/fa-*.tar.gz` | Önceki paket(ler): önbellekte eski manifesti tutan istemciler için kısa süre "
         "saklanır |"),
        "| `README.md` | Bu dosya |",
        "",
        "## Güncel paket",
        "",
        f"* Sürüm: `{manifest['version']}`",
        f"* Üretim zamanı (UTC): {manifest['generated_at']}",
        f"* Veri kesim tarihi (son oynanmış maç): {manifest.get('data_cutoff') or 'bilinmiyor'}",
        f"* Modellerin eğitim zamanı (UTC): {manifest.get('models_trained_at') or 'bilinmiyor'}",
        f"* Yayın zamanı (UTC): {manifest['published_at']}",
        f"* Hat türü: {hat}",
    ]
    if st:
        lines.append(f"* Lig: {st.get('leagues')}, analiz dosyası: {st.get('analyses')}, "
                     f"başarısız analiz: {st.get('n_failed')}")
    lines += [
        (f"* Paket: `{b['path']}` — {_fmt_size(b['size'])} ({b['size']} bayt), {b['files']} dosya, açılmış tar "
         f"{_fmt_size(b['uncompressed_size'])}"),
        f"* SHA-256: `{b['sha256']}`",
        f"* Bu paketi okuyabilen en eski uygulama sürümü: {manifest['min_app_version']}",
    ]
    if app:
        lines.append(f"* Yayımlanmış en yeni uygulama (APK): {app['version']} — {app['url']}"
                     + (f" (sürüm sayfası: {app['page']})" if app.get("page") else ""))
    lines += [
        "",
        "## Kullanım",
        "",
        "Uygulama varsayılan olarak şu manifest adresini okur:",
        "",
        f"    {manifest_url}",
        "",
        ("Adres uygulamada **Ayarlar → Güncellemeler** bölümünden değiştirilebilir. `bundle.path` manifest adresine "
         "göre görelidir (`new URL(bundle.path, manifestUrl)`). Uygulama paketi yalnızca `generated_at` mevcut "
         "veriden yeniyse indirir; boyutu ve SHA-256 değerini doğrular, arşivi açar, `meta.json`daki "
         "`generated_at` değerinin manifestle aynı olduğunu denetler ve ancak bundan sonra yeni veriye geçer. "
         "Herhangi bir adım başarısız olursa mevcut veri değişmeden kalır."),
        "",
        "Elle indirip doğrulamak için:",
        "",
        "```sh",
        f"curl -sSLO {manifest_url}",
        f"curl -sSLO {manifest_url.rsplit('/', 1)[0]}/{b['path']}",
        f"echo \"{b['sha256']}  {b['path'].rsplit('/', 1)[-1]}\" | sha256sum -c -",
        f"mkdir veri && tar -xzf {b['path'].rsplit('/', 1)[-1]} -C veri",
        "```",
        "",
        "## Kaynak ve lisans",
        "",
        f"{fd['attribution']} ({fd['url']}). {fd['license_note']}",
        "",
        "Bu dalda ham CSV dosyaları yoktur; yalnızca bunlardan türetilmiş analiz çıktıları (JSON) bulunur.",
        "",
        "## Uyarı",
        "",
        "Bu veriler **olasılık tahminidir, bahis tavsiyesi değildir.** " + DISCLAIMER,
        "",
    ]
    return "\n".join(lines)


# --------------------------------------------------------------------------- paketleme

def _pack(snapshot_dir: str | os.PathLike, out_dir: str | os.PathLike, *, keep: int = 2,
          min_app_version: str = DEFAULT_MIN_APP_VERSION, pipeline: str = "daily",
          app: dict[str, Any] | None = None, force: bool = False,
          now: datetime | None = None) -> tuple[dict[str, Any], dict[str, Any]]:
    out = Path(out_dir)
    if keep < 1:
        raise BundleError("--keep en az 1 olmalı.")
    if pipeline not in PIPELINES:
        raise BundleError(f"pipeline 'daily' ya da 'full' olmalı: {pipeline!r}")
    check_semver(min_app_version)
    app = validate_app(app)
    # İç içe dizinler: paket anlık görüntünün içine yazılır (sonraki paketleme onu reddeder) ya da anlık görüntü
    # yayın dalına karışır. --force ile bile kabul edilmez.
    snap_r, out_r = Path(snapshot_dir).resolve(), out.resolve()
    if snap_r == out_r or snap_r in out_r.parents or out_r in snap_r.parents:
        raise BundleError(f"Anlık görüntü dizini ({snap_r}) ile yayın dizini ({out_r}) ayrı olmalı; biri diğerinin "
                          "içinde olamaz.")
    _guard_publish_dir(out, force)
    scanned = _scan(Path(snapshot_dir))
    meta = scanned[0]

    old: dict[str, Any] | None = None
    try:
        old = read_manifest(out)
    except BundleError:
        if not force:
            raise
    new_gen = _parse_ts(meta["generated_at"], "generated_at")
    if old is not None and not force:
        try:
            old_gen = _parse_ts(old.get("generated_at"), "mevcut manifest generated_at")
            old_cut = _parse_date(old.get("data_cutoff"), "mevcut manifest data_cutoff")
        except BundleError as e:
            raise BundleError(f"{e}; üzerine yazmak için --force kullanın.") from None
        new_cut = _parse_date(meta.get("data_cutoff"), "meta.json data_cutoff")
        if new_gen < old_gen:
            raise BundleError(f"Yayındaki veri daha yeni (yayında generated_at={old.get('generated_at')}, bu anlık "
                              f"görüntü {meta['generated_at']}); eski veri yayımlanmaz. Bilerek geri almak için "
                              "--force.")
        if old_cut and new_cut and new_cut < old_cut:
            raise BundleError(f"Bu anlık görüntünün veri kesim tarihi ({new_cut}) yayındakinden ({old_cut}) eski; "
                              "yayımlanmaz. Bilerek geri almak için --force.")

    stamp = stamp_of(meta["generated_at"])
    rel = f"bundles/fa-{stamp}.tar.gz"
    info = write_bundle(snapshot_dir, out / rel, _scanned=scanned)
    manifest = build_manifest(meta, info, bundle_path=rel, min_app_version=min_app_version, pipeline=pipeline,
                              app=app, published_at=now or datetime.now(timezone.utc))
    same = False
    if old is not None:
        # Aynı anlık görüntü yeniden paketlendiyse (içerik aynı) yayın zamanı da korunur: manifest bayt bayt aynı kalır.
        def strip(m: dict[str, Any]) -> dict[str, Any]:
            return {k: v for k, v in m.items() if k != "published_at"}

        same = strip(old) == strip(manifest)
        if same and isinstance(old.get("published_at"), str):
            manifest["published_at"] = old["published_at"]
    write_text_atomic(out / "manifest.json", json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
    write_text_atomic(out / "README.md", render_readme(manifest))
    removed = prune(out, f"fa-{stamp}.tar.gz", keep)
    report = {"previous_version": (old or {}).get("version"), "unchanged": same, "pruned": removed,
              "bundles": list_bundles(out)}
    return manifest, report


def pack(snapshot_dir: str | os.PathLike, out_dir: str | os.PathLike, keep: int = 2,
         min_app_version: str = DEFAULT_MIN_APP_VERSION, pipeline: str = "daily",
         app: dict[str, Any] | None = None, force: bool = False, now: datetime | None = None) -> dict[str, Any]:
    """Anlık görüntüyü doğrular, paketi yazar, ardından `manifest.json`ı atomik olarak, README.md'yi yeniden yazar
    ve `bundles/` altını budar. Yazılan manifesti döner.

    Bayatlık koruması (force=False): yayında daha yeni `generated_at` ya da (ikisi de doluysa) daha yeni
    `data_cutoff` varsa BundleError. Aynı `generated_at` → aynı paket yeniden yazılır (idempotent)."""
    return _pack(snapshot_dir, out_dir, keep=keep, min_app_version=min_app_version, pipeline=pipeline, app=app,
                 force=force, now=now)[0]
