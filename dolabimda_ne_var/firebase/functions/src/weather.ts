import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { db } from './admin';
import { ENFORCE_APP_CHECK, WEATHER_PROVIDER } from './config';
import { obj, optString, requireAuth } from './common';
import { roundCoord, validLatLon, weatherCacheKey } from './lib/geo';

export interface DayForecast {
  day: string; tempMinC: number; tempMaxC: number; precipMm: number; windKph: number;
  fetchedAt: string; source: string;
}

export interface WeatherProvider {
  readonly name: string;
  geocode(city: string, lang: string): Promise<{ lat: number; lon: number; name: string } | null>;
  forecast(lat: number, lon: number, day: string): Promise<DayForecast | null>;
}

/** Open-Meteo (keyless). Free tier is for non-commercial use: see docs/v2-backend.md. */
export class OpenMeteoProvider implements WeatherProvider {
  readonly name = 'open-meteo';

  async geocode(city: string, lang: string) {
    const u = new URL('https://geocoding-api.open-meteo.com/v1/search');
    u.searchParams.set('name', city);
    u.searchParams.set('count', '1');
    u.searchParams.set('language', lang);
    const res = await fetch(u, { signal: AbortSignal.timeout(8000) });
    if (!res.ok) throw new Error(`geocode_http_${res.status}`);
    const b = (await res.json()) as { results?: Array<{ latitude: number; longitude: number; name: string }> };
    const r = b.results?.[0];
    return r ? { lat: r.latitude, lon: r.longitude, name: r.name } : null;
  }

  async forecast(lat: number, lon: number, day: string): Promise<DayForecast | null> {
    const u = new URL('https://api.open-meteo.com/v1/forecast');
    u.searchParams.set('latitude', String(lat));
    u.searchParams.set('longitude', String(lon));
    u.searchParams.set('daily', 'temperature_2m_max,temperature_2m_min,precipitation_sum,wind_speed_10m_max');
    u.searchParams.set('timezone', 'auto');
    u.searchParams.set('start_date', day);
    u.searchParams.set('end_date', day);
    const res = await fetch(u, { signal: AbortSignal.timeout(8000) });
    if (res.status === 400) return null; // day outside the forecast range
    if (!res.ok) throw new Error(`forecast_http_${res.status}`);
    const b = (await res.json()) as { daily?: Record<string, Array<number | null>> };
    const d = b.daily;
    const tmax = d?.temperature_2m_max?.[0], tmin = d?.temperature_2m_min?.[0];
    if (tmax == null || tmin == null) return null;
    return {
      day, tempMinC: tmin, tempMaxC: tmax,
      precipMm: d?.precipitation_sum?.[0] ?? 0,
      windKph: d?.wind_speed_10m_max?.[0] ?? 0,
      fetchedAt: new Date().toISOString(), source: this.name,
    };
  }
}

export function configuredWeatherProvider(): WeatherProvider | null {
  return WEATHER_PROVIDER.value() === 'open-meteo' ? new OpenMeteoProvider() : null;
}

const CACHE_MS = 3 * 60 * 60 * 1000;
const DAY_RE = /^\d{4}-\d{2}-\d{2}$/;

export const weatherForecast = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  requireAuth(req);
  const data = obj(req.data);
  const provider = configuredWeatherProvider();
  if (!provider) throw new HttpsError('unavailable', 'weather_not_configured');
  const day = optString(data, 'day', 10) ?? new Date().toISOString().slice(0, 10);
  if (!DAY_RE.test(day)) throw new HttpsError('invalid-argument', 'invalid_day');
  const lang = optString(data, 'lang', 5) ?? 'en';

  let lat: number, lon: number, place: string | undefined;
  if (validLatLon(data.lat, data.lon)) {
    lat = roundCoord(data.lat as number);
    lon = roundCoord(data.lon as number);
  } else {
    const city = optString(data, 'city', 80);
    if (!city) throw new HttpsError('invalid-argument', 'location_or_city_required');
    const g = await provider.geocode(city, lang).catch(() => {
      throw new HttpsError('unavailable', 'weather_provider_error');
    });
    if (!g) throw new HttpsError('not-found', 'city_not_found');
    lat = roundCoord(g.lat); lon = roundCoord(g.lon); place = g.name;
  }

  const ref = db().doc(`weatherCache/${weatherCacheKey(lat, lon, day)}`);
  const cached = await ref.get();
  const at = (cached.get('cachedAt') as Timestamp | undefined)?.toMillis() ?? 0;
  if (cached.exists && Date.now() - at < CACHE_MS) {
    return { ...(cached.get('forecast') as DayForecast), place, approxLat: lat, approxLon: lon, cached: true };
  }
  const f = await provider.forecast(lat, lon, day).catch(() => {
    throw new HttpsError('unavailable', 'weather_provider_error');
  });
  if (!f) throw new HttpsError('out-of-range', 'forecast_unavailable_for_day');
  await ref.set({ forecast: f, cachedAt: FieldValue.serverTimestamp() });
  return { ...f, place, approxLat: lat, approxLon: lon, cached: false };
});
