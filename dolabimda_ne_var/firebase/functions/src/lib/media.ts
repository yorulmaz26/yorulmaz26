/** Upload checks shared by try-on (and any future server-side media intake). */
export type MediaCheck = { ok: true } | { ok: false; reason: string };

const JPEG_MAGIC = [0xff, 0xd8, 0xff];

export function checkTryOnInput(
  f: { contentType?: string | null; size: number; head?: Uint8Array }, maxBytes: number,
): MediaCheck {
  if (f.contentType !== 'image/jpeg') return { ok: false, reason: 'input_type_not_allowed' };
  if (!Number.isFinite(f.size) || f.size <= 0) return { ok: false, reason: 'input_empty' };
  if (f.size > maxBytes) return { ok: false, reason: 'input_too_large' };
  if (f.head && !JPEG_MAGIC.every((b, i) => f.head![i] === b)) return { ok: false, reason: 'input_not_jpeg' };
  return { ok: true };
}
