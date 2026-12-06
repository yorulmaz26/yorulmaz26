"""Open-Meteo saat seçimi (biçim örneği SENTETİK)."""
from datetime import datetime, timezone

from futbol_analiz.ingest.open_meteo import pick_hour


def test_pick_nearest_hour():
    payload = {"hourly": {"time": ["2026-12-05T14:00", "2026-12-05T15:00", "2026-12-05T16:00"],
                          "temperature_2m": [5.0, 6.0, 7.0], "precipitation": [0, 0.4, 1.0],
                          "wind_speed_10m": [10, 12, 14], "relative_humidity_2m": [80, 82, 85],
                          "weather_code": [3, 61, 63]}}
    r = pick_hour(payload, datetime(2026, 12, 5, 15, 20, tzinfo=timezone.utc))
    assert r["temperature_c"] == 6.0 and r["weather_code"] == 61
    assert pick_hour(payload, datetime(2026, 12, 6, 15, 0, tzinfo=timezone.utc)) is None
