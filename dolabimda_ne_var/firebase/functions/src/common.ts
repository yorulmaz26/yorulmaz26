import { CallableRequest, HttpsError } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions/v2';

/** Returns the caller uid or throws. */
export function requireAuth(req: CallableRequest<unknown>): string {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'sign_in_required');
  return uid;
}

export function obj(data: unknown): Record<string, unknown> {
  if (!data || typeof data !== 'object' || Array.isArray(data)) {
    throw new HttpsError('invalid-argument', 'bad_request');
  }
  return data as Record<string, unknown>;
}

export function reqString(o: Record<string, unknown>, key: string, max: number, pattern?: RegExp): string {
  const v = o[key];
  if (typeof v !== 'string') throw new HttpsError('invalid-argument', `missing_${key}`);
  const t = v.trim();
  if (!t || t.length > max || (pattern && !pattern.test(t))) {
    throw new HttpsError('invalid-argument', `invalid_${key}`);
  }
  return t;
}

export function optString(o: Record<string, unknown>, key: string, max: number): string | undefined {
  if (o[key] === undefined || o[key] === null) return undefined;
  return reqString(o, key, max);
}

export const ID_RE = /^[A-Za-z0-9_-]{1,64}$/;

/** Structured log with ids/codes only — never user content. */
export function logEvent(event: string, fields: Record<string, string | number | boolean | undefined>): void {
  logger.info(event, fields);
}
