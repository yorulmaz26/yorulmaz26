"""Günlük veri paketi (futbol_analiz/bundle.py) ve `pack-bundle` komutu — SENTETİK küçük anlık görüntülerle.

Doğrulananlar: sürüm damgası, deterministik ustar tar.gz (aynı dizin → bayt bayt aynı paket; dosya sistemi
zamanlarından ve oluşturma sırasından bağımsız), kayıt biçimi (yalnızca düzenli dosya, sıralı, 0o644, uid/gid 0,
boş kullanıcı adı, mtime = generated_at; gzip başlığında mtime 0 ve dosya adı yok), manifest alanları, README,
bayatlık koruması, aynı sürümün idempotent yeniden yazımı, budama, geçersiz anlık görüntü/app/yayın dizini
reddi ve CLI çıkış kodu 2.
"""
from __future__ import annotations

import gzip
import hashlib
import io
import json
import os
import shutil
import tarfile
from datetime import datetime, timezone
from pathlib import Path

import pytest

from futbol_analiz import bundle as B
from futbol_analiz import cli

GEN = "2026-12-06T15:29:59Z"
NOW = datetime(2026, 12, 6, 16, 0, 0, tzinfo=timezone.utc)
MANIFEST_KEYS = ["format", "kind", "version", "generated_at", "data_cutoff", "models_trained_at", "snapshot_stats",
                 "min_app_version", "bundle", "published_at", "pipeline", "app"]


