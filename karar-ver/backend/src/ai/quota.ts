import type pg from "pg";
import { withTx } from "../db/pool.js";

export const AI_PER_MINUTE = 5;
export const AI_PER_DAY = 50;
const MINUTE = 60_000;
const DAY = 86_400_000;

class QuotaExceeded extends Error {
  constructor(readonly retryAfterSeconds: number) {
    super("quota");
  }
}

/** Atomically counts one AI request; returns null if allowed, else seconds until retry. */
export async function consumeAiQuota(pool: pg.Pool, userId: string, nowMs: number): Promise<number | null> {
  const minuteStart = Math.floor(nowMs / MINUTE) * MINUTE;
  const dayStart = Math.floor(nowMs / DAY) * DAY; // UTC day
  try {
    await withTx(pool, async (c) => {
      const bump = async (kind: "minute" | "day", start: number) =>
        (
          await c.query<{ count: number }>(
            `INSERT INTO ai_usage(user_id, window_kind, window_start, count) VALUES ($1, $2, $3, 1)
             ON CONFLICT (user_id, window_kind, window_start) DO UPDATE SET count = ai_usage.count + 1
             RETURNING count`,
            [userId, kind, new Date(start)],
          )
        ).rows[0]!.count;
      const day = await bump("day", dayStart);
      if (day > AI_PER_DAY) throw new QuotaExceeded(Math.ceil((dayStart + DAY - nowMs) / 1000));
      const minute = await bump("minute", minuteStart);
      if (minute > AI_PER_MINUTE) throw new QuotaExceeded(Math.ceil((minuteStart + MINUTE - nowMs) / 1000));
    });
    return null;
  } catch (err) {
    if (err instanceof QuotaExceeded) return Math.max(1, err.retryAfterSeconds);
    throw err;
  }
}
