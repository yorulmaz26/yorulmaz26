/**
 * External link validation for brand/affiliate/product URLs (V3 Style World
 * commercial fields) and any other URL the backend stores or returns.
 * Accepts only plain https links to public host names.
 */
export const MAX_URL_LENGTH = 2048;

const IPV4 = /^\d{1,3}(\.\d{1,3}){3}$/;
const BLOCKED_SUFFIXES = ['.localhost', '.local', '.internal', '.lan', '.home', '.corp', '.test', '.invalid', '.example'];

export type UrlCheck = { ok: true; url: string } | { ok: false; reason: string };

export function checkSafeHttpsUrl(raw: unknown, opts: { allowedHosts?: string[] } = {}): UrlCheck {
  if (typeof raw !== 'string') return { ok: false, reason: 'not_string' };
  const s = raw.trim();
  if (!s || s.length > MAX_URL_LENGTH) return { ok: false, reason: 'length' };
  // Control characters / whitespace inside a URL are never legitimate.
  if (/[\u0000-\u001f\u007f\s\\]/.test(s)) return { ok: false, reason: 'characters' };
  let u: URL;
  try { u = new URL(s); } catch { return { ok: false, reason: 'parse' }; }
  if (u.protocol !== 'https:') return { ok: false, reason: 'scheme' };
  if (u.username || u.password) return { ok: false, reason: 'credentials' };
  if (u.port && u.port !== '443') return { ok: false, reason: 'port' };
  const host = u.hostname.toLowerCase().replace(/\.$/, '');
  if (!host || host.startsWith('[') || host.includes(':') || IPV4.test(host)) return { ok: false, reason: 'ip_host' };
  if (/^\d+$/.test(host) || /^0x/i.test(host)) return { ok: false, reason: 'ip_host' };
  if (host === 'localhost' || !host.includes('.')) return { ok: false, reason: 'private_host' };
  if (BLOCKED_SUFFIXES.some((x) => host.endsWith(x))) return { ok: false, reason: 'private_host' };
  if (host.startsWith('xn--') === false && /[^a-z0-9.-]/.test(host)) return { ok: false, reason: 'host_chars' };
  if (opts.allowedHosts && opts.allowedHosts.length > 0) {
    const allowed = opts.allowedHosts.some((h) => host === h || host.endsWith(`.${h}`));
    if (!allowed) return { ok: false, reason: 'host_not_allowed' };
  }
  return { ok: true, url: u.toString() };
}
