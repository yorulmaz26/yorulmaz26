"""Telefon eşleştirme: ev ağındaki cihazlar kod ve çerez olmadan veri göremez."""
from __future__ import annotations

import pytest
from fastapi.testclient import TestClient

from akilli_tahmin.api import pairing


class _From:
    """ASGI sarmalayıcı: istekleri belirli bir istemci IP'sinden gelmiş gibi gösterir."""

    def __init__(self, app, host):
        self.app, self.host = app, host

    async def __call__(self, scope, receive, send):
        if scope["type"] in ("http", "websocket"):
            scope = dict(scope, client=(self.host, 50000))
        await self.app(scope, receive, send)


@pytest.fixture()
def apps(demo_copy_path):
    from akilli_tahmin.api.app import create_app

    pairing.clear_fails()
    app = create_app(str(demo_copy_path), auto_refresh_demo=False, lan=True)
    local = TestClient(app)
    phone = TestClient(_From(app, "192.168.1.50"))
    yield app, local, phone
    pairing.clear_fails()


def test_local_unaffected_and_shows_code(apps):
    app, local, _ = apps
    assert local.get("/api/v1/recommendations/modes").status_code == 200
    info = local.get("/api/v1/pair/info").json()
    assert info["local"] and info["lan_enabled"] and info["code"] == app.state.pair_code
    assert len(info["code"]) == 6 and info["code"].isdigit()


def test_phone_requires_pairing(apps):
    app, _, phone = apps
    assert phone.get("/api/v1/pair/ping").json()["app"] == "akilli-tahmin"
    r = phone.get("/api/v1/recommendations/modes")
    assert r.status_code == 401 and "eşleştirilmedi" in r.json()["detail"]
    assert phone.get("/").status_code == 401 and phone.get("/static/app.js").status_code == 401
    wrong = "000000" if app.state.pair_code != "000000" else "111111"
    assert phone.get(f"/eslestir?kod={wrong}").status_code == 403
    ok = phone.get(f"/eslestir?kod={app.state.pair_code}", follow_redirects=False)
    assert ok.status_code == 303 and pairing.COOKIE in ok.cookies
    assert ok.cookies[pairing.COOKIE] != app.state.pair_code  # çerez kodun kendisi değil
    assert phone.get("/api/v1/recommendations/modes").status_code == 200
    info = phone.get("/api/v1/pair/info").json()
    assert info["code"] is None and info["addresses"] == []  # kod telefona gösterilmez
    assert phone.post("/api/v1/pair/reset", json={}).status_code == 403


def test_reset_invalidates_phones_and_rate_limit(apps):
    app, local, phone = apps
    phone.get(f"/eslestir?kod={app.state.pair_code}")
    assert phone.get("/api/v1/settings").status_code == 200
    new = local.post("/api/v1/pair/reset", json={}).json()["code"]
    assert new == app.state.pair_code
    assert phone.get("/api/v1/settings").status_code == 401
    wrong = "000000" if new != "000000" else "111111"
    for _ in range(pairing.MAX_FAILS):
        phone.get(f"/eslestir?kod={wrong}")
    assert phone.get(f"/eslestir?kod={new}").status_code == 429  # doğru kod bile 10 dk beklemeli
