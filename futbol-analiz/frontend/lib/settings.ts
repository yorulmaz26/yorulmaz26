// Kullanıcı ayarları (tarayıcıda localStorage). Erişilemezse varsayılanlara düşer.

export type DataModeSetting = "auto" | "live" | "snapshot";

export const STORAGE_KEYS = {
  apiBase: "apiBase",
  dataMode: "dataMode",
  lastLeague: "lastLeague",
  updateAuto: "updateAuto",
  updateUrl: "updateUrl",
  updateLastCheck: "updateLastCheck",
  updateManifest: "updateManifest",
} as const;

export const DATA_MODE_LABELS: Record<DataModeSetting, string> = {
  auto: "Otomatik",
  live: "Canlı",
  snapshot: "Anlık görüntü",
};

/** Derleme anında verilen varsayılan sunucu adresi (boşsa aynı köken: /api/...). */
export const DEFAULT_API_BASE = (process.env.NEXT_PUBLIC_API_BASE ?? "").trim();

/** Anlık görüntü dosyalarının kökü (uygulamayla aynı kökende). */
export const SNAPSHOT_BASE = (process.env.NEXT_PUBLIC_SNAPSHOT_BASE ?? "/snapshot").replace(/\/+$/, "");

export const APP_VERSION = process.env.NEXT_PUBLIC_APP_VERSION ?? "0.0.0";

/** Günlük veri güncellemesinin herkese açık manifest adresi (docs/GUNCELLEME.md). */
export const PUBLIC_UPDATE_URL = "https://raw.githubusercontent.com/yorulmaz26/yorulmaz26/futbol-analiz-veri/manifest.json";

/** Derleme anında verilen güncelleme manifest adresi; boşsa herkese açık varsayılan. */
export const DEFAULT_UPDATE_URL = (process.env.NEXT_PUBLIC_UPDATE_URL ?? "").trim() || PUBLIC_UPDATE_URL;

function safeGet(key: string): string | null {
  try {
    return typeof window === "undefined" ? null : window.localStorage.getItem(key);
  } catch {
    return null;
  }
}

function safeSet(key: string, value: string | null): void {
  try {
    if (typeof window === "undefined") return;
    if (value === null || value === "") window.localStorage.removeItem(key);
    else window.localStorage.setItem(key, value);
  } catch {
    /* depolama kapalı olabilir (gizli pencere vb.) */
  }
}

/** "192.168.1.20:8000/" → "http://192.168.1.20:8000" */
export function normalizeApiBase(raw: string): string {
  let v = raw.trim();
  if (!v) return "";
  if (!/^https?:\/\//i.test(v)) v = `http://${v}`;
  v = v.replace(/\/+$/, "");
  // Kullanıcı yanlışlıkla /api ile bitirdiyse kırp (uç noktalar zaten /api/... ile başlar)
  v = v.replace(/\/api$/i, "");
  return v;
}

export function isValidApiBase(raw: string): boolean {
  const v = normalizeApiBase(raw);
  if (!v) return true;
  try {
    const u = new URL(v);
    return (u.protocol === "http:" || u.protocol === "https:") && !!u.hostname;
  } catch {
    return false;
  }
}

export function getStoredApiBase(): string | null {
  return safeGet(STORAGE_KEYS.apiBase);
}

export function getApiBase(): string {
  const stored = getStoredApiBase();
  return normalizeApiBase(stored ?? DEFAULT_API_BASE);
}

export function setStoredApiBase(v: string): void {
  safeSet(STORAGE_KEYS.apiBase, v ? normalizeApiBase(v) : null);
}

export function getDataModeSetting(): DataModeSetting {
  const v = safeGet(STORAGE_KEYS.dataMode);
  return v === "live" || v === "snapshot" || v === "auto" ? v : "auto";
}

export function setDataModeSetting(v: DataModeSetting): void {
  safeSet(STORAGE_KEYS.dataMode, v === "auto" ? null : v);
}

export function getLastLeague(): string | null {
  return safeGet(STORAGE_KEYS.lastLeague);
}

export function setLastLeague(code: string): void {
  safeSet(STORAGE_KEYS.lastLeague, code);
}

// ---------------- Veri güncellemesi ----------------

/** Otomatik güncelleme varsayılan olarak açıktır ("0" saklanırsa kapalı). */
export function getUpdateAuto(): boolean {
  return safeGet(STORAGE_KEYS.updateAuto) !== "0";
}

export function setUpdateAuto(on: boolean): void {
  safeSet(STORAGE_KEYS.updateAuto, on ? null : "0");
}

export function isValidUpdateUrl(raw: string): boolean {
  const v = raw.trim();
  if (!v) return true; // boş = varsayılan
  try {
    const u = new URL(v);
    return (u.protocol === "https:" || u.protocol === "http:") && !!u.hostname;
  } catch {
    return false;
  }
}

export function getStoredUpdateUrl(): string | null {
  const v = safeGet(STORAGE_KEYS.updateUrl);
  return v && isValidUpdateUrl(v) ? v.trim() : null;
}

/** Kullanılacak manifest adresi: kullanıcı ayarı, yoksa derleme varsayılanı. */
export function getUpdateUrl(): string {
  return getStoredUpdateUrl() ?? DEFAULT_UPDATE_URL;
}

/** Boş ya da varsayılanla aynı adres saklanmaz (varsayılan sonradan değişirse izlensin). */
export function setStoredUpdateUrl(v: string | null): void {
  const t = (v ?? "").trim();
  safeSet(STORAGE_KEYS.updateUrl, t && t !== DEFAULT_UPDATE_URL ? t : null);
}

export function getJsonSetting<T>(key: string, check: (x: unknown) => x is T): T | null {
  const raw = safeGet(key);
  if (!raw) return null;
  try {
    const v: unknown = JSON.parse(raw);
    return check(v) ? v : null;
  } catch {
    return null;
  }
}

export function setJsonSetting(key: string, value: unknown): void {
  safeSet(key, value == null ? null : JSON.stringify(value));
}
