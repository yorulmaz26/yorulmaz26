"""Telefon eşleştirme: Android uygulamasının ev ağı (Wi-Fi) üzerinden bilgisayardaki programa bağlanması.

`serve --lan` ile sunucu ev ağına açılır. Aynı ağdaki herkesin erişmemesi için bilgisayarın kendisi
(127.0.0.1) dışındaki her istek eşleştirme ister:

- Bilgisayarda 6 haneli bir eşleştirme kodu üretilir (`app_settings`, anahtar `pairing`); konsolda ve
  Ayarlar → "Telefon bağlantısı" bölümünde (yalnızca bilgisayardan bakıldığında) gösterilir.
- Telefon `GET /eslestir?kod=123456` adresini açar; kod doğruysa kalıcı, HttpOnly bir çerez verilir ve ana
  sayfaya yönlendirilir. Çerez değeri kodun kendisi değil, koddan türetilen bir özettir.
- Çerezsiz istekler reddedilir (API: 401 JSON; sayfa: kısa açıklama). Yalnızca `GET /api/v1/pair/ping`
  (uygulamanın ağda bilgisayarı bulması için; gizli bilgi içermez) eşleştirmesiz yanıt verir.
- Yanlış kod denemeleri IP başına sınırlıdır (10 dakikada 10 deneme).
- Kod yenilenirse (`POST /api/v1/pair/reset`, yalnızca bilgisayardan) bütün telefonların yeniden
  eşleştirilmesi gerekir.
"""
from __future__ import annotations

import hashlib
import hmac
import ipaddress
import secrets
import socket
import sqlite3
import threading
import time

from ..db.database import dumps, loads, to_iso, transaction, utcnow

SETTINGS_KEY = "pairing"
COOKIE = "at_pair"
COOKIE_MAX_AGE = 365 * 24 * 3600
PUBLIC_PATHS = frozenset({"/api/v1/pair/ping", "/eslestir"})
MAX_FAILS, FAIL_WINDOW = 10, 600
#: FastAPI TestClient istemci adı; testlerde bilgisayarın kendisi sayılır.
LOCAL_HOSTS = frozenset({"127.0.0.1", "::1", "localhost", "testclient"})

_fails: dict[str, list[float]] = {}
_fails_lock = threading.Lock()


def get_code(conn: sqlite3.Connection) -> str:
    row = conn.execute("SELECT value FROM app_settings WHERE key=?", (SETTINGS_KEY,)).fetchone()
    data = loads(row[0], {}) if row else {}
    code = (data or {}).get("code")
    if isinstance(code, str) and len(code) == 6 and code.isdigit():
        return code
    return reset_code(conn)


def reset_code(conn: sqlite3.Connection) -> str:
    code = f"{secrets.randbelow(10**6):06d}"
    with transaction(conn):
        conn.execute("INSERT INTO app_settings(key, value, updated_at) VALUES (?,?,?) ON CONFLICT(key) DO UPDATE"
                     " SET value=excluded.value, updated_at=excluded.updated_at",
                     (SETTINGS_KEY, dumps({"code": code}), to_iso(utcnow())))
    return code


def cookie_value(code: str) -> str:
    return hmac.new(code.encode(), b"akilli-tahmin-telefon", hashlib.sha256).hexdigest()


def is_local(client_host: str | None) -> bool:
    if not client_host:
        return False
    if client_host in LOCAL_HOSTS:
        return True
    try:
        return ipaddress.ip_address(client_host).is_loopback
    except ValueError:
        return False


def cookie_ok(cookie: str | None, code: str) -> bool:
    return bool(cookie) and hmac.compare_digest(cookie, cookie_value(code))


def rate_limited(ip: str) -> bool:
    now = time.monotonic()
    with _fails_lock:
        recent = [t for t in _fails.get(ip, []) if now - t < FAIL_WINDOW]
        _fails[ip] = recent
        return len(recent) >= MAX_FAILS


def record_fail(ip: str) -> None:
    with _fails_lock:
        _fails.setdefault(ip, []).append(time.monotonic())


def clear_fails() -> None:
    with _fails_lock:
        _fails.clear()


def lan_addresses() -> list[str]:
    """Bilgisayarın ev ağındaki IPv4 adresleri (özel aralıklar); en olası olan önce."""
    found: list[str] = []
    try:  # paket göndermez; yalnızca işletim sisteminin hangi arayüzü seçeceğini öğrenir
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        try:
            s.connect(("10.255.255.255", 1))
            found.append(s.getsockname()[0])
        finally:
            s.close()
    except OSError:
        pass
    try:
        for info in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET):
            found.append(info[4][0])
    except OSError:
        pass
    out: list[str] = []
    for ip in found:
        try:
            a = ipaddress.ip_address(ip)
        except ValueError:
            continue
        if a.is_private and not a.is_loopback and not a.is_link_local and ip not in out:
            out.append(ip)
    return out
