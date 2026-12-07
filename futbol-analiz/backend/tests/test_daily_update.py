"""`daily-update` komutunun adım sırası ve dallanması — ağır adımlar (indirme, modeller, dışa aktarım) yer
tutucularla değiştirilir; paketleme gerçek `bundle.pack` ile, küçük SENTETİK bir anlık görüntü üzerinde çalışır.

Senaryolar: boş veritabanı → ilk kurulum indirmesi + tam hat; dosyalar tamam → günlük hat; --skip-collect;
--full; eksik örneklem dışı dosya → tam hat; Elo parametresi yoksa ayar; adım hatası → sıfırdan farklı çıkış ve
yayın değişmez; geçersiz seçenekler → hiçbir adım çalışmadan çıkış kodu 2; tam hat kaydı (artifacts/full_run.json)
yok / eski / bozuk / model kodu değişmiş → tam hat; kayıt yalnızca tam hat başarıyla bitince yazılır.
"""
from __future__ import annotations

import json
import shutil
from datetime import datetime, timedelta, timezone
from pathlib import Path

import pytest

from futbol_analiz import __version__, cli
from futbol_analiz.config import Settings, get_settings, set_settings

from .test_bundle import make_snapshot

CHAIN = ["model-a-oos", "odds-research", "odds-oos", "model-b-backtest"]


@pytest.fixture()
def env(tmp_path, monkeypatch):
    prev = get_settings()
    st = Settings(data_dir=tmp_path / "data")
    set_settings(st)
    st.artifacts_dir.mkdir(parents=True)
    state = {"has_matches": True, "calls": [], "export_n": 0, "fail": None}
    calls = state["calls"]

    def stub(name):
        def f(args):
            calls.append(name)
            if state["fail"] == name:
                raise RuntimeError(f"{name} çöktü")
        return f

    for name, attr in (("init-db", "_init_db"), ("ingest", "_ingest"), ("collect-odds", "_collect_odds"),
                       ("model-a-oos", "_model_a_oos"), ("odds-research", "_odds_research"),
                       ("odds-oos", "_odds_oos"), ("model-b-backtest", "_model_b_backtest"),
                       ("train-live", "_train_live")):
        monkeypatch.setattr(cli, attr, stub(name))
    monkeypatch.setattr(cli, "_db_has_matches", lambda: state["has_matches"])
    monkeypatch.setattr(cli, "_cache_features", lambda tune: calls.append(f"features(tune={tune})"))

    def fake_export(args):
        calls.append("export-snapshot")
        assert args.force is True and args.played == 30 and args.played_analyses == 10
        assert args.modes is None and args.leagues is None
        state["export_n"] += 1
        out = Path(args.out)
        # Güvenlik: yer tutucu yalnızca test dizininde siler (ön denetim bozulsa bile proje ağacına dokunmaz)
        assert tmp_path.resolve() in out.resolve().parents, out
        if out.exists():  # gerçek dışa aktarım da önceki anlık görüntünün yerine geçer
            shutil.rmtree(out)
        make_snapshot(out, generated_at=f"2026-12-{state['export_n']:02d}T06:00:00Z")

    monkeypatch.setattr(cli, "_export_snapshot", fake_export)
    state["snap"], state["pub"] = tmp_path / "snapshot", tmp_path / "yayin"
    state["art"] = st.artifacts_dir
    yield state
    set_settings(prev)


def _complete_artifacts(art: Path, stamp: bool = True) -> None:
    """Tüm örneklem dışı dosyalar + Elo parametreleri; `stamp` ise güncel tam hat kaydı (bugün, bu kod)."""
    for n in cli.BACKTEST_ARTIFACTS + ("elo_params.json",):
        (art / n).write_text("{}")
    if stamp:
        cli.write_full_run_stamp(art)


def _write_stamp(art: Path, *, days_ago: float = 0.0, code: str | None = None) -> bytes:
    done = datetime.now(timezone.utc) - timedelta(days=days_ago)
    st = {"completed_at": done.strftime("%Y-%m-%dT%H:%M:%SZ"), "code_fingerprint": code or cli.model_code_fingerprint(),
          "version": __version__}
    (art / cli.FULL_RUN_STAMP).write_text(json.dumps(st))
    return (art / cli.FULL_RUN_STAMP).read_bytes()


