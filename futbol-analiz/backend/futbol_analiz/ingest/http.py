"""Ortak HTTP istemcisi: nazik bekleme, yeniden deneme ve disk önbelleği."""
from __future__ import annotations

import os
import ssl
import time
from pathlib import Path

import httpx

from ..config import Settings, get_settings


class FetchError(RuntimeError):
    pass


def _ssl_context() -> ssl.SSLContext:
    cafile = os.environ.get("SSL_CERT_FILE") or os.environ.get("REQUESTS_CA_BUNDLE")
    return ssl.create_default_context(cafile=cafile) if cafile else ssl.create_default_context()


class Http:
    def __init__(self, settings: Settings | None = None):
        self.settings = settings or get_settings()
        self._client = httpx.Client(
            timeout=self.settings.http_timeout,
            follow_redirects=True,
            verify=_ssl_context(),
            headers={"User-Agent": self.settings.user_agent},
        )
        self._last = 0.0

    def close(self) -> None:
        self._client.close()

    def __enter__(self) -> "Http":
        return self

    def __exit__(self, *exc) -> None:
        self.close()

    def _wait(self) -> None:
        delta = time.monotonic() - self._last
        if delta < self.settings.http_delay:
            time.sleep(self.settings.http_delay - delta)
        self._last = time.monotonic()

    def get(self, url: str, *, headers: dict | None = None, params: dict | None = None,
            retries: int = 3) -> httpx.Response:
        err: Exception | None = None
        for attempt in range(retries):
            self._wait()
            try:
                r = self._client.get(url, headers=headers, params=params)
                if r.status_code in (429, 500, 502, 503, 504):
                    raise FetchError(f"HTTP {r.status_code} {url}")
                return r
            except (httpx.HTTPError, FetchError) as e:  # ağ hatası: bekleyip yeniden dene
                err = e
                time.sleep(1.5 * (2 ** attempt))
        raise FetchError(f"{url} indirilemedi: {err}")

    def fetch_cached(self, url: str, path: Path, max_age_s: float | None) -> tuple[bytes | None, bool]:
        """Dosyayı önbellekten ya da ağdan getirir.

        max_age_s=None -> önbellekte varsa asla yeniden indirme (değişmeyen geçmiş sezonlar).
        Dönüş: (içerik veya None [404], ağdan mı geldi)
        """
        if path.exists() and (max_age_s is None or time.time() - path.stat().st_mtime < max_age_s):
            return path.read_bytes(), False
        r = self.get(url)
        if r.status_code == 404:
            return None, True
        if r.status_code != 200:
            if path.exists():  # ağ sorunu: eski kopyayı kullan
                return path.read_bytes(), False
            raise FetchError(f"HTTP {r.status_code} {url}")
        content = r.content
        # HTML hata sayfası gelirse CSV sanma
        if content[:200].lstrip().lower().startswith((b"<!doctype", b"<html")):
            if path.exists():
                return path.read_bytes(), False
            return None, True
        path.parent.mkdir(parents=True, exist_ok=True)
        tmp = path.with_suffix(path.suffix + ".tmp")
        tmp.write_bytes(content)
        tmp.replace(path)
        return content, True
