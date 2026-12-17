/**
 * AI request de-duplication (pure logic).
 *
 * - Identical requests (same normalized text, locale, wardrobe facts and
 *   sanitized weather) within the TTL return the stored answer: no provider
 *   call, no quota, no budget. The key is a SHA-256 hash; the raw text is
 *   never used as a document id or logged. Entries live under the user's own
 *   tree (users/{uid}/aiCache) so they are deleted with the account.
 * - A client `requestId` makes retries idempotent: a finished request is
 *   replayed, a running one is rejected instead of being charged twice.
 */
import { createHash } from 'node:crypto';

/** Lower-cases, NFC-normalizes and collapses whitespace (locale-independent; Turkish dotted İ folded). */
export function normalizeRequestText(text: string): string {
  // 'İ'.toLowerCase() is 'i' + U+0307; fold it so "GİYSEM" and "giysem" share a key.
  return text.normalize('NFC').replace(/\s+/g, ' ').trim().toLowerCase().replace(/i\u0307/g, 'i').normalize('NFC');
}

function stable(v: unknown): unknown {
  if (Array.isArray(v)) return v.map(stable);
  if (v && typeof v === 'object') {
    return Object.keys(v as Record<string, unknown>).sort()
      .reduce<Record<string, unknown>>((o, k) => { o[k] = stable((v as Record<string, unknown>)[k]); return o; }, {});
  }
  return v;
}

/** Order-independent fingerprint of the facts sent to the model. */
export function factsFingerprint(facts: ReadonlyArray<{ id: string }>): string {
  const sorted = [...facts].sort((a, b) => (a.id < b.id ? -1 : a.id > b.id ? 1 : 0));
  return createHash('sha256').update(JSON.stringify(stable(sorted))).digest('hex');
}

export function chatCacheKey(p: {
  feature: string; text: string; locale: string; factsFingerprint: string; weather?: unknown; model: string;
}): string {
  const payload = JSON.stringify(stable({
    v: 1, f: p.feature, t: normalizeRequestText(p.text), l: p.locale.toLowerCase(),
    w: p.weather ?? null, d: p.factsFingerprint, m: p.model,
  }));
  return createHash('sha256').update(payload).digest('hex');
}

export function isFresh(expiresAtMs: number | undefined, nowMs: number): boolean {
  return typeof expiresAtMs === 'number' && expiresAtMs > nowMs;
}

/** Client request ids: UUID-like, bounded. */
export const REQUEST_ID_RE = /^[A-Za-z0-9-]{8,64}$/;

export type RequestMarker =
  | { status: 'processing'; startedAt: number }
  | { status: 'done'; startedAt: number; response: unknown }
  | { status: 'failed'; startedAt: number }
  | undefined;

export const REQUEST_STALE_MS = 2 * 60_000;

export type RequestDecision = 'run' | 'replay' | 'in_progress';

/** What to do with a (possibly retried) request id. */
export function decideRequest(m: RequestMarker, nowMs: number): RequestDecision {
  if (!m) return 'run';
  if (m.status === 'done') return 'replay';
  if (m.status === 'failed') return 'run';
  return nowMs - m.startedAt > REQUEST_STALE_MS ? 'run' : 'in_progress';
}
