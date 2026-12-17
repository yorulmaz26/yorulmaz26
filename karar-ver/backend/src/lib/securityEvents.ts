import type { Queryable } from "../db/pool.js";

export type SecurityEventType =
  | "user_created"
  | "refresh_token_reuse"
  | "logout"
  | "account_deleted"
  | "google_token_rejected"
  | "rtdn_auth_failed"
  | "purchase_token_conflict";

/** Writes an audit event. `details` must never contain personal content (no tokens, text or emails). */
export async function writeSecurityEvent(
  db: Queryable,
  ev: { type: SecurityEventType; userId: string | null; ipHash: string | null; at: number; details?: Record<string, string | number | boolean> },
): Promise<void> {
  await db.query("INSERT INTO security_events(type, user_id, ip_hash, at, details) VALUES ($1, $2, $3, $4, $5)", [
    ev.type,
    ev.userId,
    ev.ipHash,
    new Date(ev.at),
    JSON.stringify(ev.details ?? {}),
  ]);
}