def _run(env, capsys, *extra: str) -> dict:
    cli.main(["daily-update", "--snapshot-out", str(env["snap"]), "--publish-dir", str(env["pub"]), *extra])
    out = capsys.readouterr().out
    for name in env["calls"]:
        step = name.split("(")[0]
        assert f"==> {step}" in out and f"<== {step} (" in out
    return json.loads(out[out.index("\n{\n") + 1:])  # son satırlardaki özet JSON


def test_empty_db_bootstraps_and_runs_full_chain(env, capsys):
    env["has_matches"] = False
    res = _run(env, capsys)
    assert env["calls"] == ["init-db", "ingest", "features(tune=True)", *CHAIN, "train-live", "export-snapshot"]
    assert res["pipeline"] == "full" and res["bootstrap"] is True
    assert [s["step"] for s in res["steps"]] == ["init-db", "ingest", "features", *CHAIN, "train-live",
                                                 "export-snapshot", "pack-bundle"]
    m = json.loads((env["pub"] / "manifest.json").read_text())
    assert m["pipeline"] == "full" and m["version"] == res["manifest_version"] == "20261201T060000Z"
    assert res["bundle_size"] == m["bundle"]["size"] > 0 and res["bundle_files"] == 11
    assert (env["pub"] / m["bundle"]["path"]).exists()


def test_daily_when_artifacts_present(env, capsys):
    _complete_artifacts(env["art"])
    res = _run(env, capsys)
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", "train-live", "export-snapshot"]
    assert res["pipeline"] == "daily" and res["full_reasons"] == [] and res["bootstrap"] is False
    assert json.loads((env["pub"] / "manifest.json").read_text())["pipeline"] == "daily"

    # İkinci gün: yeni sürüm yayımlanır, önceki paket saklanır
    env["calls"].clear()
    res2 = _run(env, capsys, "--skip-collect")
    assert env["calls"] == ["init-db", "features(tune=False)", "train-live", "export-snapshot"]
    assert res2["previous_version"] == res["manifest_version"] and res2["manifest_version"] > res["manifest_version"]
    assert len(list((env["pub"] / "bundles").glob("fa-*.tar.gz"))) == 2


def test_skip_collect_with_empty_db_still_bootstraps(env, capsys):
    _complete_artifacts(env["art"])
    env["has_matches"] = False
    res = _run(env, capsys, "--skip-collect")
    # boş veritabanından sonra maç kimlikleri yenidir: eski örneklem dışı dosyalar yeniden üretilir
    assert env["calls"] == ["init-db", "ingest", "features(tune=False)", *CHAIN, "train-live", "export-snapshot"]
    assert res["pipeline"] == "full"


def test_full_flag_runs_chain(env, capsys):
    _complete_artifacts(env["art"])
    res = _run(env, capsys, "--full", "--n-boot", "50")
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", *CHAIN, "train-live",
                            "export-snapshot"]
    assert res["pipeline"] == "full" and res["full_reasons"] == ["--full"]


def test_missing_artifact_runs_chain_and_missing_elo_tunes(env, capsys):
    _complete_artifacts(env["art"])
    (env["art"] / "odds_oos_closing.parquet").unlink()
    (env["art"] / "elo_params.json").unlink()
    res = _run(env, capsys)
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=True)", *CHAIN, "train-live", "export-snapshot"]
    assert res["pipeline"] == "full" and "odds_oos_closing.parquet" in res["full_reasons"][0]


def test_missing_model_a_wf_runs_chain(env, capsys):
    # canlı Model A (train-live) model_a_wf.parquet olmadan eğitilemez; dosya model-a-oos ile yeniden üretilir
    _complete_artifacts(env["art"])
    (env["art"] / "model_a_wf.parquet").unlink()
    res = _run(env, capsys)
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", *CHAIN, "train-live", "export-snapshot"]
    assert res["full_reasons"] == ["eksik dosya: model_a_wf.parquet"]