def _dump(p: Path, obj) -> None:
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(obj, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")


def make_snapshot(d: Path, generated_at: str = GEN, data_cutoff: str | None = "2026-12-04",
                  reverse: bool = False) -> Path:
    """export-snapshot düzeninde küçük bir anlık görüntü (sentetik test girdisi)."""
    files = {
        "meta.json": {"app": "Çift Modelli Futbol Analiz", "version": "0.2.0", "data_mode": "snapshot",
                      "generated_at": generated_at, "data_cutoff": data_cutoff,
                      "models_trained_at": "2026-12-06T15:27:20Z", "sources": [], "disclaimer": "deneme",
                      "snapshot_stats": {"leagues": 2, "analyses": 3, "n_failed": 0}},
        "leagues.json": [{"code": "E0", "name": "Premier Lig"}, {"code": "T1", "name": "Süper Lig"}],
        "data-quality.json": {"leagues": [], "variables": []},
        "backtest.json": {"results": []},
        "matches/E0.json": [{"id": 101, "status": "upcoming", "has_analysis": True}],
        "matches/T1.json": [{"id": 102, "status": "played", "has_analysis": True}],
        "teams/E0.json": [{"id": 1, "name": "Arsenal"}],
        "teams/T1.json": [{"id": 2, "name": "Göztepe"}],
        "analysis/101.json": {"match": {"id": 101}, "mode": "early"},
        "analysis/101-closing.json": {"match": {"id": 101}, "mode": "closing"},
        "analysis/102.json": {"match": {"id": 102}, "mode": "early", "not": "ışık"},
    }
    items = list(files.items())
    for rel, obj in (reversed(items) if reverse else items):
        _dump(d / rel, obj)
    return d


def _files(d: Path) -> list[str]:
    return sorted(p.relative_to(d).as_posix() for p in d.rglob("*") if p.is_file())


def test_stamp_of():
    assert B.stamp_of("2026-12-06T15:29:59Z") == "20261206T152959Z"
    assert B.stamp_of("2026-12-06T18:29:59+03:00") == "20261206T152959Z"  # UTC'ye çevrilir
    for bad in ("", None, "dün", "2026-12-06T15:29:59"):  # saat dilimsiz zaman belirsizdir
        with pytest.raises(B.BundleError):
            B.stamp_of(bad)


def test_bundle_is_deterministic_ustar(tmp_path):
    s1 = make_snapshot(tmp_path / "s1")
    s2 = make_snapshot(tmp_path / "s2", reverse=True)  # farklı oluşturma sırası
    for i, p in enumerate(sorted(s2.rglob("*.json"))):
        os.utime(p, (1_000_000 + i, 1_000_000 + i))     # farklı dosya zamanları
    info1 = B.write_bundle(s1, tmp_path / "a.tar.gz")
    info1b = B.write_bundle(s1, tmp_path / "b.tar.gz")
    info2 = B.write_bundle(s2, tmp_path / "c.tar.gz")
    raw = (tmp_path / "a.tar.gz").read_bytes()
    assert raw == (tmp_path / "b.tar.gz").read_bytes() == (tmp_path / "c.tar.gz").read_bytes()
    assert info1 == info1b == info2
    assert info1["sha256"] == hashlib.sha256(raw).hexdigest() and info1["size"] == len(raw)
    # gzip başlığı: sihirli sayı, FNAME bayrağı yok, mtime 0
    assert raw[:2] == b"\x1f\x8b" and raw[3] & 0x08 == 0 and raw[4:8] == b"\0\0\0\0"
    tar_bytes = gzip.decompress(raw)
    assert info1["uncompressed_size"] == len(tar_bytes)
    assert tar_bytes[257:265] == b"ustar\x0000"  # POSIX ustar
    epoch = int(datetime(2026, 12, 6, 15, 29, 59, tzinfo=timezone.utc).timestamp())
    with tarfile.open(fileobj=io.BytesIO(tar_bytes), mode="r:") as tar:
        members = tar.getmembers()
        names = [m.name for m in members]
        assert names == _files(s1) and names == sorted(names) and info1["files"] == len(names)
        assert "meta.json" in names and "analysis/101-closing.json" in names
        for m in members:
            assert m.isreg() and m.mode == 0o644 and m.uid == 0 and m.gid == 0
            assert m.uname == "" and m.gname == "" and m.mtime == epoch
            assert not m.name.startswith(("/", "./")) and ".." not in m.name.split("/")
            assert tar.extractfile(m).read() == (s1 / m.name).read_bytes()


def test_pack_writes_manifest_readme_and_bundle(tmp_path):
    snap, out = make_snapshot(tmp_path / "snap"), tmp_path / "yayin"
    app = {"version": "0.2.1", "url": "https://example.org/futbol-analiz-0.2.1.apk",
           "page": "https://example.org/surum", "sha256": "A" * 64, "published_at": "2026-12-05T10:00:00Z"}
    m = B.pack(snap, out, now=NOW, app=app, pipeline="full")
    assert list(m) == MANIFEST_KEYS
    assert m["format"] == 1 and m["kind"] == "futbol-analiz-veri"
    assert m["version"] == "20261206T152959Z" and m["generated_at"] == GEN and m["data_cutoff"] == "2026-12-04"
    assert m["models_trained_at"] == "2026-12-06T15:27:20Z"
    assert m["snapshot_stats"] == {"leagues": 2, "analyses": 3, "n_failed": 0}
    assert m["min_app_version"] == "0.2.0" and m["pipeline"] == "full"
    assert m["published_at"] == "2026-12-06T16:00:00Z"
    assert m["app"] == {**app, "sha256": "a" * 64}
    assert m["bundle"]["path"] == "bundles/fa-20261206T152959Z.tar.gz"
    raw = (out / m["bundle"]["path"]).read_bytes()
    assert m["bundle"]["size"] == len(raw) and m["bundle"]["sha256"] == hashlib.sha256(raw).hexdigest()
    assert m["bundle"]["files"] == 11
    assert json.loads((out / "manifest.json").read_text(encoding="utf-8")) == m
    readme = (out / "README.md").read_text(encoding="utf-8")
    for s in ("futbol-analiz-veri", "football-data.co.uk", "olasılık tahminidir, bahis tavsiyesi değildir",
              GEN, "2026-12-04", m["bundle"]["sha256"], B.DEFAULT_MANIFEST_URL, "0.2.1"):
        assert s in readme
    assert sorted(p.name for p in out.iterdir()) == ["README.md", "bundles", "manifest.json"]
    assert not list(out.rglob(".*tmp*"))  # geçici dosya kalmadı


def test_staleness_guard_and_idempotent_rewrite(tmp_path):
    out = tmp_path / "yayin"
    s1 = make_snapshot(tmp_path / "s1")
    m1 = B.pack(s1, out, now=NOW)
    man1, raw1 = (out / "manifest.json").read_bytes(), (out / m1["bundle"]["path"]).read_bytes()

    # Aynı anlık görüntü tekrar: paket ve manifest bayt bayt aynı (yayın zamanı korunur)
    m1b = B.pack(s1, out, now=datetime(2026, 12, 7, tzinfo=timezone.utc))
    assert m1b == m1 and (out / "manifest.json").read_bytes() == man1
    assert (out / m1["bundle"]["path"]).read_bytes() == raw1

    old = make_snapshot(tmp_path / "s0", generated_at="2026-12-05T15:00:00Z")
    with pytest.raises(B.BundleError, match="daha yeni"):
        B.pack(old, out, now=NOW)
    cut = make_snapshot(tmp_path / "s2", generated_at="2026-12-07T15:00:00Z", data_cutoff="2026-12-01")
    with pytest.raises(B.BundleError, match="kesim"):
        B.pack(cut, out, now=NOW)
    assert (out / "manifest.json").read_bytes() == man1          # reddedilen paketleme hiçbir şeyi değiştirmez
    assert B.list_bundles(out) == ["fa-20261206T152959Z.tar.gz"]

    # data_cutoff null ise yalnızca generated_at karşılaştırılır
    m3 = B.pack(make_snapshot(tmp_path / "s3", generated_at="2026-12-07T15:00:00Z", data_cutoff=None), out, now=NOW)
    assert m3["version"] == "20261207T150000Z" and m3["data_cutoff"] is None
    # --force: bilerek geri alma
    m0 = B.pack(old, out, now=NOW, force=True)
    assert m0["version"] == "20261205T150000Z"
    assert json.loads((out / "manifest.json").read_text())["version"] == "20261205T150000Z"


def test_prune_keeps_current_and_newest(tmp_path):
    out = tmp_path / "yayin"
    (out / "bundles").mkdir(parents=True)
    _dump(out / "manifest.json", {"kind": "futbol-analiz-veri", "generated_at": "2026-01-01T00:00:00Z",
                                  "data_cutoff": None})
    (out / "bundles" / "notlar.txt").write_text("silinmemeli")
    (out / "bundles" / "fa-bozuk.tar.gz").write_text("desene uymuyor")
    stamps = []
    for day in (3, 4, 5, 6):
        m = B.pack(make_snapshot(tmp_path / f"s{day}", generated_at=f"2026-12-0{day}T12:00:00Z"), out, now=NOW)
        stamps.append(m["version"])
    assert B.list_bundles(out) == [f"fa-{s}.tar.gz" for s in reversed(stamps[-2:])]
    assert (out / "bundles" / "notlar.txt").exists() and (out / "bundles" / "fa-bozuk.tar.gz").exists()
    # keep=1: yalnızca geçerli paket
    B.pack(make_snapshot(tmp_path / "s7", generated_at="2026-12-07T12:00:00Z"), out, now=NOW, keep=1)
    assert B.list_bundles(out) == ["fa-20261207T120000Z.tar.gz"]
    # Zorla eski veri yayımlansa da geçerli paket her zaman kalır
    B.pack(tmp_path / "s3", out, now=NOW, keep=2, force=True)
    assert B.list_bundles(out) == ["fa-20261207T120000Z.tar.gz", "fa-20261203T120000Z.tar.gz"]
    assert B.prune(out, "fa-20261203T120000Z.tar.gz", keep=1) == ["fa-20261207T120000Z.tar.gz"]
    with pytest.raises(B.BundleError):
        B.prune(out, "fa-20261203T120000Z.tar.gz", keep=0)


def _rm(rel):
    return lambda d: (d / rel).unlink()


def _edit(rel, fn):
    def go(d):
        p = d / rel
        p.write_text(json.dumps(fn(json.loads(p.read_text(encoding="utf-8"))), ensure_ascii=False), encoding="utf-8")
    return go


def _write(rel, text):
    def go(d):
        (d / rel).parent.mkdir(parents=True, exist_ok=True)
        (d / rel).write_text(text, encoding="utf-8")
    return go


def _symlink_file(d):
    (d / "analysis" / "999.json").symlink_to(d / "analysis" / "101.json")


def _symlink_dir(d):
    (d / "extra").symlink_to(d / "teams")


BAD = {
    "meta yok": _rm("meta.json"),
    "leagues yok": _rm("leagues.json"),
    "canlı mod": _edit("meta.json", lambda m: {**m, "data_mode": "live"}),
    "generated_at boş": _edit("meta.json", lambda m: {**m, "generated_at": ""}),
    "generated_at bozuk": _edit("meta.json", lambda m: {**m, "generated_at": "dün akşam"}),
    "data_cutoff bozuk": _edit("meta.json", lambda m: {**m, "data_cutoff": "geçen hafta"}),
    "meta dizi": _write("meta.json", "[]"),
    "lig listesi boş": _write("leagues.json", "[]"),
    "lig listesi nesne": _write("leagues.json", '{"code": "E0"}'),
    "lig kodu yok": _write("leagues.json", '[{"name": "x"}]'),
    "lig dosyası eksik": _rm("teams/T1.json"),
    "analiz sayısı tutmuyor": _rm("analysis/102.json"),
    "bozuk JSON": _write("analysis/101.json", '{"match": '),
    "NaN": _write("backtest.json", '{"x": NaN}'),
    "UTF-8 değil": lambda d: (d / "data-quality.json").write_bytes('{"a": "ş"}'.encode("utf-16")),
    "tanınmayan dosya": _write("notlar.txt", "x"),
    "gizli dosya": _write(".DS_Store", "x"),
    "iç içe dizin": _write("matches/eski/E0.json", "[]"),
    "ASCII olmayan ad": _write("analysis/ş.json", "{}"),
    "uzun ad": _write("analysis/" + "1" * 120 + ".json", "{}"),
    "sembolik bağ (dosya)": _symlink_file,
    "sembolik bağ (dizin)": _symlink_dir,
}


@pytest.mark.parametrize("case", list(BAD))
def test_invalid_snapshot_is_rejected(tmp_path, case):
    snap = make_snapshot(tmp_path / "snap")
    BAD[case](snap)
    out = tmp_path / "yayin"
    with pytest.raises(B.BundleError):
        B.pack(snap, out, now=NOW)
    assert not (out / "manifest.json").exists() and not B.list_bundles(out)


def test_validate_snapshot_returns_meta(tmp_path):
    meta = B.validate_snapshot(make_snapshot(tmp_path / "snap"))
    assert meta["generated_at"] == GEN and meta["data_mode"] == "snapshot"
    with pytest.raises(B.BundleError):
        B.validate_snapshot(tmp_path / "yok")


def test_app_validation(tmp_path):
    ok = {"version": "0.2.1", "url": "https://example.org/a.apk"}
    assert B.validate_app(None) is None
    assert B.validate_app(ok) == {**ok, "page": None, "sha256": None, "published_at": None}
    assert B.validate_app({**ok, "published_at": "2026-12-05T13:00:00+03:00"})["published_at"] == "2026-12-05T10:00:00Z"
    for bad in ({**ok, "version": "0.2"}, {**ok, "version": "v0.2.1"}, {**ok, "url": "http://example.org/a.apk"},
                {**ok, "url": None}, {**ok, "page": "ftp://x"}, {**ok, "sha256": "abc"}, {**ok, "surum": "1"},
                {**ok, "published_at": "dün"}, [ok], "0.2.1"):
        with pytest.raises(B.BundleError):
            B.validate_app(bad)
    p = tmp_path / "app.json"
    p.write_text("null")
    assert B.load_app_json(p) is None
    p.write_text(json.dumps(ok))
    assert B.load_app_json(p)["version"] == "0.2.1"
    p.write_text("{bozuk")
    with pytest.raises(B.BundleError):
        B.load_app_json(p)
    with pytest.raises(B.BundleError):
        B.load_app_json(tmp_path / "yok.json")
    for v in ("0.2", "1.2.3.4", "01.2.3", ""):
        with pytest.raises(B.BundleError):
            B.check_semver(v)


def test_publish_dir_guard(tmp_path):
    snap = make_snapshot(tmp_path / "snap")
    foreign = tmp_path / "baska"
    foreign.mkdir()
    (foreign / "README.md").write_text("önemli")
    with pytest.raises(B.BundleError, match="manifest.json yok"):
        B.pack(snap, foreign, now=NOW)
    assert (foreign / "README.md").read_text() == "önemli" and not (foreign / "bundles").exists()
    B.pack(snap, foreign, now=NOW, force=True)  # açıkça istenirse
    # Yalnızca .git (yayın dalının boş klonu) ve/veya yarıda kalmış bundles/ içeren dizin kabul edilir
    clone = tmp_path / "klon"
    (clone / ".git").mkdir(parents=True)
    (clone / "bundles").mkdir()
    (clone / "bundles" / "fa-20261201T000000Z.tar.gz").write_bytes(b"eski")
    B.pack(snap, clone, now=NOW)
    assert B.list_bundles(clone) == ["fa-20261206T152959Z.tar.gz", "fa-20261201T000000Z.tar.gz"]
    # Başka türde manifest: --force olmadan dokunulmaz
    other = tmp_path / "diger"
    _dump(other / "manifest.json", {"kind": "baska-bir-sey"})
    with pytest.raises(B.BundleError):
        B.pack(snap, other, now=NOW)
    # İç içe anlık görüntü ve yayın dizini --force ile bile reddedilir (paket anlık görüntüye karışmaz)
    for s, o in ((snap, snap / "yayin"), (tmp_path / "ic" / "snap", tmp_path / "ic"), (snap, snap)):
        if not s.exists():
            make_snapshot(s)
        with pytest.raises(B.BundleError, match="ayrı olmalı"):
            B.pack(s, o, now=NOW, force=True)
    assert not (snap / "yayin").exists() and not (tmp_path / "ic" / "manifest.json").exists()
    assert not (snap / "manifest.json").exists() and not (snap / "bundles").exists()
    # Kod ağacı ve ev dizini --force ile bile kullanılamaz (koruma doğrudan denenir: gerçek dizine yazılmaz)
    proj = Path(__file__).resolve().parents[2]  # futbol-analiz proje kökü
    for d in (proj, proj / "backend", proj / "backend" / "futbol_analiz", proj.parent, Path.home(), Path("/")):
        with pytest.raises(B.BundleError, match="Güvenlik"):
            B._guard_publish_dir(d, True)


def test_cli_pack_bundle(tmp_path, capsys):
    snap, out = make_snapshot(tmp_path / "snap"), tmp_path / "yayin"
    cli.main(["pack-bundle", "--snapshot", str(snap), "--out", str(out), "--pipeline", "full"])
    res = json.loads(capsys.readouterr().out)
    assert res["version"] == "20261206T152959Z" and res["pipeline"] == "full"
    assert res["bundles"] == ["fa-20261206T152959Z.tar.gz"] and res["previous_version"] is None
    cli.main(["pack-bundle", "--snapshot", str(snap), "--out", str(out), "--pipeline", "full"])
    res = json.loads(capsys.readouterr().out)
    assert res["previous_version"] == "20261206T152959Z" and res["unchanged"] is True

    # Doğrulama hatası: çıkış kodu 2, Türkçe ileti stderr'de, yayın değişmez
    before = (out / "manifest.json").read_bytes()
    (snap / "notlar.txt").write_text("x")
    with pytest.raises(SystemExit) as e:
        cli.main(["pack-bundle", "--snapshot", str(snap), "--out", str(out)])
    assert e.value.code == 2
    err = capsys.readouterr().err
    assert "Veri paketi yazılmadı" in err and "notlar.txt" in err
    assert (out / "manifest.json").read_bytes() == before
    (snap / "notlar.txt").unlink()

    app = tmp_path / "app.json"
    app.write_text(json.dumps({"version": "0.3", "url": "https://example.org/a.apk"}))
    with pytest.raises(SystemExit) as e:
        cli.main(["pack-bundle", "--snapshot", str(snap), "--out", str(out), "--app-json", str(app)])
    assert e.value.code == 2 and "app.version" in capsys.readouterr().err
    with pytest.raises(SystemExit) as e:
        cli.main(["pack-bundle", "--snapshot", str(snap), "--out", str(out), "--min-app-version", "iki"])
    assert e.value.code == 2

    old = make_snapshot(tmp_path / "eski", generated_at="2026-11-01T00:00:00Z")
    with pytest.raises(SystemExit) as e:
        cli.main(["pack-bundle", "--snapshot", str(old), "--out", str(out)])
    assert e.value.code == 2 and "--force" in capsys.readouterr().err
    shutil.rmtree(old)
