import type pg from "pg";
import { TOMBSTONE_RETENTION_MS } from "./sync/service.js";

export const SECURITY_EVENT_RETENTION_MS = 365 * 24 * 60 * 60 * 1000;
const DAY = 86_400_000;

/** Periodic retention clean-up. Safe to run concurrently on several replicas. */
export async function runMaintenance(pool: pg.Pool, nowMs: number) {
  const r1 = await pool.query("DELETE FROM sync_docs WHERE deleted AND updated_at < $1", [new Date(nowMs - TOMBSTONE_RETENTION_MS)]);
  // Expired, or revoked for more than 30 days (kept that long so reuse can still be detected).
  const r2 = await pool.query("DELETE FROM refresh_tokens WHERE expires_at < $1 OR revoked_at < $2", [
    new Date(nowMs),
    new Date(nowMs - 30 * DAY),
  ]);
  const r3 = await pool.query("DELETE FROM ai_usage WHERE window_start < $1", [new Date(nowMs - 2 * DAY)]);
  const r4 = await pool.query("DELETE FROM security_events WHERE at < $1", [new Date(nowMs - SECURITY_EVENT_RETENTION_MS)]);
  return { tombstones: r1.rowCount ?? 0, refreshTokens: r2.rowCount ?? 0, aiUsage: r3.rowCount ?? 0, securityEvents: r4.rowCount ?? 0 };
}
