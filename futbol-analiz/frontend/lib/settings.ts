// Kullanıcı ayarları (tarayıcıda localStorage). Erişilemezse varsayılanlara düşer.

export type DataModeSetting = "auto" | "live" | "snapshot";

export const STORAGE_KEYS = {
  apiBase: "apiBase",
  dataMode: "dataMode",
  lastLeague: "lastLeague",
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
