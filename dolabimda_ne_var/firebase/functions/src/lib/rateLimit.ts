/** Fixed-window per-user rate limit (state lives in a Firestore doc). */
export interface WindowState { windowStart: number; count: number }

export function rateLimitStep(
  state: WindowState | undefined, nowMs: number, limit: number, windowMs = 60_000,
): { allowed: boolean; next: WindowState; retryAfterMs: number } {
  const fresh = !state || nowMs - state.windowStart >= windowMs;
  const cur: WindowState = fresh ? { windowStart: nowMs, count: 0 } : { ...state! };
  if (cur.count >= limit) {
    return { allowed: false, next: cur, retryAfterMs: cur.windowStart + windowMs - nowMs };
  }
  return { allowed: true, next: { ...cur, count: cur.count + 1 }, retryAfterMs: 0 };
}

/** Provider circuit breaker: opens after N consecutive failures for a cool-down. */
export interface BreakerState { failures: number; openUntil: number }

export const BREAKER_THRESHOLD = 5;
export const BREAKER_COOLDOWN_MS = 5 * 60_000;

export function breakerIsOpen(s: BreakerState | undefined, nowMs: number): boolean {
  return !!s && s.openUntil > nowMs;
}

export function breakerRecord(
  s: BreakerState | undefined, success: boolean, nowMs: number,
): BreakerState {
  if (success) return { failures: 0, openUntil: 0 };
  const failures = (s?.failures ?? 0) + 1;
  return {
    failures,
    openUntil: failures >= BREAKER_THRESHOLD ? nowMs + BREAKER_COOLDOWN_MS : (s?.openUntil ?? 0),
  };
}
