"""Lig tanımları (football-data.co.uk kodları)."""
from __future__ import annotations

from dataclasses import dataclass
from datetime import date


@dataclass(frozen=True)
class League:
    code: str            # football-data kodu (E0, T1, BRA ...)
    name: str            # Türkçe görünen ad
    country: str         # Türkçe ülke adı
    tier: int            # lig seviyesi (1 = en üst)
    kind: str            # "main" (sonuç + istatistik + erken/kapanış oran) | "extra" (sonuç + kapanış oranı)
    calendar_year: bool = False  # sezon takvim yılı mı (ör. Brezilya 2025)
    fd_country: str | None = None  # ek liglerde CSV'deki Country değeri
    fd_league: str | None = None   # ek liglerde CSV'deki League değeri


MAIN_LEAGUES: list[League] = [
    League("E0", "Premier Lig", "İngiltere", 1, "main"),
    League("E1", "Championship", "İngiltere", 2, "main"),
    League("E2", "League One", "İngiltere", 3, "main"),
    League("E3", "League Two", "İngiltere", 4, "main"),
    League("EC", "National League", "İngiltere", 5, "main"),
    League("SC0", "Premiership", "İskoçya", 1, "main"),
    League("SC1", "Championship", "İskoçya", 2, "main"),
    League("SC2", "League One", "İskoçya", 3, "main"),
    League("SC3", "League Two", "İskoçya", 4, "main"),
    League("D1", "Bundesliga", "Almanya", 1, "main"),
    League("D2", "2. Bundesliga", "Almanya", 2, "main"),
    League("I1", "Serie A", "İtalya", 1, "main"),
    League("I2", "Serie B", "İtalya", 2, "main"),
    League("SP1", "La Liga", "İspanya", 1, "main"),
    League("SP2", "La Liga 2", "İspanya", 2, "main"),
    League("F1", "Ligue 1", "Fransa", 1, "main"),
    League("F2", "Ligue 2", "Fransa", 2, "main"),
    League("N1", "Eredivisie", "Hollanda", 1, "main"),
    League("B1", "Pro League", "Belçika", 1, "main"),
    League("P1", "Primeira Liga", "Portekiz", 1, "main"),
    League("T1", "Süper Lig", "Türkiye", 1, "main"),
    League("G1", "Super League", "Yunanistan", 1, "main"),
]

EXTRA_LEAGUES: list[League] = [
    League("ARG", "Liga Profesional", "Arjantin", 1, "extra", True, "Argentina"),
    League("AUT", "Bundesliga", "Avusturya", 1, "extra", False, "Austria"),
    League("BRA", "Série A", "Brezilya", 1, "extra", True, "Brazil"),
    League("CHN", "Super League", "Çin", 1, "extra", True, "China"),
    League("DNK", "Superliga", "Danimarka", 1, "extra", False, "Denmark"),
    League("FIN", "Veikkausliiga", "Finlandiya", 1, "extra", True, "Finland"),
    League("IRL", "Premier Division", "İrlanda", 1, "extra", True, "Ireland"),
    League("JPN", "J1 League", "Japonya", 1, "extra", True, "Japan"),
    League("MEX", "Liga MX", "Meksika", 1, "extra", False, "Mexico"),
    League("NOR", "Eliteserien", "Norveç", 1, "extra", True, "Norway"),
    League("POL", "Ekstraklasa", "Polonya", 1, "extra", False, "Poland"),
    League("ROU", "Liga 1", "Romanya", 1, "extra", False, "Romania"),
    League("RUS", "Premier Liga", "Rusya", 1, "extra", False, "Russia"),
    League("SWE", "Allsvenskan", "İsveç", 1, "extra", True, "Sweden"),
    League("SWZ", "Super League", "İsviçre", 1, "extra", False, "Switzerland"),
    League("USA", "MLS", "ABD", 1, "extra", True, "USA"),
]

ALL_LEAGUES: dict[str, League] = {lg.code: lg for lg in MAIN_LEAGUES + EXTRA_LEAGUES}
EXTRA_BY_COUNTRY: dict[str, League] = {lg.fd_country: lg for lg in EXTRA_LEAGUES if lg.fd_country}


def season_code(start_year: int) -> str:
    """2025 -> '2526' (football-data dizin adı)."""
    return f"{start_year % 100:02d}{(start_year + 1) % 100:02d}"


def season_label(start_year: int) -> str:
    """2025 -> '2025/26'."""
    return f"{start_year}/{(start_year + 1) % 100:02d}"


def season_for_date(d: date, calendar_year: bool = False) -> str:
    """Bir maç tarihinin sezon etiketi. Avrupa takvimi Temmuz'da başlar."""
    if calendar_year:
        return str(d.year)
    start = d.year if d.month >= 7 else d.year - 1
    return season_label(start)


def normalize_extra_season(raw: str, calendar_year: bool) -> str:
    """Ek lig CSV'sindeki Season değerini ortak biçime çevirir ('2012/2013' -> '2012/13')."""
    raw = str(raw).strip()
    if "/" in raw:
        a, b = raw.split("/", 1)
        try:
            return season_label(int(a))
        except ValueError:
            return raw
    return raw


def current_season_start_year(today: date) -> int:
    return today.year if today.month >= 7 else today.year - 1
