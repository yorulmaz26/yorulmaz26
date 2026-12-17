/**
 * Server-side data export (GDPR/KVKK access & portability). Converts Firestore
 * values to plain JSON and lists which collections were included. Secrets are
 * never stored per user (purchase tokens are kept only as SHA-256 hashes), so
 * nothing needs redaction beyond dropping internal markers below.
 */
export const EXPORT_SKIP_COLLECTIONS = new Set(['aiRequests']); // transient idempotency markers
export const EXPORT_MAX_DOCS = 20_000;
export const EXPORT_RETENTION_DAYS = 7;

export function toPlain(v: unknown): unknown {
  if (v === null || v === undefined) return v ?? null;
  if (Array.isArray(v)) return v.map(toPlain);
  if (typeof v === 'object') {
    const o = v as Record<string, unknown> & { toDate?: () => Date; path?: string; latitude?: number };
    if (typeof o.toDate === 'function') return o.toDate().toISOString(); // Timestamp
    if (typeof o.path === 'string' && 'firestore' in o) return o.path; // DocumentReference
    if (Buffer.isBuffer(o)) return `<${o.length} bytes>`;
    const out: Record<string, unknown> = {};
    for (const k of Object.keys(o).sort()) out[k] = toPlain(o[k]);
    return out;
  }
  return v;
}

export function exportFileName(now: Date): string {
  return `export-${now.toISOString().replace(/[:.]/g, '-')}.json`;
}
