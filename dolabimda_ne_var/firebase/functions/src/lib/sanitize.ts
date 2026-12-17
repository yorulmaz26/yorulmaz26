/**
 * Prompt-injection hardening helpers. User-controlled values reach the model
 * only as bounded, charset-restricted data fields; free text is JSON-encoded
 * inside a labelled block. Model output is stripped of links/markup before it
 * is shown, and validated against the owned-garment set (aiSchema.ts).
 */

/** Short enum-like token (category, colour, pattern…): letters, digits, space, #._/- only. */
export function safeToken(v: unknown, max: number): string | undefined {
  if (typeof v !== 'string') return undefined;
  // Over-long values are rejected, not truncated (a cut could hide the tail of a payload).
  const t = v.normalize('NFC').trim();
  if (!t || t.length > max || !/^[\p{L}\p{N} #._/-]+$/u.test(t)) return undefined;
  return t;
}

export interface SafeWeather { tempMinC?: number; tempMaxC?: number; precipitationPct?: number; condition?: string }

function num(v: unknown, lo: number, hi: number): number | undefined {
  return typeof v === 'number' && Number.isFinite(v) && v >= lo && v <= hi ? Math.round(v * 10) / 10 : undefined;
}

/** Whitelists the weather object the client may attach (numbers + a short code only). */
export function sanitizeWeather(raw: unknown): SafeWeather | undefined {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return undefined;
  const o = raw as Record<string, unknown>;
  const w: SafeWeather = {};
  const mn = num(o.tempMinC ?? o.minC ?? o.min, -60, 60); if (mn !== undefined) w.tempMinC = mn;
  const mx = num(o.tempMaxC ?? o.maxC ?? o.max, -60, 60); if (mx !== undefined) w.tempMaxC = mx;
  const p = num(o.precipitationPct ?? o.precipitation ?? o.rain, 0, 100); if (p !== undefined) w.precipitationPct = p;
  const c = typeof o.condition === 'string' && /^[a-z_]{1,24}$/.test(o.condition) ? o.condition : undefined;
  if (c) w.condition = c;
  return Object.keys(w).length ? w : undefined;
}

/** Removes links, markdown images/links, HTML tags and control characters from model text. */
export function stripLinksAndMarkup(s: string): string {
  return s
    .replace(/!\[[^\]]*\]\([^)]*\)/g, '')
    .replace(/\[([^\]]*)\]\([^)]*\)/g, '$1')
    .replace(/<[^>]{0,200}>/g, '')
    .replace(/\b(?:https?|ftp|file|data|javascript):\S*/gi, '')
    .replace(/\bwww\.\S+/gi, '')
    .replace(/[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f\u202a-\u202e\u2066-\u2069]/g, '')
    .replace(/[ \t]{2,}/g, ' ')
    .trim();
}

/** Bounds the serialized wardrobe facts (cost/token control); keeps the first N that fit. */
export function capFacts<T>(facts: T[], maxChars: number): T[] {
  const out: T[] = [];
  let size = 2;
  for (const f of facts) {
    const n = JSON.stringify(f).length + 1;
    if (size + n > maxChars) break;
    out.push(f); size += n;
  }
  return out;
}
