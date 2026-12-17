/**
 * Global daily AI budget (pure logic). Every provider call reserves its
 * estimated cost before it runs; failed calls release it. When the cap is
 * reached new calls are refused with an honest "temporarily unavailable"
 * (the app falls back to its on-device engine). Crossing an alert threshold
 * emits exactly one structured warning per threshold and day
 * (`ai.budget_threshold`), which a log-based metric/alert policy can watch.
 * Cost values are publisher estimates (provider price list), not measured spend.
 */
export interface BudgetState { spentCents: number; alerted: number[] }

export const ALERT_THRESHOLDS = [50, 80, 100]; // percent of the daily cap

export interface BudgetStep {
  allowed: boolean;
  next: BudgetState;
  /** Thresholds crossed by this reservation (to log once). */
  crossed: number[];
}

export function reserveBudget(
  s: BudgetState | undefined, costCents: number, capCents: number, thresholds = ALERT_THRESHOLDS,
): BudgetStep {
  const cur: BudgetState = { spentCents: Math.max(0, s?.spentCents ?? 0), alerted: [...(s?.alerted ?? [])] };
  // cap <= 0 disables AI spending entirely (safe default for a misconfiguration).
  if (capCents <= 0 || cur.spentCents + costCents > capCents) {
    const crossed = !cur.alerted.includes(100) && capCents > 0 ? [100] : [];
    return { allowed: false, next: { ...cur, alerted: [...cur.alerted, ...crossed] }, crossed };
  }
  const spent = cur.spentCents + costCents;
  const crossed = thresholds.filter((t) => !cur.alerted.includes(t) && spent * 100 >= t * capCents);
  return { allowed: true, next: { spentCents: spent, alerted: [...cur.alerted, ...crossed] }, crossed };
}

/** Gives back a reservation (failed call); never below zero, alerts stay sent. */
export function releaseBudget(s: BudgetState | undefined, costCents: number): BudgetState {
  return { spentCents: Math.max(0, (s?.spentCents ?? 0) - costCents), alerted: [...(s?.alerted ?? [])] };
}