def test_failing_step_exits_nonzero_and_keeps_publication(env, capsys):
    _complete_artifacts(env["art"])
    _run(env, capsys)
    before = (env["pub"] / "manifest.json").read_bytes()
    env["calls"].clear()
    env["fail"] = "train-live"
    with pytest.raises(RuntimeError):
        cli.main(["daily-update", "--snapshot-out", str(env["snap"]), "--publish-dir", str(env["pub"])])
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", "train-live"]
    assert "!! train-live başarısız" in capsys.readouterr().err
    assert (env["pub"] / "manifest.json").read_bytes() == before


@pytest.mark.parametrize("extra", [["--min-app-version", "0.2"], ["--keep", "0"], ["--app-json", "YOK"],
                                   ["--app-json", "BOZUK"], ["--publish-dir-inside-snapshot"]])
def test_invalid_options_fail_before_any_step(env, capsys, tmp_path, extra):
    pub = env["pub"]
    if extra == ["--publish-dir-inside-snapshot"]:
        pub, extra = env["snap"] / "yayin", []
    elif extra[-1] == "YOK":
        extra = [extra[0], str(tmp_path / "yok.json")]
    elif extra[-1] == "BOZUK":
        (tmp_path / "app.json").write_text(json.dumps({"version": "0.2.1", "url": "http://duz-http.example/a.apk"}))
        extra = [extra[0], str(tmp_path / "app.json")]
    with pytest.raises(SystemExit) as e:
        cli.main(["daily-update", "--snapshot-out", str(env["snap"]), "--publish-dir", str(pub), *extra])
    assert e.value.code == 2 and env["calls"] == []
    assert "Veri paketi yazılmadı" in capsys.readouterr().err


def test_foreign_publish_dir_fails_before_any_step(env, capsys):
    env["pub"].mkdir()
    (env["pub"] / "README.md").write_text("başka bir proje")
    with pytest.raises(SystemExit) as e:
        _run(env, capsys)
    assert e.value.code == 2 and env["calls"] == []
    assert (env["pub"] / "README.md").read_text() == "başka bir proje"
    assert "daily-update --force kabul etmez" in capsys.readouterr().err  # olmayan seçeneği önermez


def test_protected_snapshot_out_fails_before_any_step(env, capsys):
    # export-snapshot force=True ile çalışır: proje kökü gibi korunan bir dizin saatler sonra değil, başta reddedilir
    proj = Path(__file__).resolve().parents[2]
    with pytest.raises(SystemExit) as e:
        cli.main(["daily-update", "--snapshot-out", str(proj), "--publish-dir", str(env["pub"])])
    assert e.value.code == 2 and env["calls"] == []
    assert "Anlık görüntü yazılmadı" in capsys.readouterr().err


# ---------------------------------------------------------------- tam hat kaydı (artifacts/full_run.json)

def _stamp(env) -> dict:
    return json.loads((env["art"] / cli.FULL_RUN_STAMP).read_text())


