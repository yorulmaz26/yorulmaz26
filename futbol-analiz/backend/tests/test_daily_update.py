"""`daily-update` komutunun adım sırası ve dallanması — ağır adımlar (indirme, modeller, dışa aktarım) yer
tutucularla değiştirilir; paketleme gerçek `bundle.pack` ile, küçük SENTETİK bir anlık görüntü üzerinde çalışır.

Senaryolar: boş veritabanı → ilk kurulum indirmesi + tam hat; dosyalar tamam → günlük hat; --skip-collect;
--full; eksik örneklem dışı dosya → tam hat; Elo parametresi yoksa ayar; adım hatası → sıfırdan farklı çıkış ve
yayın değişmez; geçersiz seçenekler → hiçbir adım çalışmadan çıkış kodu 2.
"""
from __future__ import annotations

import json
import shutil
from pathlib import Path

import pytest

from futbol_analiz import cli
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


def _complete_artifacts(art: Path) -> None:
    for n in cli.BACKTEST_ARTIFACTS + ("elo_params.json",):
        (art / n).write_text("{}")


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
