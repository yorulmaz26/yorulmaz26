/** Rounds a coordinate to ~0.1° (≈11 km) so exact location never leaves the device cache key. */
export function roundCoord(v: number, step = 0.1): number {
  if (!Number.isFinite(v)) throw new RangeError('coordinate must be finite');
  const r = Math.round(v / step) * step;
  return Math.round(r * 10) / 10;
}

export function validLatLon(lat: unknown, lon: unknown): lat is number {
  return typeof lat === 'number' && typeof lon === 'number'
    && Number.isFinite(lat) && Number.isFinite(lon)
    && lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
}

/** Cache key for a rounded location and a local day (YYYY-MM-DD). */
export function weatherCacheKey(lat: number, lon: number, day: string): string {
  return `${roundCoord(lat).toFixed(1)}_${roundCoord(lon).toFixed(1)}_${day}`;
}
