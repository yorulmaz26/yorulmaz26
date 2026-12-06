"""Uygulama ayarları (ortam değişkenleri, `FA_` öneki)."""
from __future__ import annotations

import os
from dataclasses import dataclass, field
from pathlib import Path

BACKEND_DIR = Path(__file__).resolve().parent.parent


def _env(name: str, default: str | None = None) -> str | None:
    return os.environ.get(f"FA_{name}", default)


@dataclass
class Settings:
    database_url: str = field(
        default_factory=lambda: _env("DATABASE_URL", "postgresql+psycopg://postgres@localhost:5432/futbol")
    )
    data_dir: Path = field(default_factory=lambda: Path(_env("DATA_DIR", str(BACKEND_DIR / "data"))))
    # İlk sezonun başlangıç yılı (2005 -> 2005/06)
    first_season_year: int = field(default_factory=lambda: int(_env("FIRST_SEASON", "2005")))
    # Virgülle ayrılmış lig kodları; boşsa tüm ana + ek ligler
    leagues: list[str] = field(
        default_factory=lambda: [x.strip() for x in (_env("LEAGUES", "") or "").split(",") if x.strip()]
    )
    include_extra_leagues: bool = field(default_factory=lambda: _env("EXTRA_LEAGUES", "1") == "1")
    api_football_key: str | None = field(default_factory=lambda: _env("API_FOOTBALL_KEY"))
    api_football_base: str = field(
        default_factory=lambda: _env("API_FOOTBALL_BASE", "https://v3.football.api-sports.io")
    )
    open_meteo_enabled: bool = field(default_factory=lambda: _env("OPEN_METEO", "0") == "1")
    http_timeout: float = field(default_factory=lambda: float(_env("HTTP_TIMEOUT", "60")))
    http_delay: float = field(default_factory=lambda: float(_env("HTTP_DELAY", "0.4")))
    user_agent: str = field(
        default_factory=lambda: _env("USER_AGENT", "futbol-analiz/0.1 (arastirma amacli istemci)")
    )
    # API (FastAPI) için izin verilen kökenler
    cors_origins: list[str] = field(
        default_factory=lambda: [x.strip() for x in (_env("CORS_ORIGINS", "*") or "*").split(",")]
    )

    @property
    def raw_dir(self) -> Path:
        return self.data_dir / "raw"

    @property
    def cache_dir(self) -> Path:
        return self.data_dir / "cache"

    @property
    def artifacts_dir(self) -> Path:
        return self.data_dir / "artifacts"

    def ensure_dirs(self) -> None:
        for p in (self.data_dir, self.raw_dir, self.cache_dir, self.artifacts_dir):
            p.mkdir(parents=True, exist_ok=True)


_settings: Settings | None = None


def get_settings() -> Settings:
    global _settings
    if _settings is None:
        _settings = Settings()
    return _settings


def set_settings(s: Settings) -> None:
    """Testler için ayarları değiştir."""
    global _settings
    _settings = s
