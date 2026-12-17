/**
 * Server-side AI quota (pure logic). Values come from the admin-managed
 * config/quotas document; DEFAULT_QUOTAS is only a safe fallback.
 * On-device free features never consume server quota.
 */
export type QuotaFeature = 'chat' | 'tryOn' | 'recognition';
export type Tier = 'free' | 'premium';

export interface Limits { daily: number; monthly: number }
export type QuotaConfig = Record<Tier, Record<QuotaFeature, Limits>>;

export const DEFAULT_QUOTAS: QuotaConfig = {
  free: {
    chat: { daily: 5, monthly: 30 },
    tryOn: { daily: 1, monthly: 3 },
    recognition: { daily: 10, monthly: 60 },
  },
  premium: {
    chat: { daily: 40, monthly: 600 },
    tryOn: { daily: 5, monthly: 40 },
    recognition: { daily: 60, monthly: 1200 },
  },
};

export const FEATURES: QuotaFeature[] = ['chat', 'tryOn', 'recognition'];

/** Merges a (possibly partial or malformed) config doc over the defaults. */
export function mergeQuotaConfig(raw: unknown): QuotaConfig {
  const out: QuotaConfig = JSON.parse(JSON.stringify(DEFAULT_QUOTAS));
  if (!raw || typeof raw !== 'object') return out;
  for (const tier of ['free', 'premium'] as Tier[]) {
    const t = (raw as Record<string, unknown>)[tier];
    if (!t || typeof t !== 'object') continue;
    for (const f of FEATURES) {
      const l = (t as Record<string, unknown>)[f] as Partial<Limits> | undefined;
      if (!l || typeof l !== 'object') continue;
      for (const k of ['daily', 'monthly'] as const) {
        const v = l[k];
        if (typeof v === 'number' && Number.isInteger(v) && v >= 0) out[tier][f][k] = v;
      }
    }
  }
  return out;
}

/** UTC period keys: day "YYYY-MM-DD", month "YYYY-MM". */
export function periodKeys(now: Date): { day: string; month: string } {
  const iso = now.toISOString();
  return { day: iso.slice(0, 10), month: iso.slice(0, 7) };
}

export function resetDates(now: Date): { dayReset: Date; monthReset: Date } {
  const y = now.getUTCFullYear(), m = now.getUTCMonth(), d = now.getUTCDate();
  return {
    dayReset: new Date(Date.UTC(y, m, d + 1)),
    monthReset: new Date(Date.UTC(y, m + 1, 1)),
  };
}

/** Stored usage: users/{uid}/usage/{month} → { [feature]: {month: n, days: {day: n}} }. */
export interface FeatureUsage { month: number; days: Record<string, number> }

export interface ConsumeResult {
  allowed: boolean;
  reason?: 'daily_limit' | 'monthly_limit';
  next: FeatureUsage;
  remainingDay: number;
  remainingMonth: number;
  dayReset: string;
  monthReset: string;
}

export function consume(
  usage: FeatureUsage | undefined, limits: Limits, now: Date, amount = 1,
): ConsumeResult {
  const { day } = periodKeys(now);
  const { dayReset, monthReset } = resetDates(now);
  // Only keep today's day counter; older days are irrelevant to limits.
  const cur: FeatureUsage = {
    month: usage?.month ?? 0,
    days: { [day]: usage?.days?.[day] ?? 0 },
  };
  const usedDay = cur.days[day];
  const base = {
    dayReset: dayReset.toISOString(),
    monthReset: monthReset.toISOString(),
  };
  if (cur.month + amount > limits.monthly) {
    return { allowed: false, reason: 'monthly_limit', next: cur,
      remainingDay: Math.max(0, Math.min(limits.daily - usedDay, limits.monthly - cur.month)),
      remainingMonth: Math.max(0, limits.monthly - cur.month), ...base };
  }
  if (usedDay + amount > limits.daily) {
    return { allowed: false, reason: 'daily_limit', next: cur,
      remainingDay: Math.max(0, limits.daily - usedDay),
      remainingMonth: Math.max(0, limits.monthly - cur.month), ...base };
  }
  const next: FeatureUsage = { month: cur.month + amount, days: { [day]: usedDay + amount } };
  return {
    allowed: true, next,
    remainingDay: Math.min(limits.daily - next.days[day], limits.monthly - next.month),
    remainingMonth: limits.monthly - next.month,
    ...base,
  };
}

/**
 * Gives back a unit consumed at `consumedAt` (failed provider call). Refunds
 * into a different month are no-ops; counters never go below zero.
 */
export function refund(
  usage: FeatureUsage | undefined, consumedAt: Date, now: Date, amount = 1,
): FeatureUsage {
  const cur: FeatureUsage = { month: usage?.month ?? 0, days: { ...(usage?.days ?? {}) } };
  if (periodKeys(consumedAt).month !== periodKeys(now).month) return cur;
  const d = periodKeys(consumedAt).day;
  cur.month = Math.max(0, cur.month - amount);
  if (cur.days[d] !== undefined) cur.days[d] = Math.max(0, cur.days[d] - amount);
  return cur;
}
