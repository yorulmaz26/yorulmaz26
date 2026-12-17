import { createHash } from "crypto";
import * as logger from "firebase-functions/logger";

/**
 * Hassas veri içermeyen günlük. Yalnızca izinli anahtarlar yazılır; kullanıcı kimliği
 * kısaltılmış özetle, satın alma token'ı hiç yazılmaz. Kayıt metni, başlık veya AI çıktısı ASLA loglanmaz.
 */
const ALLOWED = new Set([
  "fn", "uidHash", "task", "state", "code", "count", "ms", "productId", "notificationType", "status", "bytes",
]);

export function hashId(value: string): string {
  return createHash("sha256").update(value).digest("hex").slice(0, 12);
}

export function sanitize(fields: Record<string, unknown>): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(fields)) {
    if (!ALLOWED.has(k)) continue;
    if (typeof v === "string") out[k] = v.slice(0, 80);
    else if (typeof v === "number" || typeof v === "boolean") out[k] = v;
  }
  return out;
}

export const safeLog = {
  info: (msg: string, fields: Record<string, unknown> = {}) => logger.info(msg, sanitize(fields)),
  warn: (msg: string, fields: Record<string, unknown> = {}) => logger.warn(msg, sanitize(fields)),
  error: (msg: string, fields: Record<string, unknown> = {}) => logger.error(msg, sanitize(fields)),
};