def test_missing_stamp_runs_chain_once_and_writes_stamp(env, capsys):
    # mevcut kurulum (dosyalar tam) ama kayıt yok: bu değişiklikten sonraki ilk çalıştırma tam hattı bir kez çalıştırır
    _complete_artifacts(env["art"], stamp=False)
    before = datetime.now(timezone.utc).replace(microsecond=0)
    res = _run(env, capsys)
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", *CHAIN, "train-live", "export-snapshot"]
    assert res["pipeline"] == "full" and res["full_reasons"] == ["tam hat kaydı yok"]
    st = _stamp(env)
    assert set(st) == {"completed_at", "code_fingerprint", "version"}
    assert st["code_fingerprint"] == cli.model_code_fingerprint() and len(st["code_fingerprint"]) == 64
    assert st["version"] == __version__ and st["completed_at"].endswith("Z")
    done = datetime.strptime(st["completed_at"], "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)
    assert before <= done <= datetime.now(timezone.utc)
    assert res["full_run_completed_at"] == st["completed_at"]
    assert not list(env["art"].glob(".*.tmp-*"))  # atomik yazım geçici dosya bırakmaz
    # ertesi gün: kayıt güncel → günlük hat
    env["calls"].clear()
    res2 = _run(env, capsys)
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", "train-live", "export-snapshot"]
    assert res2["pipeline"] == "daily" and res2["full_reasons"] == []
    assert res2["full_run_completed_at"] == st["completed_at"]


def test_old_stamp_runs_chain(env, capsys):
    _complete_artifacts(env["art"], stamp=False)
    _write_stamp(env["art"], days_ago=7)
    res = _run(env, capsys)
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", *CHAIN, "train-live", "export-snapshot"]
    assert len(res["full_reasons"]) == 1 and res["full_reasons"][0].startswith("son tam hat 7.0 gün önce")
    assert "sınır 6.5 gün" in res["full_reasons"][0]
    done = datetime.strptime(_stamp(env)["completed_at"], "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)
    assert datetime.now(timezone.utc) - done < timedelta(minutes=5)  # yeni kayıt yazıldı


def test_stamp_age_limit_is_configurable(env, capsys):
    _complete_artifacts(env["art"], stamp=False)
    _write_stamp(env["art"], days_ago=6)  # varsayılan sınırın (6,5 gün) altında
    assert _run(env, capsys)["pipeline"] == "daily"
    env["calls"].clear()
    res = _run(env, capsys, "--full-max-age-days", "2")
    assert res["pipeline"] == "full" and res["full_reasons"][0].startswith("son tam hat 6.0 gün önce")
    assert "sınır 2 gün" in res["full_reasons"][0]


def test_code_change_runs_chain(env, capsys):
    _complete_artifacts(env["art"], stamp=False)
    _write_stamp(env["art"], code="0" * 64)
    res = _run(env, capsys)
    assert env["calls"] == ["init-db", "collect-odds", "features(tune=False)", *CHAIN, "train-live", "export-snapshot"]
    assert res["full_reasons"] == ["model kodu değişti"]
    assert _stamp(env)["code_fingerprint"] == cli.model_code_fingerprint()


@pytest.mark.parametrize("content", ["{bozuk", "[]", json.dumps({"completed_at": "dün", "code_fingerprint": "x"}),
                                     json.dumps({"completed_at": "2026-12-01T00:00:00Z"})])
def test_unreadable_stamp_runs_chain(env, capsys, content):
    _complete_artifacts(env["art"], stamp=False)
    (env["art"] / cli.FULL_RUN_STAMP).write_text(content)
    res = _run(env, capsys)
    assert res["pipeline"] == "full" and res["full_reasons"] == ["tam hat kaydı okunamadı"]
    assert _stamp(env)["code_fingerprint"] == cli.model_code_fingerprint()


@pytest.mark.parametrize("failing", CHAIN)
def test_stamp_written_only_after_chain_succeeds(env, capsys, failing):
    # kayıt yok: tam hattın herhangi bir adımı çökerse kayıt yazılmaz (sonraki çalıştırma tam hattı yeniden dener)
    _complete_artifacts(env["art"], stamp=False)
    env["fail"] = failing
    with pytest.raises(RuntimeError):
        _run(env, capsys)
    assert not (env["art"] / cli.FULL_RUN_STAMP).exists()
    assert env["calls"][-1] == failing and "train-live" not in env["calls"]
    # eski kayıt varken (yaş kuralı) çöken tam hat eski kaydı değiştirmez
    env["calls"].clear()
    old = _write_stamp(env["art"], days_ago=8)
    with pytest.raises(RuntimeError):
        _run(env, capsys)
    assert (env["art"] / cli.FULL_RUN_STAMP).read_bytes() == old
    # adım düzelince kayıt yazılır ve sonraki gün günlük hat çalışır
    env["fail"], env["calls"][:] = None, []
    assert _run(env, capsys)["pipeline"] == "full"
    assert _stamp(env)["completed_at"] != json.loads(old)["completed_at"]
    env["calls"].clear()
    assert _run(env, capsys)["pipeline"] == "daily"


def test_stamp_kept_when_later_step_fails(env, capsys):
    # tam hat (örneklem dışı katmanlar) başarıyla bitti, sonraki adım çöktü: katmanlar günceldir, kayıt yazılmış olur;
    # yayın değişmez, ertesi gün tam hat yeniden çalışmaz
    _complete_artifacts(env["art"], stamp=False)
    env["fail"] = "train-live"
    with pytest.raises(RuntimeError):
        _run(env, capsys)
    assert env["calls"][-2:] == ["model-b-backtest", "train-live"]
    assert _stamp(env)["code_fingerprint"] == cli.model_code_fingerprint()
    assert not (env["pub"] / "manifest.json").exists()
    env["fail"], env["calls"][:] = None, []
    assert _run(env, capsys)["pipeline"] == "daily"


@pytest.mark.parametrize("value", ["0", "-1", "nan"])
def test_invalid_full_max_age_fails_before_any_step(env, capsys, value):
    with pytest.raises(SystemExit) as e:
        cli.main(["daily-update", "--snapshot-out", str(env["snap"]), "--publish-dir", str(env["pub"]),
                  "--full-max-age-days", value])
    assert e.value.code == 2 and env["calls"] == []
    assert "--full-max-age-days" in capsys.readouterr().err


def test_model_code_fingerprint_covers_model_packages(tmp_path):
    root = tmp_path / "paket"
    for d in cli.FULL_RUN_CODE_DIRS:
        (root / d).mkdir(parents=True)
        (root / d / "a.py").write_text(f"# {d}\n")
    (root / "odds" / "alt").mkdir()
    (root / "odds" / "alt" / "b.py").write_text("x = 1\n")
    (root / "service").mkdir()
    (root / "service" / "s.py").write_text("y = 1\n")
    fp = cli.model_code_fingerprint(root)
    assert fp == cli.model_code_fingerprint(root) and len(fp) == 64
    (root / "service" / "s.py").write_text("y = 2\n")  # kapsam dışı paket: değişmez
    (root / "model_a" / "notlar.txt").write_text("z")   # .py olmayan dosya: değişmez
    assert cli.model_code_fingerprint(root) == fp
    (root / "odds" / "alt" / "b.py").write_text("x = 2\n")  # alt dizindeki .py: değişir
    fp2 = cli.model_code_fingerprint(root)
    assert fp2 != fp
    (root / "backtest" / "a.py").rename(root / "backtest" / "c.py")  # yalnızca ad değişikliği de sayılır
    assert cli.model_code_fingerprint(root) != fp2
    # gerçek paket: tüm kapsamdaki dizinler var
    real = Path(cli.__file__).resolve().parent
    assert all((real / d).is_dir() for d in cli.FULL_RUN_CODE_DIRS)


def test_run_all_writes_stamp_only_for_both_modes(env, monkeypatch, capsys):
    monkeypatch.setattr(cli, "_features", lambda args: env["calls"].append("features"))
    cli.main(["run-all", "--skip-ingest", "--modes", "early"])
    assert env["calls"] == ["init-db", "features", *CHAIN, "train-live"]
    assert not (env["art"] / cli.FULL_RUN_STAMP).exists()  # tek mod: kapanış katmanları yeniden üretilmedi
    env["calls"].clear()
    env["fail"] = "model-b-backtest"
    with pytest.raises(RuntimeError):
        cli.main(["run-all", "--skip-ingest"])
    assert not (env["art"] / cli.FULL_RUN_STAMP).exists()
    env["fail"], env["calls"][:] = None, []
    cli.main(["run-all", "--skip-ingest"])
    assert _stamp(env)["code_fingerprint"] == cli.model_code_fingerprint()
    assert cli.full_run_reasons(env["art"], cli.DEFAULT_FULL_MAX_AGE_DAYS) == []


def test_min_app_version_default_single_source():
    from futbol_analiz.bundle import DEFAULT_MIN_APP_VERSION

    p = cli.build_parser()
    for cmd in (["pack-bundle", "--snapshot", "a", "--out", "b"], ["daily-update", "--snapshot-out", "a",
                                                                    "--publish-dir", "b"]):
        assert p.parse_args(cmd).min_app_version == DEFAULT_MIN_APP_VERSION
